# Licenses and legal

As of December 17, 2026, image `ghcr.io/abits/dnd-homebrewer:v1.1.0`, rpgtex commit `2dc5f9d`. This is a careful review, not legal advice. Where something is uncertain, it says so.

## What is where?

- **Image**: base image `pandoc/latex:3.14-ubuntu`, additional TeX Live packages, `just`, `xindy`, and `_toolchain/` (own code + rpgtex). `examples/`, `tests/` and `docs/` are **not** in the image.
- **Repo**: also contains the example vault, tests and docs.

## Overview

| Component | Where | License | ok? | Action |
| --- | --- | --- | --- | --- |
| Own code (filters, reader, template, `dnd-extras.sty`, `dnd-fixes.sty`, `dnd-build`) | Image + repo | previously **none** → now MIT | ✓ | `LICENSE` added |
| rpgtex ([DND-5e-LaTeX-Template](https://github.com/rpgtex/DND-5e-LaTeX-Template)) incl. `paper.jpg`, `footerscroll` | Image + submodule | [MIT](https://github.com/rpgtex/DND-5e-LaTeX-Template/blob/master/LICENSE) | ✓ | License file is in the image (`vendor/dnd/LICENSE`), named in NOTICE |
| Fonts used by rpgtex: `bookman` (URW), `gillius2`, `kpfonts`, `Royal`/`cfr-initials` | Image | free TeX Live licenses (GPL with font exception or LPPL, according to CTAN; not every one read individually) | ✓ | none. These are **not** WotC fonts, only free fonts that look similar. The font exception allows embedding in the PDF |
| Handwriting font `augie` (character sheet) | Image | part of TeX Live, free license according to CTAN (not read in detail) | ✓ | none |
| Solbera fonts (D&D recreations) | only mentioned in `docs/color-palette.md` | [CC BY-SA 4.0](https://github.com/jonathonf/solbera-dnd-fonts) | ✓ | not included, nothing to do |
| Icons: `fontawesome5` | Image | [Font Awesome Free](https://fontawesome.com/license/free): fonts SIL OFL 1.1, icons CC BY 4.0, LaTeX code LPPL | ✓ | Attribution is in the package files; named in NOTICE |
| Other TeX packages (tcolorbox, titlesec, …) | Image | LPPL and others, all free ([TeX Live guidelines](https://ftp.math.utah.edu/pub/tex/historic/systems/texlive/2025/web/copying.html)) | ✓ | listed in NOTICE |
| Pandoc | Image (base) | GPL-2.0-or-later | ✓ with a note | Distributing GPL binaries requires access to the source: links to [jgm/pandoc](https://github.com/jgm/pandoc) and [pandoc/dockerfiles](https://github.com/pandoc/dockerfiles) in NOTICE. Common and sufficient for an unmodified upstream image, but strictly speaking a gray area |
| Ubuntu base | Image (base) | various free licenses | ✓ | `/usr/share/doc/*/copyright` stays in the image |
| `just` | Image | CC0-1.0 | ✓ | none |
| `xindy` with GNU CLISP | Image | GPL-2.0-or-later | ✓ | unmodified Ubuntu packages, named in NOTICE |
| Example vault: texts, adventure, NPCs, spells, items, images | Repo | own → CC BY 4.0 | ✓ | `examples/vault/LICENSE` added (fits the SRD, which is CC BY 4.0 itself) |
| Example vault: `Cellar Rat Swarm` | Repo | is the *Swarm of Rats* from the [SRD 5.1](https://dnd.wizards.com/resources/systems-reference-document), CC BY 4.0 | ✓ with attribution | SRD attribution in NOTICE, README and `examples/vault/LICENSE`. The vault README used to say "no official monsters"; that was wrong and has been corrected |
| SRD elements: *Nimble Escape*, *Keen Smell*, standard text for legendary actions, spell names (*minor illusion*, *thaumaturgy*, *fire bolt* …), German rules terms in the filters and tests (RK, TP, HG) | Repo | SRD 5.1 or [German SRD 5.1](https://media.wizards.com/2023/downloads/dnd/SRD_CC_v5.1_DE.pdf), CC BY 4.0 | ✓ with attribution | as above. *hex* is a spell name from the PHB; a mere name is not a problem |
| `scripts/srd-import.py` | Repo | own code, MIT | ✓ | Contains no monsters or spells, but reads them on the user's machine from the official PDF of the SRD 5.2.1 (CC BY 4.0). The generated notes do not belong in this repo; the script also creates the attribution as `SRD-Lizenz.md` |
| Product identity / setting names (Beholder, Mind Flayer, Forgotten Realms, …) | – | – | ✓ | checked by search: does not occur |
| Stat block 2024 (`[!monster\|2024]`) | Image + repo | own LaTeX implementation | ✓ (low residual risk) | No copied material, only a similar layout. Design ("trade dress") is hardly protected; rpgtex has done the same for 2014 for years |
| Color palette `Pal*` | Repo + image | color values, own measurement | ✓ | Color values cannot be protected. The book scans themselves are not in the repo (Git history checked) |
| Images in `examples/vault/assets`, `docs/img`, `tests/vault/img` | Repo | own (generated with `_generate.py`) | ✓ | none |
| Name "D&D" in the project and action name, README | Repo, action, image | trademark of WotC | ⚠ low risk | Descriptive use is common. Disclaimer "unofficial, not affiliated" added to README, NOTICE and image label. An action name without "D&D" (e.g. "Homebrewer") would be more cautious |

## Conclusion

The image may stay public. It contains no material by Wizards of the Coast, and all third-party components may be redistributed freely. What was missing was paperwork: a license for the repo (code MIT, example vault CC BY 4.0), a NOTICE file with the third-party licenses, and the SRD attribution for the example vault. All of this has been added.

For your own books: the toolchain is neutral. If you use it to typeset and publish monsters or text from non-SRD books, you need your own rights to them.

## Sources

- rpgtex license: <https://github.com/rpgtex/DND-5e-LaTeX-Template/blob/master/LICENSE>
- SRD 5.1 (CC BY 4.0) and required attribution: <https://dnd.wizards.com/resources/systems-reference-document>
- SRD 5.1 German: <https://media.wizards.com/2023/downloads/dnd/SRD_CC_v5.1_DE.pdf>
- SRD 5.2: <https://dndbeyond.com/srd>
- WotC Fan Content Policy: <https://company.wizards.com/en/legal/fancontentpolicy>
- Font Awesome Free: <https://fontawesome.com/license/free>
- TeX Live, licenses: <https://ftp.math.utah.edu/pub/tex/historic/systems/texlive/2025/web/copying.html>
- Pandoc images: <https://github.com/pandoc/dockerfiles>
