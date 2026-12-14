# Verwendung

So wird aus deinem Vault ein Buch. Alle Beispiele stammen aus dem Beispiel-Vault [`examples/vault`](../examples/vault).

## Grundidee

- Du schreibst **normale Obsidian-Notizen**: ein Kapitel, ein Monster, ein Zauber, ein NSC pro Notiz.
- Eine **Buch-Notiz** legt fest, was in welcher Reihenfolge ins PDF kommt. Sie besteht aus Frontmatter und Embeds.
- Die Toolchain löst die Embeds auf, übersetzt Callouts und Homebrewery-Syntax in [rpgtex](https://github.com/rpgtex/DND-5e-LaTeX-Template)-Befehle und setzt alles mit LaTeX.

```text
mein-vault/
├─ .obsidian/                    ← markiert die Vault-Wurzel
├─ books/turm-der-asche.md       ← Buch-Notiz
├─ adventures/turm-der-asche/    ← Kapitel
├─ bestiary/  spells/  items/  npcs/  locations/
└─ assets/                       ← Bilder und Karten
```

Die Ordnernamen sind frei. Dateien werden wie in Obsidian **über den Dateinamen** gefunden, egal in welchem Ordner sie liegen. Darum muss jeder Name im Vault eindeutig sein, sonst bricht der Build mit einer Liste der doppelten Dateien ab. Ordner und Dateien, deren Name mit `.` oder `_` beginnt, werden ignoriert.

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
| `toc` | `true` | Inhaltsverzeichnis im rpgtex-Stil, nach der Titelseite | ✓ |
| `dropcap` | `true`, `false` | Initiale und Kapitälchen-Zeile am ersten Absatz jedes Kapitels | ✓ |
| `placeholder-list` | `true` | Liste „Offene Bilder“ am Buchende, siehe [Layout-Features](layout-features.md#platzhalter-für-fehlende-bilder) | ✓ |
| `theme-color` | rpgtex-Farbname, z. B. `PhbLightGreen` | Grundfarbe aller Boxen und Tabellen | ✓ |
| `wide` | `here` | Breite Blöcke an Ort und Stelle statt oben auf der nächsten Seite, siehe [Layout-Features](layout-features.md#wide-an-ort-und-stelle-wide-here) | ✓ |
| `cover`, `subtitle` | Bilddatei, Text | Titelseite: Coverbild randlos, Titel und Untertitel oben, Autor unten. Das Bild wird wie ein Embed über den Dateinamen gefunden. Ohne `cover` gibt es eine schlichte Titelseite. | ✓ |
| beliebige weitere | Text | Variablen für `$[name]` im Text, auch in eingebetteten Notizen | ✓ |

Frontmatter in eingebetteten Notizen (Kapitel, Monster …) wird ignoriert. Dort kannst du Tags und eigene Felder für Obsidian pflegen.

## Bauen

```sh
just pdf books/turm-der-asche.md          # ein Buch
just pdf 'books/*.md'                     # alle Bücher
DND_OUT=pdf just pdf books/*.md           # anderer Ausgabeordner
```

Im Ausgabeordner (Standard `_build/`) liegen danach `<buch>.pdf` und `<buch>.tex`. Das `.tex` ist nützlich, wenn etwas nicht so aussieht wie erwartet: Dort siehst du, welche rpgtex-Befehle erzeugt wurden.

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

## Was nicht ins PDF kommt

- `%% Notizen für die Spielleitung %%`, auch über mehrere Zeilen
- `#tags` im Text
- Block-IDs wie `^drache-frei` (das Sprungziel bleibt erhalten)
- Frontmatter eingebetteter Notizen

## Fehler finden

| Meldung | Ursache |
| --- | --- |
| `[obsidian] Embed nicht gefunden: …` | Notiz- oder Abschnittsname falsch geschrieben |
| `[obsidian] Name nicht eindeutig: …` | Zwei Dateien mit gleichem Namen im Vault |
| `[obsidian] Zyklische Einbettung: …` | Notizen betten sich gegenseitig ein |
| `[dnd-blocks] Monster '…': unbekannter Wert '…'` | Tippfehler in einem Stat-Block-Label vor den Aktionen (Liste der Labels in den Layout-Features) |
| `[dnd-blocks] Variable nicht im Frontmatter …` | `$[name]` ohne passenden Schlüssel in der Buch-Notiz |
| `! LaTeX Error …` | Im `.tex` an der genannten Zeile nachsehen; oft rohes LaTeX in einer Notiz |

Mit `DND_STRICT=1` (z. B. `DND_STRICT=1 just pdf books/abenteuer.md`) bricht der Build bei jeder `[obsidian]`- und `[dnd-blocks]`-Warnung ab statt ein PDF mit Lücken zu bauen. Die CI nutzt das.

Wie die einzelnen Layout-Elemente geschrieben werden, steht in [Layout-Features](layout-features.md).
