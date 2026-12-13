# Layout-Features

Alle Layout-Elemente des [rpgtex-Templates](https://github.com/rpgtex/DND-5e-LaTeX-Template) und wie du sie in Obsidian schreibst. Die Schreibweise lehnt sich an [Homebrewery](https://homebrewery.naturalcrit.com) an: Wo Homebrewery `{{monster,frame}}` schreibt, schreibst du ein Obsidian-Callout `> [!monster|frame]`. Innen gilt Homebrewery-Syntax. So sieht alles schon in Obsidian ordentlich aus, ohne Plugin.

**Status:** ✓ verfügbar · ○ nicht umgesetzt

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
| Seitenumbruch | `\page` | neue Seite, Floats wandern mit | ✓ |
| Spaltenumbruch | `\column` | neue Spalte | ✓ |
| Erster Absatz ohne Einzug | automatisch nach jeder Überschrift, auch wenn erst ein Bild kommt | `\noindent` | ✓ |
| Tabelle mit Titel | Pipe-Tabelle + `Table: Titel` | `DndTable[header=…]` | ✓ |
| Tabelle mit Rahmen, Farbe, volle Breite | `> [!table\|frame wide PhbLightCyan]` | `DndFrame`, `DndTable[color=…]`, `DndWide` | ✓ |
| Teil | `# Teil I: Name {.part}` | `\part` („Teil 1: Name“) | ✓ |
| Inhaltsverzeichnis | `toc: true` | `\tableofcontents` | ✓ |
| Initiale | `dropcap: true` | `\DndDropCapLine` | ✓ |
| Kommentarbox | `> [!note] Titel` (auch `tip`, `info`, `warning` …) | `DndComment` | ✓ |
| Vorlesetext | `> [!descriptive]` | `DndReadAloud` | ✓ |
| Sidebar | `> [!sidebar\|float] Titel` | `DndSidebar` | ✓ |
| Zitat mit Quelle | `> [!quote]` | kursiver Block, Quelle rechts | ✓ |
| Volle Breite | `\|wide` an jedem Block | `DndWide` (Float) | ✓ oben auf der nächsten Seite, siehe Grenzen |
| Boxfarbe | `\|PhbMauve` am Block, `theme-color:` | `\DndSetThemeColor` | ✓ |
| Areas | `### Torhaus {.area}`, `{.subarea}` | `\DndArea`, `\DndSubArea` | ✓ |
| Abstand | `:` / `::` / `:::` auf eigener Zeile | `\vspace` | ✓ |
| Ausrichtung | `:-: Text`, `-: Text` | `center`, `flushright` | ✓ |
| Definitionen | `Begriff :: Text` | fett + Text | ✓ |
| Monster | `> [!monster\|frame wide]` | `DndMonster` + Unterbefehle | ✓ |
| Würfel | `` `dice:3d8+3` `` | `\DndDice` → „16 (3d8 + 3)“ | ✓ |
| Zauber | `> [!spell]` | `\DndSpellHeader` | ✓ |
| Zauberliste | `> [!spelllist] Titel` | zweispaltige Liste | ✓ |
| Magischer Gegenstand | `> [!item]` | `\DndItemHeader` | ✓ |
| Talent, Klassenmerkmal | `> [!feat]` | `\DndFeatHeader` | ✓ |
| Titelseite mit Cover | `cover:`, `subtitle:` | eigenes Template-Stück | ✓ |
| Variablen | `$[name]` | Wert aus dem Frontmatter | ✓ |
| Icons | `:fas_dice_d20:`, `:far_…:`, `:fab_…:` | `\faIcon` (fontawesome5) | ✓ |
| Index | `[Begriff]{.idx}` | `\index`, Register am Ende | ✓ |
| Stat Block 2024 | – | – | ○ Wunschliste (rpgtex kann nur 2014) |

## Text und Struktur

```markdown
# Teil I: Das Dorf {.part}    ← Teil; „Teil I:“ im Titel entfällt, rpgtex setzt „Teil 1“ selbst
# Der Turm der Asche          ← Kapitel („Kapitel 3: Der Turm der Asche“)
## Allgemeine Merkmale        ← Abschnitt
### Wachstube {.area}         ← nummerierter Bereich auf der Karte („2. Wachstube“)
#### Geheimfach {.subarea}    ← Unterbereich („2a. Geheimfach“)
```

Fußnoten schreibst du wie gewohnt mit `[^1]` und `[^1]: Text`.

Mit `dropcap: true` in der Buch-Notiz beginnt der erste Absatz jedes Kapitels mit einer Initiale, die ersten drei Wörter in Kapitälchen. Beginnt der Absatz mit einem Satzzeichen oder Formatierung (z. B. **fett**), bleibt er ohne Initiale.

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

Homebrewery-Entsprechungen: `{{note}}` → `[!note]`, `{{descriptive}}` → `[!descriptive]`, `{{quote}}` → `[!quote]`, `{{wide}}` → Option `wide`.

Optionen nach dem `|`, durch Leerzeichen getrennt, an jedem Block:

| Option | Wirkung |
| --- | --- |
| `wide` | über beide Spalten (als Float oben auf der nächsten Seite) |
| Farbname, z. B. `PhbMauve` | Hintergrundfarbe nur dieses Blocks. Farben: `PhbLightGreen`, `PhbLightCyan`, `PhbMauve`, `PhbTan`, `DmgLavender`, `DmgCoral`, `DmgSlateGray`, `DmgLilac`, `BrGreen` |
| `float` (nur Sidebar) | Sidebar wandert ans Spaltenende |

Unbekannte Callout-Typen (`[!tip]`, `[!warning]` …) werden Kommentarboxen. In der Quote-Box wird eine Zeile, die mit `—` beginnt, rechtsbündig als Quelle gesetzt.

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
- `wide` setzt die Tabelle über beide Spalten, oben auf der nächsten Seite. Viele schmale Spalten passen oft nur so.
- `frame` legt einen Rahmen im Stil eines Stat Blocks um die Tabelle (Homebrewerys `{{classTable,frame}}`). Gerahmte Tabellen brechen nicht um.
- Ein Farbname (z. B. `PhbLightCyan`) färbt die Streifen.

## Seitenlayout

```markdown
\page        ← neue Seite
\column      ← neue Spalte
:            ← etwas Abstand (:: doppelt, ::: dreifach)
:-: Text     ← zentriert
-: Text      ← rechtsbündig
Begriff :: Erklärung      ← „**Begriff** Erklärung“, jede Zeile ein eigener Absatz
```

`\page` beginnt eine neue Seite, ohne wartende Floats (Bilder und Blöcke mit `wide`) auf eigene Seiten zu zwingen: Sie landen oben auf der neuen Seite.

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
| `wide` | über beide Spalten, zweispaltig im Block (Float) |

So wird übersetzt:

- Die erste Überschrift ist der Name, eine Zeile nur in *Kursiv* darunter der Typ. `___` ignoriert die Toolchain, rpgtex zieht die Linien selbst.
- Bekannte Labels (englisch/deutsch): Armor Class/Rüstungsklasse, Hit Points/Trefferpunkte, Speed/Bewegungsrate, Saving Throws/Rettungswürfe, Skills/Fertigkeiten, Damage Vulnerabilities/Schadensanfälligkeiten, Damage Resistances/Schadensresistenzen, Damage Immunities/Schadensimmunitäten, Condition Immunities/Zustandsimmunitäten, Senses/Sinne, Languages/Sprachen, Challenge/Herausforderung, Proficiency Bonus/Übungsbonus. Ein anderes Label vor dem ersten Merkmal bricht den Build ab.
- Gedruckt werden die Labels in der Sprache der Buch-Notiz (`lang`), egal wie du sie schreibst. Die Werte bleiben, wie sie sind.
- Attributstabelle: nur die Zahl zählt, den Modifikator rechnet rpgtex selbst aus. Bei *Challenge* genauso: aus `10 (5.900 EP)` wird der Grad 10, die EP setzt rpgtex.
- `Name :: Zauber` nach einem Merkmal (z. B. *Spellcasting*) wird eine Zauberliste im Stat Block.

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

Im Zauber muss die Liste direkt nach Name und Typzeile stehen. Die vier Einträge erkennt die Toolchain am fetten Label (deutsch oder englisch: Casting Time, Range, Components, Duration), sonst an der Reihenfolge. Die Labels druckt rpgtex in der Sprache des Buchs.

`[!spelllist] Titel` setzt den Inhalt zweispaltig, wie Homebrewerys *Spell List*. Die Liste bricht nicht über Spalten um, halte sie also kurz.

## Variablen, Icons, Index

```markdown
---
ort: Aschenfurt               ← in der Buch-Notiz
---
Seit drei Wintern fällt in $[ort] Asche.     ← „Aschenfurt“, auch in eingebetteten Notizen
:fas_dice_d20:                               ← Font-Awesome-Icon (fas, far, fab)
ein gebrochenes [Glutsiegel]{.idx}           ← Eintrag im Register am Buchende
```

Icon-Namen wie auf [fontawesome.com](https://fontawesome.com/v5/search), mit `_` statt `-`. Ein Register (Index) entsteht nur, wenn mindestens ein `{.idx}` vorkommt. Obsidian zeigt `$[ort]` und `[Glutsiegel]{.idx}` als Rohtext; das ist der Preis für Variablen ohne Plugin.

## Grenzen

- **`wide` ist ein Float.** Breite Blöcke, Tabellen und Bilder erscheinen oben auf der nächsten Seite (oder auf einer eigenen Seite, wenn sie sehr groß sind), nicht genau an der Stelle im Text wie in Homebrewery. LaTeX kann im zweispaltigen Satz nur so verlässlich über beide Spalten setzen. Ein Versuch mit `strip` (an Ort und Stelle) hat Text überdeckt, sobald darüber Bilder oder Stat Blocks standen.
- **Kapitelanfang leert die Float-Warteschlange.** Steht ein breiter Block kurz vor dem Kapitelende, landet er allein auf einer Seite vor dem nächsten Kapitel.
- Stat Blocks folgen dem Layout von 2014.

## Bewusst nicht unterstützt

Diese Homebrewery-Features gibt es nur, weil Homebrewery im Browser mit HTML und CSS rendert. In LaTeX haben sie kein sinnvolles Gegenstück:

- Watercolor-Flecken und andere Dekor-Grafiken (`{{watercolor…}}`)
- Absolute Positionierung (`{position:absolute,top:20px}`)
- Seitennummern und Fußzeilen pro Seite einzeln steuern (rpgtex setzt beides automatisch aus dem Kapitel)
- Rune-Schriften
- Homebrewery-`{{…}}`-Blöcke direkt: Obsidian würde sie nur als Rohtext zeigen; nimm die Callout-Schreibweise.
