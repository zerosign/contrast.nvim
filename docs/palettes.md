# Time-of-day palettes

Five palettes for the light around you, and three focus modes that work on all of them.

| Palette | Meant for |
| --- | --- |
| `contrast-dawn` | Early morning, soft light |
| `contrast-noon` | Bright daylight |
| `contrast-afternoon` | Normal office light |
| `contrast-dusk` | Evening, lamps on |
| `contrast-night` | Late, nearly dark |

| Focus | What it does |
| --- | --- |
| `read` | Full keyword hierarchy (default) |
| `write` | Quiet keywords, no bold ones |
| `learn` | Teal types, pink parameters, brighter comments |

## Roles

The same in every language:

- **Define** (accent, bold): `func`, `struct`, `class`, `impl`
- **Exit** (accent): `return`, `throw`, `?`
- **Branch** (accent, italic): `if`, `match`, `await`
- **Scaffolding** (quiet accent): `let`, `pub`, `import`, `end`
- **Names and types** (brightest text; bold where defined)
- **Values** (sand) and **strings** (parchment)
- **Glue** (quiet grey): brackets, operators, module paths, attributes

Red and green are only used for diagnostics and diffs. The two diff tints look almost the same
with red-green colour blindness, so keep the `+` and `-` signs visible.

## Measured contrast

Each cell is the colour, its APCA Lc value and its WCAG 2 ratio against that palette's background.
Targets: at least Lc 75 for body text; Lc 60 and 4.5:1 for anything meant to be read; Lc 45 for
glue, hints and line numbers. APCA is a design tool here, not a standard: it was removed from the
WCAG 3 draft in 2023.

| Role | Dawn | Noon | Afternoon | Dusk | Night |
| --- | --- | --- | --- | --- | --- |
| Background | `#ece5db` | `#fbfaf8` | `#f4f0e8` | `#151517` | `#100e0c` |
| Names, types | `#332e28` 85, 10.8:1 | `#06070a` 103, 19.3:1 | `#26221e` 94, 13.9:1 | `#e7e8ed` 92, 14.9:1 | `#e0dad1` 84, 13.9:1 |
| Body text | `#3f3a34` 81, 9.0:1 | `#2d2e31` 97, 13.0:1 | `#36322e` 90, 11.2:1 | `#d4d5da` 80, 12.4:1 | `#d3cdc4` 76, 12.2:1 |
| Accent | `#013980` 80, 8.8:1 | `#013375` 94, 11.6:1 | `#013375` 88, 10.7:1 | `#b7d4fe` 78, 12.0:1 | `#a9ccff` 74, 11.7:1 |
| Quiet accent | `#485b76` 69, 5.5:1 | `#566984` 75, 5.4:1 | `#50627e` 72, 5.5:1 | `#a3b4cc` 60, 8.6:1 | `#a2b3cb` 60, 9.0:1 |
| Fixed values | `#724005` 74, 6.9:1 | `#7d4a15` 82, 7.0:1 | `#78460e` 78, 6.9:1 | `#e9c595` 74, 11.2:1 | `#e1be8e` 70, 11.0:1 |
| Strings | `#6c4f25` 71, 6.0:1 | `#7b5e34` 77, 5.8:1 | `#74572d` 74, 5.9:1 | `#d0bf9c` 68, 10.1:1 | `#c9b997` 65, 10.0:1 |
| Doc comments | `#57524c` 72, 6.2:1 | `#5a5c60` 80, 6.4:1 | `#5b5752` 76, 6.3:1 | `#bfbfc4` 67, 10.0:1 | `#beb8af` 64, 9.8:1 |
| Comments | `#605b55` 68, 5.4:1 | `#6a6c70` 73, 5.0:1 | `#67635e` 71, 5.2:1 | `#b3b4b9` 61, 8.8:1 | `#b7b1a8` 60, 9.1:1 |
| Glue | `#847f78` 52, 3.2:1 | `#8a8c90` 58, 3.2:1 | `#8a8680` 55, 3.2:1 | `#98989d` 46, 6.4:1 | `#9d978e` 46, 6.7:1 |
| Hints, line numbers | `#938d86` 45, 2.6:1 | `#a0a2a6` 47, 2.5:1 | `#9d9893` 46, 2.5:1 | `#97979c` 46, 6.3:1 | `#9b958d` 45, 6.5:1 |
| Error | `#892928` 74, 7.0:1 | `#923230` 83, 7.4:1 | `#8c2d2b` 79, 7.3:1 | `#ffa59d` 66, 9.7:1 | `#ffa59d` 66, 10.2:1 |
| Warning | `#743f01` 74, 6.8:1 | `#7f4502` 83, 7.3:1 | `#794102` 79, 7.2:1 | `#e6b56f` 66, 9.7:1 | `#e5b46e` 66, 10.2:1 |
| Success | `#01573e` 74, 6.9:1 | `#055f44` 83, 7.4:1 | `#015a40` 79, 7.3:1 | `#7bcdaa` 66, 9.7:1 | `#7acca9` 66, 10.1:1 |
| Types (learn) | `#035952` 73, 6.6:1 | `#065e57` 83, 7.3:1 | `#035952` 79, 7.2:1 | `#84cec4` 68, 10.1:1 | `#7ec8be` 65, 10.0:1 |
| Parameters (learn) | `#733e5d` 73, 6.5:1 | `#784362` 83, 7.2:1 | `#733e5d` 79, 7.2:1 | `#e4b1df` 68, 10.1:1 | `#deaad8` 65, 10.0:1 |
