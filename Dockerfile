# Build-Umgebung: Pandoc 3.14 + TeX Live 2026 + rpgtex-Abhängigkeiten + just
FROM pandoc/latex:3.14-ubuntu

# Pakete, die rpgtex (dndbook) und sein example.tex zusätzlich brauchen (aus den .fls-Dateien eines Testbuilds ermittelt)
RUN tlmgr update --self \
 && tlmgr install \
      bookman courier gillius kpfonts initials cfr-initials \
      babel-german contour enumitem environ fontaxes gensymb hang lettrine lipsum \
      multitoc numprint pdfcol ragged2e sttools tcolorbox tikzfill titlesec tocloft \
      trimspaces xkeyval

RUN apt-get update \
 && apt-get install -y --no-install-recommends just \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /data
ENTRYPOINT ["just"]
