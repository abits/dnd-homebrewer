# Color palette and fonts

Derived from the original source books (DMG, Monster Manual, Player's Handbook 2014, Phandelver and Below 2023): the colors by k-means over about 100 illustrations, rendered book pages and reference maps, the stat block red measured directly on MM pages. The sources are scans and slightly faded, so the values are rather muted.

![Color palette](img/color-palette.png)

## Colors in the template

All colors are defined in `dnd-extras.sty` and work like the rpgtex colors:

- as the base color of all boxes: `theme-color: PalStatblock` in the frontmatter
- on a single block: `> [!note|PalMeadow] Title`, `> [!table|PalMapPaper]`
- in LaTeX: `\color{PalRed}`

The light tones work as box colors: `PalParchment`, `PalStatblock`, `PalDarkParchment`, `PalTorchlight`, `PalMapPaper`, `PalMeadow` and `PalWater`. `PalParchment` hardly stands out from the page background (`bg: full`).

| Group | Name | Hex | Role |
|---|---|---|---|
| Page & text | `PalParchment` | `#F3E5C0` | page background |
| | `PalStatblock` | `#F6F0D8` | stat block background |
| | `PalDarkParchment` | `#DDC798` | boxes, borders |
| | `PalInk` | `#252220` | body text |
| | `PalSoftInk` | `#5B4D42` | captions, lines |
| | `PalShadow` | `#0F1110` | deep shadow |
| Accents | `PalRed` | `#88170D` | headings, divider bars |
| | `PalOxblood` | `#582610` | dark accent |
| | `PalRust` | `#8A331D` | rust, fire |
| | `PalGold` | `#C69420` | gold |
| | `PalBrass` | `#B17E48` | brass |
| | `PalLeather` | `#5F4130` | leather, wood |
| Illustration | `PalNightBlue` | `#0E2B51` | night, shadow |
| | `PalArcaneBlue` | `#3677A4` | magic |
| | `PalForestGreen` | `#357443` | forest |
| | `PalTorchlight` | `#E1C389` | light, skin |
| | `PalStone` | `#9A9885` | stone |
| | `PalEarth` | `#6D6351` | earth |
| Maps | `PalMapPaper` | `#DFDEC8` | map background |
| | `PalMeadow` | `#B2BB81` | meadow |
| | `PalGrayGreen` | `#717462` | terrain |
| | `PalDarkForest` | `#3D4539` | forest |
| | `PalWater` | `#75B4BE` | water |
| | `PalDeepWater` | `#53848E` | deep water |

The German names from earlier versions (`PalPergament`, `PalWiese` …) still work.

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
