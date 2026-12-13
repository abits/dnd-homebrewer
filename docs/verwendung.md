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
| `lang` | `de`, `en`, `fr`, `es`, `it`, `pt`, `ru`, `ja` | Silbentrennung und Begriffe im Stat Block („Rüstungsklasse“) | ✓ |
| `bg` | `full`, `print`, `none` | Pergament-Hintergrund und Fußzeilen-Grafik; `print` ist die druckerfreundliche Variante | ✓ |
| `toc` | `true` | Inhaltsverzeichnis im rpgtex-Stil | Phase 2 |
| `dropcap` | `true`, `false` | Initiale am ersten Absatz jedes Kapitels | Phase 2 |
| `theme-color` | rpgtex-Farbname, z. B. `PhbLightGreen` | Grundfarbe aller Boxen und Tabellen | Phase 2 |
| `cover`, `subtitle` | Bilddatei, Text | Titelseite mit Coverbild | Phase 4 |
| beliebige weitere | Text | Variablen für `$[name]` im Text | Phase 4 |

Frontmatter in eingebetteten Notizen (Kapitel, Monster …) wird ignoriert. Dort kannst du Tags und eigene Felder für Obsidian pflegen.

## Bauen

```sh
just pdf books/turm-der-asche.md          # ein Buch
just pdf 'books/*.md'                     # alle Bücher
DND_OUT=pdf just pdf books/*.md           # anderer Ausgabeordner
```

Im Ausgabeordner (Standard `_build/`) liegen danach `<buch>.pdf` und `<buch>.tex`. Das `.tex` ist nützlich, wenn etwas nicht so aussieht wie erwartet: Dort siehst du, welche rpgtex-Befehle erzeugt wurden.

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
| `! LaTeX Error …` | Im `.tex` an der genannten Zeile nachsehen; oft rohes LaTeX in einer Notiz |

Mit `DND_STRICT=1` (z. B. `DND_STRICT=1 just pdf books/abenteuer.md`) bricht der Build bei jeder `[obsidian]`-Warnung ab statt ein PDF mit Lücken zu bauen. Die CI nutzt das.

Wie die einzelnen Layout-Elemente geschrieben werden, steht in [Layout-Features](layout-features.md).
