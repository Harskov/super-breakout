# Formats

<!-- milestone M4's document: the save data, the level data and the asset formats as the matched code reads and writes them; a section with nothing to describe says so and why (`None: <the evidence>`) -->

## Save data

None: the cartridge has no writable storage, and every store in `src/code_B000.s` goes to RAM ($0000-$3FFF) or a hardware
register (`PLATFORM.md` lists them). Nothing survives a power-off.

## Level data

The game has four variants rather than levels: `BREAKOUT`, `PROGRESSIVE`, `DOUBLE` and `CAVITY`, each a 16-character name at
`D_BD22+$2F` and one byte at `D_BD22+$2B` ($00, $80, $40, $20) that `func_B3D6` puts in $003D; bit 7 chooses the colour table
the display list interrupt uses (`func_B140`). How a variant's wall of bricks is built is in the set-up and play routines
(`func_B407`, `func_B448`), which have not been read through yet; this section will say more when they are.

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
