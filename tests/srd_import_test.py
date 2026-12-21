#!/usr/bin/env python3
"""Test für scripts/srd-import.py mit erfundenen Zeilen (kein SRD-Text im Repo, kein PDF nötig)."""
import importlib.util
import tempfile
from pathlib import Path

spec = importlib.util.spec_from_file_location("srd", Path(__file__).parents[1] / "scripts/srd-import.py")
srd = importlib.util.module_from_spec(spec)
spec.loader.exec_module(srd)

GH, CA, CB = ("GillSans-SemiBold", 12.0), ("Cambria", 10.0), ("Cambria-Bold", 10.0)
FK, FV, TH = ("GillSans-SemiBold", 9.5), ("GillSans", 9.5), ("GillSans-SemiBold", 9.2)
SB, OB, OR = ("GillSans-SemiBold", 15.0), ("Optima-Bold", 9.0), ("Optima-Regular", 9.0)
AB, AV, SEC = ("GillSans-SemiBold-SC700", 9.8), ("GillSans", 9.8), ("GillSans", 12.0)
AN, AT = ("Optima-BoldItalic", 9.5), ("Optima-Regular", 9.5)


def lines(*rows):
    """(y-Abstand, Einzug, (Schrift, Text), …); ein Stück mit x-Position beginnt eine Tabellenspalte."""
    out, y = [], 700
    for dy, x, *runs in rows:
        y -= dy
        rs = []
        for r in runs:
            x0 = r[2] if len(r) > 2 else x
            rs.append(srd.Run(*r[0], r[1], x0, x0 + 5 * len(r[1]), len(r) > 2 and bool(rs)))
        out.append(srd.Line(0, x, y, rs))
    return out


ZAUBER = lines(
    (20, 0, (GH, "Rußwolke: Groß")),
    (13, 0, (("Cambria-Italic", 10.0), "Beschwörungszauber 2. Grades (Magier)")),
    (15, 0, (FK, "Zeitaufwand: "), (FV, "Aktion")),
    (11, 0, (FK, "Reichweite: "), (FV, "9 Meter")),
    (11, 0, (FK, "Komponenten: "), (FV, "V, M (Ruß und ")),
    (11, 8, (FV, "Asche)")),
    (11, 0, (FK, "Wirkungsdauer: "), (FV, "Unmittelbar")),
    (19, 0, (CA, "Das Ziel muss einen Konstitutions-")),
    (12, 0, (CA, "rettungswurf ablegen, die Nah- ")),
    (12, 0, (CA, "oder Fernsicht leidet. ")),
    (12, 8, (CA, "Neuer Absatz mit Zerfetzen-")),
    (12, 0, (CA, "Angriff.")),
    (17, 0, (CB, "Husten: "), (CA, "Das Ziel ")),
    (12, 8, (CA, "hustet.")),
    (12, 0, (CB, "Niesen: "), (CA, "Es niest.")),
    (20, 4, (TH, "1W4", 67), (TH, "Farbe", 120)),
    (15, 4, (FV, "1–2", 67), (FV, "Grau und ", 120)),
    (12, 57, (FV, "matt", 120)),
    (15, 4, (FV, "3–4", 67), (FV, "Schwarz", 120)),
    (30, 0, (SB, "Rußgeist")),
    (15, 0, (("Optima-Italic", 9.0), "Kleiner Elementar, neutral")),
    (16, 0, (OB, "RK "), (OR, "12 "), (OB, "Initiative "), (OR, "+2 (12)")),
    (12, 0, (OB, "TP "), (OR, "7 (2W6)")),
    (12, 0, (OB, "Bewegungsrate "), (OR, "9 m")),
    (12, 0, (AB, "S"), (AV, "8", 10), (AV, "-1", 30), (AV, "-1", 50), (AB, "G"), (AV, " 15+2+4"), (AB, "K"), (AV, "10+0+0")),
    (12, 0, (AB, "I"), (AV, "6", 10), (AV, "-2", 30), (AV, "2", 50), (AB, "W"), (AV, "10+0+0"), (AB, "C"), (AV, "10+0+0")),
    (12, 0, (OB, "Sinne "), (OR, "Dunkelsicht 18 m; ")),
    (12, 8, (OR, "Passive Wahrnehmung 10")),
    (12, 0, (OB, "Sprachen "), (OR, "-")),
    (12, 0, (OB, "HG "), (OR, "1/4 (EP 50; ÜB +2)")),
    (18, 0, (SEC, "Aktionen")),
    (17, 0, (AN, "Rußen (Aufladung 5–")),
    (12, 0, (AN, "6): "), (AT, "Es wird dunkel.")),
    (16, 0, (("Optima-Bold", 9.5), "Beliebig oft: "), (("Optima-Italic", 9.5), "Licht")),
)

entries, skipped = srd.parse(ZAUBER, spells=True)
assert not skipped and [e.kind for e in entries] == ["spell", "monster"], (skipped, entries)
notes = srd.make_notes(entries)
spell, monster = notes[Path("spells/srd/Rußwolke - Groß.md")], notes[Path("bestiary/srd/Rußgeist.md")]

for want in (
    "tags: [zauber, grad-2, srd]",
    "> #### Rußwolke: Groß\n> *Beschwörungszauber 2. Grades (Magier)*\n> ___\n> - **Zeitaufwand:** Aktion",
    "> - **Komponenten:** V, M (Ruß und Asche)",
    "\n> Das Ziel muss einen Konstitutionsrettungswurf ablegen, die Nah- oder Fernsicht leidet.\n>\n",
    "\n> Neuer Absatz mit Zerfetzen-Angriff.\n>\n> **Husten:** Das Ziel hustet.\n>\n> **Niesen:** Es niest.\n",
    "> | 1W4 | Farbe |\n> | --- | ------------- |\n> | 1–2 | Grau und matt |\n> | 3–4 | Schwarz |",
    "\n![[Rußgeist]]\n",
):
    assert want in spell, f"fehlt: {want!r}\n{spell}"
for want in (
    'cr: "1/4"',
    "> **Initiative** :: +2\n",
    "> | 8 -1 | 15 +4 | 10 +0 | 6 -2 | 10 +0 | 10 +0 |",
    "> **Sinne** :: Dunkelsicht 18 m; Passive Wahrnehmung 10\n> **Sprachen** :: –\n",
    "> ### Aktionen\n>\n> ***Rußen (Aufladung 5–6).*** Es wird dunkel.\n>\n> **Beliebig oft** :: *Licht*\n",
):
    assert want in monster, f"fehlt: {want!r}\n{monster}"

# Vorhandene Notizen: nie doppelt, überschreiben nur mit --force
with tempfile.TemporaryDirectory() as d:
    vault = Path(d)
    (vault / "eigene").mkdir()
    (vault / "eigene/Rußgeist.md").write_text("meins")
    assert srd.write_notes(vault, notes, False) == (1, [Path("bestiary/srd/Rußgeist.md")])
    zauber = vault / "spells/srd/Rußwolke - Groß.md"
    zauber.write_text("angepasst")
    assert srd.write_notes(vault, notes, False)[0] == 0 and zauber.read_text() == "angepasst"
    assert srd.write_notes(vault, notes, True)[0] == 1 and zauber.read_text() == spell
    assert (vault / "eigene/Rußgeist.md").read_text() == "meins"
print("ok: srd-import")
