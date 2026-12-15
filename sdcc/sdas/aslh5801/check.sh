#!/bin/sh
# Assemble the LH5801 sources and compare listings with asxscn.py.
# Usage: check.sh /path/to/sdaslh5801 /path/to/aslh5801-sources

set -e
export PYTHONDONTWRITEBYTECODE=1
AS=$1
SRC=$2
if [ -z "$AS" ] || [ -z "$SRC" ]; then
    echo "usage: check.sh assembler sourcedir" >&2
    exit 2
fi
# The checks run in a temporary directory: make both paths absolute.
case $AS in /*) ;; *) AS=`pwd`/$AS ;; esac
case $SRC in /*) ;; *) SRC=`pwd`/$SRC ;; esac

TMP=`mktemp -d "${TMPDIR:-/tmp}/lh5801-as.XXXXXX"`
trap 'rm -rf "$TMP"' EXIT
cp "$SRC"/lh5801.asm "$SRC"/test.asm "$SRC"/lhrel.asm "$SRC"/lherr.asm "$SRC"/lhgbl.asm "$TMP"/
cd "$TMP"

echo "lh5801.asm"
"$AS" -l lh5801.asm
python3 "$SRC"/asxscn.py lh5801.lst

echo "test.asm"
"$AS" -l test.asm
python3 "$SRC"/asxscn.py test.lst

echo "lhrel.asm"
"$AS" -fflo lhrel.asm
python3 "$SRC"/asxscn.py lhrel.lst
if ! cmp -s "$SRC"/lhrel.expected lhrel.rel; then
    echo "lhrel.rel does not match lhrel.expected" >&2
    diff -u "$SRC"/lhrel.expected lhrel.rel >&2 || true
    exit 1
fi

echo "lhgbl.asm"
"$AS" -l lhgbl.asm

echo "lherr.asm"
if "$AS" -l lherr.asm >lherr.out 2>lherr.err; then
    echo "lherr.asm assembled without an error" >&2
    exit 1
fi
python3 "$SRC"/asxscn.py -c lherr.lst
python3 "$SRC"/asxscn.py --letters lherr.lst
for msg in \
    "Not a LH5801 instruction." \
    "Branch target must be in this area." \
    "Displacement must be absolute." \
    "Branching Range Exceeded." \
    "Byte value out of range." \
    "Invalid Addressing Mode." \
    "Manual format is LOP i (i = 0..255)." \
    "LOP distance must be absolute."
do
    if ! grep -q "$msg" lherr.err; then
        echo "lherr.asm did not report: $msg" >&2
        exit 1
    fi
done
o_count=`grep -c "Not a LH5801 instruction." lherr.err`
if [ "$o_count" -ne 79 ]; then
    echo "expected 79 LH5801V rejections, found $o_count" >&2
    exit 1
fi

echo "lh5801 assembler checks passed"
