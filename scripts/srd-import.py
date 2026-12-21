#!/usr/bin/env python3
# /// script
# requires-python = ">=3.10"
# dependencies = ["pdfplumber==0.11.10"]
# ///
"""Macht aus dem deutschen SRD 5.2.1 (PDF) Vault-Notizen: ein Monster bzw. ein Zauber pro Datei.

    uv run srd-import.py                 im aktuellen Vault: bestiary/srd/, spells/srd/, SRD-Lizenz.md
    uv run srd-import.py --pdf srd.pdf   vorhandenes PDF nehmen statt es zu laden
    uv run srd-import.py --force         schon importierte Notizen überschreiben

Notizen, deren Name im Vault schon vergeben ist, werden nie doppelt angelegt.
Die erzeugten Texte stehen unter CC BY 4.0 und gehören in den eigenen Vault, nicht in dieses Repo.
"""
import argparse
import io
import re
import sys
import unicodedata
import urllib.request
from collections import namedtuple
from pathlib import Path

URL = "https://media.dndbeyond.com/compendium-images/srd/5.2/DE_SRD_CC_v5.2.1.pdf"
# shortcut: Seiten und Anzahl gelten für genau dieses PDF, bei einer neuen SRD-Version anpassen
SPELL_PAGES = range(122, 203)
MONSTER_PAGES = range(300, 413)
EXPECTED = {"monster": 334, "spell": 339}  # Monster inklusive 4 Wertekästen aus Zaubern
SPELL_FIELDS = ("Zeitaufwand", "Reichweite", "Komponenten", "Wirkungsdauer")

LICENSE_NOTE = """---
tags: [srd, lizenz]
---

Dieses Werk enthält Material aus dem Systemreferenzdokument 5.2.1 („SRD 5.2.1“) von Wizards of the Coast LLC, \
verfügbar unter <https://www.dndbeyond.com/srd>. Das SRD 5.2.1 ist lizenziert gemäß Creative Commons Namensnennung 4.0 \
International Public License (verfügbar unter <https://creativecommons.org/licenses/by/4.0/legalcode.de>).

Die Texte wurden automatisch aus dem PDF ausgelesen und in Markdown umgewandelt.
"""
SOURCE = "%% Quelle: SRD 5.2.1, CC BY 4.0, siehe [[SRD-Lizenz]] %%"

# gap: vor diesem Stück ist eine Lücke, die breiter als ein Leerzeichen ist (Tabellenspalte)
Run = namedtuple("Run", "font size text x0 x1 gap")
# x ist der Abstand zum linken Rand der Spalte, col die laufende Nummer der Textspalte
Line = namedtuple("Line", "col x y runs")


def page_lines(page):
    """Zeilen einer zweispaltigen Seite in Lesereihenfolge."""
    for side, left in enumerate((63, 313)):
        chars = [c for c in page.chars if (c["x0"] >= 300) == bool(side)]
        rows = []
        # nach Grundlinie gruppieren: die Boxhöhen der Schriften im PDF sind unbrauchbar
        for c in sorted(chars, key=lambda c: -c["matrix"][5]):
            if rows and rows[-1][0]["matrix"][5] - c["matrix"][5] < 2:
                rows[-1].append(c)
            else:
                rows.append([c])
        for row in rows:
            y = row[0]["matrix"][5]
            if y < 40:  # Fußzeile
                continue
            row.sort(key=lambda c: c["x0"])
            runs, end = [], None
            for c, nxt in zip(row, row[1:] + [None]):
                if c["text"] == " " and nxt and nxt["x0"] - c["x0"] < 0.5:
                    continue  # Trennstelle ohne Breite
                font, size = c["fontname"].split("+")[-1], round(c["size"], 1)
                text = c["text"].replace("\xad", "-").replace("‑", "-").replace("−", "-")
                gap = end is not None and c["x0"] - end > 4.5
                if runs and not gap and runs[-1][:2] == [font, size]:
                    runs[-1][2] += text
                    runs[-1][4] = c["x1"]
                else:
                    runs.append([font, size, text, c["x0"], c["x1"], gap])
                if text != " ":
                    end = c["x1"]
            yield Line(page.page_number * 2 + side, row[0]["x0"] - left, y, [
                Run(f, s, unicodedata.normalize("NFC", t), *rest) for f, s, t, *rest in runs])


