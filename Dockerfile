# Build environment: Pandoc 3.14 + TeX Live 2026 + rpgtex + toolchain. Also the base of the GitHub Action.
FROM pandoc/latex:3.14-ubuntu

# Extra packages that rpgtex (dndbook) and its example.tex need (taken from the .fls files of a test build)
# The CTAN redirector picks a random mirror; at the end of 2026 one of them served a broken signature.
# So try several repositories in turn.
RUN pkgs="bookman courier gillius kpfonts initials cfr-initials \
      babel-german contour enumitem environ fontaxes gensymb hang lettrine lipsum \
      multitoc numprint pdfcol ragged2e sttools tcolorbox tikzfill titlesec tocloft \
      trimspaces xkeyval fontawesome5 hyphen-german hyphen-english augie" \
 && for repo in https://mirror.ctan.org/systems/texlive/tlnet \
                https://ftp.fau.de/ctan/systems/texlive/tlnet \
                https://mirrors.mit.edu/CTAN/systems/texlive/tlnet; do \
      tlmgr option repository "$repo" && tlmgr update --self && tlmgr install $pkgs && ok=1 && break; \
      echo "Repository $repo failed, trying the next one" >&2; \
    done \
 && [ -n "$ok" ]

# xindy sorts the index (makeindex cannot handle umlauts)
RUN apt-get update \
 && apt-get install -y --no-install-recommends just xindy \
 && rm -rf /var/lib/apt/lists/*

LABEL org.opencontainers.image.source="https://github.com/abits/dnd-homebrewer" \
      org.opencontainers.image.licenses="MIT" \
      org.opencontainers.image.description="Obsidian → Pandoc/LaTeX (rpgtex) for D&D homebrew. Unofficial, not affiliated with Wizards of the Coast. Third-party licenses: /opt/dnd-homebrewer/NOTICE"

# Toolchain including rpgtex (the submodule must be checked out for the build)
COPY LICENSE NOTICE /opt/dnd-homebrewer/
COPY _toolchain /opt/dnd-homebrewer/_toolchain
RUN test -f /opt/dnd-homebrewer/_toolchain/vendor/dnd/dndbook.cls \
 || (echo "rpgtex is missing: git submodule update --init" >&2; exit 1)
ENV PATH="/opt/dnd-homebrewer/_toolchain/bin:${PATH}" \
    LANG=C.UTF-8 LC_ALL=C.UTF-8

WORKDIR /data
ENTRYPOINT ["dnd-build"]
