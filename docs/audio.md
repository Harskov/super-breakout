# audio

The functions that write POKEY's sound registers. The label says only that: two of the three are much more than sound
(`func_B407` sets a game up, `func_B448` is the play routine). The sound register bits follow cc65's `_pokey.h`: an AUDC
value of $A8 is a pure tone at volume 8.

## Functions

- `func_BB7E` — adds one to player $003B's four-digit count in the line at $0650 (the digits $90-$99 are ANTIC's `0`-`9`
  with the colour bits $80), carrying into the digit before, and starts a pure tone at volume 8 on channel 1 (`AUDC1` $A8)
  at the frequency in $004F. That the count is the score is probable: it is the place `func_B250` puts each player's 0
  digit when a game starts. Called by `func_B448`.
- `func_B407` — sets each player up from $0040 down to 0 (`func_BC09`; $0066 = 2, $005A = $28, $005E = 0 for each),
  calls `func_BAE5` and `func_BC5A`, sets the frequencies of channels 1-3 (`AUDF1` $5B, `AUDF2` $60, `AUDF3` $6C), clears
  $004D, $004E, $0036 and $0037, fills eight bytes at $1BAC with $0F and falls into `func_B448`.
- `func_B448` — the play routine (1,693 bytes): every path through `func_B250` ends in it, by the jump in `func_B39A` or by
  falling through `func_B33F`, `func_B3B9`, `func_B3D6` and `func_B407`, so it runs every frame. It writes `AUDC1` and reads the texts `GAME OVER`, `PLAYER UP` and the words `OOPS`, `FAIR`, `GOOD`, `ACE`,
  `PRO`, `STAR`, `WOW!` and `BEST !`. It moves the balls and tests them against the paddle, the walls and the bricks; its sounds are a pure
  tone on channel 3 for a return off the paddle, on channel 2 for a wall, on channel 1 for a serve, and channels 1-4 switched
  off at the start of every frame. The rules are set out in the [design document](design/GAME-DESIGN-DOCUMENT.md).

## Evidence

- `sta AUDC1` after `lda #$A8` and `sta AUDF1` after `lda gChannel1AudioFrequency` in `func_BB7E` (`src/code_B000.s`)
- the strings `GAME OVER`, `PLAYER UP` and the eight words, ANTIC codes in `D_BD22` that `func_B448` reads
