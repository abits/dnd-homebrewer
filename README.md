# dnd-homebrewer

D&D-5e-Homebrew in [Obsidian](https://obsidian.md) schreiben und mit [Pandoc](https://pandoc.org) und dem [rpgtex-Template](https://github.com/rpgtex/DND-5e-LaTeX-Template) als PDF im Stil der offiziellen Bücher setzen. Lokal, per Docker oder als GitHub Action.

```markdown
> [!monster|frame]
> ## Goblin-Hexer
> *Small humanoid (goblinoid), neutral evil*
> ___
> **Armor Class** :: 13 (leather armor)
```

Die Schreibweise lehnt sich an [Homebrewery](https://homebrewery.naturalcrit.com) an, nur als Obsidian-Callouts: Alles sieht schon im Editor ordentlich aus, ohne Plugin und ohne Webserver.

## Schnellstart

```sh
git clone --recurse-submodules https://github.com/abits/dnd-homebrewer
cd dnd-homebrewer
just docker-build
just docker examples/vault/books/turm-der-asche.md   # → _build/turm-der-asche.pdf
```

Als GitHub Action in deinem Vault-Repo:

```yaml
- uses: actions/checkout@v4
- uses: abits/dnd-homebrewer@v1
  with:
    books: books/*.md
```

## Dokumentation

- [Installation](docs/installation.md): Obsidian, GitHub Action, Docker, lokal
- [Verwendung](docs/verwendung.md): Vault, Buch-Notiz, Embeds, Links, Bauen, Fehlersuche
- [Ohne Obsidian](docs/ohne-obsidian.md): Workflow mit Neovim oder einem anderen Editor
- [Layout-Features](docs/layout-features.md): alle Boxen, Stat Blocks, Tabellen, Karten mit Status
- [Farbpalette und Schriften](docs/farbpalette.md): Farben und Schriften aus den 5e-Quellbüchern
- [Lizenzen](docs/lizenzen.md): was im Image und Repo steckt und unter welcher Lizenz
- [Beispiel-Vault](examples/vault): ein komplettes Abenteuer, das jedes Feature nutzt

## Stand

**Phase 1 bis 4 umgesetzt**: Embeds, Links, Bilder, Docker, GitHub Action (1), Boxen, Teile, Inhaltsverzeichnis, Initialen, Areas, Layout-Zeilen (2), Stat Blocks, Würfel, Zauber, Gegenstände, Talente (3), Titelseite mit Cover, Variablen, Icons, Index (4). Dazu: Live-Vorschau (`just watch`), Prüfen ohne Bauen (`just check`), Druckfassung mit Beschnitt (`just print`). Was genau geht und wo die Grenzen liegen, steht in den [Layout-Features](docs/layout-features.md).

## Aufbau

| Pfad | Inhalt |
| --- | --- |
| `_toolchain/bin/dnd-build` | Build-Skript: Buch-Notiz → `.tex` → `.pdf` |
| `_toolchain/reader/obsidian-reader.lua` | Pandoc-Reader: bereitet Callouts und Kommentare zeilenweise auf |
| `_toolchain/filters/obsidian.lua` | Embeds, Wikilinks, Bilder, Tags |
| `_toolchain/filters/dnd-blocks.lua` | Callouts → rpgtex-Boxen, Stat Blocks, Zauber; Würfel, Variablen, Index |
| `_toolchain/filters/dnd-layout.lua` | Tabellen, Teile, Areas, Definitionen, Ausrichtung, Initialen |
| `_toolchain/template/dnd.latex` | Pandoc-Template, lädt die Klasse `dndbook` |
| `_toolchain/tex/dnd-extras.sty` | Ergänzungen zu rpgtex: Rahmen (`frame`), volle Breite (`wide`), `\page` |
| `_toolchain/tex/dnd-fixes.sty` | Workaround für rpgtex-Bug [#391](https://github.com/rpgtex/DND-5e-LaTeX-Template/issues/391) mit TeX Live 2026 |
| `_toolchain/vendor/dnd` | rpgtex als Git-Submodule, fester Commit |
| `action.yml`, `Dockerfile` | GitHub Action und Image (`ghcr.io/abits/dnd-homebrewer`) |
| `tests/` | Filter-Tests: `just test` |
| `examples/vault/` | Beispiel-Vault „Der Turm der Asche“ |

## Bekannte Grenzen

- Gesetzt wird mit **pdfLaTeX**, nicht LuaLaTeX: rpgtex nutzt T1-kodierte Fonts, und LuaLaTeX setzt `ß` damit als „SS“.
- Stat Blocks folgen dem Layout von 2014; das 2024er Layout bietet rpgtex nicht.

## Lizenz und Rechtliches

Code und Dokumentation stehen unter der [MIT-Lizenz](LICENSE), der Beispiel-Vault unter [CC BY 4.0](examples/vault/LICENSE). Drittkomponenten (rpgtex, Pandoc, TeX Live, Fonts) behalten ihre eigenen Lizenzen; die Liste steht in [NOTICE](NOTICE), Details in [docs/lizenzen.md](docs/lizenzen.md).

Teile des Beispiel-Vaults stammen aus dem System Reference Document 5.1 von Wizards of the Coast LLC, lizenziert unter [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/legalcode).

Inoffizielles Fanprojekt, nicht von Wizards of the Coast genehmigt oder mit ihnen verbunden. Dungeons & Dragons und D&D sind Marken von Wizards of the Coast LLC. Für eigene Bücher, die du mit der Toolchain setzt, bist du selbst verantwortlich: Fremdinhalte (Monster, Zauber, Bilder) brauchen ihre eigene Erlaubnis.
