# Layout features

All layout elements of the [rpgtex template](https://github.com/rpgtex/DND-5e-LaTeX-Template) and how to write them in Obsidian. The syntax follows [Homebrewery](https://homebrewery.naturalcrit.com): where Homebrewery writes `{{monster,frame}}`, you write an Obsidian callout `> [!monster|frame]`. Inside it, Homebrewery syntax applies. So everything already looks tidy in Obsidian, without a plugin.

**Status:** ✓ available · ○ not implemented

Every feature appears in the example vault; [`examples/vault/README.md`](../examples/vault/README.md) shows where.

## Basic rules

1. **Block = callout.** The Homebrewery class becomes the callout type; options follow after the `|`, separated by spaces: `> [!monster|frame wide]`.
2. **Homebrewery lines inside.** Every line in the callout is its own paragraph (the reader takes care of that). Tables stay together.
3. **Layout commands on their own line:** `\page`, `\column`, `:`.

## Overview

| Feature | Obsidian syntax | rpgtex / LaTeX | Status |
| --- | --- | --- | --- |
| Chapters, sections | `#` … `####` | `\chapter` … `\subsubsection` | ✓ |
| Bold, italic, lists, footnotes | Markdown | standard | ✓ |
| Highlight | `==text==` | bold | ✓ |
| Embed a note | `![[Note]]`, `#Section`, `#^block` | – | ✓ |
| Cross-reference | `[[Note#Section\|text]]` | `\hyperref` + page number | ✓ |
| Image | `![[image.png]]`, `![[image.png\|300]]` | `\includegraphics` | ✓ |
| Full-width image/map | `![[map.png\|wide]]` | `\DndWideBegin` (float or in place) | ✓ |
| Placeholder for image/map | `> [!placeholder\|map wide 9cm] Title` | `\DndPlaceholder` (TikZ), list "Missing Art" | ✓ |
| Do not print | `%% … %%` | – | ✓ |
| Printer-friendly version | `bg: print` | class option `bg` | ✓ |
| Print edition with bleed | `dnd-build --print`, `print: true`, `bleed: 3mm` | `\DndBleed` (geometry layout, TrimBox/BleedBox) | ✓ |
| Page break | `\page` | new page, floats move along | ✓ |
| Column break | `\column` | new column | ✓ |
| First paragraph without indent | automatic after every heading, even if an image comes first | `\noindent` | ✓ |
| Table with title | pipe table + `Table: Title` | `DndTable[header=…]` | ✓ |
| Table with frame, color, full width | `> [!table\|frame wide PhbLightCyan]` | `DndFrame`, `DndTable[color=…]`, `DndWide` | ✓ |
| Part | `# Part I: Name {.part}` | `\part` ("Part 1: Name") | ✓ |
| Appendix | `\appendix` in the book note before the first appendix embed | chapters are called "Appendix A: …" | ✓ |
| Automatic appendix | `> [!anhang\|monster]`, `> [!anhang\|item]` | embeds linked notes, see [Usage](usage.md#automatic-appendix) | ✓ |
| Table of contents | `toc: true` | `\tableofcontents` | ✓ |
| Drop cap | `dropcap: true` | `\DndDropCapLine` | ✓ |
| Comment box | `> [!note] Title` (also `tip`, `info`, `warning` …) | `DndComment` | ✓ |
| Rules note | `> [!regel] Title` (also `rule`) | `DndComment` in `DmgSlateGray` | ✓ |
| Read-aloud text | `> [!descriptive]` | `DndReadAloud` | ✓ |
| Sidebar | `> [!sidebar\|float] Title` | `DndSidebar` | ✓ |
| Quote with source | `> [!quote]` | italic block, source on the right | ✓ |
| Full width | `\|wide` on any block | `\DndWideBegin` … `\DndWideEnd` | ✓ Default: top of the next page; with `wide: here` in place |
| Box color | `\|PhbMauve` on the block, `theme-color:`; also the [palette](color-palette.md) (`PalWiese` …) | `\DndSetThemeColor` | ✓ |
| Areas | `### Gatehouse {.area}`, `{.subarea}` | `\DndArea`, `\DndSubArea` | ✓ |
| Spacing | `:` / `::` / `:::` on its own line | `\vspace` | ✓ |
| Alignment | `:-: Text`, `-: Text` | `center`, `flushright` | ✓ |
| Definitions | `Term :: text` | bold + text | ✓ |
| Monster | `> [!monster\|frame wide]` | `DndMonster` + subcommands | ✓ |
| Dice | `` `dice:3d8+3` `` | `\DndDice` → "16 (3d8 + 3)" | ✓ |
| Spell | `> [!spell]` | `\DndSpellHeader` | ✓ |
| Spell list | `> [!spelllist] Title` | two-column list | ✓ |
| Magic item | `> [!item]` | `\DndItemHeader` | ✓ |
| Feat, class feature | `> [!feat]` | `\DndFeatHeader` | ✓ |
| Title page with cover | `cover:`, `cover-logo:`, `subtitle:` | own template part | ✓ |
| Copyright notice | `copyright:` | own template part | ✓ |
| Logo on the blank page after the title | `logo:`, `logo-text:` | own template part | ✓ |
| Chapters start on the right | `chapter-right: true` | class option `openright` | ✓ |
| Variables | `$[name]` | value from the frontmatter | ✓ |
| Icons | `:fas_dice_d20:`, `:far_…:`, `:fab_…:` | `\faIcon` (fontawesome5) | ✓ |
| Index | `[Term]{.idx}` | `\index`, index at the end | ✓ |
| Stat block 2024 | `> [!monster\|2024 frame]` | own layout in `dnd-extras.sty` | ✓ |
| Character sheet | `> [!charakterbogen]` (also `character`) | two pages like the sheet in the Player's Handbook, `dnd-extras.sty` | ✓ |
| Blank character sheet | `> [!charakterbogen\|leer]` (also `blank`) | the same two pages without entries, for copying | ✓ |
| Grid for copying | `> [!raster] Title`, `> [!raster\|14x18] Title`, `> [!raster\|hex 1,5cm] Title` (also `grid`) | `\DndGrid` (TikZ), separate page | ✓ |
| Legal notice | `> [!rechtliches]`, `> [!rechtliches\|5.2.1]` (also `legal`) | `DndComment` with SRD attribution and fan content notice | ✓ |

## Text and structure

```markdown
# Part I: The Village {.part}    ← part; "Part I:" in the title is dropped, rpgtex adds "Part 1" itself
# The Tower of Ash               ← chapter ("Chapter 3: The Tower of Ash")
## General features              ← section
### Guard room {.area}           ← numbered area on the map ("2. Guard room")
#### Secret compartment {.subarea}    ← subarea ("2a. Secret compartment")
```

You write footnotes as usual with `[^1]` and `[^1]: text`.

With `dropcap: true` in the book note, the first paragraph of every chapter starts with a drop cap, and its first three words are in small caps. If the paragraph starts with punctuation or formatting (e.g. **bold**), it gets no drop cap.

## Images and maps

```markdown
![[turm-keller.png]]          ← as wide as the column (scaled down, never up)
![[goblin-hexer.jpg|200]]     ← 200 px wide (Obsidian syntax, ≈ 2 inches)
![[region-karte.png|wide]]    ← across both columns, at the top or bottom of the page
```

If an image stands alone in its paragraph, the toolchain centers it in the column without an indent, with a little space to the text above and below. An image in the middle of the text stays where it is.

If a page has two column images left and right at the same height, `dnd-build` reports it after the build:

```
[dnd-build] Seite 15: zwei Bilder nebeneinander auf gleicher Höhe, eins im Text verschieben
```

This means: "Page 15: two images side by side at the same height, move one of them in the text". Move one of the images before or after the matching paragraph, or make it narrower (`|250`). The toolchain does not move anything automatically, and the build still completes. Placeholders do not count.

Allowed formats: PNG, JPG, PDF. pdfLaTeX cannot include SVG and WebP; export them as PNG first. Images are found by file name, as in Obsidian.

### Placeholders for missing images

As long as an image is missing, you reserve its space with a placeholder. The PDF then shows a gray hatched, dashed frame in exactly that size, with type, title, description and dimensions in cm. This way you already see the correct page breaks and have the dimensions for the art order.

```markdown
> [!placeholder|map wide 9cm] Cellar of the tower
> Floor plan, grid 1 square = 5 feet, areas 1 to 4 numbered.

> [!placeholder|7cm] Goblins playing dice
> Two goblin hexers around an overturned table.

> [!placeholder|8x5,5cm]
> Fixed width × height, no title.
```

| Option | Effect |
| --- | --- |
| `map` | type "Map" instead of "Art" |
| `7cm`, `65mm` | height (default 6 cm) |
| `8x5,5cm` | width × height; if omitted, the frame is as wide as the column |
| `wide` | across both columns, like an image with `\|wide` (float, or in place with `wide: here`) |

The lines in the callout are the description (Markdown allowed). With `placeholder-list: true` in the book note, a list "Missing Art" with type, title, dimensions and page number (linked) is added at the end of the book. Without placeholders in the book there is no list. The labels follow `lang`: "Bild", "Karte", "Offene Bilder" for `de`, otherwise "Art", "Map", "Missing Art". During the build, the toolchain reports every placeholder in the log (`[dnd-blocks] Platzhalter: Karte „Keller des Turms“`).

Once the image is ready, replace the callout with `![[cellar.png|wide]]`. Note that an image is scaled to the column width, not to the height of the placeholder. Long descriptions in small frames run over the edge.

## Boxes

```markdown
> [!descriptive]
> The wind carries fine flakes across the roofs …

> [!note] Note for the game master
> The ash is harmless, but eerie.

> [!note|PhbMauve] Goblin tactics
> Colored comment box.

> [!sidebar|float] Adapting the adventure
> Sidebar that moves to the bottom of the page.

> [!regel] Saving throws
> Rules note for beginners, as a comment box in its own color.

> [!sl] What really happened
> Only for the game master, missing from the player edition.

> [!quote]
> "Whoever binds the fire must feed it."
>
> — Inscription above the tower gate

> [!descriptive|wide]
> Read-aloud text across both columns.
```

Homebrewery equivalents: `{{note}}` → `[!note]`, `{{descriptive}}` → `[!descriptive]`, `{{quote}}` → `[!quote]`, `{{wide}}` → option `wide`.

Options after the `|`, separated by spaces, on every block:

| Option | Effect |
| --- | --- |
| `wide` | across both columns (as a float at the top of the next page) |
| Color name, e.g. `PhbMauve` | background color of this block only. Colors: `PhbLightGreen`, `PhbLightCyan`, `PhbMauve`, `PhbTan`, `DmgLavender`, `DmgCoral`, `DmgSlateGray`, `DmgLilac`, `BrGreen` |
| `sl` | missing from the [player edition](usage.md#player-edition) |
| `float` (sidebar only) | sidebar moves to the bottom of the column |

Unknown callout types (`[!tip]`, `[!warning]` …) become comment boxes. In the quote box, a line that starts with `—` is set flush right as the source.

## Tables

```markdown
| d6 | Encounter |
|:--:|-----------|
| 1  | 2 goblins |

Table: Random encounters
```

With a frame or color, like Homebrewery's `{{classTable,frame}}`:

```markdown
> [!table|frame wide]
> ##### The Ash Caller
> | Level | Proficiency Bonus | Features |
> |:-----:|:-----------------:|----------|
> | 2nd | +2 | Cloak of Ash |
```

How it is typeset:

- Every table becomes a `DndTable` with zebra stripes and is never wider than the column. Columns with short text (up to 14 characters) get their natural width; longer ones share the rest and wrap.
- The alignment comes from the separator line: `:--:` centered, `--:` flush right.
- Title: `Table: …` below the table, or the first heading in the `[!table]` callout.
- `wide` sets the table across both columns, at the top of the next page. Many narrow columns often only fit this way.
- `frame` puts a frame in the style of a stat block around the table (Homebrewery's `{{classTable,frame}}`). Framed tables do not break across columns.
- A color name (e.g. `PhbLightCyan`) colors the stripes.

## Page layout

```markdown
\page        ← new page
\column      ← new column
:            ← a little space (:: double, ::: triple)
:-: Text     ← centered
-: Text      ← flush right
Term :: explanation      ← "**Term** explanation", every line its own paragraph
```

`\page` starts a new page without forcing waiting floats (images and blocks with `wide`) onto pages of their own: they land at the top of the new page.

## Monsters

A Homebrewery stat block in a callout. Labels in English or German.

```markdown
> [!monster|frame]
> ## Goblin-Hexer
> *Small humanoid (goblinoid), neutral evil*
> ___
> **Armor Class** :: 13 (leather armor)
> **Hit Points** :: `dice:6d6`
> **Speed** :: 30 ft.
> ___
> | STR | DEX | CON | INT | WIS | CHA |
> |:---:|:---:|:---:|:---:|:---:|:---:|
> | 8 (-1) | 14 (+2) | 10 (+0) | 10 (+0) | 12 (+1) | 15 (+2) |
> ___
> **Senses** :: darkvision 60 ft., passive Perception 11
> **Languages** :: Common, Goblin
> **Challenge** :: 1 (200 XP)
> ___
> ***Nimble Escape.*** Disengage or Hide as a bonus action.
>
> ### Actions
> ***Scimitar.*** *Melee Weapon Attack:* +4 to hit, reach 5 ft. *Hit:* `dice:1d6+2` slashing damage.
```

| Options | Effect |
| --- | --- |
| (none) | stat block without a frame |
| `frame` | with parchment background and frame |
| `wide` | across both columns, two columns inside the block (float) |

How it is translated:

- The first heading is the name; a line entirely in *italics* below it is the type. The toolchain ignores `___`, as rpgtex draws the lines itself.
- Known labels (English/German): Armor Class/Rüstungsklasse, Hit Points/Trefferpunkte, Speed/Bewegungsrate, Saving Throws/Rettungswürfe, Skills/Fertigkeiten, Damage Vulnerabilities/Schadensanfälligkeiten, Damage Resistances/Schadensresistenzen, Damage Immunities/Schadensimmunitäten, Condition Immunities/Zustandsimmunitäten, Senses/Sinne, Languages/Sprachen, Challenge/Herausforderung, Proficiency Bonus/Übungsbonus. Any other label before the first trait stops the build.
- The labels are printed in the language of the book note (`lang`), no matter how you write them. The values stay as they are.
- Ability table: only the score counts, rpgtex calculates the modifier itself. The same goes for *Challenge*: `10 (5,900 XP)` becomes challenge rating 10, and rpgtex adds the XP.
- `Name :: spells` after a trait (e.g. *Spellcasting*) becomes a spell list in the stat block.
- With `wide: here`, a stat block does not break across columns but moves to the next column as a whole. If one is longer than a column, set it with `wide`.

Sections in the stat block: `### Actions`, `### Reactions`, `### Legendary Actions`, `### Lair Actions` (German: `Aktionen`, `Reaktionen`, `Legendäre Aktionen`, `Hortaktionen`). Under *Legendary Actions*, `***Name.***` entries become legendary actions.

### Stat block 2024

With the option `2024`, the toolchain sets the stat block in the layout of the 2024 rules: initiative next to the AC, no red lines between the values, ability table with modifier and saving throw, gear, and CR with XP and proficiency bonus. rpgtex only knows 2014; the layout comes from `_toolchain/tex/dnd-extras.sty`. `frame`, `wide` and color work as above.

This example uses the German labels; the English ones are listed below:

```markdown
> [!monster|2024 frame]
> ## Aschenwichtel
> *Kleines Elementar, chaotisch böse*
> ___
> **RK** :: 13
> **Initiative** :: +3
> **TP** :: `dice:5d6`
> **Bewegungsrate** :: 9 m, Fliegen 9 m
> ___
> | STR | GES | KON | INT | WEI | CHA |
> |:---:|:---:|:---:|:---:|:---:|:---:|
> | 6 | 16 +5 | 12 | 8 | 10 | 11 |
> ___
> **Fertigkeiten** :: Heimlichkeit +5
> **Anfälligkeiten** :: Kälte
> **Immunitäten** :: Feuer; Vergiftet
> **Ausrüstung** :: Kurzschwert
> **Sinne** :: Dunkelsicht 18 m, passive Wahrnehmung 10
> **Sprachen** :: Ignal
> **HG** :: 1/2
> ___
> ### Aktionen
> ***Glutkralle.*** *Nahkampfangriffswurf:* +5, Reichweite 1,5 m. *Treffer:* `dice:1d6+3` Hiebschaden.
>
> ### Bonusaktionen
> ***Aschewolke.*** Der Wichtel wird bis zum Beginn seines nächsten Zugs unsichtbar.
```

How it is translated:

- **Ability table:** A cell is `score` or `score save` (`16 +5`). The toolchain calculates the modifier. Without a saving throw in the cell, the modifier applies, unless the line `Saving Throws :: Dex +5` (or `Rettungswürfe :: Ges +5, Wei +2`) names one. `16 (+3)` from 2014 blocks works too.
- **Initiative:** A plain number such as `+3` becomes "+3 (13)". Everything else stays as you write it.
- **CR:** A plain number such as `1/2` becomes "1/2 (XP 100; PB +2)". Everything else stays.
- **Labels** (English/German, including abbreviations): Armor Class/AC/Rüstungsklasse/RK, Initiative, Hit Points/HP/Trefferpunkte/TP, Speed/Bewegungsrate, Saving Throws/Rettungswürfe, Skills/Fertigkeiten, Vulnerabilities/Anfälligkeiten, Resistances/Resistenzen, Immunities/Immunitäten, Gear/Ausrüstung, Senses/Sinne, Languages/Sprachen, Challenge/CR/HG. The 2014 names (Damage Resistances …) work too; the toolchain appends Condition Immunities to the immunities with ";".
- The labels are printed in the language of the book note: RK, TP, HG, EP, ÜB, RW with `lang: de`, otherwise AC, HP, CR, XP, PB, SAVE.
- Sections as in 2014; typical for 2024 are `### Traits` (Merkmale) and `### Bonus Actions` (Bonusaktionen).

## Spells, items, feats

```markdown
> [!spell]
> #### Veil of Ash
> *2nd-level conjuration*
> ___
> - **Casting Time:** 1 action
> - **Range:** 60 feet
> - **Components:** V, S, M (a pinch of ash)
> - **Duration:** Concentration, up to 1 minute
>
> Description …

> [!item]
> #### Amulet of Embers
> *Wondrous item, rare (requires attunement)*
>
> Description …

> [!feat]
> #### Child of Ash
> *Prerequisite: resistance to fire*
>
> Description …
```

In the spell, the list must come directly after the name and type line. The toolchain recognizes the four entries by their bold label (English, or German: Zeitaufwand, Reichweite, Komponenten, Wirkungsdauer), otherwise by their order. rpgtex prints the labels in the language of the book.

`[!spelllist] Title` sets the content in two columns, like Homebrewery's *Spell List*. The list does not break across columns, so keep it short.

## Character sheet

`[!charakterbogen]` sets a pregenerated character on two pages of its own, laid out like the sheet in the 2014 Player's Handbook: page 1 with abilities, skills, combat values and features, page 2 with appearance, backstory and spells. The artwork is our own recreation. The pages have the parchment background of the book pages, no footer, and a brass frame. Entered values are set in a handwriting font (Augie), rules text such as features and spells in the book font. For a sheet to copy without a background, build the print edition (`just print`).

The keys and section names are German only:

```markdown
> [!charakterbogen]
> ## Harbek Glutesse
> - Klasse: Kämpfer 1
> - Hintergrund: Soldat
> - Volk: Hügelzwerg
> - Gesinnung: rechtschaffen gut
> - Attribute: ST 15, GE 10, KO 16, IN 8, WE 13, CH 13
> - Rettungswürfe: Stärke, Konstitution
> - Fertigkeiten: Athletik, Einschüchtern, Wahrnehmung
> - Expertise: Wahrnehmung
> - Rüstungsklasse: 19
> - Trefferpunkte: 14
> - Trefferwürfel: 1W10
> - Bewegungsrate: 7,5 m
> - Angriff: Kriegshammer | +4 | 1W8 + 2 Wucht
> - Münzen: GM 10, SM 5
> - Alter: 142 Jahre
> - Zauberattribut: Weisheit
> - Zauberplätze: 1. Grad 2
>
> ### Merkmale und Fähigkeiten
> ***Durchatmen.*** Bonusaktion, 1W10 + 1 TP zurück.
>
> ### Zauber
> ***Segnen.*** …
```

The keys in this example, in order: class, background, race, alignment, abilities, saving throws, skills, expertise, armor class, hit points, hit dice, speed, attack, coins, age, spellcasting ability, spell slots.

The filter calculates the rest itself: modifiers, proficiency bonus from the level, saving throws, all 18 skills with proficiency and expertise, initiative, passive perception, spell save DC and spell attack bonus. You write attack bonuses yourself because they depend on the weapon. `Initiative:` overrides the calculated value.

Other entries of the list: `Spieler` (player), `Erfahrung` (experience), `Inspiration`, `Größe` (height), `Gewicht` (weight), `Augen` (eyes), `Haut` (skin), `Haare` (hair), `Zauberklasse` (spellcasting class). Coins: KM, SM, EM, GM, PM (copper, silver, electrum, gold, platinum).

Sections under `###`:

| Page | Section | Meaning |
| --- | --- | --- |
| 1 | `Übungen und Sprachen` | proficiencies and languages |
| 1 | `Ausrüstung` | equipment |
| 1 | `Persönlichkeitsmerkmale` | personality traits |
| 1 | `Ideale` | ideals |
| 1 | `Bindungen` | bonds |
| 1 | `Makel` | flaws |
| 1 | `Merkmale und Fähigkeiten` | features and traits |
| 2 | `Aussehen` | appearance |
| 2 | `Verbündete und Organisationen` | allies and organizations |
| 2 | `Hintergrundgeschichte` | backstory |
| 2 | `Weitere Merkmale` | additional features |
| 2 | `Schätze` | treasure |
| 2 | `Zauber` | spells |

An image or a `[!placeholder]` under `Aussehen` becomes the portrait. For the nested placeholder, write only the title line; a description line would otherwise end up below the frame.

Limits: only German keys and labels. The boxes grow with the text, and too much text pushes the column off the page. Keep features short and check the result in the PDF.

### Blank sheet

`> [!charakterbogen|leer]` sets the same two pages without entries, to copy and fill in. The filter then calculates nothing: abilities, saving throws, skills, proficiency bonus and initiative stay empty, and page 2 has an empty spell box. Name and entries are optional.

```markdown
> [!charakterbogen|leer]
```

## Grids

`[!raster]` sets an empty page with a grid, for example to copy for battle maps or regional maps. Like the character sheet, the page has no footer. Without a fixed number, the grid fills the page with whole cells. The title is at the top left, the lines of the callout in small type at the top right.

```markdown
> [!raster] Battle grid
> 1 square = 5 feet (1.5 m)

> [!raster|14x18] Fine battle grid

> [!raster|hex 1,5cm] Hex map
> Scale: 1 hex = ______
```

| Option | Effect |
| --- | --- |
| `hex` | flat-topped hex grid instead of squares |
| `1in`, `2,5cm`, `15mm` | cell size: the edge of the square, or for a hex the distance between two opposite sides (default 1 inch, right for miniatures) |
| `14x18` | number of cells, width by height. The cells become as large as the page allows. Combined with a cell size (`14x18 1cm`), that size applies; cells that are too large are scaled down |

## Legal notice

`[!rechtliches]` (also `legal`) sets the standard text: the attribution for the SRD and the notice about the Fan Content Policy. It uses `title:` from the book note as the title of the work.

```markdown
> [!rechtliches]

> [!rechtliches|5.2.1]
> Cover image: Mira Kessel, CC BY 4.0
```

| Option | Effect |
| --- | --- |
| `5.1` | attribution for SRD 5.1 (default) |
| `5.2.1` | attribution for SRD 5.2.1 |
| `5.1 5.2.1` | both, for books with material from both versions |
| `nur-srd` | "SRD only": without the paragraph on fan content, can be combined: `[!rechtliches\|5.2.1 nur-srd]` |

If your book only uses your own and SRD material, use `nur-srd`: according to page 1 of the SRD, a work may not contain any other attribution to Wizards besides the SRD attribution.

Your own lines in the callout appear below the standard text. The text is always German, even with `lang: en`.

## Variables, icons, index

```markdown
---
place: Ashford                ← in the book note
---
Ash has been falling in $[place] for three winters.     ← "Ashford", also in embedded notes
:fas_dice_d20:                                          ← Font Awesome icon (fas, far, fab)
a broken [ember seal]{.idx}                             ← entry in the index at the end of the book
```

Icon names as on [fontawesome.com](https://fontawesome.com/v5/search), with `_` instead of `-`. An index is only created if at least one `{.idx}` occurs. Obsidian shows `$[place]` and `[ember seal]{.idx}` as raw text; that is the price of variables without a plugin.

## Limits

- **In the default mode, `wide` is a float.** Wide blocks, tables and images appear at the top of the next page (or on a page of their own if they are very large), not exactly at their place in the text. An attempt with `strip` (in place in native two-column mode) covered text whenever there were images or stat blocks above.
- **The start of a chapter empties the float queue.** If a wide block comes shortly before the end of a chapter, it lands alone on a page before the next chapter.

### Wide blocks in place: `wide: here`

With `wide: here` in the book note, wide blocks land exactly where they are in the text, as in Homebrewery. For this, the toolchain typesets the text differently: a one-column page with columns made by `multicols`. Before a wide block it balances the columns, sets the block across the full width and starts new columns below it. The example vault builds the adventure in both modes (`books/turm-der-asche.md` and `books/turm-der-asche-here.md`).

What changes:

- **No `float` for the sidebar.** `[!sidebar|float]` stays in place instead of moving to the bottom of the column (`multicols` has no column floats).
- **Comment boxes, read-aloud text and sidebars do not break.** tcolorbox misjudges the space in `multicols` and would otherwise change columns before the box. A very long box therefore sticks out at the bottom of the column; split it up in that case. Stat blocks still break.
- **Balanced columns at the end of a chapter and before wide blocks.** If there is a large block on the right that does not break (table, image), space stays empty on the left.
- **A wide block that no longer fits on the page** moves to the next one; the rest of the page stays empty (pages are not stretched to full height).
- `\column` changes the column, `\page` closes the columns and starts a new page.

Recommendation: the default mode for long books with many boxes, `wide: here` if a map or a stat block has to be exactly at its place in the text. Read through the PDF once afterwards.

## Deliberately not supported

These Homebrewery features only exist because Homebrewery renders in the browser with HTML and CSS. They have no sensible counterpart in LaTeX:

- Watercolor stains and other decorative graphics (`{{watercolor…}}`)
- Absolute positioning (`{position:absolute,top:20px}`)
- Controlling page numbers and footers page by page (rpgtex sets both automatically from the chapter)
- Rune fonts
- Homebrewery `{{…}}` blocks directly: Obsidian would only show them as raw text; use the callout syntax.
