# Obsidian → LaTeX → PDF. Aufruf: just pdf hallo-welt
set positional-arguments

export TEXINPUTS := "./_toolchain/vendor/dnd//:./_toolchain/tex//:"
image := "dnd-homebrewer:latest"

default:
    @just --list

# Buch-Notiz books/<name>.md → _build/<name>.tex
tex name:
    mkdir -p _build
    pandoc "books/{{name}}.md" \
      -f markdown+wikilinks_title_after_pipe+alerts+mark \
      -t latex --top-level-division=chapter \
      --template _toolchain/template/dnd.latex \
      -o "_build/{{name}}.tex"

# Buch-Notiz → _build/<name>.pdf
pdf name: (tex name)
    latexmk -pdf -interaction=nonstopmode -halt-on-error -outdir=_build "_build/{{name}}.tex"

# rpgtex-Beispiel bauen (prüft die TeX-Installation)
example:
    mkdir -p _build
    latexmk -pdf -interaction=nonstopmode -halt-on-error -outdir=_build -usepretex='\AddToHook{begindocument/before}{\RequirePackage{dnd-fixes}}' _toolchain/vendor/dnd/example.tex

clean:
    rm -rf _build

# Docker-Image bauen
docker-build:
    docker build -t {{image}} .

# Beliebiges just-Ziel im Container ausführen, z. B. just docker pdf hallo-welt
docker *args:
    docker run --rm -v "$PWD":/data -u "$(id -u):$(id -g)" -e HOME=/tmp {{image}} {{args}}
