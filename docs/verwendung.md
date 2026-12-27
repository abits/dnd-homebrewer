# Verwendung

So wird aus deinem Vault ein Buch. Alle Beispiele stammen aus dem Beispiel-Vault [`examples/vault`](../examples/vault).

## Grundidee

- Du schreibst **normale Obsidian-Notizen**: ein Kapitel, ein Monster, ein Zauber, ein NSC pro Notiz.
- Eine **Buch-Notiz** legt fest, was in welcher Reihenfolge ins PDF kommt. Sie besteht aus Frontmatter und Embeds.
- Die Toolchain löst die Embeds auf, übersetzt Callouts und Homebrewery-Syntax in [rpgtex](https://github.com/rpgtex/DND-5e-LaTeX-Template)-Befehle und setzt alles mit LaTeX.

```text
mein-vault/
├─ .obsidian/                    ← markiert die Vault-Wurzel (darf leer sein)
├─ books/turm-der-asche.md       ← Buch-Notiz
├─ adventures/turm-der-asche/    ← Kapitel
├─ bestiary/  spells/  items/  npcs/  locations/
└─ assets/                       ← Bilder und Karten
```

Die Ordnernamen sind frei. Dateien werden wie in Obsidian **über den Dateinamen** gefunden, egal in welchem Ordner sie liegen. Darum muss jeder Name im Vault eindeutig sein, sonst bricht der Build mit einer Liste der doppelten Dateien ab. Ordner und Dateien, deren Name mit `.` oder `_` beginnt, werden ignoriert. Wer ohne Obsidian schreibt, findet den Ablauf unter [Ohne Obsidian](ohne-obsidian.md).

## Die Buch-Notiz

```markdown
---
title: Der Turm der Asche
author: Christoph
lang: de
bg: full
---

# Teil I: Das Dorf {.part}

![[01 Einleitung]]

![[02 Aschenfurt]]
```

### Frontmatter-Optionen

| Schlüssel | Werte | Wirkung | Status |
| --- | --- | --- | --- |
| `title` | Text | Titel auf der Titelseite | ✓ |
| `author` | Text oder Liste | Autor(en) auf der Titelseite | ✓ |
| `lang` | `de`, `en` (auch `fr`, `es`, `it`, `pt`, `ru`) | Sprache des ganzen Templates, siehe [Sprache](#sprache) | ✓ |
| `bg` | `full`, `print`, `none` | Pergament-Hintergrund und Fußzeilen-Grafik; `print` ist die druckerfreundliche Variante | ✓ |
| `print` | `true` | Druckfassung: `bg: print` plus Beschnitt, siehe [Druckfassung](#druckfassung) | ✓ |
| `bleed` | Länge, z. B. `3mm`, `0.125in` | Beschnitt der Druckfassung (Standard `3mm`) | ✓ |
| `toc` | `true` | Inhaltsverzeichnis im rpgtex-Stil, nach der Titelseite | ✓ |
| `dropcap` | `true`, `false` | Initiale und Kapitälchen-Zeile am ersten Absatz jedes Kapitels | ✓ |
| `chapter-right` | `true` | Inhaltsverzeichnis, Kapitel, Anhänge und Charakterbögen beginnen immer auf einer ungeraden (rechten) Seite, bei Bedarf mit einer Leerseite davor. Nach der Titelseite ist das immer der Fall | ✓ |
| `placeholder-list` | `true` | Liste „Offene Bilder“ am Buchende, siehe [Layout-Features](layout-features.md#platzhalter-für-fehlende-bilder) | ✓ |
| `theme-color` | rpgtex-Farbname, z. B. `PhbLightGreen` | Grundfarbe aller Boxen und Tabellen | ✓ |
| `wide` | `here` | Breite Blöcke an Ort und Stelle statt oben auf der nächsten Seite, siehe [Layout-Features](layout-features.md#wide-an-ort-und-stelle-wide-here) | ✓ |
| `cover`, `subtitle` | Bilddatei, Text | Titelseite: Coverbild randlos, Titel und Untertitel oben, Autor unten. Das Bild wird wie ein Embed über den Dateinamen gefunden. Ohne `cover` gibt es eine schlichte Titelseite. | ✓ |
| `copyright` | Text, z. B. `© 2026 Name` | Kleiner Copyright-Hinweis: mit `chapter-right` unten auf der Leerseite nach der Titelseite, zentriert, sonst am Fuß der letzten Seite | ✓ |
| `cover-logo` | Bilddatei | Schriftzug oder Logo auf der Titelseite über dem Titel, halb so breit wie die Seite. Der Titel rückt dafür etwas nach unten. Braucht `cover`. Am besten ein helles PNG mit durchsichtigem Hintergrund | ✓ |
| `logo` | Bilddatei | Schriftzug oder Logo auf der Leerseite nach der Titelseite, mittig, auf dem oberen goldenen Schnitt, halb so breit wie die Seite. Braucht `chapter-right: true`. Am besten ein PNG mit durchsichtigem Hintergrund | ✓ |
| `logo-text` | Text oder Liste, z. B. `[Neue Reihe, Modul 1]` | Text zentriert unter dem `logo`, jeder Listeneintrag in einer eigenen Zeile. Logo und Text sitzen dann zusammen auf dem goldenen Schnitt. Geht auch ohne `logo`, braucht aber `chapter-right: true` | ✓ |
| beliebige weitere | Text | Variablen für `$[name]` im Text, auch in eingebetteten Notizen | ✓ |

Frontmatter in eingebetteten Notizen (Kapitel, Monster …) wird ignoriert. Dort kannst du Tags und eigene Felder für Obsidian pflegen.

## Vorlagen

Das [Startpaket](installation.md#startpaket-für-einen-neuen-vault) bringt im Ordner `_vorlagen/` je eine Vorlage für Buch, Kapitel, Monster (2014 und 2024), Zauber, Gegenstand, Talent und NSC mit. So fügst du sie in Obsidian ein:

1. Neue Notiz anlegen und so nennen wie das Monster oder den Zauber.
2. Befehlspalette öffnen, *Vorlagen: Vorlage einfügen* wählen. `{{title}}` wird durch den Namen der Notiz ersetzt.

Dahinter steckt das mitgelieferte Plugin [Vorlagen](https://obsidian.md/help/plugins/templates) (*Einstellungen → Core-Plugins*). Für einen vorhandenen Vault kopierst du den Ordner [`_vorlagen`](../examples/start/_vorlagen) und trägst ihn dort als Vorlagenordner ein. Die Toolchain überspringt Ordner mit `_` am Anfang, die Vorlagen landen also nie im Buch.

## Bauen

```sh
just pdf books/turm-der-asche.md          # ein Buch
just pdf 'books/*.md'                     # alle Bücher
DND_OUT=pdf just pdf books/*.md           # anderer Ausgabeordner
```

Im Ausgabeordner (Standard `_build/`) liegen danach `<buch>.pdf` und `<buch>.tex`. Das `.tex` ist nützlich, wenn etwas nicht so aussieht wie erwartet: Dort siehst du, welche rpgtex-Befehle erzeugt wurden.

Leerzeichen im Pfad sind erlaubt, der Pfad steht dann in Anführungszeichen. Im Namen des PDFs werden sie zu Bindestrichen (`Mein Buch.md` → `Mein-Buch.pdf`). `title` und `author` stehen auch in den Dokumenteigenschaften des PDFs.

### Einzelne Notiz bauen

```sh
just notiz books/turm-der-asche.md "adventures/turm-der-asche/03 Der Turm.md"
dnd-build --buch books/turm-der-asche.md bestiary/Goblin-Hexer.md               # ohne just
dnd-build --watch --buch books/turm-der-asche.md bestiary/Goblin-Hexer.md       # Live-Vorschau
```

Baut nur diese Notiz als PDF, mit Sprache, Farben und Variablen aus der Buch-Notiz, aber ohne Titelseite und Inhaltsverzeichnis. Praktisch, um ein Monster oder ein Kapitel schnell anzusehen. Kapitel zählen dabei immer ab 1, und Links auf Notizen, die nicht in diesem PDF stehen, erscheinen ohne Seitenzahl.

### Sprache

`lang:` in der Buch-Notiz schaltet alles um, was die Toolchain und rpgtex selbst ins PDF schreiben. Ohne `lang` gilt Englisch.

| | `lang: de` | `lang: en` |
| --- | --- | --- |
| Überschriften | Kapitel 1, Teil 1, Inhaltsverzeichnis, Index | Chapter 1, Part 1, Contents, Index |
| Stat Block 2014 | Rüstungsklasse, Trefferpunkte, Herausforderungsgrad, EP, Übungsbonus | Armor Class, Hit Points, Challenge, XP, Proficiency Bonus |
| Stat Block 2024 | RK, TP, HG, EP, ÜB, RW | AC, HP, CR, XP, PB, SAVE |
| Zauber | Zeitaufwand, Reichweite, Komponenten, Wirkungsdauer | Casting Time, Range, Components, Duration |
| Querverweise | „(S. 12)“ | „(p. 12)“ |
| Fehlende Embeds | [Fehlt: …] | [Missing: …] |
| Silbentrennung (babel-Trennmuster), Anführungszeichen | deutsch („Kon-sti-tu-ti-ons-ret-tungs-wurf“) | englisch |

Fehlen die Trennmuster einer Sprache (lokale TeX-Installation ohne `hyphen-german`), setzt LaTeX ohne Silbentrennung. `dnd-build` warnt dann, mit `DND_STRICT=1` bricht es ab. Das Docker-Image bringt Deutsch und Englisch mit.

Labels in deinen Notizen (z. B. `**Armor Class** ::` oder `**Rüstungsklasse** ::`) darfst du in beiden Sprachen schreiben, gedruckt wird immer in der Sprache des Buchs. Dein eigener Text wird nicht übersetzt.

Dasselbe Buch in der anderen Sprache bauen, ohne die Notiz zu ändern:

```sh
DND_LANG=en DND_OUT=_build/en just pdf books/turm-der-asche.md
```

In der GitHub Action geht das mit `lang: en` unter `with:`. Die anderen Sprachen, die rpgtex kennt (`fr`, `es`, `it`, `pt`, `ru`), übersetzen nur die rpgtex-Begriffe; die Texte der Toolchain bleiben dort Englisch.

### Druckfassung

```sh
just print books/turm-der-asche.md           # → _build/turm-der-asche-print.pdf
dnd-build --print books/turm-der-asche.md    # ohne just
```

Die Druckfassung ist für die Druckerei (Copyshop, Online-Druck, Print-on-Demand) und unterscheidet sich vom Bildschirm-PDF so:

- **Ohne Pergament-Hintergrund** (`bg=print`), das spart Toner und sieht auf weißem Papier sauberer aus. Die Fußzeilen-Grafik bleibt.
- **Beschnitt**: Das Papier ist rundum 3 mm größer, die Seite sitzt in der Mitte. Was bis an den Seitenrand reicht (Coverbild, Fußzeilen-Grafik, bei `bg: full` auch der Hintergrund), läuft in den Beschnitt, damit nach dem Schneiden kein weißer Blitzer bleibt.
- Im PDF stehen **TrimBox** (Endformat) und **BleedBox** (mit Beschnitt). Daran erkennt die Druckerei, wo geschnitten wird. Schnittmarken gibt es keine; die meisten Druckereien wollen sie nicht.

Das Endformat bleibt US Letter (216 × 279 mm), wie bei rpgtex. Viele Druckereien verlangen 3 mm Beschnitt, Print-on-Demand-Dienste für Rollenspiele oft 0,125 Zoll; das stellst du in der Buch-Notiz mit `bleed: 0.125in` ein. Wer immer nur die Druckfassung will, schreibt `print: true` ins Frontmatter. `DND_PRINT=1` wirkt wie `--print`, in der GitHub Action heißt es `print: true`.

### Spielerfassung

```sh
just spieler books/turm-der-asche.md           # → _build/turm-der-asche-spieler.pdf
dnd-build --spieler books/turm-der-asche.md    # ohne just
```

Dasselbe Buch, aber ohne alles, was nur die Spielleitung wissen soll. Das markierst du so:

| Schreibweise | Fehlt in der Spielerfassung |
| --- | --- |
| `> [!sl] Falltür` | diese Box. In der normalen Fassung ist sie eine Kommentarbox in eigener Farbe |
| `> [!table\|sl]`, `> [!placeholder\|map sl]` | dieser Block; `sl` geht als Option an jedem Callout |
| `## Das Geheimnis {.sl}` | der ganze Abschnitt samt Unterabschnitten und Embeds, bis zur nächsten gleichrangigen Überschrift, höchstens bis zum Ende dieser Notiz |
| `![[karte-sl.png\|sl]]`, `\|wide sl` | dieses Bild oder diese eingebettete Notiz. Für die Spieler bettest du daneben die Karte ohne Geheimtüren ein |

**Ohne Markierung fehlen** alle `[!monster]`-Blöcke, eingebettete Monster-Notizen (samt Bild und Text) und der automatische Anhang. Links auf Weggelassenes werden zu normalem Text. Nummerierte Bereiche zählen weiter, die Nummern passen also zur Karte der Spielleitung. Einen Titel wie `# Bestiarium` markierst du mit `{.sl}`, sonst bleibt eine leere Überschrift.

Alles andere steht drin, auch Kapiteltexte mit Auflösungen. Darum listet `dnd-build` nach jedem Bau die Überschriften und Bilder der Spielerfassung auf. **Lies die Liste und das PDF durch, bevor du es weitergibst.** Auch ein Linktext oder eine Überschrift kann etwas verraten. `just check` mit `DND_SPIELER=1` zeigt die Liste ohne PDF.

### Mehrere Fassungen auf einmal

```sh
just alle books/turm-der-asche.md
dnd-build --fassungen "bildschirm spieler" books/turm-der-asche.md
```

Mögliche Fassungen sind `bildschirm` (`<buch>.pdf`), `druck` (`<buch>-print.pdf`) und `spieler` (`<buch>-spieler.pdf`). In der GitHub Action heißt es `fassungen: bildschirm druck spieler`.

### Live-Vorschau

```sh
just watch books/turm-der-asche.md          # lokal
just docker-watch books/turm-der-asche.md   # im Container
dnd-build --watch books/turm-der-asche.md   # ohne just
```

Baut das Buch einmal und danach jedes Mal neu, wenn du im Vault eine Notiz oder ein Bild speicherst (`.md`, `.png`, `.jpg`, `.pdf`). Beenden mit Strg+C. Ein fehlerhafter Build beendet die Vorschau nicht, die Meldung steht im Terminal, und der nächste Speichervorgang baut wieder.

Am bequemsten: Obsidian links, das PDF rechts in einem Viewer, der Änderungen selbst neu lädt (z. B. Skim auf macOS mit „Auto-Reload“, SumatraPDF auf Windows, Okular oder Evince auf Linux). Ein Neubau dauert beim Beispielbuch einige Sekunden.

Die Vorschau fragt einmal pro Sekunde den ganzen Vault ab, statt auf Dateisystem-Ereignisse zu warten. Das braucht kein Zusatztool und funktioniert auch im Container, wenn der Vault von macOS oder Windows eingebunden ist. Ordner, die mit `.` oder `_` beginnen, und der Ausgabeordner werden ignoriert. Löschst du eine Datei, baut erst die nächste Änderung neu.

## Embeds und Links

| Obsidian | Ergebnis im PDF |
| --- | --- |
| `![[Kapitel 2]]` | Ganze Notiz wird eingefügt, Embeds darin werden ebenfalls aufgelöst |
| `![[Gerüchte#Gerüchte in der Taverne]]` | Nur dieser Abschnitt, bis zur nächsten gleichrangigen Überschrift |
| `![[03 Der Turm#^drache-frei]]` | Nur der Absatz, der mit `^drache-frei` endet |
| `Text ![[Amulett der Glut]] Text` | Embed mitten im Absatz: Der Absatz wird an dieser Stelle geteilt |
| `[[Goblin-Hexer]]` | Verweis mit Seitenzahl „Goblin-Hexer (S. 14)“, wenn die Notiz im Buch vorkommt, sonst nur der Text |
| `[[02 Aschenfurt#Rabenkreuz\|Rabenkreuz]]` | Verweis auf den Abschnitt, mit eigenem Linktext |

Wird dieselbe Notiz mehrmals eingebettet, erscheint sie mehrmals; Verweise zeigen auf das erste Vorkommen. Ein Embed, der sich selbst (auch über Umwege) einbettet, bricht den Build ab. Fehlt eine Notiz, steht im PDF **[Fehlt: Name]** und im Build-Log eine Warnung.

### Automatischer Anhang

Verlinkte Monster und Gegenstände musst du nicht einzeln einbetten. Setz im Anhang eine Box dorthin, wo sie stehen sollen:

```markdown
# Bestiarium

> [!anhang|monster]

# Magische Gegenstände

> [!anhang|item]
```

Schreibst du irgendwo im Buch `[[Goblin-Hexer]]`, landet der Stat Block im Bestiarium, und der Link bekommt die Seitenzahl. Alles steht alphabetisch nach Dateiname. Die Überschriften schreibst du selbst, Text in der Box wird nicht gedruckt.

- **Nur Links zählen.** Ein fett geschriebener Name ohne `[[…]]` zieht nichts nach.
- **Keine Dopplung.** Was du schon mit `![[…]]` eingebettet hast, kommt nicht noch einmal. Willst du es trotzdem auch im Anhang, bette es dort von Hand ein.
- **Auch über Umwege.** Verlinkt ein Monster im Anhang ein weiteres Monster, kommt das ebenfalls dazu.
- **Was als Monster gilt:** eine Notiz mit `> [!monster]` (bzw. `> [!item]`) vor der ersten Überschrift. Sie wird ganz eingebettet, samt Bild und Text. Ein Kapitel mit einem Stat Block mittendrin zählt nicht.

Ohne Anhang-Box ändert sich nichts.

## SRD-Monster und Zauber importieren

`scripts/srd-import.py` lädt das [deutsche SRD 5.2.1](https://www.dndbeyond.com/srd) (PDF) und macht daraus Notizen: 330 Monster, 339 Zauber und vier Wertekästen, die zu Zaubern gehören. Du brauchst nur [uv](https://docs.astral.sh/uv/). Im eigenen Vault ausführen, nicht in diesem Repo:

```sh
cd mein-vault
uv run https://raw.githubusercontent.com/abits/dnd-homebrewer/main/scripts/srd-import.py
```

```text
mein-vault/
├─ bestiary/srd/Goblinkrieger.md    ← [!monster|2024 frame]
├─ spells/srd/Feuerball.md          ← [!spell]
└─ SRD-Lizenz.md                    ← Pflicht-Quellenangabe
```

Danach bettest du sie ein wie eigene Notizen: `![[Goblinkrieger]]`.

- **Quellenangabe:** Das SRD steht unter CC BY 4.0. Wenn du ein PDF oder den Vault mit SRD-Texten weitergibst, muss die Quellenangabe dabei sein. Am einfachsten `![[SRD-Lizenz]]` ans Ende der Buch-Notiz setzen.
- **Eigene Notizen sind sicher:** Ist ein Name im Vault schon vergeben, lässt das Skript diese Notiz aus und meldet sie. `--force` überschreibt nur früher importierte Notizen, also auch deine Änderungen daran.
- **Namen:** Ein Doppelpunkt wird im Dateinamen zum Strich (`Wort der Macht - Tod`). `Rieseninsekt` ist der Zauber, `Rieseninsekt (Monster)` sein Wertekasten.
- `--pdf datei.pdf` nimmt ein schon geladenes PDF. Andere Versionen und Sprachen des SRD gehen nicht.

## Was nicht ins PDF kommt

- `%% Notizen für die Spielleitung %%`, auch über mehrere Zeilen
- `#tags` im Text
- Block-IDs wie `^drache-frei` (das Sprungziel bleibt erhalten)
- Frontmatter eingebetteter Notizen

## Fehler finden

### Prüfen ohne Bauen

```sh
just check books/turm-der-asche.md
dnd-build --check books/turm-der-asche.md
```

Liest das Buch samt aller Embeds, baut aber kein PDF, und listet alle Probleme auf einmal auf statt beim ersten abzubrechen:

```text
==> books/turm-der-asche.md
adventures/03 Der Turm.md:5: [obsidian] Bild nicht gefunden: karte-keller.png
adventures/02 Aschenfurt.md:12: [obsidian] Link-Ziel nicht gefunden: [[Goblin-Hexr]]
adventures/02 Aschenfurt.md:20: [obsidian] Abschnitt nicht gefunden: [[03 Der Turm#Archiv]]
adventures/01 Einleitung.md:9: [dnd-blocks] Variable nicht im Frontmatter der Buch-Notiz: $[ort]
bestiary/Goblin-Hexer.md:7: [dnd-blocks] Unbekannter Block [!monstr], meintest du [!monster]?
5 Problem(e) gefunden.
```

Geprüft werden Embeds, Bilder, Links (Notiz und Abschnitt bzw. `^block`, auch auf Notizen, die nicht im Buch stehen), Variablen, Stat-Block-Labels und Tippfehler in Blocknamen. Platzhalter zählen nicht als Fehler. Der Exit-Code ist 1, wenn etwas gefunden wurde; so taugt `--check` für die CI oder einen Git-Hook. Dauert Sekunden, weil LaTeX nicht läuft. Mit `--watch --check` prüft es bei jedem Speichern.

### Prüfung vor der Veröffentlichung

```sh
just release books/turm-der-asche.md
dnd-build --release books/turm-der-asche.md
```

Prüft alles wie `--check` und meldet zusätzlich:

- offene Platzhalter
- fehlenden `title` oder `author` in der Buch-Notiz
- Texte aus dem SRD 5.2.1 ohne Quellenangabe, also ohne `> [!rechtliches|5.2.1]` und ohne `![[SRD-Lizenz]]`. Erkannt werden nur Notizen aus dem [SRD-Import](#srd-monster-und-zauber-importieren), selbst abgetippte Texte nicht.

In der GitHub Action heißt es `release: true`.

## Abenteuer veröffentlichen

Mit dem Workflow [`veroeffentlichen.yml`](../examples/start/.github/workflows/veroeffentlichen.yml) aus dem Startpaket genügt ein Tag im Vault-Repo:

```sh
git tag v1.0 && git push origin v1.0
```

GitHub prüft das Buch, baut Bildschirm-, Druck- und Spielerfassung mit „Version 1.0“ auf der Titelseite und legt einen Release-**Entwurf** mit den PDFs an. Findet die Prüfung etwas, entsteht kein Entwurf. Du liest die PDFs durch und klickst unter *Releases* auf *Publish release*. In einem privaten Repo sehen das Release nur Leute mit Zugriff auf das Repo.

Soll die Fassung für die Spielleitung nicht öffentlich werden, nimm im Workflow `bildschirm druck` aus der letzten `fassungen`-Zeile. Bei einem öffentlichen Repo sind die Notizen selbst aber ohnehin lesbar.

Die Version setzt du sonst mit `DND_VERSION=v1.0` oder in der Action mit `version: v1.0`. Im Text steht sie als `$[version]`, dann überschreibt sie ein `version:` im Frontmatter.

Nicht geprüft werden Links innerhalb derselben Notiz (`[[#Abschnitt]]`).

Vorn stehen Datei und Zeile, sofern sich die Stelle im Text finden lässt. Kommt derselbe Fehler mehrmals vor, nennt jede Meldung die nächste Stelle. Bei einigen Fehlern im Aufbau eines Blocks (etwa einem Monster ohne Namen) fehlt die Angabe.

### Meldungen

| Meldung | Ursache |
| --- | --- |
| `[obsidian] Embed nicht gefunden: …` | Notiz- oder Abschnittsname falsch geschrieben |
| `[obsidian] Link-Ziel nicht gefunden: [[…]]` | Link auf eine Notiz, die es im Vault nicht gibt. Im PDF steht nur der Linktext |
| `[obsidian] Abschnitt nicht gefunden: [[…]]` | Notiz gibt es, die Überschrift oder `^block`-ID darin nicht |
| `[obsidian] Anhang-Box braucht monster oder item …` | Nach `[!anhang\|` steht etwas anderes oder nichts |
| `[obsidian] Name nicht eindeutig: …` | Zwei Dateien mit gleichem Namen im Vault |
| `[obsidian] Zyklische Einbettung: …` | Notizen betten sich gegenseitig ein |
| `[dnd-blocks] Monster '…': unbekannter Wert '…'` | Tippfehler in einem Stat-Block-Label vor den Aktionen (Liste der Labels in den Layout-Features) |
| `[dnd-blocks] Unbekannter Block [!…], meintest du [!…]?` | Tippfehler im Blocknamen, der Block wird sonst zur Kommentarbox. Gemeldet werden nur Namen, die einem Block der Toolchain sehr ähnlich sind; eigene Callouts wie `[!wetter]` bleiben ohne Meldung Kommentarboxen |
| `Datei nicht gefunden: …` | Der Pfad im Aufruf stimmt nicht; bei Leerzeichen im Namen in Anführungszeichen setzen |
| `[dnd-blocks] Variable nicht im Frontmatter …` | `$[name]` ohne passenden Schlüssel in der Buch-Notiz |
| `! LaTeX Error …` | Im `.tex` an der genannten Zeile nachsehen; oft rohes LaTeX in einer Notiz |

Mit `DND_STRICT=1` (z. B. `DND_STRICT=1 just pdf books/abenteuer.md`) bricht der Build bei jeder `[obsidian]`- und `[dnd-blocks]`-Warnung ab statt ein PDF mit Lücken zu bauen. Die CI nutzt das.

Wie die einzelnen Layout-Elemente geschrieben werden, steht in [Layout-Features](layout-features.md).

## Teststrecke mit Obsidian

Für die Arbeit an der Toolchain selbst: `just test-obsidian` öffnet Kopien von `examples/start` und `examples/vault` in der echten Obsidian-App, ohne Bildschirm und mit eigenem Profil. Die CI führt das bei jedem Pull Request aus. Geprüft wird:

- Obsidian löst alle Links und Embeds auf.
- Jede Notiz erscheint in der Leseansicht richtig: Callouts mit den Farben aus dem Snippet, Bilder, Embeds, keine Markdown-Reste.
- Jede Vorlage lässt sich über *Vorlage einfügen* einsetzen, `{{title}}` wird ersetzt.

Aus den eingefügten Vorlagen baut die CI danach ein PDF. Die Screenshots liegen lokal in `_build/obsidian/screenshots/` und in der CI als Artefakt `obsidian-screenshots`. Lokal brauchst du Linux (x86_64), Node und `xvfb`. Die Obsidian-Version ist in `tests/obsidian.sh` festgelegt, samt Prüfsumme.
