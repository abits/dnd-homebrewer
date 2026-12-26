# Obsidian → LaTeX → PDF
#   just pdf examples/vault/books/turm-der-asche.md
set positional-arguments

image := "dnd-homebrewer:latest"

default:
    @just --list

# Buch-Notiz(en) → _build/<name>.pdf (auch Globs wie 'books/*.md')
pdf +books:
    _toolchain/bin/dnd-build "$@"

# Bei jeder Änderung im Vault neu bauen (Strg+C beendet)
watch +books:
    _toolchain/bin/dnd-build --watch "$@"

# Nur prüfen: kaputte Links, Embeds, Bilder, Variablen (kein PDF)
check +books:
    _toolchain/bin/dnd-build --check "$@"

# Druckfassung → _build/<name>-print.pdf (ohne Hintergrund, mit Beschnitt)
print +books:
    _toolchain/bin/dnd-build --print "$@"

# Spielerfassung → _build/<name>-spieler.pdf (ohne alles, was nur für die Spielleitung ist)
spieler +books:
    _toolchain/bin/dnd-build --spieler "$@"

# Bildschirm-, Druck- und Spielerfassung in einem Lauf
alle +books:
    _toolchain/bin/dnd-build --fassungen "bildschirm druck spieler" "$@"

# Vor der Veröffentlichung prüfen: wie check, dazu Platzhalter, Titel, Autor, SRD-Quellenangabe
release +books:
    _toolchain/bin/dnd-build --release "$@"

# Einzelne Notiz(en) mit den Einstellungen eines Buchs, z. B. just notiz books/abenteuer.md "bestiary/Alter Drache.md"
notiz buch +notizen:
    _toolchain/bin/dnd-build --buch "$@"

# Filter-Tests (Markdown → erwartetes LaTeX)
test:
    tests/run.sh

# Teststrecke mit echtem Obsidian (Linux x86_64, braucht Node und xvfb)
test-obsidian:
    tests/obsidian.sh

# rpgtex-Beispiel bauen (prüft die TeX-Installation)
example:
    mkdir -p _build
    TEXINPUTS=./_toolchain/vendor/dnd//:./_toolchain/tex//: latexmk -pdf -interaction=nonstopmode -halt-on-error -outdir=_build -usepretex='\AddToHook{begindocument/before}{\RequirePackage{dnd-fixes}}' _toolchain/vendor/dnd/example.tex

clean:
    rm -rf _build

# Docker-Image bauen
docker-build:
    docker build -t {{image}} .

# Buch-Notiz(en) im Container bauen, z. B. just docker examples/vault/books/turm-der-asche.md
docker +books:
    docker run --rm -v "$PWD":/data -u "$(id -u):$(id -g)" -e HOME=/tmp {{image}} "$@"

# Watch-Modus im Container
docker-watch +books:
    docker run --rm -it --init -v "$PWD":/data -u "$(id -u):$(id -g)" -e HOME=/tmp {{image}} --watch "$@"
