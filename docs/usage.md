# Usage

This is how your vault becomes a book. All examples come from the example vault [`examples/vault`](../examples/vault).

## Basic idea

- You write **normal Obsidian notes**: one chapter, one monster, one spell, one NPC per note.
- A **book note** defines what goes into the PDF and in which order. It consists of frontmatter and embeds.
- The toolchain resolves the embeds, translates callouts and Homebrewery syntax into [rpgtex](https://github.com/rpgtex/DND-5e-LaTeX-Template) commands and typesets everything with LaTeX.

```text
my-vault/
├─ .obsidian/                    ← marks the vault root (may be empty)
├─ books/tower-of-ash.md       ← book note
├─ adventures/tower-of-ash/    ← chapters
├─ bestiary/  spells/  items/  npcs/  locations/
└─ assets/                       ← images and maps
```

You can name the folders as you like. As in Obsidian, files are found **by file name**, no matter which folder they are in. So every name in the vault must be unique, otherwise the build stops with a list of the duplicate files. Folders and files whose name starts with `.` or `_` are ignored. If you write without Obsidian, see [Without Obsidian](without-obsidian.md) for the workflow.

## The book note

```markdown
---
title: The Tower of Ash
author: Christoph
lang: en
bg: full
---

# Part I: The Village {.part}

![[01 Introduction]]

![[02 Ashford]]
```

### Frontmatter options

| Key | Values | Effect | Status |
| --- | --- | --- | --- |
| `title` | text | Title on the title page | ✓ |
| `author` | text or list | Author(s) on the title page | ✓ |
| `lang` | `de`, `en` (also `fr`, `es`, `it`, `pt`, `ru`) | Language of the whole template, see [Language](#language) | ✓ |
| `bg` | `full`, `print`, `none` | Parchment background and footer graphic; `print` is the printer-friendly variant | ✓ |
| `print` | `true` | Print edition: `bg: print` plus bleed, see [Print edition](#print-edition) | ✓ |
| `bleed` | length, e.g. `3mm`, `0.125in` | Bleed of the print edition (default `3mm`) | ✓ |
| `papersize` | `a4`, `letter` | Paper size (default `a4`), as in Pandoc | ✓ |
| `toc` | `true` | Table of contents in rpgtex style, after the title page | ✓ |
| `dropcap` | `true`, `false` | Drop cap and small caps at the start of the first paragraph of every chapter | ✓ |
| `chapter-right` | `true` | Table of contents, chapters, appendices and character sheets always start on an odd (right-hand) page, with a blank page before them if needed. After the title page there is always one | ✓ |
| `placeholder-list` | `true` | List of missing images at the end of the book, see [Layout features](layout-features.md#placeholders-for-missing-images) | ✓ |
| `theme-color` | rpgtex color name, e.g. `PhbLightGreen` | Base color of all boxes and tables | ✓ |
| `wide` | `here` | Wide blocks in place instead of at the top of the next page, see [Layout features](layout-features.md#wide-blocks-in-place-wide-here) | ✓ |
| `cover`, `subtitle` | image file, text | Title page: full-bleed cover image, title and subtitle at the top, author at the bottom. Like an embed, the image is found by file name. Without `cover` you get a plain title page. | ✓ |
| `copyright` | text, e.g. `© 2026 Name` | Small copyright notice: with `chapter-right` centered at the bottom of the blank page after the title page, otherwise at the foot of the last page | ✓ |
| `cover-logo` | image file | Wordmark or logo above the title on the title page, half as wide as the page. The title moves down a little to make room. Needs `cover`. Works best with a light PNG with a transparent background | ✓ |
| `logo` | image file | Wordmark or logo on the blank page after the title page, centered, at the upper golden section, half as wide as the page. Needs `chapter-right: true`. Works best with a PNG with a transparent background | ✓ |
| `logo-text` | text or list, e.g. `[New series, Module 1]` | Text centered below the `logo`, each list item on its own line. Logo and text then sit at the golden section together. Also works without `logo`, but needs `chapter-right: true` | ✓ |
| any other key | text | Variables for `$[name]` in the text, also in embedded notes | ✓ |

Frontmatter in embedded notes (chapters, monsters …) is ignored. You can keep tags and your own Obsidian fields there.

## Templates

The [starter kit](installation.md#starter-kit-for-a-new-vault) has one template each for book, chapter, monster (2014 and 2024), spell, item, feat and NPC in the folder `_templates/`. To insert one in Obsidian:

1. Create a new note and name it after the monster or spell.
2. Open the command palette and choose *Templates: Insert template*. `{{title}}` is replaced by the name of the note.

This uses the built-in plugin [Templates](https://obsidian.md/help/plugins/templates) (*Settings → Core plugins*). For an existing vault, copy the folder [`_templates`](../examples/start/_templates) and enter it there as the template folder. The toolchain skips folders that start with `_`, so the templates never end up in the book.

## Building

```sh
just pdf books/tower-of-ash.md          # one book
just pdf 'books/*.md'                     # all books
DND_OUT=pdf just pdf books/*.md           # different output folder
```

The output folder (default `_build/`) then contains `<book>.pdf` and `<book>.tex`. The `.tex` file helps when something does not look as expected: it shows you which rpgtex commands were generated.

Paths may contain spaces; put the path in quotes then. In the name of the PDF the spaces become hyphens (`My Book.md` → `My-Book.pdf`). `title` and `author` are also stored in the document properties of the PDF.

### Building a single note

```sh
just note books/tower-of-ash.md "adventures/tower-of-ash/03 The Tower.md"
dnd-build --book books/tower-of-ash.md bestiary/Goblin Hexer.md               # without just
dnd-build --watch --book books/tower-of-ash.md bestiary/Goblin Hexer.md       # live preview
```

Builds only this note (`note`) as a PDF, with the language, colors and variables of the book note (`--book`), but without title page and table of contents. This is handy for a quick look at a monster or a chapter. Chapters always count from 1 here, and links to notes that are not in this PDF appear without a page number.

### Language

`lang:` in the book note switches everything that the toolchain and rpgtex write into the PDF themselves. Without `lang`, English applies.

| | `lang: de` | `lang: en` |
| --- | --- | --- |
| Headings | Kapitel 1, Teil 1, Inhaltsverzeichnis, Index | Chapter 1, Part 1, Contents, Index |
| Stat block 2014 | Rüstungsklasse, Trefferpunkte, Herausforderungsgrad, EP, Übungsbonus | Armor Class, Hit Points, Challenge, XP, Proficiency Bonus |
| Stat block 2024 | RK, TP, HG, EP, ÜB, RW | AC, HP, CR, XP, PB, SAVE |
| Spells | Zeitaufwand, Reichweite, Komponenten, Wirkungsdauer | Casting Time, Range, Components, Duration |
| Cross-references | "(S. 12)" | "(p. 12)" |
| Missing embeds | [Fehlt: …] | [Missing: …] |
| Sorting of the index | German (ä like a, ß like ss) | English |
| Hyphenation (babel patterns), quotation marks | German ("Kon-sti-tu-ti-ons-ret-tungs-wurf") | English |

If the hyphenation patterns of a language are missing (local TeX installation without `hyphen-german`), LaTeX typesets without hyphenation. `dnd-build` then prints a warning; with `DND_STRICT=1` it stops. The Docker image includes German and English.

You may write the labels in your notes in either language (e.g. `**Armor Class** ::` or `**Rüstungsklasse** ::`); they are always printed in the language of the book. Your own text is not translated.

To build the same book in the other language without changing the note:

```sh
DND_LANG=de DND_OUT=_build/de just pdf books/tower-of-ash.md
```

In the GitHub Action, use `lang: de` under `with:`. The other languages rpgtex knows (`fr`, `es`, `it`, `pt`, `ru`) only translate the rpgtex terms; the toolchain's own texts stay English there.

### Print edition

```sh
just print books/tower-of-ash.md           # → _build/tower-of-ash-print.pdf
dnd-build --print books/tower-of-ash.md    # without just
```

The print edition is for the print shop (copy shop, online printing, print on demand). It differs from the screen PDF in these ways:

- **No parchment background** (`bg=print`). This saves toner and looks cleaner on white paper. The footer graphic stays.
- **Bleed**: the paper is 3 mm larger on all sides, with the page in the middle. Everything that reaches the page edge (cover image, footer graphic, with `bg: full` also the background) runs into the bleed, so that no white slivers remain after cutting.
- The PDF contains a **TrimBox** (final size) and a **BleedBox** (with bleed). They tell the print shop where to cut. There are no crop marks; most print shops do not want them.

The final size is A4 (210 × 297 mm), or US Letter (216 × 279 mm) with `papersize: letter`. Many print shops ask for 3 mm of bleed, print-on-demand services for roleplaying games often for 0.125 inches; set this in the book note with `bleed: 0.125in`. If you only ever want the print edition, write `print: true` in the frontmatter. `DND_PRINT=1` works like `--print`; in the GitHub Action it is `print: true`.

### Player edition

```sh
just player books/tower-of-ash.md           # → _build/tower-of-ash-player.pdf
dnd-build --player books/tower-of-ash.md    # without just
```

The same book, but without everything that only the game master should know. You mark such content like this:

| Syntax | Missing from the player edition |
| --- | --- |
| `> [!gm] Trapdoor` | this box. In the normal edition it is a comment box in its own color |
| `> [!table\|gm]`, `> [!placeholder\|map gm]` | this block; `gm` works as an option on every callout |
| `## The secret {.gm}` | the whole section including subsections and embeds, up to the next heading of the same level, but at most to the end of this note |
| `![[map-gm.png\|gm]]`, `\|wide gm` | this image or this embedded note. For the players, embed the map without secret doors next to it |

**Left out even without a mark** are all `[!monster]` blocks, embedded monster notes (including image and text) and the automatic appendix. Links to anything left out become normal text. Numbered areas keep counting, so the numbers match the game master's map. Mark a title such as `# Bestiary` with `{.gm}`, otherwise an empty heading remains.

Everything else is included, even chapter text that gives away solutions. That is why `dnd-build` lists the headings and images of the player edition after every build. **Read the list and the PDF before you hand it out.** Even a link text or a heading can give something away. `just check` with `DND_PLAYER=1` shows the list without a PDF.

### Several editions at once

```sh
just all books/tower-of-ash.md
dnd-build --editions "screen player" books/tower-of-ash.md
```

The possible editions are:

| Name | File |
| --- | --- |
| `screen` | `<book>.pdf` |
| `print` | `<book>-print.pdf` |
| `player` | `<book>-player.pdf` |

`just all` builds all three. In the GitHub Action it is `editions: screen print player`.

### Live preview

```sh
just watch books/tower-of-ash.md          # local
just docker-watch books/tower-of-ash.md   # in the container
dnd-build --watch books/tower-of-ash.md   # without just
```

Builds the book once and then again every time you save a note or an image in the vault (`.md`, `.png`, `.jpg`, `.pdf`). Stop with Ctrl+C. A failed build does not end the preview: the message appears in the terminal, and the next save builds again.

The most convenient setup: Obsidian on the left, the PDF on the right in a viewer that reloads changes by itself (e.g. Skim on macOS with auto-reload, SumatraPDF on Windows, Okular or Evince on Linux). A rebuild of the example book takes a few seconds.

The preview polls the whole vault once per second instead of waiting for file system events. This needs no extra tool and also works in the container when the vault is mounted from macOS or Windows. Folders that start with `.` or `_` and the output folder are ignored. If you delete a file, only the next change triggers a rebuild.

## Embeds and links

| Obsidian | Result in the PDF |
| --- | --- |
| `![[Chapter 2]]` | The whole note is inserted; embeds inside it are resolved too |
| `![[Rumors#Rumors in the Tavern]]` | Only this section, up to the next heading of the same level |
| `![[03 The Tower#^dragon-free]]` | Only the paragraph that ends with `^dragon-free` |
| `Text ![[Ember Amulet]] text` | Embed in the middle of a paragraph: the paragraph is split at this point |
| `[[Goblin Hexer]]` | Reference with page number, "Goblin Hexer (p. 14)", if the note is in the book, otherwise only the text |
| `[[02 Ashford#Raven Cross\|Raven Cross]]` | Reference to the section, with your own link text |

If the same note is embedded several times, it appears several times; references point to the first occurrence. An embed that embeds itself, even indirectly, stops the build. If a note is missing, the PDF shows **[Missing: Name]** and the build log a warning.

### Automatic appendix

You do not have to embed linked monsters and items one by one. In the appendix, put a box where they should appear:

```markdown
# Bestiary

> [!appendix|monster]

# Magic items

> [!appendix|item]
```

If you write `[[Goblin Hexer]]` anywhere in the book, the stat block lands in the bestiary and the link gets the page number. Everything is sorted alphabetically by file name. You write the headings yourself; text inside the box is not printed.

- **Only links count.** A name in bold without `[[…]]` pulls nothing in.
- **No duplicates.** What you have already embedded with `![[…]]` does not appear again. If you want it in the appendix as well, embed it there by hand.
- **Indirect links count too.** If a monster in the appendix links to another monster, that one is added as well.
- **What counts as a monster:** a note with `> [!monster]` (or `> [!item]`) before the first heading. It is embedded as a whole, including image and text. A chapter with a stat block somewhere in the middle does not count.

Without an appendix box, nothing changes.

## Importing SRD monsters and spells

`scripts/srd-import.py` downloads the [German SRD 5.2.1](https://www.dndbeyond.com/srd) (PDF) and turns it into notes: 330 monsters, 339 spells and four stat blocks that belong to spells. All you need is [uv](https://docs.astral.sh/uv/). Run it in your own vault, not in this repo:

```sh
cd my-vault
uv run https://raw.githubusercontent.com/abits/dnd-homebrewer/main/scripts/srd-import.py
```

```text
my-vault/
├─ bestiary/srd/Goblinkrieger.md    ← [!monster|2024 frame]
├─ spells/srd/Feuerball.md          ← [!spell]
└─ SRD-Lizenz.md                    ← required attribution
```

After that you embed them like your own notes: `![[Goblinkrieger]]`.

- **Attribution:** The SRD is under CC BY 4.0. If you share a PDF or the vault with SRD text, the attribution must be included. The easiest way is to put `![[SRD-Lizenz]]` at the end of the book note.
- **Your own notes are safe:** If a name is already taken in the vault, the script skips that note and reports it. `--force` only overwrites notes that were imported earlier, including any changes you made to them.
- **Names:** A colon becomes a dash in the file name (`Wort der Macht - Tod`). `Rieseninsekt` is the spell, `Rieseninsekt (Monster)` its stat block.
- `--pdf file.pdf` uses a PDF you have already downloaded. Other versions and languages of the SRD do not work.

## What does not go into the PDF

- `%% notes for the game master %%`, also across several lines
- `#tags` in the text
- Block IDs such as `^dragon-free` (the link target is kept)
- Frontmatter of embedded notes

## Troubleshooting

### Checking without building

```sh
just check books/tower-of-ash.md
dnd-build --check books/tower-of-ash.md
```

Reads the book with all its embeds but builds no PDF, and lists all problems at once instead of stopping at the first one. The [table below](#messages) explains the messages:

```text
==> books/tower-of-ash.md
adventures/03 The Tower.md:5: [obsidian] Image not found: map-cellar.png
adventures/02 Ashford.md:12: [obsidian] Link target not found: [[Goblin Hexr]]
adventures/02 Ashford.md:20: [obsidian] Section not found: [[03 The Tower#Archive]]
adventures/01 Introduction.md:9: [dnd-blocks] Variable not in the frontmatter of the book note: $[place]
bestiary/Goblin Hexer.md:7: [dnd-blocks] Unknown block [!monstr], did you mean [!monster]?
5 problem(s) found.
```

It checks embeds, images, links (note and section or `^block`, also to notes that are not in the book), variables, stat block labels and typos in block names. It does not check links within the same note (`[[#Section]]`). Placeholders do not count as errors. The exit code is 1 if anything was found, so `--check` is suitable for CI or a Git hook. It takes seconds because LaTeX does not run. With `--watch --check` it checks on every save.

Each message starts with the file and line if the spot can be found in the text. If the same error occurs several times, each message names the next spot. For some errors in the structure of a block (such as a monster without a name), the location is missing.

### Pre-release check

```sh
just release books/tower-of-ash.md
dnd-build --release books/tower-of-ash.md
```

Checks everything `--check` does and also reports:

- open placeholders
- a missing `title` or `author` in the book note
- text from the SRD 5.2.1 without attribution, i.e. without `> [!legal|5.2.1]` and without `![[SRD-Lizenz]]`. Only notes from the [SRD import](#importing-srd-monsters-and-spells) are recognized, not text you typed yourself.

In the GitHub Action it is `release: true`.

### Messages

| Message | Cause |
| --- | --- |
| `[obsidian] Embed not found: …` | The note or section name is misspelled |
| `[obsidian] Image not found: …` | The file name is misspelled or the image is missing from the vault |
| `[obsidian] Link target not found: [[…]]` | The note does not exist in the vault. The PDF only shows the link text |
| `[obsidian] Section not found: [[…]]` | The note exists, but the heading or `^block` ID in it does not |
| `[obsidian] Appendix box needs monster or item …` | Something else or nothing follows `[!appendix\|` |
| `[obsidian] Name not unique: …` | Two files in the vault have the same name |
| `[obsidian] Circular embed: …` | Notes embed each other |
| `[dnd-blocks] Monster '…': unknown label '…'` | A typo in a stat block label before the actions (the labels are listed under [Layout features](layout-features.md#monsters)) |
| `[dnd-blocks] Unknown block [!…], did you mean [!…]?` | A typo in the block name; the block would otherwise become a comment box. Only names very similar to a toolchain block are reported; your own callouts such as `[!weather]` stay comment boxes without a message |
| `[dnd-blocks] Variable not in the frontmatter …` | `$[name]` without a matching key in the book note |
| `File not found: …` | The path in the command is wrong; put names with spaces in quotes |
| `! LaTeX Error …` | Look at the given line in the `.tex` file; often raw LaTeX in a note |

With `DND_STRICT=1` (e.g. `DND_STRICT=1 just pdf books/adventure.md`), the build stops at every `[obsidian]` and `[dnd-blocks]` warning instead of building a PDF with gaps. The CI uses this.

How to write each layout element is described in [Layout features](layout-features.md).

## Publishing an adventure

With the workflow [`publish.yml`](../examples/start/.github/workflows/publish.yml) from the starter kit, a tag in the vault repo is enough:

```sh
git tag v1.0 && git push origin v1.0
```

GitHub checks the book, builds the screen, print and player edition with "Version 1.0" on the title page, and creates a **draft** release with the PDFs. If the check finds something, no draft is created. You read the PDFs and click *Publish release* under *Releases*. In a private repo, only people with access to the repo can see the release.

If the game master's edition should not become public, remove `screen print` from the last `editions` line in the workflow. In a public repo, however, the notes themselves are readable anyway.

Otherwise you set the version with `DND_VERSION=v1.0`, or in the action with `version: v1.0`. In the text it is available as `$[version]`; it then overrides a `version:` in the frontmatter.

## Older German names

Earlier versions used German names for some blocks, options and commands. They still work, so an existing vault needs no changes:

| Now | Before |
| --- | --- |
| `[!gm]`, option `gm`, `{.gm}` | `[!sl]`, `sl`, `{.sl}` |
| `[!appendix\|monster]` | `[!anhang\|monster]` |
| `[!legal\|srd-only]` | `[!rechtliches\|nur-srd]` |
| `[!character\|blank]` | `[!charakterbogen\|leer]` |
| `[!grid]`, `[!rule]` | `[!raster]`, `[!regel]` |
| `--player`, `DND_PLAYER=1` | `--spieler`, `DND_SPIELER=1` (the file is still called `<book>-spieler.pdf` then) |
| `--editions "screen print player"`, `DND_EDITIONS` | `--fassungen "bildschirm druck spieler"`, `DND_FASSUNGEN` |
| `--book` | `--buch` |
| `editions:` in the action | `fassungen:` |
| Colors `PalMeadow`, `PalParchment` … | `PalWiese`, `PalPergament` … |

Two things follow `lang` now that used to be German in every book: the legal notice and the character sheet. A German book needs `lang: de` in the book note to keep them in German.

## Tests with Obsidian

For work on the toolchain itself: `just test-obsidian` opens copies of `examples/start` and `examples/vault` in the real Obsidian app, without a screen and with its own profile. The CI runs this on every pull request. It checks that:

- Obsidian resolves all links and embeds.
- Every note renders correctly in reading view: callouts with the colors from the snippet, images, embeds, no Markdown leftovers.
- Every template can be inserted with *Insert template*, and `{{title}}` is replaced.

The CI then builds a PDF from the inserted templates. The screenshots are in `_build/obsidian/screenshots/` locally and in the artifact `obsidian-screenshots` in the CI. To run it locally you need Linux (x86_64), Node and `xvfb`. The Obsidian version is pinned in `tests/obsidian.sh`, including its checksum.
