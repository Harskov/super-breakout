# Glossary

| Term | Meaning | Evidence |
|---|---|---|
| BREAKOUT, PROGRESSIVE, DOUBLE, CAVITY | the four game variants, chosen with key $0B and kept in $003E | the 16-character names at `D_BD22+$2F` that `func_B3D6` copies to $0600 |
| PLAYER, PLAYERS; ONE to FOUR | the player count, chosen with key $0A and kept in $0040 (0 for one player) | `func_B33F` writes the word from `D_BD22+$7A` and adds `S` past one |
| GAME OVER | text the play routine shows | a string `func_B448` reads |
| PLAYER UP | text the play routine shows, probably before a player's turn | a string `func_B448` reads |
| OOPS, FAIR, GOOD, ACE, PRO, STAR, WOW!, BEST ! | eight words the play routine shows, probably ratings | a string `func_B448` reads |
| BALL | the word drawn down missiles 2 and 3 above the ball number | the bytes at `D_BD22+$D0` that `func_B250` copies to $1B66 |
| COPYRIGHT 1982 ATARI | the text the opening state shows at $068C | `func_B33F` copies it while $0004 is $3C or more |
