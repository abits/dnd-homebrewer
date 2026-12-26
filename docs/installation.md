# Installation

Es gibt drei Wege, die Toolchain zu nutzen. Für den Alltag reicht einer davon.

| Weg | Wofür | Was du brauchst |
| --- | --- | --- |
| [GitHub Action](#github-action) | PDFs automatisch bei jedem Push | Ein GitHub-Repo mit deinem Vault |
| [Docker](#docker) | Lokal bauen ohne TeX-Installation | Docker, optional `just` |
| [Lokal](#lokal-ohne-docker) | Schnellste Iteration beim Schreiben | Pandoc 3.14, TeX Live, `just` |

In allen Fällen schreibst du in [Obsidian](https://obsidian.md) oder einem anderen Editor ([ohne Obsidian](ohne-obsidian.md), z. B. Neovim). Es braucht kein Plugin und keinen Webserver.

## Startpaket für einen neuen Vault

[`examples/start`](../examples/start) ist ein fertiger Vault zum Kopieren:

```sh
git clone https://github.com/abits/dnd-homebrewer
cp -r dnd-homebrewer/examples/start mein-vault
cd mein-vault
just pdf books/mein-abenteuer.md     # → _build/mein-abenteuer.pdf
```

Drin sind eine Buch-Notiz mit einem Kapitel und einem Monster, [Vorlagen](verwendung.md#vorlagen) für die wichtigsten Blöcke, das CSS-Snippet, die Workflows für die GitHub Action und ein `justfile` mit `pdf`, `watch`, `check`, `print`, `spieler`, `alle`, `release` und `notiz`. Die Befehle starten das fertige Image, du brauchst nur Docker und [`just`](https://github.com/casey/just). `just update` holt die neueste 1.x-Version. Die versteckten Ordner `.obsidian` und `.github` gehören dazu.

Den Ordner öffnest du in Obsidian mit *Ordner als Vault öffnen*. Snippet und Vorlagenordner sind schon eingestellt.

## Vorhandenen Vault einrichten

1. Lege einen Vault an oder nimm einen bestehenden. Die Toolchain erkennt die Vault-Wurzel am Ordner `.obsidian`. Fehlt er (etwa weil `.obsidian/` in `.gitignore` steht), nimmt die GitHub Action das ganze Repo als Vault. Lokal legst du ihn dann leer an oder setzt `DND_VAULT`, siehe [Ohne Obsidian](ohne-obsidian.md#vault-wurzel-festlegen).
2. Kopiere [`examples/vault/.obsidian/snippets/dnd-callouts.css`](../examples/vault/.obsidian/snippets/dnd-callouts.css) nach `<dein-vault>/.obsidian/snippets/`.
3. In Obsidian: *Einstellungen → Darstellung → CSS-Snippets* → `dnd-callouts` einschalten. Dann sehen Monster, Zauber und Boxen schon im Editor ähnlich aus wie im PDF. Die Farben brauchen Obsidian 1.13 oder neuer. Hast du das Snippet schon länger im Vault, kopiere es neu: Seit 1.13 zeigt Obsidian die Farben der alten Fassung nicht mehr an.
4. Empfohlen: *Einstellungen → Dateien und Links → Neuer Link-Format: Kürzester Pfad*. Die Toolchain findet Dateien wie Obsidian über den Dateinamen.

## GitHub Action

Lege in deinem Vault-Repo `.github/workflows/pdf.yml` an:

```yaml
name: PDF
on: [push]
jobs:
  pdf:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: abits/dnd-homebrewer@v1
        with:
          books: books/*.md      # eine oder mehrere Buch-Notizen, Globs erlaubt
          output: _build         # Standard
          # lang: en             # optional: überschreibt lang im Frontmatter
          # check: true          # optional: nur prüfen, kein PDF (Job scheitert bei kaputten Links)
          # print: true          # optional: Druckfassung <buch>-print.pdf mit Beschnitt
          # fassungen: bildschirm druck spieler   # optional: mehrere Fassungen in einem Lauf
          # release: true        # optional: Prüfung vor der Veröffentlichung, kein PDF
          # version: v1.0        # optional: Version auf der Titelseite
      - uses: actions/upload-artifact@v4
        with:
          name: pdfs
          path: _build/*.pdf
```

Nach jedem Push liegen die PDFs am Workflow-Lauf unter *Artifacts*. Bildschirm-, Druck- und [Spielerfassung](verwendung.md#spielerfassung) zugleich baut `fassungen: bildschirm druck spieler`. Wie du per Tag einen Release-Entwurf mit den PDFs bekommst, steht unter [Abenteuer veröffentlichen](verwendung.md#abenteuer-veröffentlichen). Ein erster Schritt mit `check: true` meldet alle kaputten Links auf einmal, bevor gebaut wird.

> Voraussetzung: Im Toolchain-Repo ist ein Release `v1.x.y` getaggt. Erst dann gibt es das Image `ghcr.io/abits/dnd-homebrewer:v1.x.y`, auf das die Action zeigt. Siehe [Release](#release-des-toolchain-images).

## Docker

```sh
git clone --recurse-submodules https://github.com/abits/dnd-homebrewer
cd dnd-homebrewer
docker build -t dnd-homebrewer .
```

Dann im Ordner deines Vaults:

```sh
docker run --rm -v "$PWD":/data -u "$(id -u):$(id -g)" -e HOME=/tmp dnd-homebrewer books/mein-buch.md
```

Mit `just` im Toolchain-Repo geht dasselbe kürzer: `just docker-build`, dann `just docker examples/vault/books/turm-der-asche.md`. Live-Vorschau im Container: `just docker-watch examples/vault/books/turm-der-asche.md`.

Statt selbst zu bauen, kannst du auch das veröffentlichte Image nehmen: `ghcr.io/abits/dnd-homebrewer:v1`.

## Lokal ohne Docker

Du brauchst:

- [Pandoc 3.14](https://github.com/jgm/pandoc/releases/tag/3.14) oder neuer
- TeX Live mit `pdflatex` und `latexmk`, dazu die Pakete aus dem [`Dockerfile`](../Dockerfile) (`tlmgr install …`). Am einfachsten ist `texlive-full`.
- [`just`](https://github.com/casey/just) (optional)

```sh
git clone --recurse-submodules https://github.com/abits/dnd-homebrewer
cd dnd-homebrewer
just example                                        # prüft die TeX-Installation
just pdf examples/vault/books/turm-der-asche.md     # baut das Beispielabenteuer
just watch examples/vault/books/turm-der-asche.md   # baut bei jeder Änderung neu
```

Ohne `just`: `_toolchain/bin/dnd-build <buch.md>`. Du kannst `_toolchain/bin` auch in deinen `PATH` aufnehmen und `dnd-build` in jedem Vault aufrufen.

Unter Debian/Ubuntu mit `apt`-TeX: Nach der Installation einmal `sudo updmap-sys` ausführen, sonst fehlen die Bookman-Schriften.

## Release des Toolchain-Images

Für Maintainer: Ein Tag `vX.Y.Z` auf `main` startet den Workflow *Release*. Er baut das Image, pusht `ghcr.io/abits/dnd-homebrewer:vX.Y.Z` und `:vX` und zieht den Git-Tag `vX` nach.

**Regel: Kein Release ohne aktuelles README.** Vor jedem Tag, im selben PR wie die letzte Änderung oder in einem eigenen:

1. `README.md`, Abschnitt *Version*: neue Versionsnummer (`vX.Y.Z`) eintragen, Liste „Neu in vX.Y.Z“ mit den Features seit dem letzten Tag, die alte Liste auf eine Zeile kürzen.
2. Beispiele für die Action prüfen (`@v1`, feste Version `@vX.Y.Z`, neue Inputs).
3. Links nach `docs/` für neue Features ergänzen, *Stand* und *Bekannte Grenzen* nachziehen.
4. `action.yml`: `image:` auf `ghcr.io/abits/dnd-homebrewer:vX.Y.Z` setzen. Bis der Tag gesetzt ist, gibt es dieses Image noch nicht; wer `@main` nutzt, muss so lange warten.
5. Mergen, dann taggen:

```sh
git checkout main && git pull
git tag v1.2.0 && git push origin v1.2.0
```

Der Workflow *Release* prüft als ersten Schritt, ob die Tag-Version im README und in `action.yml` steht. Fehlt sie, bricht er ab, bevor ein Image gebaut wird. Dann die Datei nachziehen, den Tag löschen (`git push origin :v1.2.0 && git tag -d v1.2.0`) und neu setzen.

Nach dem Release testet der Workflow *Action-Test* die veröffentlichte Action (`@v1`) am Beispiel-Vault: prüfen, bauen, Druckfassung, Englisch. Du kannst ihn auch von Hand starten.

Beim ersten Release: Unter *Packages → dnd-homebrewer → Package settings* die Sichtbarkeit auf *Public* stellen, damit fremde Repos die Action ohne Login nutzen können.
