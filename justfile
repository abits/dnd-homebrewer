# Obsidian → LaTeX → PDF
#   just pdf examples/vault/books/tower-of-ash.md
set positional-arguments

image := "dnd-homebrewer:latest"

default:
    @just --list

# Book note(s) → _build/<name>.pdf (also globs like 'books/*.md')
pdf +books:
    _toolchain/bin/dnd-build "$@"

# Rebuild on every change in the vault (Ctrl+C stops)
watch +books:
    _toolchain/bin/dnd-build --watch "$@"

# Check only: broken links, embeds, images, variables (no PDF)
check +books:
    _toolchain/bin/dnd-build --check "$@"

# Print edition → _build/<name>-print.pdf (no background, with bleed)
print +books:
    _toolchain/bin/dnd-build --print "$@"

# Player edition → _build/<name>-player.pdf (without anything that is only for the GM)
player +books:
    _toolchain/bin/dnd-build --player "$@"

# Screen, print and player edition in one run
all +books:
    _toolchain/bin/dnd-build --editions "screen print player" "$@"

# Check before publishing: like check, plus placeholders, title, author, SRD attribution
release +books:
    _toolchain/bin/dnd-build --release "$@"

# Single note(s) with the settings of a book, e.g. just note books/adventure.md "bestiary/Old Dragon.md"
note book +notes:
    _toolchain/bin/dnd-build --book "$@"

# Older German recipe names
alias spieler := player
alias alle := all
alias notiz := note

# Filter tests (Markdown → expected LaTeX)
test:
    tests/run.sh

# Tests with the real Obsidian app (Linux x86_64, needs Node and xvfb)
test-obsidian:
    tests/obsidian.sh

# Build the rpgtex example (checks the TeX installation)
example:
    mkdir -p _build
    TEXINPUTS=./_toolchain/vendor/dnd//:./_toolchain/tex//: latexmk -pdf -interaction=nonstopmode -halt-on-error -outdir=_build -usepretex='\AddToHook{begindocument/before}{\RequirePackage{dnd-fixes}}' _toolchain/vendor/dnd/example.tex

clean:
    rm -rf _build

# Build the Docker image
docker-build:
    docker build -t {{image}} .

# Build book note(s) in the container, e.g. just docker examples/vault/books/tower-of-ash.md
docker +books:
    docker run --rm -v "$PWD":/data -u "$(id -u):$(id -g)" -e HOME=/tmp {{image}} "$@"

# Watch mode in the container
docker-watch +books:
    docker run --rm -it --init -v "$PWD":/data -u "$(id -u):$(id -g)" -e HOME=/tmp {{image}} --watch "$@"
