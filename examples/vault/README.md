# Beispiel-Vault: Der Turm der Asche

Ein kleines, vollständiges D&D-5e-Abenteuer, das **jede Zeile der Syntax-Referenz** aus dem Plan mindestens einmal benutzt. Es ist Testfall und Vorlage zugleich: Öffne den Ordner als Vault in Obsidian (das CSS-Snippet `dnd-callouts` ist schon aktiv) und lies `books/turm-der-asche.md`.

Es ist zugleich die Abnahme-Checkliste: Ein Feature gilt als fertig, wenn es hier im PDF richtig aussieht. Bauen mit `just pdf examples/vault/books/turm-der-asche.md`.

Die Inhalte sind selbst geschrieben, nutzen aber Regelbausteine aus dem SRD 5.1 (CC BY 4.0): `Kellerratten-Schwarm` ist der SRD-*Swarm of Rats*, dazu Merkmale wie *Nimble Escape* und *Keen Smell* und der Standardtext für legendäre Aktionen. Der Vault steht unter [CC BY 4.0](LICENSE), dort steht auch die SRD-Quellenangabe. Die Bilder erzeugt `assets/_generate.py`.

## Aufbau

```text
books/turm-der-asche.md          Buch-Notiz: Frontmatter + Embeds
adventures/turm-der-asche/       5 Kapitel
bestiary/                        3 Monster als eigene Notizen
spells/  items/  npcs/  locations/
assets/                          Karten, Illustrationen, Cover
.obsidian/snippets/              Callout-Farben für Obsidian
```

## Feature-Abdeckung

| Feature | Wo getestet | Phase |
| --- | --- | --- |
| Kapitel, Abschnitte, Fett, Kursiv, Listen | alle Kapitel | 0 |
| Fußnoten | `01 Einleitung` | 0 |
| Druckversion `bg:` | `books/turm-der-asche.md` (auf `print` umstellen) | 0 |
| Frontmatter: Titel, Untertitel, Autor, Sprache | `books/turm-der-asche.md` | 0 |
| Embed ganzer Notiz, verschachtelt (Buch → Kapitel → Gegenstand → Bild) | Buch, `04 Regelanhang`, `items/Amulett der Glut` | 1 |
| Embed eines Abschnitts (`#Überschrift`) | `02 Aschenfurt` → `Gerüchte#Gerüchte in der Taverne` | 1 |
| Embed eines Blocks (`#^id`) | `01 Einleitung` → `03 Der Turm#^drache-frei` | 1 |
| Dieselbe Notiz zweimal eingebettet | `Kellerratten-Schwarm` in `03` und `05` | 1 |
| Wikilink, mit Alias, auf Abschnitt | `01 Einleitung`, `02 Aschenfurt`, `04 Regelanhang` | 1 |
| Automatischer Anhang `[!anhang\|monster]` | `05 Bestiarium` (Aschendrache, Aschenwichtel, Goblin-Hexer über Links) | – |
| Bilder: Spaltenbreite, feste Breite, volle Breite, im Callout | `02` (Regionalkarte `\|wide`), `03` (`\|300`, `\|wide`), Goblin (`\|200`), Amulett | 1 |
| Nicht drucken `%% … %%` | Buch, `Gerüchte`, `Aschendrache` | 1 |
| Tags `#spoiler`, Frontmatter in eingebetteten Notizen | `01 Einleitung`, alle Notizen | 1 |
| Markierung `==…==` | `01 Einleitung` | 1 |
| Teile `{.part}` | Buch | 2 |
| Inhaltsverzeichnis `toc: true` | Buch | 2 |
| Drop Caps `dropcap: true` | jedes Kapitel | 2 |
| Kommentarbox `[!note]`, mit Farbe `\|PhbMauve` | `01`, `02`, `03` | 2 |
| Platzhalter `[!placeholder]` (Karte `wide`, Bild mit Höhe), Liste „Offene Bilder“ | `03` (Keller, Wachstube), Buch-Notizen | – |
| Nur für die Spielleitung `[!sl]`, `{.sl}`, `\|wide sl` (Spielerfassung) | `01 Einleitung`, `03 Der Turm`, `05 Bestiarium` | – |
| Vorlesetext `[!descriptive]`, auch `\|wide` | `01`, `02`, `03` | 2 |
| Sidebar `[!sidebar\|float]` | `01 Einleitung` | 2 |
| Zitat `[!quote]` mit Quelle | `01 Einleitung`, `Mira Kessel` | 2 |
| Themenfarbe `theme-color:` | Buch | 2 |
| Stat Block 2024 `[!monster\|2024 frame]` | Aschenwichtel | – |
| `wide: here` (breite Blöcke an Ort und Stelle) | `books/turm-der-asche-here.md` | – |
| Copyright-Hinweis `copyright:` am Fuß der letzten Seite | `books/turm-der-asche-here.md` | – |
| Tabelle mit `Table:`-Titel, Ausrichtung pro Spalte | `01`, `02`, `03`, `Gerüchte` | 2 |
| Tabelle im Rahmen `[!table\|frame]`, auch `wide` | `02` (Zufallsbegegnungen), `04` (Klassentabelle) | 2–3 |
| Areas, Subareas | `02`, `03` | 2 |
| Seitenumbruch `\page`, Spaltenumbruch `\column` | Kapitelenden, `02` | 2 |
| Abstand `:` und `:::` | `01`, `02` | 2 |
| Ausrichtung `:-:` und `-:` | `01`, `02` | 2 |
| Definitionen `Begriff :: Text` | `01` (Begriffe), Zauberlisten in Monstern | 2 |
| Monster: gerahmt, ungerahmt, volle Breite | Goblin, Ratten, Drache | 3 |
| Monster: englische und deutsche Labels | Goblin/Vaelra, Drache | 3 |
| Monster: Rettungswürfe, Fertigkeiten, Resistenzen, Immunitäten | Vaelra, Ratten, Drache | 3 |
| Monster: Zauberwirken, angeborenes Zauberwirken | Vaelra, Goblin | 3 |
| Monster: Aktionen, Reaktionen, legendäre Aktionen, Hortaktionen | Drache, Vaelra | 3 |
| Monster direkt im Kapitel (nicht eingebettet) | Vaelra in `03` | 3 |
| Würfel `` `dice:…` `` | überall | 3 |
| Zauber `[!spell]` | `Aschenschleier`, `Funkenregen` | 3 |
| Zauberliste `[!spelllist]` | `04 Regelanhang` | 3 |
| Gegenstand `[!item]`, eingebettet und direkt | `Amulett der Glut`, Rußfackel in `04` | 3 |
| Talent und Klassenmerkmal `[!feat]` | `04 Regelanhang` | 3 |
| Rechtliches `[!rechtliches\|nur-srd]` | Buch, am Ende | – |
| Cover `cover:` | Buch | 4 |
| Variablen `$[ort]`, `$[schurke]` | `01 Einleitung` | 4 |
| Icons `:fas_dice_d20:` | `04 Regelanhang` | 4 |
| Index `[Begriff]{.idx}` | `04 Regelanhang` | 4 |
