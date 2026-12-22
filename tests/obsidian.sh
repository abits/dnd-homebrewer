#!/usr/bin/env bash
# Teststrecke mit echtem Obsidian (nur Linux x86_64): lädt Obsidian und Playwright nach _build/obsidian-app,
# startet die App ohne Bildschirm und führt tests/obsidian_test.js aus.
# Ergebnis in _build/obsidian/: benutzte Vaults (mit dem Buch books/Probe Buch.md) und Screenshots.
set -euo pipefail
cd "$(dirname "$0")/.."
version=1.15.1
sha256=f77b6dfc8c040214f2febad2b1b9b051b6a838a47b0f4fb90a31cfcb79b8fcec
playwright=1.56.1

app="$PWD/_build/obsidian-app/$version"
if [ ! -x "$app/opt/Obsidian/obsidian" ]; then
  mkdir -p "$app"
  deb="$app/obsidian.deb"
  curl -fsSL --retry 3 -o "$deb" "https://github.com/obsidianmd/obsidian-releases/releases/download/v$version/obsidian_${version}_amd64.deb"
  echo "$sha256  $deb" | sha256sum -c --quiet
  dpkg-deb -x "$deb" "$app"
  rm "$deb"
fi
[ -d "$app/node_modules/playwright-core" ] || npm install --silent --no-audit --no-fund --prefix "$app" "playwright-core@$playwright"

OBSIDIAN_BIN="$app/opt/Obsidian/obsidian" NODE_PATH="$app/node_modules" \
  xvfb-run -a -s "-screen 0 1400x1000x24" node tests/obsidian_test.js
