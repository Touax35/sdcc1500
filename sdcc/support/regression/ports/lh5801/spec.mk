# Regression test specification for the lh5801 target (Sharp PC-1500),
# running on ucsim5801's ucsim_lh5801: uCsim with the Sail model of
# sail5801, a bare LH5801 in flat ME0 and ME1. Build ucsim5801 in
# ucsim5801/build next to this repository, or pass
# UCSIM_LH5801=/path/to/ucsim_lh5801.
#
# uCsim.cmd starts the program at 0100H with S at FEFDH and puts uCsim's
# simif at ME1 FFF0H (support.c prints and stops through it).
#
# Tests link with support/scripts/build-lh5801.sh (this port's two-pass
# area layout and its runtime library), loaded at 0100H.

UCSIM_LH5801 ?= $(abspath $(top_srcdir)/../../ucsim5801/build/src/sims/lh5801.src/ucsim_lh5801)
EMU = $(UCSIM_LH5801)
EMU_PORT_FLAG = -tLH5801
BUILD_LH5801 = $(top_srcdir)/support/scripts/build-lh5801.sh
LOAD_ADDR = 0100

# STACK_SIZE: what the gcc-torture tests size their arrays by (memcpy-1's
# are 128K without it); 4K, a modest share of a 28K PC-1500.
SDCCFLAGS += -mlh5801 --less-pedantic -DSTACK_SIZE=4096 -I$(top_srcdir) \
             -I$(top_srcdir)/device/include -I$(top_srcdir)/device/include/lh5801

OBJEXT = .rel
BINEXT = .ihx

# otherwise `make` deletes testfwk.rel and `make -j` will fail
.PRECIOUS: $(PORT_CASES_DIR)/%$(OBJEXT)

# Required extras
EXTRAS = $(PORT_CASES_DIR)/testfwk$(OBJEXT) $(PORT_CASES_DIR)/support$(OBJEXT)
include $(srcdir)/fwk/lib/spec.mk

# Link: build-lh5801.sh names its output after the first object, in the
# current directory, so each test links in its own directory.
# (build-lh5801.sh as a prerequisite also keeps Makefile.in's generic
# sdcc-driver rule, with otherwise the same prerequisites, from replacing this.)
%$(BINEXT): %$(OBJEXT) $(EXTRAS) $(FWKLIB) $(PORT_CASES_DIR)/fwk.lib $(BUILD_LH5801)
	cd $(dir $@) && $(abspath $(BUILD_LH5801)) $(abspath $< $(EXTRAS) $(PORT_CASES_DIR)/fwk.lib) $(LOAD_ADDR) > /dev/null
	mv $(basename $@)-$(LOAD_ADDR)-pc1500.ihx $@
	rm -f $(basename $@)-$(LOAD_ADDR)-pc1500.bin
	mv $(basename $@)-$(LOAD_ADDR)-pc1500.map $(basename $@).map

%$(OBJEXT): %.c
	$(VALGRIND) $(SDCC) $(SDCCFLAGS) -c $< -o $@

$(PORT_CASES_DIR)/%$(OBJEXT): $(PORTS_DIR)/$(PORT)/%.c
	$(SDCC) $(SDCCFLAGS) -c $< -o $@

$(PORT_CASES_DIR)/%$(OBJEXT): $(srcdir)/fwk/lib/%.c
	$(SDCC) $(SDCCFLAGS) -c $< -o $@


_clean:
