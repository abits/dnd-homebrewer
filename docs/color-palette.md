# Color palette and fonts

Derived from the original source books (DMG, Monster Manual, Player's Handbook 2014, Phandelver and Below 2023): the colors by k-means over about 100 illustrations, rendered book pages and reference maps, the stat block red measured directly on MM pages. The sources are scans and slightly faded, so the values are rather muted.

![Color palette](img/farbpalette.png)

## Colors in the template

All colors are defined in `dnd-extras.sty` and work like the rpgtex colors:

- as the base color of all boxes: `theme-color: PalStatblock` in the frontmatter
- on a single block: `> [!note|PalWiese] Title`, `> [!table|PalKartenpapier]`
- in LaTeX: `\color{PalRot}`

The light tones work as box colors: `PalPergament`, `PalStatblock`, `PalPergamentDunkel`, `PalFackellicht`, `PalKartenpapier`, `PalWiese` and `PalWasser`. `PalPergament` hardly stands out from the page background (`bg: full`).

| Group | Name | Hex | Role |
|---|---|---|---|
| Page & text | `PalPergament` | `#F3E5C0` | page background (parchment) |
| | `PalStatblock` | `#F6F0D8` | stat block background |
| | `PalPergamentDunkel` | `#DDC798` | boxes, borders (dark parchment) |
| | `PalTinte` | `#252220` | body text (ink) |
| | `PalTinteWeich` | `#5B4D42` | captions, lines (soft ink) |
| | `PalSchatten` | `#0F1110` | deep shadow |
| Accents | `PalRot` | `#88170D` | headings, divider bars (red) |
| | `PalOchsenblut` | `#582610` | dark accent (oxblood) |
| | `PalRost` | `#8A331D` | rust, fire |
| | `PalGold` | `#C69420` | gold |
| | `PalMessing` | `#B17E48` | brass |
| | `PalLeder` | `#5F4130` | leather, wood |
| Illustration | `PalNachtblau` | `#0E2B51` | night, shadow (night blue) |
| | `PalArkanblau` | `#3677A4` | magic (arcane blue) |
| | `PalWaldgruen` | `#357443` | forest (forest green) |
| | `PalFackellicht` | `#E1C389` | light, skin (torchlight) |
| | `PalStein` | `#9A9885` | stone |
| | `PalErde` | `#6D6351` | earth |
| Maps | `PalKartenpapier` | `#DFDEC8` | map background (map paper) |
| | `PalWiese` | `#B2BB81` | meadow |
| | `PalGraugruen` | `#717462` | terrain (gray green) |
| | `PalWaldDunkel` | `#3D4539` | forest (dark) |
| | `PalWasser` | `#75B4BE` | water |
| | `PalWasserTief` | `#53848E` | deep water |

For image prompts, write the hex values directly into the prompt text, e.g. "muted palette: parchment #F3E5C0, ink #252220, accent red #88170D".

## Fonts

The 5e books (2014) use these fonts. Through rpgtex, the template already renders them with free pdfLaTeX fonts:

| Role | Original | Size approx. | rpgtex (pdfLaTeX) | Free clone (OTF) |
|---|---|---|---|---|
| Body text, emphasis | Bookmania | 9–9.5 pt | `bookman` (URW Bookman) | Bookinsanity |
| Headings, stat block names | Mrs Eaves Small Caps, red | 11–12 pt | small caps from `kpfonts`, `titlered` | Mr Eaves Small Caps |
| Tables, stat block values | Scala Sans | 7.5–8.5 pt | `gillius2` | Scaly Sans |
| Book and chapter titles | Modesto Bold Condensed | large | – | Nodesto Caps Condensed |
| Table titles | Dai Vernon Misdirect | – | – | Zatanna Misdirection |
| Drop caps | (unknown) | – | `Royal` | Solbera Imitation |

The OTF clones are by Solbera (CC BY-SA 4.0, [solbera-dnd-fonts](https://github.com/jonathonf/solbera-dnd-fonts)). They would need XeLaTeX or LuaLaTeX; the template stays with pdfLaTeX.
