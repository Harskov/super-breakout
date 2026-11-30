# Roadmap — Super Breakout

The project serves four purposes — preservation, recompilation, porting and learning — and orders its milestones by what helps other people soonest. Each milestone's exit is a file or a record, not a judgment. Generated from `config/milestones.json` and the match records; never edited by hand.

| # | Milestone | Status | Exit judged on |
|---|---|---|---|
| M1 | Contributable | done | public-build.json ok=True; matched outside their unit: 0 |
| M2 | Identified | done | name pass closed: True; unlabelled game functions: 0; review pending: 0 |
| M3 | Platform boundary | done | 4/4 platform functions matched; PLATFORM.md present |
| M4 | Core | done | 13/13 core functions matched; FORMATS.md present |
| M5 | Gameplay | done | 0/0 gameplay functions matched (no function carries the label) |
| M6 | Complete | current | 19/20 game functions matched; check ok=True |
| M7 | Documented | later | docs.py check on the tree as it stands: 1 gap(s), first: 8 matched function(s) without a purpose line: ['func_B250', 'func_B407', 'func_BAE5', 'func_BBAD', 'func_BC09']; last recorded ok=True (2026-11-30T13:24:43Z) |
| M8 | Behaviour-verified | not required | last behaviour compare ok=None at never |
| M9 | Reverse-engineered | later | names without checked evidence: 0; matches since the last name pass: 19; named types with two layouts: 0 |
| M10 | Designed | later | GAME-DESIGN-DOCUMENT.md Draft; gdd.py check ok=True; written at 11 of 20 game functions matched; last name pass 2026-10-30T15:39:04Z; now 19 of 20 game functions matched; last name pass 2026-10-30T15:39:04Z |

Readability debt: 0 function(s) carry a `// !FAKE:` body and 0 carry a lint finding (see CONTRIBUTING.md); a pull request that replaces one with plain source that still matches is welcome.

Reverse-engineering debt: 0 name(s) wait for a fact a script can check (M9); [docs/NAMES.md](docs/NAMES.md) lists every name with its evidence.
