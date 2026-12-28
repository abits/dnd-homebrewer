#!/usr/bin/env bash
# Tests with the real Obsidian app (Linux x86_64 only): downloads Obsidian and Playwright to _build/obsidian-app,
# starts the app without a screen and runs tests/obsidian_test.js.
# Result in _build/obsidian/: the vaults used (with the book books/Test Book.md) and screenshots.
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
