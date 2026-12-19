# Build-Umgebung: Pandoc 3.14 + TeX Live 2026 + rpgtex + Toolchain. Auch Basis der GitHub Action.
FROM pandoc/latex:3.14-ubuntu

# Pakete, die rpgtex (dndbook) und sein example.tex zusätzlich brauchen (aus den .fls-Dateien eines Testbuilds ermittelt)
# Der CTAN-Redirector wählt zufällig einen Mirror; einer lieferte Ende 2026 eine kaputte Signatur.
# Darum der Reihe nach mehrere Repositories probieren.
RUN pkgs="bookman courier gillius kpfonts initials cfr-initials \
      babel-german contour enumitem environ fontaxes gensymb hang lettrine lipsum \
      multitoc numprint pdfcol ragged2e sttools tcolorbox tikzfill titlesec tocloft \
      trimspaces xkeyval fontawesome5 makeindex hyphen-german hyphen-english augie" \
 && for repo in https://mirror.ctan.org/systems/texlive/tlnet \
                https://ftp.fau.de/ctan/systems/texlive/tlnet \
                https://mirrors.mit.edu/CTAN/systems/texlive/tlnet; do \
      tlmgr option repository "$repo" && tlmgr update --self && tlmgr install $pkgs && ok=1 && break; \
      echo "Repository $repo fehlgeschlagen, nächstes" >&2; \
    done \
 && [ -n "$ok" ]

RUN apt-get update \
 && apt-get install -y --no-install-recommends just \
 && rm -rf /var/lib/apt/lists/*

LABEL org.opencontainers.image.source="https://github.com/abits/dnd-homebrewer" \
      org.opencontainers.image.licenses="MIT" \
      org.opencontainers.image.description="Obsidian → Pandoc/LaTeX (rpgtex) für D&D-Homebrew. Inoffiziell, nicht mit Wizards of the Coast verbunden. Drittlizenzen: /opt/dnd-homebrewer/NOTICE"

# Toolchain samt rpgtex (Submodule muss beim Build ausgecheckt sein)
COPY LICENSE NOTICE /opt/dnd-homebrewer/
COPY _toolchain /opt/dnd-homebrewer/_toolchain
RUN test -f /opt/dnd-homebrewer/_toolchain/vendor/dnd/dndbook.cls \
 || (echo "rpgtex fehlt: git submodule update --init" >&2; exit 1)
ENV PATH="/opt/dnd-homebrewer/_toolchain/bin:${PATH}" \
    LANG=C.UTF-8 LC_ALL=C.UTF-8

WORKDIR /data
ENTRYPOINT ["dnd-build"]
