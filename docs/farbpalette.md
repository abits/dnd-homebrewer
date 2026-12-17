# Farbpalette und Schriften

Abgeleitet aus den Original-Quellbüchern (DMG, Monster Manual, Spielerhandbuch 2014, Phandelver and Below 2023): Farben per k-means über rund 100 Illustrationen, gerenderte Buchseiten und Vorbild-Karten, Statblock-Rot direkt auf MM-Seiten gemessen. Die Vorlagen sind Scans und leicht ausgeblichen; die Werte sind deshalb eher gedeckt.

![Farbpalette](img/farbpalette.png)

## Farben im Template

Alle Farben sind in `dnd-extras.sty` definiert und funktionieren wie die rpgtex-Farben:

- als Grundfarbe aller Boxen: `theme-color: PalStatblock` im Frontmatter
- an einem Block: `> [!note|PalWiese] Titel`, `> [!table|PalKartenpapier]`
- in LaTeX: `\color{PalRot}`

Als Boxfarbe taugen die hellen Töne (Pergament, Statblock, Pergament dunkel, Fackellicht, Kartenpapier, Wiese, Wasser). `PalPergament` hebt sich vom Seitenhintergrund (`bg: full`) kaum ab.

| Gruppe | Name | Hex | Rolle |
|---|---|---|---|
| Seite & Text | `PalPergament` | `#F3E5C0` | Seitenhintergrund |
| | `PalStatblock` | `#F6F0D8` | Statblock-Grund |
| | `PalPergamentDunkel` | `#DDC798` | Kästen, Ränder |
| | `PalTinte` | `#252220` | Fließtext |
| | `PalTinteWeich` | `#5B4D42` | Bildunterschriften, Linien |
| | `PalSchatten` | `#0F1110` | Tiefschatten |
| Akzente | `PalRot` | `#88170D` | Überschriften, Trennbalken |
| | `PalOchsenblut` | `#582610` | dunkler Akzent |
| | `PalRost` | `#8A331D` | Rost, Feuer |
| | `PalGold` | `#C69420` | Gold |
| | `PalMessing` | `#B17E48` | Messing |
| | `PalLeder` | `#5F4130` | Leder, Holz |
| Illustration | `PalNachtblau` | `#0E2B51` | Nacht, Schatten |
| | `PalArkanblau` | `#3677A4` | Magie |
| | `PalWaldgruen` | `#357443` | Wald |
| | `PalFackellicht` | `#E1C389` | Licht, Haut |
| | `PalStein` | `#9A9885` | Stein |
| | `PalErde` | `#6D6351` | Erde |
| Karten | `PalKartenpapier` | `#DFDEC8` | Kartengrund |
| | `PalWiese` | `#B2BB81` | Wiese |
| | `PalGraugruen` | `#717462` | Gelände |
| | `PalWaldDunkel` | `#3D4539` | Wald |
| | `PalWasser` | `#75B4BE` | Wasser |
| | `PalWasserTief` | `#53848E` | tiefes Wasser |

Für Bild-Prompts die Hex-Werte direkt in den Prompttext schreiben, z. B. „muted palette: parchment #F3E5C0, ink #252220, accent red #88170D“.

## Schriften

Die 5e-Bücher (2014) nutzen diese Schriften. Das Template setzt sie schon über rpgtex mit freien pdfLaTeX-Schriften um:

| Rolle | Original | Größe ca. | rpgtex (pdfLaTeX) | Freier Klon (OTF) |
|---|---|---|---|---|
| Fließtext, Hervorhebung | Bookmania | 9–9,5 pt | `bookman` (URW Bookman) | Bookinsanity |
| Überschriften, Statblock-Namen | Mrs Eaves Small Caps, rot | 11–12 pt | Kapitälchen aus `kpfonts`, `titlered` | Mr Eaves Small Caps |
| Tabellen, Statblock-Werte | Scala Sans | 7,5–8,5 pt | `gillius2` | Scaly Sans |
| Buch- und Kapiteltitel | Modesto Bold Condensed | groß | – | Nodesto Caps Condensed |
| Tabellentitel | Dai Vernon Misdirect | – | – | Zatanna Misdirection |
| Initialen | (unbekannt) | – | `Royal` | Solbera Imitation |

Die OTF-Klone stammen von Solbera (CC BY-SA 4.0, [solbera-dnd-fonts](https://github.com/jonathonf/solbera-dnd-fonts)). Sie bräuchten XeLaTeX oder LuaLaTeX; das Template bleibt bei pdfLaTeX.
