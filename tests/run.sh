#!/usr/bin/env bash
# Filter tests: every tests/vault/*.md becomes LaTeX (without the template) and is compared with tests/expected/<name>.tex.
# The German fixtures also cover the older German block names, english.md covers the English ones.
#   tests/run.sh           check
#   tests/run.sh --update  rewrite the expected output (then look at the diff!)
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
        | sed "s|$PWD/||g")"   # make absolute image paths independent of the machine
  if [ "${1:-}" = "--update" ]; then
    printf '%s\n' "$got" > "tests/expected/$name.tex"
  elif ! diff -u "tests/expected/$name.tex" <(printf '%s\n' "$got"); then
    echo "FAILED: $name"; fail=1
  else
    echo "ok: $name"
  fi
done
# Lint: dnd-build --check must report every problem in lint.md (tests/expected/lint.txt)
got="$(_toolchain/bin/dnd-build --check tests/vault/lint.md 2>&1 || true)"
if [ "${1:-}" = "--update" ]; then
  printf '%s\n' "$got" > tests/expected/lint.txt
elif ! diff -u tests/expected/lint.txt <(printf '%s\n' "$got"); then
  echo "FAILED: lint (--check)"; fail=1
else
  echo "ok: lint (--check)"
fi
# Spaces in the path, single, as a glob and as a list; --book takes variables from the book
expect() {
  local name="$1" want="$2" out; shift 2
  out="$("$@" 2>&1 || true)"
  if [[ "$out" == *"$want"* ]]; then echo "ok: $name"; else echo "FAILED: $name"; fail=1; fi
}
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/.obsidian" "$tmp/Mein Ordner"
printf -- '---\ntitle: T\nort: Dorf\n---\n\n![[Zwei Worte]]\n' > "$tmp/Mein Buch.md"
printf 'Hallo $[ort].\n' > "$tmp/Mein Ordner/Zwei Worte.md"
printf 'Text\n' > "$tmp/eins.md"
printf 'Text\n' > "$tmp/zwei.md"
build=_toolchain/bin/dnd-build
expect "Path with spaces" "No problems" "$build" --check "$tmp/Mein Buch.md"
expect "Glob with spaces" "No problems" "$build" --check "$tmp/Mein B*.md"
expect "List in one argument" "$tmp/zwei.md" "$build" --check "$tmp/eins.md $tmp/zwei.md"
expect "Missing file" "File not found" "$build" --check "$tmp/fehlt.md"
expect "Note without --book" "Variable not in the frontmatter" "$build" --check "$tmp/Mein Ordner/Zwei Worte.md"
expect "Note with --book" "No problems" "$build" --check --book "$tmp/Mein Buch.md" "$tmp/Mein Ordner/Zwei Worte.md"
printf -- '---\nlogo: fehlt.png\nchapter-right: true\n---\n\nText\n' > "$tmp/logo.md"
expect "Missing logo" "Logo not found: fehlt.png" "$build" --check "$tmp/logo.md"
printf 'x' > "$tmp/da.png"; printf -- '---\nlogo: da.png\n---\n\nText\n' > "$tmp/logo.md"
expect "Logo without chapter-right" "logo needs chapter-right" "$build" --check "$tmp/logo.md"
# Player edition: tests/spieler/ marks everything secret with SL- in the text or geheim in the file name
got="$(DND_PLAYER=1 pandoc tests/spieler/Buch.md -f "$tc/reader/obsidian-reader.lua" -t latex --top-level-division=chapter \
        -L "$tc/filters/obsidian.lua" -L "$tc/filters/dnd-blocks.lua" -L "$tc/filters/dnd-layout.lua" 2>/dev/null | sed "s|$PWD/||g")"
if [ "${1:-}" = "--update" ]; then
  printf '%s\n' "$got" > tests/expected/spieler.tex
elif ! diff -u tests/expected/spieler.tex <(printf '%s\n' "$got"); then
  echo "FAILED: player edition"; fail=1
elif grep -E 'SL-|geheim' <<< "$got"; then
  echo "FAILED: player edition contains GM info"; fail=1
else
  echo "ok: player edition"
fi
expect "Editions" "== Edition: player" "$build" --check --editions "screen player" tests/spieler/Buch.md
if "$build" --check --editions "screen player" tests/spieler/Buch.md >/dev/null 2>&1; then echo "ok: editions without errors"; else echo "FAILED: editions without errors"; fail=1; fi
# The older German option names still work
expect "German option --fassungen" "== Edition: spieler" "$build" --check --fassungen "bildschirm spieler" tests/spieler/Buch.md
expect "German option --buch" "No problems" "$build" --check --buch "$tmp/Mein Buch.md" "$tmp/Mein Ordner/Zwei Worte.md"
expect "Unknown edition" "Unknown edition: gm" "$build" --editions gm tests/spieler/Buch.md
expect "Placeholders without --release" "No problems" "$build" --check tests/spieler/Buch.md
expect "Placeholders with --release" "2 problem(s)" "$build" --release tests/spieler/Buch.md
expect "Missing title with --release" "title is missing" "$build" --release "$tmp/eins.md"
printf -- '---\ntitle: T\nauthor: A\n---\n\n![[Wolf]]\n' > "$tmp/srd.md"
printf '%%%% Quelle: SRD 5.2.1, CC BY 4.0, siehe [[SRD-Lizenz]] %%%%\n\nText\n' > "$tmp/Wolf.md"
expect "SRD without attribution" "SRD 5.2.1 without attribution" "$build" --release "$tmp/srd.md"
printf '\n> [!legal|5.2.1]\n' >> "$tmp/srd.md"
expect "SRD with attribution" "No problems" "$build" --release "$tmp/srd.md"
# Starter kit: example book and all templates (with {{title}} filled in) without messages
expect "Starter kit" "No problems" "$build" --check "examples/start/books/*.md"
mkdir -p "$tmp/templates/.obsidian"
for t in examples/start/_templates/*.md; do sed 's/{{title}}/Test/g' "$t" > "$tmp/templates/$(basename "$t")"; done
expect "Templates" "No problems" "$build" --check "$tmp/templates/*.md"
# Index: xindy sorts umlauts like their base letter, also in subentries and next to entries with a sort key
printf -- '---\nlang: de\n---\n\n[Lost]{.idx} [Lächelnd]{.idx} [Mutter]{.idx} [Mühlhof]{.idx} \\index{Ort!Zaun}\\index{Ort!Übung}\\index{Laden@Läden}\n' > "$tmp/index.md"
DND_OUT="$tmp/out" "$build" "$tmp/index.md" > "$tmp/index.log" 2>&1 || tail -20 "$tmp/index.log"
expect "Index sorting" "Lächelnd Läden Lost Mühlhof Mutter Ort Übung Zaun" \
  bash -c "sed -nE 's/^ *.(sub)?item ([^,]*).*/\2/p' '$tmp/out/index.ind' | paste -sd' '"
cmp examples/start/.obsidian/snippets/dnd-callouts.css examples/vault/.obsidian/snippets/dnd-callouts.css || fail=1
exit $fail
