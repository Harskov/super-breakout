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

The display list's bytes say what the screen is: after two blank-line bytes ($30, $70; the 108-byte copy starts after them) a load-memory-scan instruction ($4B)
points ANTIC at $1000 for the playfield, whose lines are mode $B. Seven instructions carry the interrupt bit: six mode $B
lines ($8B) and one pair of blank lines ($90) below the playfield. The tail (`46 00 06`, three `06`, `41 00 07`) adds four
text lines of 20 characters, at $0600, $0614, $0628 and $063C, and jumps back to $0700. `CartridgeStart` sets the
character set to the BIOS's at $F800 (`CHBASE` $F8) and player-missile graphics at $1800 (`PMBASE` $18, single-line with
`DMACTL` $3E), clears $1000-$1FFF, draws the top wall at $1000 and the side walls in the missile area $1B00, and calls `func_B33F` with $0004 set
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
  the previous keypad interrupt, so a key whose interrupts repeat faster than that gives one press.
- `func_B179` is the exit the display list and keypad handlers share.

## The state machine

`func_B250` takes the key from $0024 each frame (and sets $0024 to $FF) into $0023. Bits 5-7 of $003F latch a key until
another value comes in; since the no-key value $FF comes in every frame, that latch re-arms a frame later, and what makes one
press act once is the keypad handler's 10-frame rule. None of the keys is limited to the opening: during player 1's turn in a
game, $0A and $0B end the game, and $0C restarts at any time.

- $0E resets to the opening state: the player count $0040, the variant $003E and the play flags are cleared and the text
  rewritten through `func_B33F` (probably the 5200's Reset key).
- $0C starts a game: the text page $0600 is cleared, a 0 digit is put in each player's score place in the line at $0650,
  the player graphics are cleared, the reading ranges of the controllers from the current player's to the last player's are
  reset, and `func_B407` sets each player up and falls into `func_B448` (probably the Start key).
- $0A, while $003B is 0, adds one to the player count $0040 (shown by `func_B33F` as ONE to FOUR and PLAYER or
  PLAYERS, the count returning to ONE past FOUR).
- $0B, while $003B is 0, steps the variant $003E in `func_B39A` (BREAKOUT, PROGRESSIVE, DOUBLE, CAVITY, shown by
  `func_B3D6`).
- Any other value, and $0A or $0B while $003B is not 0, goes on to `func_B448`. Every other path reaches it too, through the
  chain `func_B33F`, `func_B3B9`, `func_B3D6`, `func_B407`, each falling into the next, so it runs every frame: the large routine (1,693 bytes) that reads the texts `GAME OVER`, `PLAYER UP` and
  the words `OOPS`, `FAIR`, `GOOD`, `ACE`, `PRO`, `STAR`, `WOW!`, `BEST !` (the word each score earns at a game's end, by its hundreds,
  from the thresholds at `D_BD22+$108`). It moves the balls, tests them against the paddle, the walls and the bricks,
  scores, renews the wall, and ends each player's ball and the game; the rules it carries out are set out in the
  [design document](design/GAME-DESIGN-DOCUMENT.md).

`func_B448` acts on two more values of $0023, both only in a game whose start tune is over:

- $0D, while the first ball is in play ($007A is 0), flips $0036. While $0036 is not 0, `func_B448` returns before it moves
  anything and `VerticalBlankDeferredHandler` leaves the paddle where it is (probably the Pause key).
- $01, on player 1's turn with the ball number $0048 at 5, sets the ball number back to 1, sets $0037 so that this happens
  once a game, and fills the eight bytes at $1BAC with $FF, which shows as a bar below the ball number.

## The score line

The scores are kept at $0650, which the display list does not show. `func_BB7E` adds each point there, and `func_B448` copies
the 40 bytes at $0650 to the third and fourth text lines ($0628-$064F) at the start of every frame. When no game is being
played, `func_B448` copies the 40 bytes at $0678 over them while bit 7 of the frame count $0038 is set, so the two sets of
lines alternate every 128 frames. $0678 holds the copyright text after power-on and after key $0E, a copy of the score line
after key $0A or $0B (`func_B3B9`), and the rating words after a game.

## The brick animation

`func_BCC7`, the second call of the frame, steps four of eight countdown slots each frame (the even or odd ones by
$0038's low bit) and writes two bytes from tables at `D_BD22+$23D` and `D_BD22+$243` through each slot's pointer: each slot is a brick a ball has just broken. One
of the brick's two lines takes $FE, $EE, $C6, $82 and $00 in five steps, and the other is one step ahead, so the brick
narrows until it is gone.

## Subsystems

- [audio](audio.md) — 3 function(s)
- [core](core.md) — 12 function(s)
- [platform](platform.md) — 5 function(s)
