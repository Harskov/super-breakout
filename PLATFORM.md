# Platform boundary

What the game asks of the Atari 5200: the hardware registers and BIOS locations its code reads and
writes, the BIOS routines it calls or jumps to, and the interrupt vectors it points at its own code. A port or an
emulator provides these.

## Registers and BIOS locations

| Name | Address | Reads | Writes | Functions |
|---|---|---|---|---|
| VVBLKD | $0204 | 0 | 1 | 1 |
| VDSLST | $0206 | 0 | 1 | 1 |
| VKYBDF | $020A | 0 | 1 | 1 |
| HPOSP0 | $C000 | 0 | 2 | 2 |
| HPOSP1 | $C001 | 0 | 3 | 1 |
| HPOSM0 | $C004 | 0 | 1 | 1 |
| HPOSM1 | $C005 | 0 | 1 | 1 |
| HPOSM2 | $C006 | 0 | 1 | 1 |
| HPOSM3 | $C007 | 0 | 1 | 1 |
| SIZEP0 | $C008 | 0 | 3 | 2 |
| M0PL | $C008 | 1 | 0 | 1 |
| M1PL | $C009 | 1 | 0 | 1 |
| SIZEM | $C00C | 0 | 1 | 1 |
| P1PL | $C00D | 1 | 0 | 1 |
| TRIG0 | $C010 | 2 | 0 | 1 |
| PAL | $C014 | 1 | 0 | 1 |
| COLPF0 | $C016 | 0 | 1 | 1 |
| PRIOR | $C01B | 0 | 1 | 1 |
| GRACTL | $C01D | 0 | 1 | 1 |
| HITCLR | $C01E | 0 | 1 | 1 |
| CONSOL | $C01F | 0 | 3 | 3 |
| DMACTL | $D400 | 0 | 1 | 1 |
| PMBASE | $D407 | 0 | 1 | 1 |
| CHBASE | $D409 | 0 | 1 | 1 |
| WSYNC | $D40A | 0 | 1 | 1 |
| NMIEN | $D40E | 0 | 2 | 1 |
| AUDF1 | $E800 | 0 | 2 | 2 |
| AUDC1 | $E801 | 0 | 3 | 2 |
| AUDF2 | $E802 | 0 | 1 | 1 |
| AUDC2 | $E803 | 0 | 3 | 1 |
| AUDF3 | $E804 | 0 | 1 | 1 |
| AUDC3 | $E805 | 0 | 2 | 1 |
| AUDF4 | $E806 | 0 | 1 | 1 |
| AUDC4 | $E807 | 0 | 2 | 1 |
| AUDCTL | $E808 | 0 | 1 | 1 |
| RANDOM | $E80A | 3 | 0 | 2 |
| IRQEN | $E80E | 0 | 1 | 1 |
| SKCTL | $E80F | 0 | 1 | 1 |

## BIOS routines

| Address | Calls and jumps | Functions |
|---|---|---|

## Interrupt vectors the game sets

| Vector | Handler |
|---|---|
| VVBLKD | VerticalBlankDeferredHandler |
| VDSLST | DisplayListInterruptHandler |
| VKYBDF | KeyboardDeferredHandler |
