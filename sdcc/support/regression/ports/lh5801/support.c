/* Hooks for ucsim5801's ucsim_lh5801 (uCsim running the Sail model of
   sail5801), the simulator this port's regression tests run on. uCsim.cmd
   puts uCsim's simif at ME1 FFF0H, an address no PC-1500 hardware answers
   to: 'p' then a byte prints the byte, 's' stops the simulation. */

unsigned char simByte;

void
_putchar(unsigned char c)
{
  simByte = c;
  __asm
    ldi a, #0x70
    sta #(0xFFF0)
    lda (_simByte)
    sta #(0xFFF0)
  __endasm;
}

void
_initEmu(void)
{
}

void
_exitEmu(void)
{
  __asm
    ldi a, #0x73
    sta #(0xFFF0)
  __endasm;
}
