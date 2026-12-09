# Glossary

| Term | Meaning | Evidence |
|---|---|---|
| BREAKOUT, PROGRESSIVE, DOUBLE, CAVITY | the four game variants, chosen with key $0B and kept in $003E | the 16-character names at `D_BD22+$2F` that `func_B3D6` copies to $0600 |
| PLAYER, PLAYERS; ONE to FOUR | the player count, chosen with key $0A and kept in $0040 (0 for one player) | `func_B33F` writes the word from `D_BD22+$7A` and adds `S` past one |
| GAME OVER | the first text line after the last player's fifth ball | `func_B448` copies it to $0600 when the ball number $0048 reaches 6 |
| PLAYER UP | the prompt shown from the start tune until the player serves, with the player's number between the words | `func_B448` copies it to $0604 and writes the digit $11 plus $003B to $060B |
| OOPS, FAIR, GOOD, ACE, PRO, STAR, WOW!, BEST ! | the rating words, lowest first; each score gets one at a game's end | `func_B448` compares the score's hundreds with the variant's eight thresholds at `D_BD22+$108` |
| BALL | the word drawn down missiles 2 and 3 above the ball number | the bytes at `D_BD22+$D0` that `func_B250` copies to $1B66 |
| COPYRIGHT 1982 ATARI | the text the opening state shows at $068C | `func_B33F` copies it while $0004 is $3C or more |
