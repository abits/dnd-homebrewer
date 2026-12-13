# Build-Umgebung: Pandoc 3.14 + TeX Live 2026 + rpgtex + Toolchain. Auch Basis der GitHub Action.
FROM pandoc/latex:3.14-ubuntu

# Pakete, die rpgtex (dndbook) und sein example.tex zusätzlich brauchen (aus den .fls-Dateien eines Testbuilds ermittelt)
RUN tlmgr update --self \
 && tlmgr install \
      bookman courier gillius kpfonts initials cfr-initials \
      babel-german contour enumitem environ fontaxes gensymb hang lettrine lipsum \
      multitoc numprint pdfcol ragged2e sttools tcolorbox tikzfill titlesec tocloft \
      trimspaces xkeyval \
      fontawesome5 makeindex

RUN apt-get update \
 && apt-get install -y --no-install-recommends just \
 && rm -rf /var/lib/apt/lists/*

# Toolchain samt rpgtex (Submodule muss beim Build ausgecheckt sein)
COPY _toolchain /opt/dnd-homebrewer/_toolchain
RUN test -f /opt/dnd-homebrewer/_toolchain/vendor/dnd/dndbook.cls \
 || (echo "rpgtex fehlt: git submodule update --init" >&2; exit 1)
ENV PATH="/opt/dnd-homebrewer/_toolchain/bin:${PATH}" \
    LANG=C.UTF-8 LC_ALL=C.UTF-8

WORKDIR /data
ENTRYPOINT ["dnd-build"]
