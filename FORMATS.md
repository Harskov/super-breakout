# Formats

<!-- milestone M4's document: the save data, the level data and the asset formats as the matched code reads and writes them; a section with nothing to describe says so and why (`None: <the evidence>`) -->

## Save data

None: the cartridge has no writable storage, and every store in `src/code_B000.s` goes to RAM ($0000-$3FFF) or a hardware
register (`PLATFORM.md` lists them). Nothing survives a power-off.

## Level data

The game has four variants rather than levels: `BREAKOUT`, `PROGRESSIVE`, `DOUBLE` and `CAVITY`, each a 16-character name at
`D_BD22+$2F` and one byte at `D_BD22+$2B` ($00, $80, $40, $20) that `func_B3D6` puts in $003D; bit 7 chooses the colour table
`DisplayListInterruptHandler` uses. `func_B448` reads the same byte for the variant's rules: $80 (PROGRESSIVE) moves the wall down
one row after a number of paddle returns, $40 (DOUBLE) adds the second ball, $20 (CAVITY) puts two balls in pockets of the
wall, and $40 or $20 draws the second paddle.

When the wall moves down, `func_B448` writes a new top row into the player's record: four empty rows, then four rows of 14
bricks, in turn (the count is kept in $0044).

A wall is a 32-byte pattern: 16 rows of two bytes, whose low 14 bits are the row's bricks (a set bit is a brick). `func_BC09`
copies the variant's pattern from `D_BD22+$1D5` (PROGRESSIVE), `D_BD22+$1F5` (BREAKOUT and DOUBLE) or `D_BD22+$215` (CAVITY)
into the player's 64-byte record (at $0500 plus $40 for each player, from the tables at `D_BD22+$128` and `D_BD22+$12C`),
clears the record's other 32 bytes, and sets the brick count: $70 (112), or $68 (104) in CAVITY. `func_BBAD` draws the
record's 32 rows, each bit as the byte $FE or 0 on two screen lines from $1040, one row every $20 bytes.

## Asset formats

- bytes: 1 entry, 710 bytes (`assets/MANIFEST.json`): the block `D_BD22`, whose tables are listed below. Its texts are in
  ANTIC's internal codes (0 a space, $10-$19 digits, $21-$3A letters).
- header: 1 entry, 24 bytes (`assets/MANIFEST.json`): `D_BFE8`, the cartridge name `SUPER BREAKOUT` in ANTIC codes with
  colour bits, the year bytes $58 $52 (`82`), and the start vector $B000.

The tables of `D_BD22`, by offset:

| Offset | Bytes | Contents | Read by |
|---|---|---|---|
| $000 | 20 | two 10-byte settings tables, one copied to $0019-$0022: the first for a `PAL` reading of $0F | `CartridgeStart` |
| $014 | 9 | the values of the colour shadows $0008-$0010 | `VerticalBlankDeferredHandler` |
| $01D, $024 | 7 each | the seven band colours: in PROGRESSIVE, in the other variants | `DisplayListInterruptHandler` |
| $02B | 4 | the variant bytes | `func_B3D6` |
| $02F | 64 | the four variant names, 16 characters each | `func_B3D6` |
| $06F | 11 | `PLAYER` and `UP`, with the place of the player's number between them | `func_B33F`, `func_B448` |
| $07A | 20 | `ONE` to `FOUR`, five characters each | `func_B33F` |
| $08E | 16 | `GAME OVER` | `func_B448` |
| $09E | 20 | `COPYRIGHT 1982 ATARI` | `func_B33F` |
| $0B2 | 30 | the shapes of the ball number, five rows each: blank for 0, then 1 to 5 | `func_BC98` |
| $0D0 | 24 | the word BALL as missile graphics | `func_B250` |
| $0E8 | 32 | the eight rating words, four characters each | `func_B448` |
| $108 | 32 | the lowest score for each rating word, in hundreds, eight for each variant | `func_B448` |
| $128, $12C | 4 each | the low and high bytes of each player's wall record address | `func_B448`, `func_BAE5`, `func_BBAD`, `func_BC09` |
| $130 | 4 | the offset from $006E of each player's three saved ball states | `func_B448`, `func_BAE5`, `func_BC09` |
| $134 | 4 | the offset of each player's score in its line; `func_B33F` also uses it to find the count's word at $07A | `func_B33F`, `func_B448`, `func_BAE5` |
| $138, $160 | 40 each | a ball's vertical and horizontal step, by speed, angle and a four-frame phase | `func_B448` |
| $188 | 3 | the page of each ball's player graphics ($1D, $1E, $1F) | `func_B448` |
| $18B | 3 | the x at which each ball waits in its pocket (0 for the first ball, which has none) | `func_B448`, `func_BC5A` |
| $18E, $196 | 8, 28 | a mask for each bit, and the bit map of the moving wall's lines in PROGRESSIVE: on a line whose bit is 0, a ball that has broken a brick can break one again | `func_B448` |
| $1B2 | 17 | the paddle returns before each move of the PROGRESSIVE wall, minus one | `func_B448` |
| $1C3 | 3 | each ball's bit in the missile collision registers | `func_B448` |
| $1C6 | 15 | the masks that clear a brick's bit in the wall record, by column from 1 | `func_B448` |
| $1D5 | 96 | the three wall patterns | `func_BC09` |
| $236 | 8 | the frequencies of the start tune, last note first | `func_B448` |
| $23E, $244 | 5 each | the bytes of a shrinking brick's two lines, last step first | `func_BCC7` |
| $249 | 110 | the display list: 106 bytes from $249 for a `PAL` reading of $0F, otherwise 108 bytes from $24B | `CartridgeStart` |
| $2B7 | 9 | the display list's tail; its last two bytes are the display list's address, $0700 | `CartridgeStart` |

The bytes at $235 and $243 and the last six, from $2C0, belong to no table; all of them are 0.

## Evidence

- `CartridgeStart` copies the display list with `lda D_BD22+$249,x` and its tail with `lda D_BD22+$2B7,x`, the settings with
  `lda D_BD22,x`, and the display list's address from `D_BD22+$2BE` and `D_BD22+$2BF` (`src/code_B000.s`)
- `func_B3D6` reads the variant names at `D_BD22+$2F` and the variant bytes at `D_BD22+$2B`
- `func_BC09` reads the wall patterns with `lda D_BD22+$1D5,x` (X 0, $20 or $40) and `func_BBAD` draws them (`src/code_B000.s`)