def style(font):
    return "**" * ("Bold" in font) + "*" * ("Italic" in font)


def glue(a, b):
    """Zwei Zeilen verbinden und Silbentrennung auflösen."""
    a, b = a.rstrip(), b.lstrip()
    if re.search(r"\d–$", a):
        return a + b
    if a.endswith("-"):
        if re.match(r"(und|oder|bzw\.|sowie)\b", b):
            return a + " " + b
        return a[:-1] + b if b[:1].islower() and a[-2:-1].isalpha() else a + b
    return a + " " + b


def markdown(parts):
    """[(Stil, Text)] zu Markdown; Leerzeichen am Rand gehören nicht in die Sternchen."""
    merged = []
    for st, text in parts:
        if merged and (merged[-1][0] == st or not text.strip()):
            merged[-1][1] += text
        else:
            merged.append([st, text])
    out = ""
    for st, text in merged:
        core = text.strip()
        if st and core:
            text = text.replace(core, st + core + st[::-1])
        out += text
    return re.sub(r"  +", " ", out).strip()


def extend(para, parts):
    """Nächste Zeile an einen Absatz aus [(Stil, Text)] hängen."""
    (st, text), (lead, first) = para.pop(), parts[0]
    joined = glue(text, first)
    if st == lead:
        para.append((st, joined))
    else:
        cut = len(joined) - len(first.lstrip())
        para += [(st, joined[:cut]), (lead, joined[cut:])]
    para += parts[1:]


class Text:
    """Sammelt Zeilen und zerlegt sie in Absätze."""

    def __init__(self):
        self.paras, self.last, self.hang = [], None, False

    def add(self, line):
        parts = [(style(r.font), r.text) for r in line.runs]
        lead, first = parts[0]
        prev, self.last = self.last, line
        bullet = first.startswith("•")
        # Einträge mit hängendem Einzug (beim Säbelzahntiger auch ein Merkmal, in 9 pt)
        item = bullet or lead == "**" and first.rstrip().endswith(":") or lead == "***" and line.runs[0].size == 9.0
        indent = line.x > 4
        if not prev:
            new = True
        elif prev.col != line.col:
            new = item or indent != self.hang or lead == "***" and style(prev.runs[-1].font) != "***"
        else:
            new = prev.y - line.y > 14 or bullet or item and not indent or indent != self.hang
        if new:
            self.hang = item
            self.paras.append([("", "- " + first[1:].lstrip())] + parts[1:] if bullet else parts)
        else:
            extend(self.paras[-1], parts)


def table(lines):
    """Zeilen einer Tabelle (Kopf halbfett in 9,2 pt) → Markdown."""
    rows = []
    for ln in lines:
        head = ln.runs[0].size == 9.2
        cells = []
        for r in ln.runs:
            if not cells or r.gap:
                cells.append([r.x0, r.x1, []])
            cells[-1][1] = r.x1 - (2.3 if r.text.endswith(" ") else 0)
            cells[-1][2].append(("" if head else style(r.font), r.text))
        rows.append((ln, head, [c for c in cells if markdown(c[2])]))
    # Spalten sind die Bereiche, die in keiner Zeile von einer Lücke getrennt sind; je Textspalte der Seite
    result, columns, width = [], {}, 0
    for col in dict.fromkeys(ln.col for ln in lines):
        spans = []
        for x0, x1 in sorted((c[0], c[1]) for ln, _, cs in rows if ln.col == col for c in cs):
            if spans and x0 < spans[-1][1]:
                spans[-1][1] = max(spans[-1][1], x1)
            else:
                spans.append([x0, x1])
        columns[col], width = spans, max(width, len(spans))
    prev = None
    for ln, head, cells in rows:
        pitch = 12 if head else 14
        if prev is None or prev[0].col != ln.col or prev[1] != head or prev[0].y - ln.y > pitch:
            result.append((head, [[] for _ in range(width)]))
        prev = (ln, head)
        for x0, _, parts in cells:
            i = next(i for i, s in enumerate(columns[ln.col]) if s[0] <= x0 < s[1])
            cell = result[-1][1][i]
            if cell:
                extend(cell, parts)
            else:
                cell.extend(parts)
    texts = [(head, [re.sub("^-$", "–", markdown(c)) for c in cells]) for head, cells in result]
    head = texts[0][1]
    body = [cells for is_head, cells in texts[1:] if not is_head]  # wiederholter Kopf nach Spaltenumbruch fällt weg
    dashes = ["-" * min(80, max(3, *(len(r[i]) for r in [head] + body))) for i in range(width)]
    return ["| " + " | ".join(r) + " |" for r in [head, dashes] + body]


