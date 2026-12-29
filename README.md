# dnd-homebrewer

Write D&D 5e homebrew in [Obsidian](https://obsidian.md) and typeset it with [Pandoc](https://pandoc.org) and the [rpgtex template](https://github.com/rpgtex/DND-5e-LaTeX-Template) as a PDF in the style of the official books. Locally, with Docker or as a GitHub Action.

```markdown
> [!monster|frame]
> ## Goblin Hexer
> *Small humanoid (goblinoid), neutral evil*
> ___
> **Armor Class** :: 13 (leather armor)
```

The syntax follows [Homebrewery](https://homebrewery.naturalcrit.com), but uses Obsidian callouts: everything already looks tidy in the editor, without a plugin and without a web server.

It typesets books in English and German.

## Quick start

```sh
git clone --recurse-submodules https://github.com/abits/dnd-homebrewer
cd dnd-homebrewer
just docker-build
just docker examples/vault/books/tower-of-ash.md   # → _build/tower-of-ash.pdf
```

As a GitHub Action in your vault repo:

```yaml
- uses: actions/checkout@v7
- uses: abits/dnd-homebrewer@v1        # always the latest 1.x
  with:
    books: books/*.md
    lang: en                           # optional, overrides lang in the frontmatter
- uses: actions/upload-artifact@v7
  with:
    name: pdf
    path: _build/*.pdf
```

`@v1` follows every new 1.x release automatically. If you want a fixed version, write `@v1.13.0`. This works from v1.4.0 on; older tags such as `@v1.3.0` always start the latest 1.x image. The other inputs (`check`, `print`, `editions`, `release`, `version`, `output`) are described under [Installation](docs/installation.md#github-action).

For a new vault of your own there is a [starter kit](docs/installation.md#starter-kit-for-a-new-vault) with templates, shortcuts and a workflow.

**Obsidian version:** Tested with Obsidian 1.15.1. The colored boxes in the editor (snippet `dnd-callouts.css`) need Obsidian 1.13 or newer. If you copied the snippet earlier, copy it into your vault again, see [Installation](docs/installation.md#setting-up-an-existing-vault). The PDFs do not depend on the Obsidian version.

## Documentation

- [Installation](docs/installation.md): Obsidian, GitHub Action, Docker, local
- [Usage](docs/usage.md): vault, book note, embeds, links, building, troubleshooting
- [Without Obsidian](docs/without-obsidian.md): workflow with Neovim or another editor
- [Layout features](docs/layout-features.md): all boxes, stat blocks, tables and maps with their status
- [Color palette and fonts](docs/color-palette.md): colors and fonts from the 5e source books
- [Licenses](docs/licenses.md): what is in the image and the repo, and under which license
- [Example vault](examples/vault): a complete adventure that uses every feature

## Version

Current: **v1.13.0** (image `ghcr.io/abits/dnd-homebrewer:v1.13.0`, action `abits/dnd-homebrewer@v1`).

New in v1.13.0:

- The index is sorted by xindy in the language of the book (ä like a in German) and has a letter above each group, see [Layout features](docs/layout-features.md#variables-icons-index). For local builds without Docker, install `xindy`

v1.12.0:

- **A4 is the default paper size now.** Page breaks shift, so look through your book once. For US Letter as before, write `papersize: letter` in the book note, see [Usage](docs/usage.md#frontmatter-options)
- The character sheet fills the page on either paper size
- `![[map.png|landscape]]` sets an image or map rotated on a page of its own, see [Layout features](docs/layout-features.md#images-and-maps)
- A link to a whole note shows the page of its chapter heading, no longer the page before it

v1.11.0:

- Everything is in English now: messages, inputs of the action, starter kit, templates and example adventure
- English names for blocks, options and commands: `[!gm]`, `[!appendix|monster]`, `[!legal|srd-only]`, `--player`, `--editions "screen print player"`, `--book`, `just player`, `just all`, `just note`, `PalMeadow` … The German names still work, see [Usage](docs/usage.md#older-german-names)
- The character sheet has English keys and labels
- **Legal notice and character sheet follow `lang`.** A German book without `lang: de` in the book note gets them in English now
- `dnd-callouts.css` has colors for the new block names. If you use them in an existing vault, copy the file again

v1.10.0:

- `cover-logo: image.png` places a wordmark above the title on the title page, see [Usage](docs/usage.md#frontmatter-options)
- `logo-text` also works without `logo`

v1.9.0:

- Logo: with `chapter-right: true`, `logo: image.png` places a wordmark or logo on the blank page after the title page, and `logo-text: [Line 1, Line 2]` sets the text below it, see [Usage](docs/usage.md#frontmatter-options)
- The `copyright` notice on this blank page is now centered
- Grids with a fixed number of cells: `> [!raster|14x18]`, also with `hex` or a cell size, see [Layout features](docs/layout-features.md#grids)

v1.8.0:

- Player edition: `dnd-build --spieler` or `just spieler` builds `<book>-spieler.pdf` without monsters, `> [!sl]` boxes, sections marked `{.sl}` and everything with the option `sl`, see [Usage](docs/usage.md#player-edition)
- Several editions in one run: `fassungen: bildschirm druck spieler` in the action or `just alle`, see [Usage](docs/usage.md#several-editions-at-once)
- Pre-release check: `release: true` or `just release` also reports open placeholders, a missing title or author, and SRD text without attribution, see [Usage](docs/usage.md#pre-release-check)
- Publish an adventure with a tag: the workflow `veroeffentlichen.yml` in the starter kit creates a draft release with the PDFs, with the version on the title page (`version:`), see [Usage](docs/usage.md#publishing-an-adventure)
- A callout inside a callout stays a box. `dnd-callouts.css` has a color for `sl`; for an existing vault, copy the file again

v1.7.0:

- `chapter-right: true` now also adds the blank page after the title page, with or without `copyright`
- `copyright` now only sets the notice: on this blank page with `chapter-right`, otherwise at the foot of the last page. **Books with `copyright` but without `chapter-right` therefore lose their separate copyright page**, see [Usage](docs/usage.md#frontmatter-options)

v1.6.0:

- Copyright page: `copyright: © 2026 Name` in the book note adds a blank page with a small notice after the title page, see [Usage](docs/usage.md#frontmatter-options)
- Chapters start on the right: `chapter-right: true` in the book note starts every chapter and every character sheet on an odd page, see [Usage](docs/usage.md#frontmatter-options)

v1.5.0:

- Starter kit `examples/start`: a ready-made vault to copy, with templates for monster, spell, item, feat, NPC, chapter and book, a `justfile` and a workflow, see [Installation](docs/installation.md#starter-kit-for-a-new-vault)
- Build a single note: `dnd-build --buch <book> <note>` or `just notiz` typesets one chapter or monster on its own, with the settings of the book, see [Usage](docs/usage.md#building-a-single-note)
- Messages name the file and line, see [Usage](docs/usage.md#troubleshooting)
- Typos in block names such as `[!monstr]` are reported. `check: true` and `DND_STRICT=1` then fail, even if the vault passed without errors before
- Paths of book notes may contain spaces. In the name of the PDF they become hyphens
- A hint after the build when two images sit side by side at the same height, see [Layout features](docs/layout-features.md#images-and-maps)
- Title, author and language are stored in the document properties of the PDF
- Callout colors for Obsidian 1.13 and newer, plus colors for `regel`, `placeholder`, `charakterbogen` and `raster`. **If you already have `dnd-callouts.css` in your vault, you have to copy the file again**, see [Installation](docs/installation.md#setting-up-an-existing-vault)
- Templates and example vault are tested in the real Obsidian app on every pull request

v1.4.0:

- Automatic appendix `> [!anhang|monster]` and `> [!anhang|item]`: collects all monsters or items linked in the book, see [Usage](docs/usage.md#automatic-appendix)
- Legal block `> [!rechtliches]`: SRD attribution (`5.1`, `5.2.1`) and fan content notice, with `nur-srd` without the notice, see [Layout features](docs/layout-features.md#legal-notice)
- SRD import `scripts/srd-import.py`: 330 monsters and 339 spells from the German SRD 5.2.1 as vault notes. Runs locally with `uv`, not through the action, see [Usage](docs/usage.md#importing-srd-monsters-and-spells)
- Fixed version of the action: `abits/dnd-homebrewer@v1.4.0` now starts exactly the image v1.4.0 instead of the latest 1.x

v1.3.0:

- Printable blanks: empty character sheet `> [!charakterbogen|leer]` and grid pages `> [!raster]` (square or `hex`), see [Layout features](docs/layout-features.md)

v1.2.0:

- Character sheet box `> [!charakterbogen]`: pregenerated characters on two pages like the sheet in the Player's Handbook, see [Layout features](docs/layout-features.md)

v1.1.0:

- Rules note box `> [!regel] Title` (also `rule`) for rules appendices, see [Layout features](docs/layout-features.md)
- Color palette from the 5e source books as `Pal*` colors, see [Color palette and fonts](docs/color-palette.md)
- Working without Obsidian, e.g. with Neovim: the vault root is also found without an `.obsidian` folder (build, filters and action), see [Without Obsidian](docs/without-obsidian.md)
- The workflow *Action-Test* checks the published action against the example vault after every release
- Licenses: code and docs MIT, example vault CC BY 4.0, `NOTICE` with third-party licenses and SRD attribution (also in the image at `/opt/dnd-homebrewer/NOTICE`), see [Licenses](docs/licenses.md)

v1.0.0: first release with phases 1 to 4 (see below).

## Status

**Phases 1 to 4 are done**: embeds, links, images, Docker, GitHub Action (1), boxes, parts, table of contents, drop caps, areas, layout lines (2), stat blocks, dice, spells, items, feats (3), title page with cover, variables, icons, index (4). On top of that: stat blocks in the 2024 layout (`[!monster|2024]`), full width in place (`wide: here`), German and English (`lang`), placeholders for images, live preview (`just watch`), checking without building (`just check`), print edition with bleed (`just print`), automatic appendix with all linked monsters and items (`[!appendix|monster]`), legal block (`[!legal]`), import of SRD monsters and spells (`scripts/srd-import.py`), building a single note (`just note`), starter kit with templates (`examples/start`), player edition (`just player`), pre-release check (`just release`). [Layout features](docs/layout-features.md) lists exactly what works and where the limits are.

## Structure

| Path | Content |
| --- | --- |
| `_toolchain/bin/dnd-build` | Build script: book note → `.tex` → `.pdf` |
| `_toolchain/reader/obsidian-reader.lua` | Pandoc reader: prepares callouts and comments line by line |
| `_toolchain/filters/obsidian.lua` | Embeds, wikilinks, images, tags |
| `_toolchain/filters/dnd-blocks.lua` | Callouts → rpgtex boxes, stat blocks, spells; dice, variables, index |
| `_toolchain/filters/dnd-layout.lua` | Tables, parts, areas, definitions, alignment, drop caps |
| `_toolchain/template/dnd.latex` | Pandoc template, loads the class `dndbook` |
| `_toolchain/tex/dnd-extras.sty` | Additions to rpgtex: frame (`frame`), full width (`wide`), `\page` |
| `_toolchain/tex/dnd-fixes.sty` | Workaround for rpgtex bug [#391](https://github.com/rpgtex/DND-5e-LaTeX-Template/issues/391) with TeX Live 2026 |
| `_toolchain/vendor/dnd` | rpgtex as a Git submodule, pinned commit |
| `action.yml`, `Dockerfile` | GitHub Action and image (`ghcr.io/abits/dnd-homebrewer`) |
| `.github/workflows/` | CI, release (image + tag `v1`), action test |
| `scripts/srd-import.py` | Turns the German SRD 5.2.1 into vault notes, see [Usage](docs/usage.md#importing-srd-monsters-and-spells) |
| `tests/` | Filter tests: `just test`, [tests with the real Obsidian app](docs/usage.md#tests-with-obsidian): `just test-obsidian` |
| `examples/start/` | Starter kit for a new vault, with templates |
| `examples/vault/` | Example vault "The Tower of Ash" |

## Known limits

- Typesetting uses **pdfLaTeX**, not LuaLaTeX: rpgtex uses T1-encoded fonts, and with those LuaLaTeX sets `ß` as "SS".
- rpgtex only has stat blocks in the 2014 layout. The 2024 layout (`[!monster|2024]`) comes from `dnd-extras.sty` and is a recreation.
- The SRD import only handles the German SRD 5.2.1, so its notes are in German.

## Release

Every release updates this README: version number, new features, examples for the action. The release workflow stops if the tag version is missing here or in `action.yml`. The steps are described under [Installation](docs/installation.md#releasing-the-toolchain-image).

## License and legal

Code and documentation are under the [MIT License](LICENSE), the example vault under [CC BY 4.0](examples/vault/LICENSE). Third-party components (rpgtex, Pandoc, TeX Live, fonts) keep their own licenses; they are listed in [NOTICE](NOTICE), with details in [docs/licenses.md](docs/licenses.md).

Parts of the example vault come from the System Reference Document 5.1 by Wizards of the Coast LLC, licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/legalcode).

Unofficial fan project, not approved by or affiliated with Wizards of the Coast. Dungeons & Dragons and D&D are trademarks of Wizards of the Coast LLC. You are responsible for the books you typeset with the toolchain: third-party content (monsters, spells, images) needs its own permission.
