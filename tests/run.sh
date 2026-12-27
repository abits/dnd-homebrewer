#!/usr/bin/env bash
# Filter-Tests: jede tests/vault/*.md wird zu LaTeX (ohne Template) und mit tests/expected/<name>.tex verglichen.
#   tests/run.sh           prüfen
#   tests/run.sh --update  erwartete Ausgabe neu schreiben (danach Diff ansehen!)
set -euo pipefail
export LANG=C.UTF-8 LC_ALL=C.UTF-8
cd "$(dirname "$0")/.."
tc=_toolchain
mkdir -p tests/expected
fail=0
for md in tests/vault/*.md; do
  name="$(basename "$md" .md)"
  got="$(pandoc "$md" -f "$tc/reader/obsidian-reader.lua" -t latex --top-level-division=chapter \
          -L "$tc/filters/obsidian.lua" -L "$tc/filters/dnd-blocks.lua" -L "$tc/filters/dnd-layout.lua" 2>/dev/null \
        | sed "s|$PWD/||g")"   # absolute Bildpfade maschinenunabhängig machen
  if [ "${1:-}" = "--update" ]; then
    printf '%s\n' "$got" > "tests/expected/$name.tex"
  elif ! diff -u "tests/expected/$name.tex" <(printf '%s\n' "$got"); then
    echo "FEHLER: $name"; fail=1
  else
    echo "ok: $name"
  fi
done
# Lint: dnd-build --check muss alle Probleme in lint.md melden (tests/expected/lint.txt)
got="$(_toolchain/bin/dnd-build --check tests/vault/lint.md 2>&1 || true)"
if [ "${1:-}" = "--update" ]; then
  printf '%s\n' "$got" > tests/expected/lint.txt
elif ! diff -u tests/expected/lint.txt <(printf '%s\n' "$got"); then
  echo "FEHLER: lint (--check)"; fail=1
else
  echo "ok: lint (--check)"
fi
# Leerzeichen im Pfad, einzeln, als Glob und als Liste; --buch nimmt Variablen aus dem Buch
expect() {
  local name="$1" want="$2" out; shift 2
  out="$("$@" 2>&1 || true)"
  if [[ "$out" == *"$want"* ]]; then echo "ok: $name"; else echo "FEHLER: $name"; fail=1; fi
}
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/.obsidian" "$tmp/Mein Ordner"
printf -- '---\ntitle: T\nort: Dorf\n---\n\n![[Zwei Worte]]\n' > "$tmp/Mein Buch.md"
printf 'Hallo $[ort].\n' > "$tmp/Mein Ordner/Zwei Worte.md"
printf 'Text\n' > "$tmp/eins.md"
printf 'Text\n' > "$tmp/zwei.md"
build=_toolchain/bin/dnd-build
expect "Pfad mit Leerzeichen" "Keine Probleme" "$build" --check "$tmp/Mein Buch.md"
expect "Glob mit Leerzeichen" "Keine Probleme" "$build" --check "$tmp/Mein B*.md"
expect "Liste in einem Argument" "$tmp/zwei.md" "$build" --check "$tmp/eins.md $tmp/zwei.md"
expect "Fehlende Datei" "Datei nicht gefunden" "$build" --check "$tmp/fehlt.md"
expect "Notiz ohne --buch" "Variable nicht im Frontmatter" "$build" --check "$tmp/Mein Ordner/Zwei Worte.md"
expect "Notiz mit --buch" "Keine Probleme" "$build" --check --buch "$tmp/Mein Buch.md" "$tmp/Mein Ordner/Zwei Worte.md"
printf -- '---\nlogo: fehlt.png\nchapter-right: true\n---\n\nText\n' > "$tmp/logo.md"
expect "Logo fehlt" "Logo nicht gefunden: fehlt.png" "$build" --check "$tmp/logo.md"
printf 'x' > "$tmp/da.png"; printf -- '---\nlogo: da.png\n---\n\nText\n' > "$tmp/logo.md"
expect "Logo ohne chapter-right" "logo braucht chapter-right" "$build" --check "$tmp/logo.md"
# Spielerfassung: tests/spieler/ markiert alles Geheime mit SL- im Text oder geheim im Dateinamen
got="$(DND_SPIELER=1 pandoc tests/spieler/Buch.md -f "$tc/reader/obsidian-reader.lua" -t latex --top-level-division=chapter \
        -L "$tc/filters/obsidian.lua" -L "$tc/filters/dnd-blocks.lua" -L "$tc/filters/dnd-layout.lua" 2>/dev/null | sed "s|$PWD/||g")"
if [ "${1:-}" = "--update" ]; then
  printf '%s\n' "$got" > tests/expected/spieler.tex
elif ! diff -u tests/expected/spieler.tex <(printf '%s\n' "$got"); then
  echo "FEHLER: spieler"; fail=1
elif grep -E 'SL-|geheim' <<< "$got"; then
  echo "FEHLER: spieler enthält SL-Infos"; fail=1
else
  echo "ok: spieler"
fi
expect "Fassungen" "== Fassung: spieler" "$build" --check --fassungen "bildschirm spieler" tests/spieler/Buch.md
if "$build" --check --fassungen "bildschirm spieler" tests/spieler/Buch.md >/dev/null 2>&1; then echo "ok: Fassungen ohne Fehler"; else echo "FEHLER: Fassungen ohne Fehler"; fail=1; fi
expect "Unbekannte Fassung" "Unbekannte Fassung: gm" "$build" --fassungen gm tests/spieler/Buch.md
expect "Platzhalter ohne --release" "Keine Probleme" "$build" --check tests/spieler/Buch.md
expect "Platzhalter mit --release" "2 Problem(e)" "$build" --release tests/spieler/Buch.md
expect "Titel fehlt mit --release" "title fehlt" "$build" --release "$tmp/eins.md"
printf -- '---\ntitle: T\nauthor: A\n---\n\n![[Wolf]]\n' > "$tmp/srd.md"
printf '%%%% Quelle: SRD 5.2.1, CC BY 4.0, siehe [[SRD-Lizenz]] %%%%\n\nText\n' > "$tmp/Wolf.md"
expect "SRD ohne Namensnennung" "SRD 5.2.1 ohne Namensnennung" "$build" --release "$tmp/srd.md"
printf '\n> [!rechtliches|5.2.1]\n' >> "$tmp/srd.md"
expect "SRD mit Namensnennung" "Keine Probleme" "$build" --release "$tmp/srd.md"
# Startpaket: Beispielbuch und alle Vorlagen (mit eingesetztem {{title}}) ohne Meldung
expect "Startpaket" "Keine Probleme" "$build" --check "examples/start/books/*.md"
mkdir -p "$tmp/vorlagen/.obsidian"
for t in examples/start/_vorlagen/*.md; do sed 's/{{title}}/Probe/g' "$t" > "$tmp/vorlagen/$(basename "$t")"; done
expect "Vorlagen" "Keine Probleme" "$build" --check "$tmp/vorlagen/*.md"
cmp examples/start/.obsidian/snippets/dnd-callouts.css examples/vault/.obsidian/snippets/dnd-callouts.css || fail=1
exit $fail