class Entry:
    def __init__(self, kind, name):
        self.kind, self.name, self.type = kind, name, []
        self.file = None
        self.fields, self.abilities = [], []
        self.body = []  # Text, ("section", Name), ("table", Zeilen), ("embed", Eintrag)

    def field_line(self, line):
        for r in line.runs:
            if "Bold" in r.font and r.text.strip() and (self.kind == "monster" or r.text.rstrip().endswith(":")):
                self.fields.append([r.text.strip(" :"), ""])
            else:
                self.fields[-1][1] = glue(self.fields[-1][1], r.text).strip()

    def text(self):
        if not self.body or not isinstance(self.body[-1], Text):
            self.body.append(Text())
        return self.body[-1]

    def table_line(self, line):
        last = self.body[-1][1] if self.body and isinstance(self.body[-1], tuple) and self.body[-1][0] == "table" else []
        # neuer Kopf in derselben Textspalte: neue Tabelle; nach einem Spaltenumbruch ist es der wiederholte Kopf
        if not last or line.runs[0].size == 9.2 != last[-1].runs[0].size and line.col == last[-1].col:
            self.body.append(("table", []))
        self.body[-1][1].append(line)

    def body_md(self):
        for part in self.body:
            if isinstance(part, Text):
                for p in part.paras:
                    yield from self.para_md(p)
            elif part[0] == "section":
                yield "### " + part[1]
            elif part[0] == "table":
                yield "\n".join(table(part[1]))

    def para_md(self, para):
        if self.kind == "monster":
            st, text = para[0]
            if st == "***":  # Name eines Merkmals: Punkt statt Doppelpunkt wie im Rest der Toolchain
                para = [(st, text.rstrip().rstrip(":.") + ". ")] + para[1:]
            elif st == "**" and text.rstrip().endswith(":"):  # Beliebig oft: Licht, …
                yield markdown([(st, text.rstrip(" :"))]) + " :: " + markdown(para[1:])
                return
        yield markdown(para)

    def note(self):
        typ = markdown(self.type).strip("*")
        fields = {k: re.sub(r"^-(?= |$)", "–", v) for k, v in self.fields}  # „keine Sprachen“ ist im PDF ein Minus
        if self.kind == "monster":
            missing = {"RK", "TP", "Bewegungsrate", "Sinne", "Sprachen", "HG"} - fields.keys()
            if missing or len(self.abilities) != 18 or not typ or not self.body:
                raise ValueError(f"Wertekasten unvollständig: {self.name} (fehlt: {missing or 'Attribute, Typ oder Text'})")
            scores = []
            for score, mod, save in zip(*[iter(self.abilities)] * 3):
                if (int(score) - 10) // 2 != int(mod):
                    raise ValueError(f"Attribute falsch gelesen: {self.name} {self.abilities}")
                # im PDF fehlt beim Jungen weißen Drachen das Minus: ohne Vorzeichen gilt der Modifikator
                scores.append(f"{score} {save if save[0] in '+-' else mod}")
            cr = fields["HG"].split()[0]
            front = ["tags: [monster, srd]", f'cr: "{cr}"']
            out = ["[!monster|2024 frame]", "## " + self.name, f"*{typ}*", "___"]
            init = re.fullmatch(r"([+-]\d+) \((\d+)\)", fields.get("Initiative", ""))
            if init and int(init[1]) + 10 == int(init[2]):
                fields["Initiative"] = init[1]  # die Toolchain rechnet den Wert in Klammern selbst aus
            top = ("RK", "Initiative", "TP", "Bewegungsrate")
            out += [f"**{k}** :: {fields[k]}" for k in top if k in fields]
            out += ["___", "| STR | GES | KON | INT | WEI | CHA |", "|:---:|:---:|:---:|:---:|:---:|:---:|",
                    "| " + " | ".join(scores) + " |", "___"]
            out += [f"**{k}** :: {v}" for k, v in fields.items() if k not in top]
            out.append("___")
        else:
            if tuple(fields) != SPELL_FIELDS or not all(fields.values()) or not self.body:
                raise ValueError(f"Zauber unvollständig: {self.name} ({fields})")
            grade = re.search(r"(\d)\. Grade", typ)
            front = [f"tags: [zauber, {'grad-' + grade[1] if grade else 'zaubertrick'}, srd]"]
            out = ["[!spell]", "#### " + self.name, f"*{typ}*", "___"]
            out += [f"- **{k}:** {fields[k]}" for k in SPELL_FIELDS]
        head = "\n".join("> " + s for s in out)
        blocks = ["\n".join("> " + s for s in b.split("\n")) for b in self.body_md()]
        embeds = [f"![[{p[1].file}]]" for p in self.body if isinstance(p, tuple) and p[0] == "embed"]
        # direkt nach den Feldern folgt ein Absatz, also immer eine leere Callout-Zeile dazwischen
        return "\n".join(["---", *front, "---", "", "\n>\n".join([head] + blocks), "", *(e + "\n" for e in embeds), SOURCE, ""])


