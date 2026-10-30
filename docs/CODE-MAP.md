# Code map

The cartridge image, $B000-$BFFF, in address order: each code unit's functions and each data block.
A function starts at the start vector, a JSR target, an interrupt vector the code sets, an added entry or another
function's branch target; a data block is bytes no path of the trace reached.

| Address | Name | Kind | Size (bytes) | File |
|---|---|---|---|---|
| $B000 | func_B000 | function | 320 | src/code_B000.s |
| $B140 | func_B140 | function | 45 | src/code_B000.s |
| $B16D | func_B16D | function | 12 | src/code_B000.s |
| $B179 | func_B179 | function | 6 | src/code_B000.s |
| $B17F | func_B17F | function | 209 | src/code_B000.s |
| $B250 | func_B250 | function | 239 | src/code_B000.s |
| $B33F | func_B33F | function | 91 | src/code_B000.s |
| $B39A | func_B39A | function | 31 | src/code_B000.s |
| $B3B9 | func_B3B9 | function | 29 | src/code_B000.s |
| $B3D6 | func_B3D6 | function | 49 | src/code_B000.s |
| $B407 | func_B407 | function | 65 | src/code_B000.s |
| $B448 | func_B448 | function | 1693 | src/code_B000.s |
| $BAE5 | func_BAE5 | function | 153 | src/code_B000.s |
| $BB7E | func_BB7E | function | 47 | src/code_B000.s |
| $BBAD | func_BBAD | function | 92 | src/code_B000.s |
| $BC09 | func_BC09 | function | 81 | src/code_B000.s |
| $BC5A | func_BC5A | function | 51 | src/code_B000.s |
| $BC8D | func_BC8D | function | 11 | src/code_B000.s |
| $BC98 | func_BC98 | function | 47 | src/code_B000.s |
| $BCC7 | func_BCC7 | function | 91 | src/code_B000.s |
| $BD22 | D_BD22 | data (bytes) | 710 | — |
| $BFE8 | D_BFE8 | data (header) | 24 | — |
