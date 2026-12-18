# Super Breakout — Game Design Document

| | |
|---|---|
| **Document** | Game Design Document (GDD), retrospective |
| **Game** | Super Breakout (Atari 5200) |
| **Version** | 1.0, 2026-12-18 |
| **Status** | Final |
| **Coverage** | 20 of 20 game functions matched; last name pass 2026-11-30T13:51:32Z |
| **Source of truth** | The matched source in `src/` and the original's records. Where this document and the source disagree, the source wins |

| Version | Date | Change |
|---|---|---|
| 0.1 | 2026-11-30 | Skeleton |
| 0.2 | 2026-11-30 | First Draft: every section from a reading of the whole cartridge's code and data; the play routine read from its bytes |
| 0.3 | 2026-11-30 | Coverage at 19 of 20 matched: every function but the play routine is matched source now; section 1 says so |
| 1.0 | 2026-12-18 | Final at 20 of 20 matched: the current function names; the attract mode, where play starts, the band colour of each scoring tier and the tones' pitches added; the text lines a new game clears and the alternating lines corrected |

**Contents.** [1 About this document](#1-about-this-document) · [2 One-page design](#2-one-page-design) ·
[3 Game concept](#3-game-concept) · [4 Core gameplay](#4-core-gameplay) · [5 Player character and controls](#5-player-character-and-controls) ·
[6 Systems](#6-systems) · [7 Gameplay elements](#7-gameplay-elements) · [8 Bosses](#8-bosses) · [9 Story](#9-story) ·
[10 Level design](#10-level-design) · [11 User interface](#11-user-interface) · [12 Art direction](#12-art-direction) ·
[13 Audio](#13-audio) · [14 Technical summary](#14-technical-summary) · [15 Design analysis](#15-design-analysis) ·
[16 Open questions](#16-open-questions) · [17 References](#17-references)

---

## 1. About this document

This document describes Super Breakout as a design: what the player does, why it works the way it does, and how the content is
paced. It is written for designers, porters and students of the game. How the code is organised is the job of the
[architecture page](../ARCHITECTURE.md); this document is the game as a player and a designer see it.

The game shipped long before this document was written, so it records a finished design rather than proposing one. Every
statement carries one of four levels of certainty:

| Label | Meaning | Where it comes from |
|---|---|---|
| **Implemented** | The game does this. Unlabelled statements are at this level | The matched source and the original's records |
| **Stated** | The author's text says this; the code may or may not do it | The game's own text |
| **Derived** | Calculated from implemented values; nobody has measured it | Arithmetic shown with its inputs |
| **Inferred** | A reading of intent by the writer of this document | The layouts and the content order |

**Not play-tested.** The game has not been run for this document. Timings are Derived, level routes are read from the
layouts, and difficulty is reported as a count of hazards rather than a measured result.

**Left out on purpose.** Market analysis, budget, schedule, team and monetisation sections are normal in a proposal, but no
record of them exists for this game, and inventing them would add nothing. No concept art or screenshots appear, because this
repository publishes no game assets. Diagrams are Mermaid source, not rendered here.

**Companion pages.** Each subject has one home, and this document links to it rather than repeating it.

| Subject | Page |
|---|---|
| Boot, code structure | [ARCHITECTURE.md](../ARCHITECTURE.md) |
| Terms | [GLOSSARY.md](../GLOSSARY.md) |
| Each function's purpose | [functions.tsv](../functions.tsv) |
| The hardware the game uses | [PLATFORM.md](../../PLATFORM.md) |
| The cartridge's layout | [FORMATS.md](../../FORMATS.md) |
| The interrupt handlers | [platform.md](../platform.md) |
| The key handling and text lines | [core.md](../core.md) |
| The play routine and the sounds | [audio.md](../audio.md) |

**What this document rests on.** Every rule below comes from the whole cartridge's code, all 20 functions of which are matched
source in `src/code_B000.s`, and from the tables in the data block `D_BD22` that the code reads. Section 16 lists what that
reading could not settle.

---

## 2. One-page design

**Hook.** Keep up to three balls in the air with a paddle and break a wall of bricks, in one of four variants, alone or with up
to three others taking turns.

| Fact | Value |
|---|---|
| Platform | Atari 5200, one 4 KB cartridge |
| Players | 1 to 4, taking turns on one console |
| Variants | `BREAKOUT`, `PROGRESSIVE`, `DOUBLE`, `CAVITY` |
| Balls per player | 5, played one at a time; each ball's turn may put up to three balls in play |
| Bricks in a wall | 112 (104 in CAVITY) |
| Points per brick | 1, 3, 5 or 7 by the brick's row, times the number of balls in play |
| Win state | None: the game ends after every player's fifth ball, and each score earns a rating word |
| Lose state | A ball that passes the paddle is gone; the last one lost ends the player's ball |

```mermaid
flowchart TD
  A["Serve with the trigger"] --> B["Ball rebounds off paddle, walls, bricks"]
  B --> C["Brick broken: points"]
  C --> B
  B --> D["Ball passes the paddle"]
  D --> E{"Any ball left in play?"}
  E -- "yes" --> B
  E -- "no" --> F{"Fifth ball done for all?"}
  F -- "no" --> G["Next player's ball"]
  G --> A
  F -- "yes" --> H["GAME OVER and ratings"]
```

**Pillars** (Inferred). One control, the paddle, does everything; more balls in play means more points per brick and more
to watch; each variant changes the wall rather than the rules of the ball.

---

## 3. Game concept

### 3.1 Introduction

Super Breakout is a paddle-and-ball game: a wall of bricks fills the upper part of the screen, a paddle moves along the
bottom, and a ball rebounds between them. Every brick the ball breaks scores, and the game is about how much a player
scores with five balls. The cartridge holds four variants of the wall and up to four players.

### 3.2 Description

You pick how many are playing and which wall to face from the keypad, and press start. Your paddle sits at the bottom, wide
at first. You press the trigger, and the ball appears at a random point across the screen, level with the lower part of the wall,
and comes down towards you. You steer the paddle under it with
the stick; where the ball meets the paddle decides its new angle. Each brick it breaks counts up into your score with a
ticking tone, and the ball turns back and passes through any other brick until it has touched your paddle or the top wall. The first time
the ball reaches the top wall your paddle shrinks to half its width. Bricks in the upper rows are worth more, and a ball that
breaks one of the upper rows' bricks speeds up at once. In DOUBLE a second ball joins after your first return and two
paddles, one above the other, move together; in CAVITY two balls wait in pockets inside the wall until you break them free;
in PROGRESSIVE the wall creeps down towards you, more often the longer a ball stays in play. When your last ball in play gets past you, the
next player takes a turn; after everyone's fifth ball the game ends with `GAME OVER` and a word for each score.

### 3.3 Key features

- Four variants of the wall (section 10).
- Up to three balls at once, each multiplying the value of a brick (section 6.2).
- A paddle that halves after the ball first reaches the top (section 5.1).
- Ball speed that changes with returns and jumps to its fastest on the upper rows (section 6.1).
- One to four players in turns, each with their own wall kept between turns (section 6.3).
- A rating word for each final score, by variant (section 11.3).

### 3.4 Genre, platform and audience

An action game of the paddle-and-ball kind, on the Atari 5200, for one to four players on one console. No record of an
intended audience exists in the cartridge.

---

## 4. Core gameplay

The objective at every scale is points: per brick, per ball, per game. There is no wall count to reach and no final wall;
the game always ends by running out of balls.

- **Per brick:** 1, 3, 5 or 7 points by the brick's row tier, multiplied by the balls in play (section 6.2).
- **Per ball:** keep at least one ball in play as long as possible. A ball's turn ends when no ball is left in play and
  the points still pending have counted into the score.
- **Per game:** five balls per player. The ball number shows as a digit beside the playfield (`func_BC98`).
- **Win and lose:** no win state. The last ball lost on the fifth round ends the game; each player's score then earns one
  of eight words from OOPS to BEST (section 11.3).

The flow between screens, from `func_B250`, `func_B39A` and `func_B448`:

```mermaid
flowchart TD
  O["Opening: COPYRIGHT 1982 ATARI, player count, variant"] -- "key 0A: players" --> O
  O -- "key 0B: variant" --> O
  O -- "key 0C: start" --> J["Start: eight-note tune"]
  J --> S["PLAYER n UP: wait for the trigger"]
  S --> P["Play"]
  P -- "last ball in play lost" --> N{"Fifth ball for the last player?"}
  N -- "no" --> S
  N -- "yes" --> G["GAME OVER: scores and ratings alternate"]
  G -- "key 0C" --> J
  P -- "key 0D" --> Z["Paused"]
  Z -- "key 0D" --> P
  P -- "key 0E" --> O
  P -- "key 0A or 0B on player 1's turn: the game ends" --> O
  P -- "key 0C" --> J
```

The keys $0A, $0B and $0C are not limited to the opening: during player 1's turn $0A and $0B end the game in progress and
change the count or the variant, and $0C restarts a game at any time (`func_B250`, `func_B39A`: no test of a game in progress).
Key $0E returns to the opening state from anywhere; it is probably the 5200's Reset key, $0C its Start and $0D its Pause
(Inferred from what each does; the cartridge holds no key names).

**Attract mode.** The game has no demo: nothing plays itself. Between games the opening or the game-over screen stays up with
the selected wall drawn and no paddle. In CAVITY, on the opening screen the two waiting balls move inside their pockets
(section 6.5); after a game only the waiting balls that were never freed in the last turn still move, since nothing refills
the pockets at the game's end. Text
lines 3 and 4 switch every 128 frames (section 11.1). While $0004 is negative, the display list interrupt mixes the wall's band
colours with the clock byte $0001. The code sets $0004 to 0 at every serve, every broken brick, the start and the end of a game,
and each pass through the opening's set-up (power-on, Reset, a new player count or variant). That $0004 is the BIOS's attract
counter, which shifts colours on an idle console, is Inferred.

---

## 5. Player character and controls

The player is a paddle: player graphic 0, a bar six pixels wide and four lines tall (`$FC` written to four rows by
`func_B448`), moved only horizontally.

### 5.1 The paddle

| Form | When | Width | Right-hand limit |
|---|---|---|---|
| Wide | from each serve and each player's turn (`SIZEP0` 1, `func_B448`, `func_BAE5`) | double: 12 colour clocks (Derived: 6 pixels at double size) | $AC |
| Narrow | from the first time a ball reaches the top wall (`SIZEP0` 0) until the next serve | 6 colour clocks | $B1 |

In DOUBLE and CAVITY a second copy of the bar is drawn 32 lines higher in the same player graphic, so two paddles move
together and both return the ball (the same collision bit, `P1PL`). The paddle is not drawn before a game starts or after it
ends, nor, for a whole game, when controller 1 reads $E4 as the start tune ends (section 5.3).

### 5.2 Controls

| Control | Action | Source |
|---|---|---|
| Stick (horizontal) | moves the paddle | `VerticalBlankDeferredHandler`, the potentiometer shadow at $0011 onward |
| Fire button (`TRIG0` onward) | serves the ball | `TRIG0` in `func_B448`: the active player's controller, or controller 1 for all in the stick-offset mode below |
| Keypad $0A | adds a player (back to one after four); on player 1's turn in a game it also ends the game | `func_B250` |
| Keypad $0B | next variant; on player 1's turn in a game it also ends the game | `func_B39A` |
| Keypad $0C | starts a game, also during one | `func_B250` |
| Keypad $0D | pauses and resumes play; read only while the first ball is in play | `func_B448` |
| Keypad $0E | back to the opening state | `func_B250` |
| Keypad $01 | on player 1's fifth ball, once a game: the shared ball number goes back to 1, so every player gets balls 2-5 again, and a bar appears in missile graphics below the ball number | `func_B448` |

A key counts once: `KeyboardDeferredHandler` keeps a key only after 10 frames without a keypad interrupt. `func_B250` and `func_B39A` also
latch a key until another value comes in, but the no-key value $FF comes in every frame, so that latch re-arms one frame later
and only the 10-frame rule limits repeats. The keys $0A and $0B act only while player 1 is the
active player.

### 5.3 Movement

Two modes, chosen at each start, when the tune's fourth note plays: if controller 1's horizontal reading is then anything but
$E4, that reading becomes the stick's rest value and the paddle **moves by** a quarter of controller 1's offset from it each
frame; at $E4 the paddle **follows** the active player's own controller directly. Separately, if controller 1 reads $E4 when
the tune ends, the paddle is not drawn for that game, in either mode. The fourth-note reading is taken while `CONSOL` is still 0, before the game writes $04 to it. In the follow mode the reading's distance from the middle of the highest
and lowest readings seen so far is limited to $50 either way, small changes (under 2) are ignored, and the result is scaled
by 11/16 (Derived from the code's `x - x/4 - x/16`) before $47 is added: so the paddle's left edge spans about $47 to $B5
before the right-hand limit applies (Derived: $47 + 160 × 11/16). The side walls stand at $40 and $B7 (`HPOSM0`, `HPOSM1`
in `CartridgeStart`). While the game is paused the paddle does not move. In the stick-offset mode the paddle starts each game
at $81 (Derived: the start value $3A plus $47), near the middle of its range.

---

## 6. Systems

Five systems run the game: the ball's movement and speed, the bricks and scoring, the turns, the wall's renewal, and the
balls that wait in pockets. All are in the play routine `func_B448` and its helpers.

### 6.1 Ball movement and speed

Each ball moves every frame by a vertical and a horizontal step read from two tables (`D_BD22+$138`, `D_BD22+$160`), chosen by
the ball's speed step, its angle and a four-frame phase. On the second settings table (probably a PAL console's) every step is one larger (`CartridgeStart` sets $009B
to 1 there); that this makes up for the slower frame rate is Inferred.

- **Angle.** Where the ball meets the paddle sets it: its position along the paddle is read as one of four zones, the
  outer two give one angle and the inner two another, and the half it hits sends it to that side.
- **Speed step.** Every return off the paddle (a ball moving down that meets it) adds one to the count of each ball that is not in a pocket, while the
  returning ball's own count is under 12; the step is the count divided by four (0 to 3). Breaking a brick in the two highest-scoring tiers puts the ball at once on step 4, the fastest. A serve starts
  the count at 0.
- **Rebounds.** Side walls (missiles 0 and 1) send the ball back inwards; the top wall sends it down, narrows the paddle,
  and one time in eight moves the ball one colour clock to the right (`RANDOM` and 7). A brick sends it back the way it came
  vertically, except in the top row, which always sends it down.

| Step | Returns | Vertical, outer zones | Vertical, inner zones | Horizontal |
|---|---|---|---|---|
| 0 | 0-3 | 1 | 2 | 1 |
| 1 | 4-7 | 2 | 2 or 3 alternately | 1 |
| 2 | 8-11 | 1 | 1 | 1 or 2 alternately |
| 3 | 12 and on | 2 | 2 | 1 or 2 alternately |
| 4 | after an upper-tier brick | 3 | 3 | 1 or 2 alternately |

The values are lines and colour clocks per frame, NTSC (Derived: read from the two tables; PAL adds one to each).

### 6.2 Bricks and scoring

A brick is broken by a ball in play. The ball turns back and then passes through any other brick, unbroken and without
rebounding, until it touches the paddle or the top wall, so a ball that gets behind the wall can break bricks from above.
In PROGRESSIVE it can also break bricks again after crossing an empty band of the wall (the mask at `D_BD22+$196`). A served
ball passes through bricks the same way until it first touches the paddle: it is launched downwards, and only the paddle
ends its pass. A pocket ball just freed passes through bricks until it touches the paddle or the top wall.

| Rows from the top of the wall area | Points (BREAKOUT, DOUBLE, CAVITY) | Points (PROGRESSIVE) |
|---|---|---|
| rows 0-3 | 7 | 7 |
| rows 4-7 | 7 | 5 |
| rows 8-9 | 5 | 3 |
| rows 10-11 | 3 | 3 |
| rows 12 and below | 1 | 1 |

In BREAKOUT, DOUBLE and CAVITY the wall occupies rows 6 to 13, so its eight rows score 7, 7, 5, 5, 3, 3, 1, 1 from the top
(Derived from the row limits $20, $28, $30 in `func_B448` and the wall patterns at `D_BD22+$1F5` and `D_BD22+$215`).

The points are multiplied by the balls in play (one, two or three) and added to a pending tally, which counts into the
player's four-digit score one point at a time: one point every fourth frame, or, from the moment 100 or more are pending
until the tally is empty, every second frame at a higher tone (`func_B448`, `func_BB7E`). So a large hit keeps ticking after the ball has moved on (Derived: 15
points a second, 30 when fast, at 60 frames a second).

### 6.3 Turns, balls and players

Each player has five balls, played in rounds: player 1's ball, then player 2's, and so on, then everyone's second ball. A
ball's turn ends when no ball is left in play and the pending points have counted out (the turn-end test is skipped while
any are pending); the next player then sees `PLAYER n UP` and serves. Each player's wall, the
pieces of state the variant needs and the remaining-brick count are kept for them between turns (`func_B448` saves them,
`func_BAE5` restores them). When the last player's fifth ball ends, the game ends.

### 6.4 Renewing the wall

A count of the bricks left (112, or 104 in CAVITY) falls with every brick. When it reaches zero, the next contact of a ball with
the paddle brings a new wall, whichever way the ball is moving (in DOUBLE and CAVITY a ball rising through the upper paddle
counts):

- **BREAKOUT:** every time.
- **DOUBLE and CAVITY:** twice per player, so three walls in all; after that the empty playfield stays empty.
- **PROGRESSIVE:** never; instead the wall moves down one row after a number of returns, and a new row enters at the top:
  four empty rows, then four of bricks, in turn (section 10.3).

### 6.5 Balls in pockets

In CAVITY the wall has two pockets, and at the start of the game two of the three balls wait inside them. At each renewal
the pockets are refilled only with balls that are out of play, so a freed ball still in play stays free. The wall and its waiting balls are set up on the opening screen too, so in
CAVITY the two balls already move in their pockets before a game starts. A waiting ball moves and rebounds off the bricks around it without breaking them,
and does not count as in play. Once it gets outside its pocket it is free: it counts as a ball in play (raising the
multiplier) and, once it has touched the paddle or the top wall, breaks bricks like any other, and once lost it does not return to its pocket until the wall is renewed.
At a renewal the ball that made the return plays on, and the balls not in play go back into the pockets.

In DOUBLE the second ball enters play at the first ball's first contact with the paddle in the turn.

### 6.6 Who can be hurt by what

Only balls can be lost, and only one way.

| Threat | Ball in play | Ball in a pocket | Paddle | Brick |
|---|---|---|---|---|
| Passing the paddle (the bottom edge: line $D6, or $EA with the other settings table) | lost | not reached while it is in its pocket (Inferred: the pocket's bricks surround it) | none | none |
| A ball | none | none | none (the paddle only rebounds it) | broken by a ball in play; a ball just served passes through it until it touches the paddle, and a ball freed or turned back by a brick until it touches the paddle or the top wall; a ball in a pocket rebounds |
| The top wall | rebounds; narrows the paddle | none | none | none |

The paddle cannot be harmed at all; the only loss in the game is a ball.

---

## 7. Gameplay elements

| Element | First in | Count | Behaviour |
|---|---|---|---|
| Paddle | every variant | 1 (2 copies in DOUBLE and CAVITY) | moves with the stick; wide until a ball reaches the top wall (section 5) |
| Ball | every variant | up to 3 at once (players 1-3 of the hardware) | moves and rebounds (section 6.1); lost past the paddle |
| Brick | every variant | 14 per row; 112 per wall, 104 in CAVITY | broken by a ball in play; worth 1-7 points by row (section 6.2) |
| Side walls | every variant | 2 (missiles 0 and 1, at $40 and $B7) | turn a ball back inwards |
| Top wall | every variant | 1 | turns a ball down and narrows the paddle |
| Pocket | CAVITY | 2 (gaps of two bricks in two rows) | holds a waiting ball (section 6.5) |
| Second ball | DOUBLE | 1 | joins at the first return |
| Descending wall | PROGRESSIVE | the whole wall | moves down a row after a number of returns (section 10.3) |

---

## 8. Bosses

Not applicable: the game has no set-piece encounter; every variant is a wall of bricks and the same ball rules.

---

## 9. Story

Not applicable: the cartridge's text is the variant names, the player count, the prompts `PLAYER n UP` and `GAME OVER`, the
copyright line, the eight rating words and the word BALL drawn in missile graphics. None of it tells a story.

---

## 10. Level design

The unit here is the variant: the game has no levels, only four walls, chosen before play. The cartridge keeps no level
records, so this section is read from the code that builds each wall (`func_BC09` copies a 32-byte pattern from
`D_BD22+$1D5`, `+$1F5` or `+$215`, and `func_BBAD` draws it, one bit per brick) and the play routine; its tables are
written here, not generated.

### 10.1 Structure

The wall area is 32 rows of 14 bricks; a variant's 32-byte pattern fills its top 16 rows and the rest starts empty. In
PROGRESSIVE a row moved past row 29 is lost, and rows 26 to 31 are cleared at each of the player's turns (`func_BAE5`). So its
bricks never come down to the paddle (Derived: row k starts at line $1D + 5k, so row 29 at line $AE, 174; the paddle is at
line $CC, 204).

**Where play starts.** Every variant starts the same way. At each serve the ball appears at line $53, level with wall row 10 (Derived:
($53 − $1D) / 5 = 10.8), at a random horizontal position from $4B to $B3, and moves down; it passes through the bricks below
it until it first touches the paddle (section 6.2). In CAVITY the two waiting balls start at the same line, at
$66 and $90, just below the pockets, and move up into them on their first touch of a brick (section 6.5). The paddle starts
wide, where the stick puts it.

| Variant | Rows with bricks | Bricks | Extras |
|---|---|---|---|
| BREAKOUT | 6-13 | 112 | none |
| PROGRESSIVE | 0-3 and 8-11 | 112 | the wall descends; new rows enter at the top |
| DOUBLE | 6-13 | 112 | a second ball and a second paddle |
| CAVITY | 6-13; rows 8 and 9 have a two-brick gap on each side of the centre | 104 | two balls waiting in the gaps; a second paddle |

### 10.2 Beat chart

| Variant (selection order) | What is new | Goal | Balls at most |
|---|---|---|---|
| BREAKOUT | the plain wall | score with five balls; each cleared wall returns | 1 |
| PROGRESSIVE | a wall in two blocks that moves down | score with five balls while the wall comes down | 1 |
| DOUBLE | two balls, two paddles | keep both balls up for double points | 2 |
| CAVITY | pockets with waiting balls | break the balls free for up to triple points | 3 |

### 10.3 Pacing

Only PROGRESSIVE's wall changes gradually during a ball's play (the others are replaced whole at a renewal). Its wall moves down after 8 returns, then after every 4 for the next four
moves, then after every 2 for ten moves, and from then on at every return (Derived from the table at `D_BD22+$1B2`: 7, 3, 3,
3, 3, then ten 1s, then 0, each the returns minus one). Breaking a brick in the two highest-scoring tiers brings the next move
forward to the next return and, if the schedule is slower, moves it on to a move every 2 returns; this happens once per
serve, since it is tied to the ball's jump to the fastest speed step. A new serve starts the schedule again.

### 10.4 Element schedule

| Variant | Bricks | Second paddle | Second ball | Pockets | Descending wall |
|---|---|---|---|---|---|
| BREAKOUT | **yes** | no | no | no | no |
| PROGRESSIVE | yes | no | no | no | **yes** |
| DOUBLE | yes | **yes** | **yes** | no | no |
| CAVITY | yes | yes | no | **yes** | no |

### 10.5 Level seeds

- **BREAKOUT:** an eight-row wall with six empty rows above it; clear it and it returns.
- **PROGRESSIVE:** two four-row blocks with a gap between them, sliding down as you return the ball.
- **DOUBLE:** the BREAKOUT wall, two paddles stacked, and a second ball after the first return.
- **CAVITY:** the BREAKOUT wall with two pockets in its middle rows, each holding a ball.

---

## 11. User interface

One screen: the playfield above four lines of text (the display list's tail, ANTIC mode 6, the BIOS's character set). What
changes between states is the text and whether the paddle is drawn.

### 11.1 Screens

| State | What shows | Leads to |
|---|---|---|
| Opening (power-on, key $0E) | the variant name, the player count (`ONE` to `FOUR`, `PLAYER` or PLAYERS), the scores, the selected wall; no paddle | keys $0A, $0B change the text; $0C starts |
| Start | the eight-note tune | the first serve |
| Serve | `PLAYER n UP` with the active player's number | the fire button serves |
| Play | the wall, the balls, the paddle, the scores | the next serve, or game over; on player 1's turn $0A or $0B ends the game; $0C restarts |
| Paused (key $0D, while the first ball is in play) | play stops; bricks already shrinking finish shrinking | key $0D again |
| Game over | `GAME OVER`; the third text line alternates between the scores and each player's rating word | key $0C starts again |

Between games, text lines 3 and 4 switch every 128 frames between the scores (with line 4 blank) and a second 40-byte buffer at
$0678 (Derived: about 2.1 seconds each at 60 frames a second, from bit 7 of the frame count $0038). After a game the buffer
holds each player's rating word on line 3. At power-on and after Reset it holds a blank line 3 and the copyright line on line 4.
A change of the player count or the variant copies the scores into the buffer, so the copyright line then disappears until
the next Reset. Holding a fire button between games colours the four characters at that player's place on text line 3: the score digits,
or, while the buffer is shown, the rating word or blanks (`TRIG0` onward,
`func_B448`).

### 11.2 The in-game display

```text
  top wall
  (empty rows)
  [ rows of bricks ]
  (empty rows)               o
  text line 1 ($0600): PLAYER 1 UP / variant name / GAME OVER
  text line 2 ($0614): ONE PLAYER          ====   (the paddle's height)
  text line 3 ($0628): scores, or the ratings      (the bottom edge's height)
  text line 4 ($063C): blank, or the copyright line
```

- **Scores:** four digits per player, five characters apart. `func_BAE5` sets bit 7 of the active player's digits, which
  selects the third playfield colour; its shadow $000E holds $0A, the same value the seventh band gives plain text, so the
  active player's digits are not set apart by colour. The fire-button bit $40 between games selects the second colour ($66).
- **Ball number:** a digit from 1 to 5 drawn beside the left wall with missiles 2 and 3 (`func_BC98`, glyphs at
  `D_BD22+$B2`, five rows each), below the word BALL written down the same missiles (`D_BD22+$D0`, copied by `func_B250`).
  Key $01's bonus leaves a bar below the digit for the rest of the game.
- The four text lines start at $0600, $0614, $0628 and $063C (the display list's tail at `D_BD22+$2B7`: `46 00 06`, one
  line that loads its address $0600, then `06 06 06`, three more lines, then the jump back to $0700; mode 6 lines of 20 characters at normal width, `DMACTL` $3E from the seventh interrupt). The paddle's rows
  and the bottom edge fall at the height of text lines 2 and 3 (Derived from the NTSC display list: the side walls start at
  line $14 and wall row 0 at line $1D, from the settings table; 32 rows of 5 lines, the last without its blank line, end at
  line $BB; 7 blank lines follow, so text line 1 covers lines $C3-$CA, line 2 $CB-$D2 and line 3 $D3-$DA; the paddle is at line $CC and the bottom edge at $D6).
  The scores are kept at $0650, which the display list does not show; every frame the game copies them into line 3. A new
  game clears $0600-$06FF, the four text lines, the scores and the buffer at $0678, then writes a 0 for each player's score. The mock-up shows where things are, not the art.

### 11.3 Feedback

- A broken brick shrinks in five steps before it is gone (`func_BCC7`: one line takes $FE, $EE, $C6, $82, $00, the other
  $EE, $C6, $82, $00, $00, one step every second frame; Derived: gone 8 frames after the first step); up to eight at once.
- Each point counts up with a tick (section 13).
- At game over each score earns a word by its hundreds:

| Word | BREAKOUT | PROGRESSIVE | DOUBLE | CAVITY |
|---|---|---|---|---|
| OOPS | under 100 | under 200 | under 200 | under 200 |
| FAIR | 100 | 200 | 200 | 200 |
| GOOD | 200 | 400 | 400 | 400 |
| ACE | 600 | 800 | 600 | 800 |
| PRO | 1,000 | 1,400 | 1,000 | 1,200 |
| STAR | 1,600 | 2,200 | 1,400 | 1,800 |
| WOW! | 2,500 | 3,200 | 2,000 | 2,400 |
| BEST | 3,600 | 4,400 | 2,600 | 2,700 |

The table gives the lowest score for each word (Derived: the thresholds at `D_BD22+$108` are in hundreds, compared with the
score's first two digits).

---

## 12. Art direction

The art is built by code from a few bytes; no picture is stored. What follows is what those bytes draw; how the colours look
on a screen is not described, because no palette is recorded here (section 16).

| Element | How it is drawn |
|---|---|
| Playfield | ANTIC mode $B, one bit per pixel, narrow width (the display list from $0700, `SDMCTL` $3D at boot) |
| Brick | one byte $FE: seven lit pixels and a one-pixel gap, on two lines (`func_BBAD`) |
| Wall colours | six horizontal bands over the wall area and a seventh from just above the text lines (the display list's six $8B lines and one $90), each set by the display list interrupt from `B6 96 96 38 38 2D 0A` in PROGRESSIVE or `D6 D6 B6 96 38 2D 0A` otherwise. The six bands start at wall rows 0, 4, 6, 8, 10 and 12, so in every variant a brick's colour value tells its points (section 6.2): $B6 for 7, $96 for 5, $38 for 3 and $2D for 1 (Derived from where the $8B lines fall in the NTSC display list and the rows each variant's bricks can reach) |
| Paddle | player 0, a bar of six pixels by four lines ($FC), doubled in width while wide |
| Ball | players 1 to 3, two pixels by three lines ($C0, `func_BC8D`) |
| Side walls | missiles 0 and 1 (`SIZEM` $4F) |
| Ball number | missiles 2 and 3, five-row digit shapes |
| Text | ANTIC mode 6 in the BIOS's character set (`CHBASE` $F8) |

The colours of the paddle and balls, and of text drawn with the second, third and fourth playfield colours, come from the
shadows $0008-$0010, reloaded every frame from `D_BD22+$14` (`0A 0C 0C 0C 0A 66 0A 0A 00`); plain text takes the first
playfield colour, which the seventh band sets. While $0004 is negative the bands' colours are mixed with the clock byte $0001 (`DisplayListInterruptHandler`); that this is the BIOS's
attract mode, which shifts colours on an idle console, is Inferred.

---

## 13. Audio

Short pure tones only, on POKEY's four channels; no music beyond the start tune. The play routine switches all four channels
off at the start of every frame (`AUDC1` to `AUDC4` set to 0 in `func_B448`), so a sound lasts the frame it is set in unless
it is set again (Derived: about 1/60 of a second on an NTSC console).

| Sound | Channel | Pitch (divider) | Starts | Stops |
|---|---|---|---|---|
| Start tune | 4 | eight notes, in the order played: $00, $5B, $60, $6C, $60, $5B, $60, $5B (`D_BD22+$23D` down to `+$236`) | key $0C; one note every eighth frame, each sounding for one frame | after the eighth note (Derived: the first note can sound on the key's own frame, so it comes 0 to 7 frames after the key by the frame count's phase, and the eighth 56 to 63 frames after it) |
| Serve | 1 | the divider channel 1 holds | the fire button serves | the next frame |
| Return off the paddle | 3 | $6C (`AUDF3`, `func_B407`) | a ball moving down meets the paddle; a ball rising through the upper paddle in DOUBLE or CAVITY makes no sound | the next frame |
| Wall | 2 | $60 (`AUDF2`, `func_B407`) | a ball meets a side wall or the top wall | the next frame |
| Score tick | 1 | $5B, or $2F while the tally counts fast | each point counted (`func_BB7E`) | the next frame |

Every sound is AUDC $A8: a pure tone at volume 8. The game writes 0 to `AUDCTL`, so each channel divides POKEY's 64 kHz
clock (Derived: the pitch is 63,920 Hz / (2 × (divider + 1)), so $5B gives about 347 Hz, $60 about 330 Hz, $6C about 293 Hz and
$2F about 666 Hz). Divider $00 gives about 32 kHz, above human hearing, so the start tune's first note is probably not heard
(Inferred); the seven other notes move between the three pitches of $5B, $60 and $6C.

---

## 14. Technical summary

| Subject | Fact | Home |
|---|---|---|
| Hardware | Atari 5200: 6502C, 16 KB RAM, GTIA, ANTIC, POKEY | [PLATFORM.md](../../PLATFORM.md) |
| Cartridge | 4 KB at $B000-$BFFF: one code unit, one data block, the header | [FORMATS.md](../../FORMATS.md) |
| Timing | the game runs once per frame, after the vertical blank | [ARCHITECTURE.md](../ARCHITECTURE.md) |
| Screen | a mode $B playfield and four mode 6 text lines, two settings tables chosen by the `PAL` register | [ARCHITECTURE.md](../ARCHITECTURE.md) |
| Input | the stick's horizontal potentiometer, the fire button, the keypad | [PLATFORM.md](../../PLATFORM.md) |
| Saving | none | [FORMATS.md](../../FORMATS.md) |

---

## 15. Design analysis

The code and its on-screen words agree; one small routine is unused; several behaviours are easy to lose in a port.

### 15.1 Stated against implemented

Nothing to compare: the cartridge's only text is what it shows, and that agrees with the code (the count word and `PLAYER` or
PLAYERS, the number in `PLAYER n UP`, the variant names in selection order, the word BALL above the ball number). The manual is not in the cartridge.

### 15.2 Content that exists but is not used

- Fourteen bytes after `func_BAE5`'s return (`18 A5 52 69 10 85 52 A5 53 69 00 85 53 60`) decode as a small routine that adds
  $10 to the pointer at $0052 and returns. No code reaches it.
- The cartridge name in the header (`SUPER BREAKOUT`) is read by the console's BIOS, not by the game's code; that is its
  purpose, so it is not unused.

### 15.3 Behaviours worth knowing

- Sounds last one frame each unless set again (section 13).
- On the second settings table (probably PAL) every ball step is one larger and the screen limits differ (the bottom edge
  $EA instead of $D6).
- A key acts once per press: 10 frames must pass without a keypad interrupt.
- The keys $0A and $0B act only while player 1 is the active player. A game with more than one player ends on the last
  player's ball, so after such a game they do nothing until Reset ($0E) or Start ($0C) makes player 1 active again; both
  run the set-up that ends with player 1 active (`func_B407`). During player 1's turn in a game they end that game.
- Key $0C restarts a game at any moment.
- Key $01 on player 1's fifth ball, once per game, sets the shared ball number back to 1: every player gets balls 2 to 5
  again.
- If controller 1 reads $E4 when the start tune ends, the paddle is never drawn in that game.
- The control mode (section 5.3) is decided at each start by one reading of controller 1.
- At the top wall a ball moves one colour clock to the right one time in eight.
- Balls waiting in CAVITY's pockets do not count towards the multiplier until they are free.
- The score has four digits; past 9999 it starts again from 0 (Derived: the carry stops at the fourth digit).
- At most eight broken bricks are animated at once. A brick broken while eight are shrinking is removed from the wall's
  record but stays drawn, and since a ball's brick test reads the screen (`$FE`), it can be broken again: it scores again
  and lowers the remaining-brick count again, so the count can reach zero, and the wall be renewed, with bricks standing.
  Whether eight can be shrinking at once with three balls at most is not established.

**What the design does well** (Inferred). The multiplier rewards the riskier states (two or three balls) without changing
the controls; the paddle's halving after the first top-wall hit makes the reward for breaking through also a cost; each
variant keeps the same ball rules, so the four walls are learned at once.

**What a follow-up would address** (Inferred). Keys that end or restart a game in progress without a confirmation, and
the unlimited renewal in BREAKOUT against the limit of two in DOUBLE and CAVITY, which the cartridge
does not explain.

---

## 16. Open questions

| Question | Why it matters |
|---|---|
| What does a horizontal reading of $E4 on controller 1 mean: which controller or which state gives it, and does `CONSOL` 0 at the first reading affect it? | It picks the control mode and whether the paddle is drawn at all (section 5.3); a port has to map its controls the same way |
| Is the settings table the `PAL` reading $0F selects the NTSC one? | The timings and screen limits per region rest on it |
| What colours do the band values and the shadow values give on a 5200? | Section 12 cannot describe the look without them |
| Can eight bricks be shrinking at once, so that the case in section 15.3 arises in play? | Whether a port must keep the stale-brick behaviour |
| Why does key $01 give every player's balls 2-5 back once per game? | It could be a hidden feature or a test aid left in; a port deciding to keep it needs to know |
| How do the paddle and the bottom edge look at the height of the text lines (section 11.2)? | The screen's layout; no view of it was made |

---

## 17. References

There is no formal industry standard for a GDD, and studios adapt the form to the project. This document combines the parts of
the established guidance that apply to a finished game.

| Used for | Source |
|---|---|
| Concept layout: introduction, second-person description, key features, genre, platform | Tim Ryan, [The Anatomy of a Design Document, Part 1](https://www.gamedeveloper.com/design/the-anatomy-of-a-design-document-part-1-documentation-guidelines-for-the-game-concept-and-proposal), Gamasutra, 1999 |
| Functional layout: mechanics, elements, interface, art, sound, story, level diagram, asset revelation schedule, level seeds; a summary at the start of each section | Tim Ryan, [The Anatomy of a Design Document, Part 2](https://www.gamedeveloper.com/design/the-anatomy-of-a-design-document-part-2-documentation-guidelines-for-the-functional-and-technical-specifications), Gamasutra, 1999 |
| The one-page design, the flow chart, the timing diagram and the matrix of relationships | Stone Librande, [One-Page Designs](https://www.stonetronix.com/gdc-2010/), GDC 2010 |
| The beat chart | Scott Rogers, *Level Up! The Guide to Great Video Game Design*, Wiley; Nick Filatov, [Beat-chart: game designer's best friend](https://www.gamedeveloper.com/design/beat-chart-game-designer-s-best-friend), 2015 |
| A design document as reference material: a table of contents, a summary before each section, no back-story tome, no overkill, kept current | Richard Rouse III, [Game Design: Theory & Practice, 2nd ed., chapter 19](https://www.gamedeveloper.com/design/game-design-theory-practice-second-edition-not-all-game-design-documents-are-created-equal-) (excerpt) |

**Evidence.** The matched source in `src/`, the original's records as the repository's tools read them, and the asset manifest.
Nothing from the game's pictures is reproduced, and its text is paraphrased with short quotations.