def parse(lines, spells):
    """Zeilen → Einträge. spells: Zauberkapitel (dort stehen auch vereinzelt Wertekästen)."""
    entries, cur, spell, prev = [], None, None, None
    skipped = []
    for ln in lines:
        font, size = ln.runs[0][:2]
        whole = "".join(r.text for r in ln.runs).strip()
        if not whole:
            continue
        key = (font, size)
        if key in (("GillSans-SemiBold", 18.0), ("GillSans-SemiBold", 26.0)):
            cur = spell = None  # Gruppen- oder Kapitelüberschrift
        elif key == ("GillSans-SemiBold", 15.0) or spells and key == ("GillSans-SemiBold", 12.0):
            if prev == key and cur:
                cur.name = glue(cur.name, whole)
            else:
                cur = Entry("monster" if size == 15.0 else "spell", whole)
                entries.append(cur)
                if cur.kind == "spell":
                    spell = cur
                elif spell:
                    spell.body.append(("embed", cur))
        elif cur is None:
            skipped.append(whole)
        elif cur.kind == "monster" and font.startswith("Cambria") and spell:
            cur = spell  # der Zaubertext geht nach dem Wertekasten weiter
            cur.text().add(ln)
        elif cur.kind == "monster":
            if size == 6.0:
                pass  # Kopf MOD/RW der Attributstabelle
            elif "SC700" in font:
                cur.abilities += [v for r in ln.runs if r.font == "GillSans" for v in re.findall(r"[+-]?\d+", r.text)]
            elif key == ("GillSans", 12.0):
                cur.body.append(("section", whole))
            elif not cur.fields and font == "Optima-Italic":
                if cur.type:
                    cur.type[-1] = ("*", glue(cur.type[-1][1], whole))
                else:
                    cur.type.append(("*", whole))
            elif not cur.body and size == 9.0:
                cur.field_line(ln)
            elif cur.body and font.startswith("Optima"):
                cur.text().add(ln)
            else:
                skipped.append(whole)
        else:
            if not cur.fields and font == "Cambria-Italic":
                cur.type.append(("*", glue(cur.type.pop()[1], whole) if cur.type else whole))
            elif not cur.body and (font == "GillSans" and cur.fields or whole.split(":")[0] in SPELL_FIELDS):
                cur.field_line(ln)
            elif size == 10.5:
                # Tabellentitel, bei zwei Tabellen nebeneinander zwei Stücke
                t = Text()
                t.paras.append([("**", " / ".join(r.text.strip() for r in ln.runs))])
                cur.body.append(t)
            elif font.startswith("GillSans") and size in (9.2, 9.5):
                cur.table_line(ln)
            elif font.startswith("Cambria"):
                cur.text().add(ln)
            else:
                skipped.append(whole)
        prev = key
    return entries, skipped


