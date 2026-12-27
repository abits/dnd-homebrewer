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
- uses: actions/checkout@v7
- uses: abits/dnd-homebrewer@v2        # immer das neueste 2.x
  with:
    books: books/*.md
    lang: de                           # optional, überschreibt lang im Frontmatter
- uses: actions/upload-artifact@v7
  with:
    name: pdf
    path: _build/*.pdf
```

`@v2` zieht automatisch jedes neue 2.x-Release nach. Wer eine feste Version will, schreibt `@v2.0.0`. Das geht ab v1.4.0; ältere Tags wie `@v1.3.0` starten immer das neueste 1.x-Image. Weitere Inputs (`check`, `print`, `fassungen`, `release`, `version`, `output`) stehen in der [Installation](docs/installation.md#github-action).

Für einen neuen eigenen Vault gibt es ein [Startpaket](docs/installation.md#startpaket-für-einen-neuen-vault) mit Vorlagen, Kurzbefehlen und Workflow.

**Obsidian-Version:** Getestet mit Obsidian 1.15.1. Die farbigen Boxen im Editor (Snippet `dnd-callouts.css`) brauchen Obsidian 1.13 oder neuer. Wer das Snippet schon früher kopiert hat, kopiert es neu in den eigenen Vault, siehe [Installation](docs/installation.md#vorhandenen-vault-einrichten). Die PDFs hängen nicht von der Obsidian-Version ab.

## Dokumentation

- [Installation](docs/installation.md): Obsidian, GitHub Action, Docker, lokal
- [Verwendung](docs/verwendung.md): Vault, Buch-Notiz, Embeds, Links, Bauen, Fehlersuche
- [Ohne Obsidian](docs/ohne-obsidian.md): Workflow mit Neovim oder einem anderen Editor
- [Layout-Features](docs/layout-features.md): alle Boxen, Stat Blocks, Tabellen, Karten mit Status
- [Farbpalette und Schriften](docs/farbpalette.md): Farben und Schriften aus den 5e-Quellbüchern
- [Lizenzen](docs/lizenzen.md): was im Image und Repo steckt und unter welcher Lizenz
- [Beispiel-Vault](examples/vault): ein komplettes Abenteuer, das jedes Feature nutzt

## Version

Aktuell: **v2.0.0** (Image `ghcr.io/abits/dnd-homebrewer:v2.0.0`, Action `abits/dnd-homebrewer@v2`).

Neu in v2.0.0:

- `cover-logo: bild.png` setzt einen Schriftzug auf der Titelseite über den Titel, siehe [Verwendung](docs/verwendung.md#frontmatter-optionen)
- `logo-text` geht auch ohne `logo`
- Umstieg von 1.x: `@v1` durch `@v2` ersetzen, sonst ändert sich nichts. `@v1` bleibt auf v1.9.0 stehen

v1.9.0:

- Logo: `logo: bild.png` setzt mit `chapter-right: true` einen Schriftzug oder ein Logo auf die Leerseite nach der Titelseite, `logo-text: [Zeile 1, Zeile 2]` den Text darunter, siehe [Verwendung](docs/verwendung.md#frontmatter-optionen)
- Der `copyright`-Hinweis auf dieser Leerseite steht jetzt zentriert
- Raster mit fester Anzahl Felder: `> [!raster|14x18]`, auch mit `hex` oder Feldgröße, siehe [Layout-Features](docs/layout-features.md#raster)

v1.8.0:

- Spielerfassung: `dnd-build --spieler` oder `just spieler` baut `<buch>-spieler.pdf` ohne Monster, `> [!sl]`-Boxen, Abschnitte mit `{.sl}` und alles mit der Option `sl`, siehe [Verwendung](docs/verwendung.md#spielerfassung)
- Mehrere Fassungen in einem Lauf: `fassungen: bildschirm druck spieler` in der Action oder `just alle`, siehe [Verwendung](docs/verwendung.md#mehrere-fassungen-auf-einmal)
- Prüfung vor der Veröffentlichung: `release: true` oder `just release` meldet zusätzlich offene Platzhalter, fehlenden Titel oder Autor und SRD-Texte ohne Quellenangabe, siehe [Verwendung](docs/verwendung.md#prüfung-vor-der-veröffentlichung)
- Abenteuer per Tag veröffentlichen: Der Workflow `veroeffentlichen.yml` im Startpaket legt einen Release-Entwurf mit den PDFs an, mit Version auf der Titelseite (`version:`), siehe [Verwendung](docs/verwendung.md#abenteuer-veröffentlichen)
- Ein Callout im Callout bleibt eine Box. `dnd-callouts.css` hat eine Farbe für `sl`; für einen vorhandenen Vault die Datei neu kopieren

v1.7.0:

- `chapter-right: true` setzt jetzt auch die Leerseite nach der Titelseite, mit oder ohne `copyright`
- `copyright` setzt nur noch den Hinweis: mit `chapter-right` auf diese Leerseite, sonst an den Fuß der letzten Seite. **Bücher mit `copyright` ohne `chapter-right` verlieren damit die eigene Copyright-Seite**, siehe [Verwendung](docs/verwendung.md#frontmatter-optionen)

v1.6.0:

- Copyright-Seite: `copyright: © 2026 Name` in der Buch-Notiz setzt nach der Titelseite eine leere Seite mit kleinem Hinweis, siehe [Verwendung](docs/verwendung.md#frontmatter-optionen)
- Kapitelanfang rechts: `chapter-right: true` in der Buch-Notiz lässt jedes Kapitel und jeden Charakterbogen auf einer ungeraden Seite beginnen, siehe [Verwendung](docs/verwendung.md#frontmatter-optionen)

v1.5.0:

- Startpaket `examples/start`: fertiger Vault zum Kopieren mit Vorlagen für Monster, Zauber, Gegenstand, Talent, NSC, Kapitel und Buch, `justfile` und Workflow, siehe [Installation](docs/installation.md#startpaket-für-einen-neuen-vault)
- Einzelne Notiz bauen: `dnd-build --buch <buch> <notiz>` oder `just notiz` setzt ein Kapitel oder Monster allein, mit den Einstellungen des Buchs, siehe [Verwendung](docs/verwendung.md#einzelne-notiz-bauen)
- Meldungen nennen Datei und Zeile, siehe [Verwendung](docs/verwendung.md#fehler-finden)
- Tippfehler in Blocknamen wie `[!monstr]` werden gemeldet. `check: true` und `DND_STRICT=1` schlagen dann fehl, auch wenn der Vault bisher fehlerfrei durchlief
- Leerzeichen in den Pfaden von Buch-Notizen sind erlaubt. Im Namen des PDFs werden sie zu Bindestrichen
- Hinweis nach dem Bauen, wenn zwei Bilder links und rechts auf gleicher Höhe stehen, siehe [Layout-Features](docs/layout-features.md#bilder-und-karten)
- Titel, Autor und Sprache stehen in den Dokumenteigenschaften des PDFs
- Callout-Farben für Obsidian ab 1.13, dazu Farben für `regel`, `placeholder`, `charakterbogen` und `raster`. **Wer `dnd-callouts.css` schon im eigenen Vault hat, muss die Datei neu kopieren**, siehe [Installation](docs/installation.md#vorhandenen-vault-einrichten)
- Vorlagen und Beispiel-Vault werden bei jedem Pull Request in der echten Obsidian-App getestet

v1.4.0:

- Automatischer Anhang `> [!anhang|monster]` und `> [!anhang|item]`: sammelt alle im Buch verlinkten Monster bzw. Gegenstände, siehe [Verwendung](docs/verwendung.md#automatischer-anhang)
- Rechtliches-Block `> [!rechtliches]`: SRD-Namensnennung (`5.1`, `5.2.1`) und Fan-Inhalt-Hinweis, mit `nur-srd` ohne den Hinweis, siehe [Layout-Features](docs/layout-features.md#rechtliches)
- SRD-Import `scripts/srd-import.py`: 330 Monster und 339 Zauber aus dem deutschen SRD 5.2.1 als Vault-Notizen. Läuft lokal mit `uv`, nicht über die Action, siehe [Verwendung](docs/verwendung.md#srd-monster-und-zauber-importieren)
- Feste Version der Action: `abits/dnd-homebrewer@v1.4.0` startet jetzt genau das Image v1.4.0 statt des neuesten 1.x

v1.3.0:

- Kopiervorlagen: leerer Charakterbogen `> [!charakterbogen|leer]` und Raster-Seiten `> [!raster]` (Quadrat oder `hex`), siehe [Layout-Features](docs/layout-features.md)

v1.2.0:

- Charakterbogen-Box `> [!charakterbogen]`: vorgefertigte Charaktere auf zwei Seiten wie der Bogen im Spielerhandbuch, siehe [Layout-Features](docs/layout-features.md)

v1.1.0:

- Regelhinweis-Box `> [!regel] Titel` (auch `rule`) für Regelanhänge, siehe [Layout-Features](docs/layout-features.md)
- Farbpalette aus den 5e-Quellbüchern als `Pal*`-Farben, siehe [Farbpalette und Schriften](docs/farbpalette.md)
- Arbeiten ohne Obsidian, z. B. mit Neovim: Vault-Wurzel wird auch ohne `.obsidian`-Ordner erkannt (Build, Filter und Action), siehe [Ohne Obsidian](docs/ohne-obsidian.md)
- Workflow *Action-Test* prüft nach jedem Release die veröffentlichte Action am Beispiel-Vault
- Lizenzen: Code und Doku MIT, Beispiel-Vault CC BY 4.0, `NOTICE` mit Drittlizenzen und SRD-Attribution (auch im Image unter `/opt/dnd-homebrewer/NOTICE`), siehe [Lizenzen](docs/lizenzen.md)

v1.0.0: erstes Release mit Phase 1 bis 4 (siehe unten).

## Stand

**Phase 1 bis 4 umgesetzt**: Embeds, Links, Bilder, Docker, GitHub Action (1), Boxen, Teile, Inhaltsverzeichnis, Initialen, Areas, Layout-Zeilen (2), Stat Blocks, Würfel, Zauber, Gegenstände, Talente (3), Titelseite mit Cover, Variablen, Icons, Index (4). Dazu: Stat Blocks im Layout von 2024 (`[!monster|2024]`), volle Breite an Ort und Stelle (`wide: here`), Sprache Deutsch/Englisch (`lang`), Platzhalter für Bilder, Live-Vorschau (`just watch`), Prüfen ohne Bauen (`just check`), Druckfassung mit Beschnitt (`just print`), automatischer Anhang mit allen verlinkten Monstern und Gegenständen (`[!anhang|monster]`), Rechtliches-Block (`[!rechtliches]`), Import von SRD-Monstern und -Zaubern (`scripts/srd-import.py`), einzelne Notiz bauen (`just notiz`), Startpaket mit Vorlagen (`examples/start`), Spielerfassung (`just spieler`), Prüfung vor der Veröffentlichung (`just release`). Was genau geht und wo die Grenzen liegen, steht in den [Layout-Features](docs/layout-features.md).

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
| `.github/workflows/` | CI, Release (Image + Tag `v2`), Action-Test |
| `scripts/srd-import.py` | Macht aus dem deutschen SRD 5.2.1 Vault-Notizen, siehe [Verwendung](docs/verwendung.md#srd-monster-und-zauber-importieren) |
| `tests/` | Filter-Tests: `just test`, [Teststrecke mit echtem Obsidian](docs/verwendung.md#teststrecke-mit-obsidian): `just test-obsidian` |
| `examples/start/` | Startpaket für einen neuen Vault, mit Vorlagen |
| `examples/vault/` | Beispiel-Vault „Der Turm der Asche“ |

## Bekannte Grenzen

- Gesetzt wird mit **pdfLaTeX**, nicht LuaLaTeX: rpgtex nutzt T1-kodierte Fonts, und LuaLaTeX setzt `ß` damit als „SS“.
- rpgtex kennt nur Stat Blocks im Layout von 2014. Das 2024er Layout (`[!monster|2024]`) kommt aus `dnd-extras.sty` und ist ein Nachbau.
- Der Rechtliches-Block ist immer deutsch, auch mit `lang: en`. Der SRD-Import kennt nur das deutsche SRD 5.2.1.

## Release

Jedes Release zieht dieses README mit: Versionsnummer, neue Features, Beispiele für die Action. Der Release-Workflow bricht ab, wenn die Tag-Version hier oder in `action.yml` nicht steht. Ablauf in der [Installation](docs/installation.md#release-des-toolchain-images).

## Lizenz und Rechtliches

Code und Dokumentation stehen unter der [MIT-Lizenz](LICENSE), der Beispiel-Vault unter [CC BY 4.0](examples/vault/LICENSE). Drittkomponenten (rpgtex, Pandoc, TeX Live, Fonts) behalten ihre eigenen Lizenzen; die Liste steht in [NOTICE](NOTICE), Details in [docs/lizenzen.md](docs/lizenzen.md).

Teile des Beispiel-Vaults stammen aus dem System Reference Document 5.1 von Wizards of the Coast LLC, lizenziert unter [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/legalcode).

Inoffizielles Fanprojekt, nicht von Wizards of the Coast genehmigt oder mit ihnen verbunden. Dungeons & Dragons und D&D sind Marken von Wizards of the Coast LLC. Für eigene Bücher, die du mit der Toolchain setzt, bist du selbst verantwortlich: Fremdinhalte (Monster, Zauber, Bilder) brauchen ihre eigene Erlaubnis.
