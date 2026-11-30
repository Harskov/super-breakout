# core

The game's own logic outside the sound and the hardware handlers: the key handling, the text lines, the set-up of a game
and the per-frame helpers. The key handling and the screen's text lines are described in `ARCHITECTURE.md`; this page
lists what each function does as far as it has been read.

## Functions

- `func_B250` — the first call of every frame: takes the key from $0024 and acts on $0E, $0C and $0A (`ARCHITECTURE.md`,
  the state machine); its last path falls into `func_B33F`.
- `func_B33F` — the player-count text: the word for $0040 (`ONE` to `FOUR`, five characters each from `D_BD22+$7A`) at
  $0617, `PLAYER` at $061D and an `S` after it when $0040 is not 0, and a 0 digit ($10) in the new player's score place in
  the line at $0650, which is cleared when the count is at one. With $0004 at $3C or more it also copies
  `COPYRIGHT 1982 ATARI` to $068C and goes on to `func_B3D6`; otherwise it falls into `func_B3B9`.
- `func_B39A` — the variant key $0B (`ARCHITECTURE.md`); falls into `func_B3B9` after a step, otherwise jumps to `func_B448`.
- `func_B3B9` — clears the four player graphics pages $1C00-$1FFF and copies the 40 bytes at $0650 to $0678; falls into
  `func_B3D6`.
- `func_B3D6` — sets $0004 to 0, calls `func_BC98`, and shows the variant $003E (returned to 0 past 3): its 16-character
  name from `D_BD22+$2F` at $0600 and its byte from `D_BD22+$2B` ($00, $80, $40, $20) in $003D, whose bit 7 chooses the
  display list interrupt's colour table; falls into `func_B407`.
- `func_BC8D` — stores A in three bytes in a row through the pointer at $0058, from the offset in $008C,x; called by
  `func_B448`.
- `func_B179` — the interrupt exit: pulls Y, X and A and returns (`platform.md`).
- `func_BC98` — called by `func_B250`, `func_B3D6` and `func_B448` with a value in A, kept in $0048: with 0 it first fills
  $1B66-$1BAA (in the missile area) with $0F; then, for five byte pairs from $1BA0, it keeps the first byte's low four
  bits, ORs in one of five bytes from `D_BD22+$B2` plus five times A, and writes the result to both bytes of the pair.
- `func_BCC7` — the second call of every frame (`ARCHITECTURE.md`): four of eight countdown slots at $00A8 a frame.
- `func_BAE5`, `func_BBAD`, `func_BC09`, `func_BC5A` — called from the set-up (`func_B407`) and the play routine
  (`func_B448`); read only as far as the RAM they write at power-on: `func_BC09` copies 32 bytes from `D_BD22+$1F5` to
  $0500, `func_BBAD` builds the pointers at $0050-$0057 from `D_BD22+$128` and `D_BD22+$12C`, `func_BAE5` writes the line
  at $0650. Their purpose is not established yet.

## Evidence

- the strings `func_B33F` and `func_B3D6` read: `PLAYER`, `ONE`, `TWO`, `THREE`, `FOUR`, `COPYRIGHT 1982 ATARI`, `BREAKOUT`,
  `PROGRESSIVE`, `DOUBLE`, `CAVITY` (ANTIC codes in `D_BD22`)
- the key values: `cmp #$0E`, `cmp #$0C` and `cmp #$0A` in `func_B250`, `cmp #$0B` in `func_B39A` (`src/code_B000.s`)
- the variant bytes: `D_BD22+$2B` is `00 80 40 20`
