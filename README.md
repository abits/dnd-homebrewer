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
- [Layout-Features](docs/layout-features.md): alle Boxen, Stat Blocks, Tabellen, Karten mit Status
- [Beispiel-Vault](examples/vault): ein komplettes Abenteuer, das jedes Feature nutzt

## Stand

**Phase 2** (Boxen und Seitenlayout): Embeds, Links, Bilder und Karten, Docker, GitHub Action, dazu Vorlesetext, Kommentar- und Sidebar-Boxen, Tabellen, Teile, Inhaltsverzeichnis, Initialen, Areas, Abstände und Ausrichtung. Monster, Zauber und Gegenstände erscheinen noch ohne eigenes Layout, sie kommen in Phase 3. Was genau geht, steht in den [Layout-Features](docs/layout-features.md).

## Aufbau

| Pfad | Inhalt |
| --- | --- |
| `_toolchain/bin/dnd-build` | Build-Skript: Buch-Notiz → `.tex` → `.pdf` |
| `_toolchain/reader/obsidian-reader.lua` | Pandoc-Reader: bereitet Callouts und Kommentare zeilenweise auf |
| `_toolchain/filters/obsidian.lua` | Embeds, Wikilinks, Bilder, Tags |
| `_toolchain/filters/dnd-layout.lua` | Layout für rpgtex: Boxen, Tabellen, Areas, Homebrewery-Zeilen |
| `_toolchain/template/dnd.latex` | Pandoc-Template, lädt die Klasse `dndbook` |
| `_toolchain/tex/dnd-fixes.sty` | Workaround für rpgtex-Bug [#391](https://github.com/rpgtex/DND-5e-LaTeX-Template/issues/391) mit TeX Live 2026 |
| `_toolchain/vendor/dnd` | rpgtex als Git-Submodule, fester Commit |
| `action.yml`, `Dockerfile` | GitHub Action und Image (`ghcr.io/abits/dnd-homebrewer`) |
| `tests/` | Filter-Tests: `just test` |
| `examples/vault/` | Beispiel-Vault „Der Turm der Asche“ |

## Bekannte Grenzen

- Gesetzt wird mit **pdfLaTeX**, nicht LuaLaTeX: rpgtex nutzt T1-kodierte Fonts, und LuaLaTeX setzt `ß` damit als „SS“.
- Stat Blocks folgen dem Layout von 2014; das 2024er Layout bietet rpgtex nicht.
