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
| Bild/Karte volle Breite | `![[karte.png\|wide]]` | `\DndWideBegin` (Float oder an Ort und Stelle) | ✓ |
| Platzhalter für Bild/Karte | `> [!placeholder\|map wide 9cm] Titel` | `\DndPlaceholder` (TikZ), Liste „Offene Bilder“ | ✓ |
| Nicht drucken | `%% … %%` | – | ✓ |
| Druckversion | `bg: print` | Klassenoption `bg` | ✓ |
| Druckfassung mit Beschnitt | `dnd-build --print`, `print: true`, `bleed: 3mm` | `\DndBleed` (geometry-Layout, TrimBox/BleedBox) | ✓ |
| Seitenumbruch | `\page` | neue Seite, Floats wandern mit | ✓ |
| Spaltenumbruch | `\column` | neue Spalte | ✓ |
| Erster Absatz ohne Einzug | automatisch nach jeder Überschrift, auch wenn erst ein Bild kommt | `\noindent` | ✓ |
| Tabelle mit Titel | Pipe-Tabelle + `Table: Titel` | `DndTable[header=…]` | ✓ |
| Tabelle mit Rahmen, Farbe, volle Breite | `> [!table\|frame wide PhbLightCyan]` | `DndFrame`, `DndTable[color=…]`, `DndWide` | ✓ |
| Teil | `# Teil I: Name {.part}` | `\part` („Teil 1: Name“) | ✓ |
| Anhang | `\appendix` in der Buch-Notiz vor dem ersten Anhang-Embed | Kapitel heißen „Anhang A: …“ | ✓ |
| Automatischer Anhang | `> [!anhang\|monster]`, `> [!anhang\|item]` | bettet verlinkte Notizen ein, siehe [Verwendung](verwendung.md#automatischer-anhang) | ✓ |
| Inhaltsverzeichnis | `toc: true` | `\tableofcontents` | ✓ |
| Initiale | `dropcap: true` | `\DndDropCapLine` | ✓ |
| Kommentarbox | `> [!note] Titel` (auch `tip`, `info`, `warning` …) | `DndComment` | ✓ |
| Regelhinweis | `> [!regel] Titel` (auch `rule`) | `DndComment` in `DmgSlateGray` | ✓ |
| Vorlesetext | `> [!descriptive]` | `DndReadAloud` | ✓ |
| Sidebar | `> [!sidebar\|float] Titel` | `DndSidebar` | ✓ |
| Zitat mit Quelle | `> [!quote]` | kursiver Block, Quelle rechts | ✓ |
| Volle Breite | `\|wide` an jedem Block | `\DndWideBegin` … `\DndWideEnd` | ✓ Standard: oben auf der nächsten Seite; mit `wide: here` an Ort und Stelle |
| Boxfarbe | `\|PhbMauve` am Block, `theme-color:`; auch die [Palette](farbpalette.md) (`PalWiese` …) | `\DndSetThemeColor` | ✓ |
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
| Titelseite mit Cover | `cover:`, `cover-logo:`, `subtitle:` | eigenes Template-Stück | ✓ |
| Copyright-Hinweis | `copyright:` | eigenes Template-Stück | ✓ |
| Logo auf der Leerseite nach dem Titel | `logo:`, `logo-text:` | eigenes Template-Stück | ✓ |
| Kapitelanfang rechts | `chapter-right: true` | Klassenoption `openright` | ✓ |
| Variablen | `$[name]` | Wert aus dem Frontmatter | ✓ |
| Icons | `:fas_dice_d20:`, `:far_…:`, `:fab_…:` | `\faIcon` (fontawesome5) | ✓ |
| Index | `[Begriff]{.idx}` | `\index`, Register am Ende | ✓ |
| Stat Block 2024 | `> [!monster\|2024 frame]` | eigenes Layout in `dnd-extras.sty` | ✓ |
| Charakterbogen | `> [!charakterbogen]` | zwei Seiten wie der Bogen im Spielerhandbuch, `dnd-extras.sty` | ✓ |
| Leerer Charakterbogen | `> [!charakterbogen\|leer]` | dieselben zwei Seiten ohne Einträge, als Kopiervorlage | ✓ |
| Raster als Kopiervorlage | `> [!raster] Titel`, `> [!raster\|14x18] Titel`, `> [!raster\|hex 1,5cm] Titel` | `\DndGrid` (TikZ), eigene Seite | ✓ |
| Rechtliches | `> [!rechtliches]`, `> [!rechtliches\|5.2.1]` | `DndComment` mit SRD-Namensnennung und Fan-Inhalt-Hinweis | ✓ |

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

Steht ein Bild allein in seinem Absatz, setzt die Toolchain es ohne Einzug zentriert in die Spalte, mit etwas Abstand zum Text darüber und darunter. Ein Bild mitten im Text bleibt, wo es ist.

Stehen auf einer Seite zwei Spaltenbilder links und rechts auf gleicher Höhe, meldet `dnd-build` das nach dem Bauen:

```
[dnd-build] Seite 15: zwei Bilder nebeneinander auf gleicher Höhe, eins im Text verschieben
```

Schieb dann eins der Bilder vor oder hinter den passenden Absatz oder mach es schmaler (`|250`). Automatisch verschiebt die Toolchain nichts, der Build läuft trotzdem durch. Platzhalter zählen nicht mit.

Erlaubte Formate: PNG, JPG, PDF. SVG und WebP kann pdfLaTeX nicht einbinden, exportiere sie vorher als PNG. Bilder werden über den Dateinamen gefunden, wie in Obsidian.

### Platzhalter für fehlende Bilder

Solange ein Bild noch fehlt, reservierst du den Platz mit einem Platzhalter. Im PDF steht ein grau schraffierter, gestrichelter Rahmen in genau der Größe, mit Art, Titel, Beschreibung und Maßen in cm. So siehst du den Umbruch schon richtig und hast die Maße für den Zeichenauftrag.

```markdown
> [!placeholder|map wide 9cm] Keller des Turms
> Grundriss, Raster 1 Feld = 5 Fuß, Bereiche 1 bis 4 nummeriert.

> [!placeholder|7cm] Goblins beim Würfeln
> Zwei Goblin-Hexer um einen umgestürzten Tisch.

> [!placeholder|8x5,5cm]
> Feste Breite × Höhe, ohne Titel.
```

| Option | Wirkung |
| --- | --- |
| `map` | Art „Karte“ statt „Bild“ |
| `7cm`, `65mm` | Höhe (Standard 6 cm) |
| `8x5,5cm` | Breite × Höhe; ohne Angabe ist der Rahmen so breit wie die Spalte |
| `wide` | über beide Spalten, wie ein Bild mit `\|wide` (Float oder mit `wide: here` an Ort und Stelle) |

Die Zeilen im Callout sind die Beschreibung (Markdown erlaubt). Mit `placeholder-list: true` in der Buch-Notiz kommt am Buchende eine Liste „Offene Bilder“ mit Art, Titel, Maßen und Seitenzahl (verlinkt). Ohne Platzhalter im Buch entfällt sie. Die Beschriftung folgt `lang`: „Bild“, „Karte“, „Offene Bilder“ bei `de`, sonst „Art“, „Map“, „Missing Art“. Beim Bauen meldet die Toolchain jeden Platzhalter im Log (`[dnd-blocks] Platzhalter: Karte „Keller des Turms“`).

Ist das Bild fertig, ersetzt du das Callout durch `![[keller.png|wide]]`. Achtung: Ein Bild wird auf die Spaltenbreite skaliert, nicht auf die Höhe des Platzhalters. Lange Beschreibungen in kleinen Rahmen laufen über den Rand.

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

> [!regel] Rettungswürfe
> Regelhinweis für Einsteiger, als Kommentarbox in eigener Farbe.

> [!sl] Was wirklich geschah
> Nur für die Spielleitung, fehlt in der Spielerfassung.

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
| `sl` | fehlt in der [Spielerfassung](verwendung.md#spielerfassung) |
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
- Mit `wide: here` bricht ein Stat Block nicht über Spalten um, sondern rückt als Ganzes in die nächste Spalte. Ist einer länger als eine Spalte, setz ihn mit `wide`.

Abschnitte im Stat Block: `### Actions`, `### Reactions`, `### Legendary Actions`, `### Lair Actions` (deutsch: `Aktionen`, `Reaktionen`, `Legendäre Aktionen`, `Hortaktionen`). Unter *Legendary Actions* werden `***Name.***`-Einträge zu legendären Aktionen.

### Stat Block 2024

Mit der Option `2024` setzt die Toolchain den Stat Block im Layout der Regeln von 2024: Initiative neben der RK, keine roten Linien zwischen den Werten, Attributstabelle mit Modifikator und Rettungswurf, Ausrüstung und HG mit EP und Übungsbonus. rpgtex kennt nur 2014, das Layout kommt aus `_toolchain/tex/dnd-extras.sty`. `frame`, `wide` und Farbe funktionieren wie oben.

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

So wird übersetzt:

- **Attributstabelle:** Eine Zelle ist `Wert` oder `Wert Rettungswurf` (`16 +5`). Den Modifikator rechnet die Toolchain aus. Ohne Rettungswurf in der Zelle gilt der Modifikator, außer die Zeile `Rettungswürfe :: Ges +5, Wei +2` (bzw. `Saving Throws :: Dex +5`) nennt einen. `16 (+3)` aus 2014er Blöcken geht auch.
- **Initiative:** Eine reine Zahl wie `+3` wird zu „+3 (13)“. Alles andere bleibt, wie du es schreibst.
- **HG:** Eine reine Zahl wie `1/2` wird zu „1/2 (EP 100; ÜB +2)“. Alles andere bleibt.
- **Labels** (englisch/deutsch, auch Kürzel): Armor Class/AC/Rüstungsklasse/RK, Initiative, Hit Points/HP/Trefferpunkte/TP, Speed/Bewegungsrate, Saving Throws/Rettungswürfe, Skills/Fertigkeiten, Vulnerabilities/Anfälligkeiten, Resistances/Resistenzen, Immunities/Immunitäten, Gear/Ausrüstung, Senses/Sinne, Languages/Sprachen, Challenge/CR/HG. Die 2014er Namen (Damage Resistances …) gehen auch, Condition Immunities hängt die Toolchain mit „;“ an die Immunitäten an.
- Gedruckt werden die Labels in der Sprache der Buch-Notiz: RK, TP, HG, EP, ÜB, RW bei `lang: de`, sonst AC, HP, CR, XP, PB, SAVE.
- Abschnitte wie bei 2014; für 2024 typisch sind `### Merkmale` (Traits) und `### Bonusaktionen` (Bonus Actions).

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

## Charakterbogen

`[!charakterbogen]` setzt einen vorgefertigten Charakter auf zwei eigene Seiten, aufgebaut wie der Bogen im Spielerhandbuch 2014: Seite 1 mit Attributen, Fertigkeiten, Kampfwerten und Merkmalen, Seite 2 mit Aussehen, Hintergrund und Zaubern. Die Grafik ist ein eigener Nachbau. Die Seiten stehen auf dem Pergamentgrund der Buchseiten, ohne Fußzeile, mit Messingrahmen. Eingetragene Werte stehen in einer Handschrift (Augie), Regeltexte wie Merkmale und Zauber in der Buchschrift. Für einen Kopierbogen ohne Hintergrund die Druckfassung bauen (`just print`).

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

Der Filter rechnet selbst: Modifikatoren, Übungsbonus aus der Stufe, Rettungswürfe, alle 18 Fertigkeiten mit Übung und Expertise, Initiative, passive Wahrnehmung, Zauberrettungswurf-SG und Zauberangriffsbonus. Angriffsboni schreibst du selbst, weil sie von der Waffe abhängen. `Initiative:` überschreibt den berechneten Wert.

Weitere Einträge der Liste: `Spieler`, `Erfahrung`, `Inspiration`, `Größe`, `Gewicht`, `Augen`, `Haut`, `Haare`, `Zauberklasse`. Münzen: KM, SM, EM, GM, PM.

Abschnitte unter `###`: Übungen und Sprachen, Ausrüstung, Persönlichkeitsmerkmale, Ideale, Bindungen, Makel, Merkmale und Fähigkeiten (Seite 1); Aussehen, Verbündete und Organisationen, Hintergrundgeschichte, Weitere Merkmale, Schätze, Zauber (Seite 2). Ein Bild oder ein `[!placeholder]` unter Aussehen wird das Porträt. Beim verschachtelten Platzhalter nur die Titelzeile schreiben, eine Beschreibungszeile landet sonst unter dem Rahmen.

Grenzen: nur deutsche Schlüssel und Beschriftungen. Die Kästen wachsen mit dem Text, zu viel Text schiebt die Spalte über die Seite. Halte Merkmale knapp und prüfe den Umbruch im PDF.

### Leerer Bogen

`> [!charakterbogen|leer]` setzt dieselben zwei Seiten ohne Einträge, zum Kopieren und Ausfüllen. Der Filter rechnet dann nichts aus: Attribute, Rettungswürfe, Fertigkeiten, Übungsbonus und Initiative bleiben leer, auf Seite 2 steht ein leerer Zauberkasten. Name und Einträge sind optional.

```markdown
> [!charakterbogen|leer]
```

## Raster

`[!raster]` setzt eine leere Seite mit Raster, etwa als Kopiervorlage für Kampfkarten oder Landkarten. Wie beim Charakterbogen hat die Seite keine Fußzeile. Ohne feste Anzahl füllt das Raster die Seite mit ganzen Feldern. Der Titel steht oben links, die Zeilen im Callout klein oben rechts.

```markdown
> [!raster] Kampfraster
> 1 Feld = 1,5 m (5 Fuß)

> [!raster|14x18] Feines Kampfraster

> [!raster|hex 1,5cm] Hexkarte
> Maßstab: 1 Feld = ______
```

| Option | Wirkung |
| --- | --- |
| `hex` | Hexraster mit flacher Oberkante statt Quadraten |
| `1in`, `2,5cm`, `15mm` | Feldgröße: Kante des Quadrats, beim Hex der Abstand zweier gegenüberliegender Seiten (Standard 1 Zoll, passend für Miniaturen) |
| `14x18` | Anzahl der Felder, Breite mal Höhe. Die Felder werden so groß, wie es auf die Seite passt. Zusammen mit einer Feldgröße (`14x18 1cm`) gilt diese, zu große Felder werden verkleinert |

## Rechtliches

`[!rechtliches]` (auch `legal`) setzt den Standardtext: die Namensnennung für das SRD und den Hinweis auf die Richtlinie für Fan-Inhalte. Als Werktitel steht dort `title:` aus der Buch-Notiz.

```markdown
> [!rechtliches]

> [!rechtliches|5.2.1]
> Titelbild: Mira Kessel, CC BY 4.0
```

| Option | Wirkung |
| --- | --- |
| `5.1` | Namensnennung für SRD 5.1 (Standard) |
| `5.2.1` | Namensnennung für SRD 5.2.1 |
| `5.1 5.2.1` | beide, für Bücher mit Material aus beiden Versionen |
| `nur-srd` | ohne den Absatz zum Fan-Inhalt, kombinierbar: `[!rechtliches\|5.2.1 nur-srd]` |

Nutzt dein Buch nur eigenes und SRD-Material, nimm `nur-srd`: Laut Seite 1 des SRD darf ein Werk neben der Namensnennung keine weitere Zuschreibung zu Wizards enthalten.

Eigene Zeilen im Callout stehen unter dem Standardtext. Der Text ist immer deutsch, auch mit `lang: en`.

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

- **`wide` im Standardmodus ist ein Float.** Breite Blöcke, Tabellen und Bilder erscheinen oben auf der nächsten Seite (oder auf einer eigenen Seite, wenn sie sehr groß sind), nicht genau an der Stelle im Text. Ein Versuch mit `strip` (an Ort und Stelle im nativen Zweispaltensatz) hat Text überdeckt, sobald darüber Bilder oder Stat Blocks standen.
- **Kapitelanfang leert die Float-Warteschlange.** Steht ein breiter Block kurz vor dem Kapitelende, landet er allein auf einer Seite vor dem nächsten Kapitel.

### `wide` an Ort und Stelle: `wide: here`

Mit `wide: here` in der Buch-Notiz landen breite Blöcke genau dort, wo sie im Text stehen, wie in Homebrewery. Dafür setzt die Toolchain den Text anders: einspaltige Seite, Spalten mit `multicols`. Vor einem breiten Block gleicht sie die Spalten aus, setzt den Block über die volle Breite und beginnt darunter neue Spalten. Der Beispiel-Vault baut das Abenteuer in beiden Modi (`books/turm-der-asche.md` und `books/turm-der-asche-here.md`).

Was sich dabei ändert:

- **Kein `float` bei der Sidebar.** `[!sidebar|float]` steht an Ort und Stelle statt unten in der Spalte (`multicols` kennt keine Spalten-Floats).
- **Kommentarboxen, Vorlesetext und Sidebars brechen nicht um.** tcolorbox schätzt den Platz in `multicols` falsch und würde sonst vor der Box die Spalte wechseln. Eine sehr lange Box ragt deshalb unten aus der Spalte; teile sie dann auf. Stat Blocks brechen weiter um.
- **Ausgeglichene Spalten am Kapitelende und vor breiten Blöcken.** Ist rechts ein großer Block, der nicht umbricht (Tabelle, Bild), bleibt links Platz frei.
- **Ein breiter Block, der nicht mehr auf die Seite passt,** rutscht auf die nächste; der Rest der Seite bleibt leer (die Seiten werden nicht auf volle Höhe gestreckt).
- `\column` wechselt die Spalte, `\page` schließt die Spalten und beginnt eine neue Seite.

Empfehlung: Standardmodus für lange Bücher mit vielen Boxen, `wide: here`, wenn eine Karte oder ein Stat Block genau an seiner Textstelle stehen muss. Prüf das PDF danach einmal durch.

## Bewusst nicht unterstützt

Diese Homebrewery-Features gibt es nur, weil Homebrewery im Browser mit HTML und CSS rendert. In LaTeX haben sie kein sinnvolles Gegenstück:

- Watercolor-Flecken und andere Dekor-Grafiken (`{{watercolor…}}`)
- Absolute Positionierung (`{position:absolute,top:20px}`)
- Seitennummern und Fußzeilen pro Seite einzeln steuern (rpgtex setzt beides automatisch aus dem Kapitel)
- Rune-Schriften
- Homebrewery-`{{…}}`-Blöcke direkt: Obsidian würde sie nur als Rohtext zeigen; nimm die Callout-Schreibweise.