def make_notes(entries):
    """Einträge → {relativer Pfad: Text} mit eindeutigen, überall erlaubten Dateinamen."""
    used = set()
    for e in entries:
        e.file = re.sub(r"\s*:\s*", " - ", e.name).replace("/", "-")
        if e.file in used:  # z. B. Rieseninsekt: Zauber und Wertekasten
            e.file += " (Monster)" if e.kind == "monster" else " (Zauber)"
        used.add(e.file)
    return {Path("bestiary/srd" if e.kind == "monster" else "spells/srd", e.file + ".md"): e.note() for e in entries}


def write_notes(vault, notes, force):
    """notes: {relativer Pfad: Text}. Gibt (geschrieben, übersprungen) zurück."""
    # Die Toolchain verlangt eindeutige Dateinamen im ganzen Vault
    taken = {}
    for p in vault.rglob("*.md"):
        if not any(part.startswith((".", "_")) for part in p.relative_to(vault).parts):
            taken.setdefault(p.name.lower(), set()).add(p.relative_to(vault))
    written, kept = 0, []
    for rel, text in notes.items():
        others = taken.get(rel.name.lower(), set())
        if others - {rel} or others and not force:
            kept.append(rel)
            continue
        (vault / rel).parent.mkdir(parents=True, exist_ok=True)
        (vault / rel).write_text(text, encoding="utf-8")
        written += 1
    return written, kept


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("vault", nargs="?", default=".", type=Path, help="Vault-Wurzel (Standard: aktueller Ordner)")
    ap.add_argument("--pdf", type=Path, help="lokales deutsches SRD-5.2.1-PDF statt Download")
    ap.add_argument("--force", action="store_true", help="schon importierte Notizen überschreiben")
    args = ap.parse_args()
    if not args.vault.is_dir():
        ap.error(f"Kein Ordner: {args.vault}")

    import pdfplumber  # erst hier, damit die Tests ohne PDF-Bibliothek laufen

    if args.pdf:
        src = args.pdf
    else:
        print(f"Lade {URL}")
        with urllib.request.urlopen(URL, timeout=60) as r:
            src = io.BytesIO(r.read())

    entries = []
    with pdfplumber.open(src) as pdf:
        if len(pdf.pages) != 412:
            sys.exit(f"Das ist nicht das deutsche SRD 5.2.1 (412 Seiten erwartet, {len(pdf.pages)} gefunden).")
        for pages, spells in ((SPELL_PAGES, True), (MONSTER_PAGES, False)):
            print(f"Lese {'Zauber' if spells else 'Monster'} (Seite {pages[0]} bis {pages[-1]})")
            lines = []
            for n in pages:
                lines += page_lines(pdf.pages[n - 1])
                pdf.pages[n - 1].close()
            found, skipped = parse(lines, spells)
            entries += found
            for s in skipped:
                print(f"Nicht zugeordnet: {s}", file=sys.stderr)

    count = {k: sum(e.kind == k for e in entries) for k in EXPECTED}
    if count != EXPECTED:
        sys.exit(f"Unerwartete Anzahl {count}, erwartet {EXPECTED}. Nichts geschrieben.")
    notes = {Path("SRD-Lizenz.md"): LICENSE_NOTE, **make_notes(entries)}
    written, kept = write_notes(args.vault, notes, args.force)
    print(f"{written} Notizen geschrieben, {len(kept)} übersprungen (Name im Vault schon vergeben).")
    for rel in kept[:20]:
        print(f"  {rel}")
    if len(kept) > 20:
        print(f"  … und {len(kept) - 20} weitere")


if __name__ == "__main__":
    main()
