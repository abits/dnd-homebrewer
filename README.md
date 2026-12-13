# dnd-homebrewer

D&D-Homebrew in Obsidian schreiben, mit Pandoc und dem [rpgtex-Template](https://github.com/rpgtex/DND-5e-LaTeX-Template) als PDF setzen.

Stand: **Phase 0** (Spike). Eine Buch-Notiz in `books/` wird zu einem PDF im rpgtex-Look. Obsidian-Features (Wikilinks, Embeds, Callouts, Stat Blocks) kommen in Phase 1 bis 3.

## Einrichten

```sh
git clone --recurse-submodules https://github.com/abits/dnd-homebrewer
# oder in einem bestehenden Klon:
git submodule update --init
```

## Bauen mit Docker (empfohlen)

```sh
just docker-build              # einmalig, Image dnd-homebrewer:latest
just docker pdf hallo-welt     # books/hallo-welt.md → _build/hallo-welt.pdf
just docker example            # rpgtex-Beispiel, prüft die TeX-Installation
```

Ohne `just` auf dem Host: `docker build -t dnd-homebrewer .` und `docker run --rm -v "$PWD":/data dnd-homebrewer pdf hallo-welt`.

## Bauen lokal

Braucht Pandoc 3.14, `just` und eine TeX-Live-Installation mit den Paketen aus dem `Dockerfile` (oder `texlive-full`).

```sh
just pdf hallo-welt
```

## Aufbau

| Pfad | Inhalt |
| --- | --- |
| `books/` | Buch-Notizen: Frontmatter (`title`, `author`, `lang`) + Inhalt |
| `_toolchain/template/dnd.latex` | Pandoc-Template, lädt die Klasse `dndbook` |
| `_toolchain/vendor/dnd` | rpgtex als Git-Submodule, fester Commit |
| `_toolchain/tex/dnd-fixes.sty` | Workaround für rpgtex-Bug [#391](https://github.com/rpgtex/DND-5e-LaTeX-Template/issues/391) mit TeX Live 2026 |
| `_build/` | erzeugte `.tex` und `.pdf` (nicht im Git) |

## Bekannte Grenzen

- Gesetzt wird mit **pdfLaTeX**, nicht LuaLaTeX: rpgtex nutzt T1-kodierte Fonts, und LuaLaTeX setzt `ß` damit als „SS“.
- Tabellen brechen nicht über Spalten um (Übergangslösung bis zum `DndTable`-Filter in Phase 2).
