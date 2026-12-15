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
exit $fail
