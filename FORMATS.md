# Formats

<!-- milestone M4's document: the save data, the level data and the asset formats as the matched code reads and writes them; a section with nothing to describe says so and why (`None: <the evidence>`) -->

## Save data

None: the cartridge has no writable storage, and every store in `src/code_B000.s` goes to RAM ($0000-$3FFF) or a hardware
register (`PLATFORM.md` lists them). Nothing survives a power-off.

## Level data

The game has four variants rather than levels: `BREAKOUT`, `PROGRESSIVE`, `DOUBLE` and `CAVITY`, each a 16-character name at
`D_BD22+$2F` and one byte at `D_BD22+$2B` ($00, $80, $40, $20) that `func_B3D6` puts in $003D; bit 7 chooses the colour table
the display list interrupt uses (`func_B140`). The other bits of that byte select the variant's rules in `func_B448`: $40 the
second ball (DOUBLE), $20 the pockets (CAVITY), and $40 or $20 the second paddle.

A wall is a 32-byte pattern: 16 rows of two bytes, whose low 14 bits are the row's bricks (a set bit is a brick). `func_BC09`
copies the variant's pattern from `D_BD22+$1D5` (PROGRESSIVE), `D_BD22+$1F5` (BREAKOUT and DOUBLE) or `D_BD22+$215` (CAVITY)
into the player's 64-byte record (at $0500 plus $40 for each player, from the tables at `D_BD22+$128` and `D_BD22+$12C`),
clears the record's other 32 bytes, and sets the brick count: $70 (112), or $68 (104) in CAVITY. `func_BBAD` draws the
record's 32 rows, each bit as the byte $FE or 0 on two screen lines from $1040, one row every $20 bytes.

## Asset formats

- bytes: 1 entry, 710 bytes (`assets/MANIFEST.json`): the block `D_BD22`, which holds the texts in ANTIC's internal codes
  (0 a space, $10-$19 digits, $21-$3A letters), two 10-byte settings tables at offsets 0 and $A copied to $0019-$0022, the
  display list at offset $249 (the copy for a `PAL` reading of $0F starts there, the other two bytes later) with its 9-byte tail at $2B7, the
  display list's address ($0700) at $2BE, and the colour tables at $14, $1D and $24.
- header: 1 entry, 24 bytes (`assets/MANIFEST.json`): `D_BFE8`, the cartridge name `SUPER BREAKOUT` in ANTIC codes with
  colour bits, the year bytes $58 $52 (`82`), and the start vector $B000.

## Evidence

- `func_B000` copies the display list with `lda D_BD22+$249,x` and its tail with `lda D_BD22+$2B7,x`, the settings with
  `lda D_BD22,x`, and the display list's address from `D_BD22+$2BE` and `D_BD22+$2BF` (`src/code_B000.s`)
- `func_B3D6` reads the variant names at `D_BD22+$2F` and the variant bytes at `D_BD22+$2B`
- `func_BC09` reads the wall patterns with `lda D_BD22+$1D5,x` (X 0, $20 or $40) and `func_BBAD` draws them (`src/code_B000.s`)
