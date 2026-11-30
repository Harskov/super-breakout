# Architecture

Super Breakout is one 4 KB cartridge image at $B000-$BFFF: one code unit, `src/code_B000.s` ($B000-$BD21), then the data
block `D_BD22` (710 bytes) and the 24-byte header `D_BFE8` (the name `SUPER BREAKOUT`, the year bytes, the start vector
$B000). There is no loader: everything the game shows is built in RAM from `D_BD22` by the code.

## Boot

The header's start vector points at `CartridgeStart`. It turns the interrupts off, points three of the BIOS's page-2 vectors at
the game (`VVBLKD` at `VerticalBlankDeferredHandler`, `VKYBDF` at `KeyboardDeferredHandler`, `VDSLST` at `DisplayListInterruptHandler`), enables the display list and
vertical blank interrupts (`NMIEN` $C0) and writes $40 to `IRQEN` and its shadow at $0000 (probably the keypad's
interrupt), and clears $0080-$00FF and $0580-$07FF. It then reads GTIA's `PAL` register: $0F selects one set of values (probably the
NTSC console; the other is taken for PAL). For each it copies a display list into $0700 (106 bytes from `D_BD22+$249`, or
108 from `D_BD22+$24B`), appends 9 more bytes from `D_BD22+$2B7`, and copies a 10-byte settings table (`D_BD22` or
`D_BD22+$A`) to $0019-$0022. The display-list pointer at $0005/$0006 comes from `D_BD22+$2BE`, which holds $0700.

The display list's bytes say what the screen is: after two blank-line bytes ($30, $70) a load-memory-scan instruction ($4B)
points ANTIC at $1000 for the playfield, whose lines are mode $B, and some carry the interrupt bit ($8B); the tail
(`46 00 06`, four `06`, `41 00 07`) adds five text lines from $0600 and jumps back to $0700. `CartridgeStart` sets the
character set to the BIOS's at $F800 (`CHBASE` $F8) and player-missile graphics at $1800 (`PMBASE` $18, single-line with
`DMACTL` $3E), clears $1000-$1FFF, fills parts of $1000 and the missile area $1B00, and calls `func_B33F` with $0004 set
to $3C, which writes the opening text and sets the game up through `func_B3D6`, `func_B407` and `func_B448`.

## The main loop

`CartridgeStart` ends in a loop: it waits until `VerticalBlankDeferredHandler`, the deferred vertical blank, sets $0041, clears it, counts $0038
and calls `func_B250`, then `func_BCC7`. So the game runs once per frame, after the vertical blank.

## The interrupts

- `VerticalBlankDeferredHandler` (deferred vertical blank): moves player 0 horizontally from the controller's potentiometer (the BIOS's shadow
  at $0011 plus twice the player index $003B), each controller's highest and lowest readings kept at $0028 and $0030 and
  their middle at $002C; reloads the colour shadows $0008-$0010 from `D_BD22+$14`; sets $0041; counts $0025 up to $80.
- `DisplayListInterruptHandler` (display list interrupt): one playfield colour per band, seven bands a frame, from one of two tables chosen
  by bit 7 of $003D.
- `KeyboardDeferredHandler` (keypad): stores the value the BIOS passes in A into $0024 only when $0025 shows at least 10 frames since
  the previous keypad interrupt, so a held key gives one press.
- `func_B179` is the exit the display list and keypad handlers share.

## The state machine

`func_B250` takes the key from $0024 each frame (and sets $0024 to $FF) into $0023. Bits 5-7 of $003F latch a key until
another value comes in; since the no-key value $FF comes in every frame, that latch re-arms a frame later, and what makes one
press act once is the keypad handler's 10-frame rule. None of the keys is limited to the opening: during player 1's turn in a
game, $0A and $0B end the game, and $0C restarts at any time.

- $0E resets to the opening state: the player count $0040, the variant $003E and the play flags are cleared and the text
  rewritten through `func_B33F` (probably the 5200's Reset key).
- $0C starts a game: the text page $0600 is cleared, a 0 digit is put in each player's score place in the line at $0650,
  the player graphics are cleared, each controller's reading range is reset, and `func_B407` sets each player up and falls
  into `func_B448` (probably the Start key).
- $0A, while $003B is 0, adds one to the player count $0040 (shown by `func_B33F` as ONE to FOUR and PLAYER or
  PLAYERS, the count returning to ONE past FOUR).
- $0B, while $003B is 0, steps the variant $003E in `func_B39A` (BREAKOUT, PROGRESSIVE, DOUBLE, CAVITY, shown by
  `func_B3D6`).
- Any other value, and any key while $003B is not 0, goes on to `func_B448`. Every other path reaches it too, through the
  chain `func_B33F`, `func_B3B9`, `func_B3D6`, `func_B407`, each falling into the next, so it runs every frame: the large routine (1,693 bytes) that reads the texts `GAME OVER`, `PLAYER UP` and
  the words `OOPS`, `FAIR`, `GOOD`, `ACE`, `PRO`, `STAR`, `WOW!`, `BEST !` (the word each score earns at a game's end, by its hundreds,
  from the thresholds at `D_BD22+$108`). It moves the balls, tests them against the paddle, the walls and the bricks,
  scores, renews the wall, and ends each player's ball and the game; the rules it carries out are set out in the
  [design document](design/GAME-DESIGN-DOCUMENT.md).

`func_BCC7`, the second call of the frame, steps four of eight countdown slots each frame (the even or odd ones by
$0038's low bit) and writes two bytes from tables at `D_BD22+$23D` and `D_BD22+$243` through each slot's pointer: each slot is a brick a ball has just broken, redrawn narrower in five steps ($FE, $EE,
$C6, $82, $00) until it is gone.

## Subsystems

- [audio](audio.md) — 3 function(s)
- [core](core.md) — 13 function(s)
- [platform](platform.md) — 4 function(s)
