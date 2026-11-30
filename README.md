# Super Breakout

[![Audit](https://github.com/Harskov/super-breakout/actions/workflows/audit.yml/badge.svg)](https://github.com/Harskov/super-breakout/actions/workflows/audit.yml)
[![Code](https://bytematch.dev/Harskov/super-breakout.svg?label=Code&measure=matched_code_percent)](https://bytematch.dev/Harskov/super-breakout)
[![Functions](https://bytematch.dev/Harskov/super-breakout.svg?label=Functions&measure=matched_functions)](https://bytematch.dev/Harskov/super-breakout)

A decompilation of Super Breakout (Atari 5200). It builds the following file:

| File | SHA-1 | Size |
|---|---|---|
| `Super Breakout (USA).a52` | `f5f9c7f97bf09e5647e808d892b656f3ee1e19e0` | 4096 bytes |

**This repository contains no game assets**: no original file, no extracted asset, no decompiler output and no reference
P-code or assembly. Building it needs your own copy of the game. The source was written function by function, much of it
with AI assistance, and accepted only when the pinned toolchain rebuilt it to match the original; see
[How the source was made](#how-the-source-was-made-and-the-ai-disclosure).

## Building

1. Clone this repository.
2. Put your own copy of the cartridge at `orig/Super Breakout (USA).a52` (its SHA-1 must be the one above).
3. `python3 configure.py` reassembles the image from `src/` with `tools/a52asm.py` (Python's standard library
   only; the source is in ca65's syntax) and runs `tools/check.py`, which
   compares it with your original byte for byte and prints `check: OK` when they agree.

## Progress

**19 of 20 game functions are matched** (1,669 of 3,362 bytes of code, 49.64 %). 0 of the matched and 0 of all game functions carry a name whose evidence a script checked; so do 0 of 122 globals the matched code reaches; 20 functions carry a subsystem label. Every name and its evidence: [docs/NAMES.md](docs/NAMES.md).

| Milestone | Status | Exit judged on |
|---|---|---|
| M1 Contributable | done | public-build.json ok=True; matched outside their unit: 0 |
| M2 Identified | done | name pass closed: True; unlabelled game functions: 0; review pending: 0 |
| M3 Platform boundary | done | 4/4 platform functions matched; PLATFORM.md present |
| M4 Core | done | 13/13 core functions matched; FORMATS.md present |
| M5 Gameplay | done | 0/0 gameplay functions matched (no function carries the label) |
| M6 Complete | current | 19/20 game functions matched; check ok=True |
| M7 Documented | later | docs.py check on the tree as it stands: 1 gap(s), first: 8 matched function(s) without a purpose line: ['func_B250', 'func_B407', 'func_BAE5', 'func_BBAD', 'func_BC09']; last recorded ok=True (2026-11-30T13:24:43Z) |
| M8 Behaviour-verified | not required | last behaviour compare ok=None at never |
| M9 Reverse-engineered | later | names without checked evidence: 0; matches since the last name pass: 19; named types with two layouts: 0 |
| M10 Designed | later | GAME-DESIGN-DOCUMENT.md Draft; gdd.py check ok=True; written at 11 of 20 game functions matched; last name pass 2026-10-30T15:39:04Z; now 19 of 20 game functions matched; last name pass 2026-10-30T15:39:04Z |

The milestones and why they come in this order: [ROADMAP.md](ROADMAP.md).

The same reports are tracked on [ByteMatch](https://bytematch.dev/Harskov/super-breakout): the report workflow uploads it on every push (`cart_report`).

## How the source was made, and the AI disclosure

The source here was written function by function and accepted only when the pinned toolchain rebuilt it to match the
original under the project's criterion (the compiled code must be byte for byte the original's). Much of it was drafted with AI assistance (Claude, and the
batch lane's models); every accepted function was rebuilt and compared by the tooling on the maintainer's machine, and
the commit that adds a function carries a credit line naming who wrote it (`Co-Authored-By: Claude <noreply@anthropic.com>`
for the operator's model, `Assisted-by: <model> (batch)` for the batch lane). A name — of a function, a type, a struct member
or a global — is written only after a script has checked each fact it cites against the code (a string, an SDK prototype, a
library symbol, a checked caller, what the matched code does with a member) and every word of the name against those facts;
otherwise the systematic placeholder stays. [docs/NAMES.md](docs/NAMES.md) lists every name with its evidence, so each one can
be checked again. A function marked `// !FAKE:` matches
through an implausible form and is listed as readability debt in [ROADMAP.md](ROADMAP.md).

## Platform: Atari 5200

The game is an Atari 5200 cartridge, written in 6502 assembly. `src/` holds that code in ca65's syntax, one file per stretch of code between two data blocks (`src/code_<address>.s`), each function beginning at its label; `include/atari5200.inc` names the console's registers (Atari's own names, as cc65 carries them) and `include/ram.inc` the RAM the code uses. A function is accepted when its source assembles to exactly the original's bytes at its address. Data blocks (pictures, tables, text) stay in your own copy of the cartridge: the build takes their bytes from it, except a pointer table, a fill run or the cartridge header written as source under `src/data/`. The rebuild must give an image byte-identical to your copy (`python3 configure.py`).


## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md): the layout, the toolchain, the naming rule, the readability lint and what the
maintainer's tooling does with a merged pull request.

## Layout

`src/` the source in the layout the toolchain consumes (one file per unit; a function not yet accepted is a reference
line) · `docs/` the architecture, the subsystem pages, the code map and `NAMES.md` (every name and its evidence), and the [game design document](docs/design/GAME-DESIGN-DOCUMENT.md) · `config/atari5200-ca65/` the toolchain pin and the
checksum · `symbols/` the symbol map with its evidence · `tools/` the contributor copies of the lint and the check ·
`progress/report.json` the progress report.

## License

The source in this repository is dedicated to the public domain under CC0 1.0 Universal (see LICENSE). The game itself is not
covered: nothing of it is here.
