# platform

The code the console starts and the three interrupt handlers the game installs: what a port replaces first. The registers
and BIOS locations each reaches are counted in `PLATFORM.md`.

## Functions

- `CartridgeStart` — the start routine the header's start vector ($BFFE) names: installs the handlers below, clears RAM, chooses
  the NTSC or PAL display list and settings by the `PAL` register (the value $0F takes the first set; that it means NTSC is
  probable, not checked), sets `CHBASE`, `PMBASE`, `PRIOR`, `SIZEM`, `GRACTL` and the missile positions, then loops once
  per frame on $0041.
- `VerticalBlankDeferredHandler` — the deferred vertical blank (`VVBLKD`). Player 0's horizontal position (`HPOSP0`, kept in $004A) comes from
  the potentiometer the BIOS shadows at $0011 onward, for the controller $003B names: the routine keeps each controller's
  highest and lowest readings ($0028, $0030) and their middle ($002C), takes the reading's distance from that middle
  limited to $50, ignores changes under 2 and scales the result before adding $47; positions are held at $AC (or $B1 when
  bit 7 of $004B is set). With $0034 set the position comes instead from a quarter of the difference between $0011 and
  $0026, added to $0027 (a negative sum becomes 0, an overflow $71), and $0011 at $E4 leaves it unchanged; with $0036 set
  it is not moved at all. It then copies the nine colour shadows $0008-$0010 from `D_BD22+$14`, sets $0041 and counts
  $0025, which stops at $80.
- `DisplayListInterruptHandler` — the display list interrupt (`VDSLST`): writes `COLPF0` after `WSYNC` for band $0039 from `D_BD22+$1D`, or
  from `D_BD22+$24` while bit 7 of $003D is clear; while $0004 is negative the colour is mixed with $0001 and masked with
  $F6 (probably the attract mode's colour shift). After the seventh band it sets `DMACTL` to $3E.
- `KeyboardDeferredHandler` — the keypad handler (`VKYBDF`): see the state machine in `ARCHITECTURE.md`.

## Evidence

- the vectors: `CartridgeStart` stores the three handlers' addresses as `#<VerticalBlankDeferredHandler`/`#>VerticalBlankDeferredHandler` into `VVBLKD`,
  `#<KeyboardDeferredHandler`/`#>KeyboardDeferredHandler` into `VKYBDF` and `#<DisplayListInterruptHandler`/`#>DisplayListInterruptHandler` into `VDSLST` (`src/code_B000.s`)
- the start vector: the header `D_BFE8`'s last two bytes, $00 $B0
- the colour tables: `D_BD22+$1D` is `B6 96 96 38 38 2D 0A`, `D_BD22+$24` is `D6 D6 B6 96 38 2D 0A`
