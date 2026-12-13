# Layout-Features

Alle Layout-Elemente des [rpgtex-Templates](https://github.com/rpgtex/DND-5e-LaTeX-Template) und wie du sie in Obsidian schreibst. Die Schreibweise lehnt sich an [Homebrewery](https://homebrewery.naturalcrit.com) an: Wo Homebrewery `{{monster,frame}}` schreibt, schreibst du ein Obsidian-Callout `> [!monster|frame]`. Innen gilt Homebrewery-Syntax. So sieht alles schon in Obsidian ordentlich aus, ohne Plugin.

**Status:** ✓ verfügbar · ◐ Übergangslösung (funktioniert, sieht noch nicht wie rpgtex aus) · ○ geplant, mit Phase

Jedes Feature kommt im Beispiel-Vault vor; die Zuordnung steht in [`examples/vault/README.md`](../examples/vault/README.md).

## Grundregeln

1. **Block = Callout.** Die Homebrewery-Klasse wird zum Callout-Typ, Optionen stehen nach dem `|`, durch Leerzeichen getrennt: `> [!monster|frame wide]`.
2. **Innen Homebrewery-Zeilen.** Jede Zeile im Callout ist ein eigener Absatz (das erledigt der Reader). Tabellen bleiben zusammen.
3. **Layout-Befehle auf eigener Zeile:** `\page`, `\column`, `:`.

## Übersicht

| Feature | Obsidian-Syntax | rpgtex / LaTeX | Status |
| --- | --- | --- | --- |
| Kapitel, Abschnitte | `#` … `####` | `\chapter` … `\subsubsection` | ✓ |
| Fett, kursiv, Listen, Fußnoten | Markdown | Standard | ✓ |
| Markierung | `==Text==` | fett | ✓ |
| Notiz einbetten | `![[Notiz]]`, `#Abschnitt`, `#^block` | – | ✓ |
| Querverweis | `[[Notiz#Abschnitt\|Text]]` | `\hyperref` + Seitenzahl | ✓ |
| Bild | `![[bild.png]]`, `![[bild.png\|300]]` | `\includegraphics` | ✓ |
| Bild/Karte volle Breite | `![[karte.png\|wide]]` | `figure*` | ✓ |
| Nicht drucken | `%% … %%` | – | ✓ |
| Druckversion | `bg: print` | Klassenoption `bg` | ✓ |
| Seitenumbruch | `\page` | `\clearpage` | ✓ |
| Spaltenumbruch | `\column` | neue Spalte | ✓ |
| Erster Absatz ohne Einzug | automatisch nach jeder Überschrift, auch wenn erst ein Bild kommt | `\noindent` | ✓ |
| Tabelle mit Titel | Pipe-Tabelle + `Table: Titel` | `DndTable[header=…]` | ✓ auf Spaltenbreite, lange Spalten brechen um |
| Teil | `# Das Dorf {.part}` | `\part` | ✓ eigene Seite „Teil 1 – Das Dorf“; Nummer nicht in den Titel schreiben |
| Inhaltsverzeichnis | `toc: true` | `\tableofcontents` | ✓ |
| Initiale | `dropcap: true` | `\DndDropCapLine` | ✓ erster Absatz jedes Kapitels |
| Kommentarbox | `> [!note] Titel` | `DndComment` | ✓ auch andere Obsidian-Typen (`tip`, `warning` …) |
| Vorlesetext | `> [!descriptive]` | `DndReadAloud` | ✓ |
| Sidebar | `> [!sidebar\|float] Titel` | `DndSidebar` | ✓ `float` = unten auf der Seite |
| Zitat mit Quelle | `> [!quote]` | kursiver Block | ✓ Zeile mit `—` wird rechtsbündige Quelle |
| Volle Breite | `\|wide` an jedem Block | `strip` (an Ort und Stelle) | ✓ |
| Boxfarbe | `\|PhbMauve`, `theme-color:` | `color=…`, `\DndSetThemeColor` | ✓ |
| Tabelle mit Rahmen, Farbe, volle Breite | `> [!table\|frame wide PhbLightCyan]` | `DndTable[color=…]`, `strip` | ✓ |
| Areas | `### Torhaus {.area}`, `{.subarea}` | `\DndArea`, `\DndSubArea` | ✓ Nummern 1, 2, 2a …, je Kapitel neu |
| Abstand | `:` / `::` auf eigener Zeile | `\vspace` | ✓ |
| Ausrichtung | `:-: Text`, `-: Text` | `center`, `flushright` | ✓ |
| Definitionen | `Begriff :: Text` | fett + Text | ✓ |
| Monster | `> [!monster\|frame wide]` | `DndMonster` | ◐ · ○ Phase 3 |
| Würfel | `` `dice:3d8+3` `` | `\DndDice` → „16 (3d8 + 3)“ | ◐ Code-Schrift · ○ Phase 3 |
| Zauber | `> [!spell]` | `\DndSpellHeader` | ◐ · ○ Phase 3 |
| Zauberliste | `> [!spelllist]` | mehrspaltige Liste | ◐ · ○ Phase 3 |
| Magischer Gegenstand | `> [!item]` | `\DndItemHeader` | ◐ · ○ Phase 3 |
| Talent, Klassenmerkmal | `> [!feat]` | `\DndFeatHeader` | ◐ · ○ Phase 3 |
| Titelseite mit Cover | `cover:`, `subtitle:` | eigenes Template | ○ Phase 4 |
| Variablen | `$[name]` | Textersetzung | ○ Phase 4 |
| Icons | `:fas_dice_d20:` | `fontawesome5` | ○ Phase 4 |
| Index | `[Begriff]{.idx}` | `\index` | ○ Phase 4 |

## Text und Struktur

```markdown
# Der Turm der Asche          ← Kapitel („Kapitel 3: Der Turm der Asche“)
## Allgemeine Merkmale        ← Abschnitt
### Wachstube {.area}         ← nummerierter Bereich auf der Karte („1. Wachstube“)
#### Geheimfach {.subarea}    ← Unterbereich („1a. Geheimfach“)
```

Fußnoten schreibst du wie gewohnt mit `[^1]` und `[^1]: Text`.

## Bilder und Karten

```markdown
![[turm-keller.png]]          ← so breit wie die Spalte (verkleinert, nie vergrößert)
![[goblin-hexer.jpg|200]]     ← 200 px breit (Obsidian-Schreibweise, ≈ 2 Zoll)
![[region-karte.png|wide]]    ← über beide Spalten, oben oder unten auf der Seite
```

Erlaubte Formate: PNG, JPG, PDF. SVG und WebP kann pdfLaTeX nicht einbinden, exportiere sie vorher als PNG. Bilder werden über den Dateinamen gefunden, wie in Obsidian.

## Boxen

```markdown
> [!descriptive]
> Der Wind trägt feine Flocken über die Dächer …

> [!note] Hinweis für die Spielleitung
> Die Asche ist harmlos, aber unheimlich.

> [!note|PhbMauve] Taktik der Goblins
> Farbige Kommentarbox.

> [!sidebar|float] Das Abenteuer anpassen
> Sidebar, die ans Seitenende wandert.

> [!quote]
> „Wer das Feuer fesselt, muss es füttern.“
>
> — Inschrift über dem Turmportal

> [!descriptive|wide]
> Vorlesetext über beide Spalten.
```

Ohne Titel hinter dem Marker wird eine Überschrift in der ersten Zeile des Callouts zum Titel (wie in Homebrewery `#### Titel`). Optionen lassen sich kombinieren: `> [!note|wide PhbMauve]`.

Homebrewery-Entsprechungen: `{{note}}` → `[!note]`, `{{descriptive}}` → `[!descriptive]`, `{{quote}}` → `[!quote]`, `{{wide}}` → Option `wide`.

## Tabellen

```markdown
| W6 | Begegnung |
|:--:|-----------|
| 1  | 2 Goblins |

Table: Zufällige Begegnungen
```

Mit Rahmen oder Farbe, wie Homebrewerys `{{classTable,frame}}`:

```markdown
> [!table|frame wide]
> ##### Der Aschenrufer
> | Stufe | Übungsbonus | Merkmale |
> |:-----:|:-----------:|----------|
> | 2. | +2 | Aschenmantel |
```

So wird gesetzt:

- Jede Tabelle wird eine `DndTable` mit Zebrastreifen und ist nie breiter als die Spalte. Spalten mit kurzem Text (bis 14 Zeichen) bekommen ihre natürliche Breite, längere teilen sich den Rest und brechen um.
- Die Ausrichtung kommt aus der Trennzeile: `:--:` zentriert, `--:` rechtsbündig.
- Titel: `Table: …` unter der Tabelle oder die erste Überschrift im `[!table]`-Callout.
- `wide` setzt die Tabelle über beide Spalten, an genau dieser Stelle im Text (nicht als Float). Viele schmale Spalten passen oft nur so.
- Ein Farbname (z. B. `PhbLightCyan`) färbt die Streifen.

## Seitenlayout

```markdown
\page        ← neue Seite
\column      ← neue Spalte
:            ← etwas Abstand (:: doppelt, ::: dreifach)
:-: Text     ← zentriert
-: Text      ← rechtsbündig
Begriff :: Erklärung
```

## Monster

Homebrewery-Stat-Block im Callout. Labels auf Englisch oder Deutsch.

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
> ***Nimble Escape.*** Disengage oder Hide als Bonusaktion.
>
> ### Actions
> ***Scimitar.*** *Melee Weapon Attack:* +4 to hit, reach 5 ft. *Hit:* `dice:1d6+2` slashing damage.
```

| Optionen | Wirkung |
| --- | --- |
| (keine) | Stat Block ohne Rahmen |
| `frame` | mit Pergament-Hintergrund und Rahmen |
| `wide` | über beide Spalten |

Abschnitte im Stat Block: `### Actions`, `### Reactions`, `### Legendary Actions`, `### Lair Actions` (deutsch: `Aktionen`, `Reaktionen`, `Legendäre Aktionen`, `Hortaktionen`). Unter *Legendary Actions* werden `***Name.***`-Einträge zu legendären Aktionen.

## Zauber, Gegenstände, Talente

```markdown
> [!spell]
> #### Aschenschleier
> *Beschwörung des 2. Grades*
> ___
> - **Zeitaufwand:** 1 Aktion
> - **Reichweite:** 60 Fuß
> - **Komponenten:** V, G, M (eine Prise Asche)
> - **Wirkungsdauer:** Konzentration, bis zu 1 Minute
>
> Beschreibungstext …

> [!item]
> #### Amulett der Glut
> *Wundersamer Gegenstand, selten (erfordert Einstimmung)*
>
> Beschreibungstext …

> [!feat]
> #### Aschenkind
> *Voraussetzung: Feuerresistenz*
>
> Beschreibungstext …
```

`[!spelllist]` setzt eine Liste mehrspaltig, wie Homebrewerys *Spell List*.

## Bewusst nicht unterstützt

Diese Homebrewery-Features gibt es nur, weil Homebrewery im Browser mit HTML und CSS rendert. In LaTeX haben sie kein sinnvolles Gegenstück:

- Watercolor-Flecken und andere Dekor-Grafiken (`{{watercolor…}}`)
- Absolute Positionierung (`{position:absolute,top:20px}`)
- Seitennummern und Fußzeilen pro Seite einzeln steuern (rpgtex setzt beides automatisch aus dem Kapitel)
- Rune-Schriften
- Homebrewery-`{{…}}`-Blöcke direkt: Obsidian würde sie nur als Rohtext zeigen; nimm die Callout-Schreibweise.
