# Names and their evidence — Super Breakout

Every name in this repository that is not a placeholder, with the facts it stands on. A name is written only after a script has checked each cited fact against the code and every word of the name against those facts; this page lets anyone check them again. A placeholder (`func_00123456`, `unk_1C`, `D_00123456`) is a thing no checked fact names yet: it is better unnamed than named wrongly. Generated from the ledger at each publication; never edited by hand.

Classes of evidence:

- anchored — a fact in the artifact that carries the name (a string, an SDK prototype, a library symbol)
- propagated — a neighbour's checked name (a caller, a callee, a member assigned from another)
- behavioural — what the matched code demonstrably does (a mask test, a loop bound, a self-pointer); descriptive words only
- original — an identifier the artifact kept

| Named with checked evidence | Count |
|---|---|
| Game functions | 4 of 20 (16 placeholders, 0 awaiting evidence) |
| Functions, library included | 4 of 20 (16 placeholders, 0 awaiting evidence) |
| Types | 0 of 0 (0 placeholders, 0 awaiting evidence) |
| Members the matched code reaches | 0 of 0 (0 placeholders, 0 awaiting evidence) |
| Globals the matched code reaches | 20 of 122 (102 placeholders, 0 awaiting evidence) |

## Functions

| Function | Address or script | Class | Evidence |
|---|---|---|---|
| `CartridgeStart` | 0xB000 | anchored | the cartridge's start vector (GOCART) points at it — checked: the cartridge's start vector (GOCART) points at it |
| `DisplayListInterruptHandler` | 0xB140 | anchored | its address is stored to VDSLST — checked: its address is stored to VDSLST |
| `KeyboardDeferredHandler` | 0xB16D | anchored | its address is stored to VKYBDF — checked: its address is stored to VKYBDF |
| `VerticalBlankDeferredHandler` | 0xB17F | anchored | its address is stored to VVBLKD — checked: its address is stored to VVBLKD |

## Globals

| Global | Address | Class | Evidence |
|---|---|---|---|
| `gChannel1AudioFrequency` | 0x004F | anchored | func_BB7E: its value stored to AUDF1 — checked: func_BB7E at $BBA7: D_004F's value stored to AUDF1 |
| `gCount_1C` | 0x001C | behavioural | func_B000: bound — checked: CartridgeStart: it bounds the loop at $B0FB (compared) |
| `gFlags_3D` | 0x003D | behavioural | func_B140: mask-test — checked: DisplayListInterruptHandler: it is tested against $80 at $B14A |
| `gFlags_3F` | 0x003F | behavioural | func_B250: mask-test — checked: func_B250: it is tested against $20 at $B280 |
| `gFlags_4B` | 0x004B | behavioural | func_B17F: mask-test — checked: VerticalBlankDeferredHandler: it is tested against $80 at $B221 |
| `gFlags_7D` | 0x007D | behavioural | func_B448: mask-test — checked: func_B448: it is tested against $20 at $B6FD |
| `gFlags_86` | 0x0086 | behavioural | func_B448: mask-test — checked: func_B448: it is tested against $01 at $B79D |
| `gFlags_A0` | 0x00A0 | behavioural | func_BCC7: mask-test — checked: func_BCC7: it is tested against $01 at $BCE3 |
| `gPointerHi_53` | 0x0053 | behavioural | func_B000: pointer — checked: CartridgeStart at $B0D3 reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_55` | 0x0055 | behavioural | func_BBAD: pointer — checked: func_BBAD at $BBE7 reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_57` | 0x0057 | behavioural | func_B448: pointer — checked: func_B448 at $B835 reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_59` | 0x0059 | behavioural | func_BC8D: pointer — checked: func_BC8D at $BC8F reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_9F` | 0x009F | behavioural | func_BCC7: pointer — checked: func_BCC7 at $BCF0 reads through it (hi byte of a zero-page pointer) |
| `gPointer_1F` | 0x001F | behavioural | func_B448: pointer — checked: func_B448 at $B4B7 reads through it (lo byte of a zero-page pointer) |
| `gPointer_21` | 0x0021 | behavioural | func_B448: pointer — checked: func_B448 at $B4C6 reads through it (lo byte of a zero-page pointer) |
| `gPointer_52` | 0x0052 | behavioural | func_B000: pointer — checked: CartridgeStart at $B0D3 reads through it (lo byte of a zero-page pointer) |
| `gPointer_54` | 0x0054 | behavioural | func_BBAD: pointer — checked: func_BBAD at $BBE7 reads through it (lo byte of a zero-page pointer) |
| `gPointer_56` | 0x0056 | behavioural | func_B448: pointer — checked: func_B448 at $B835 reads through it (lo byte of a zero-page pointer) |
| `gPointer_58` | 0x0058 | behavioural | func_BC8D: pointer — checked: func_BC8D at $BC8F reads through it (lo byte of a zero-page pointer) |
| `gPointer_9E` | 0x009E | behavioural | func_BCC7: pointer — checked: func_BCC7 at $BCF0 reads through it (lo byte of a zero-page pointer) |
