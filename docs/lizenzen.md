# Lizenzen und Rechtliches

Stand: 17.12.2026, Image `ghcr.io/abits/dnd-homebrewer:v1.1.0`, rpgtex-Commit `2dc5f9d`. Das ist eine sorgfältige Durchsicht, keine Rechtsberatung. Wo etwas unsicher ist, steht es dabei.

## Was steckt wo?

- **Image**: Basis-Image `pandoc/latex:3.14-ubuntu`, zusätzliche TeX-Live-Pakete, `just`, und `_toolchain/` (eigener Code + rpgtex). `examples/`, `tests/` und `docs/` sind **nicht** im Image.
- **Repo**: zusätzlich Beispiel-Vault, Tests, Doku.

## Übersicht

| Bestandteil | Wo | Lizenz | ok? | Maßnahme |
| --- | --- | --- | --- | --- |
| Eigener Code (Filter, Reader, Template, `dnd-extras.sty`, `dnd-fixes.sty`, `dnd-build`) | Image + Repo | bisher **keine** → jetzt MIT | ✓ | `LICENSE` ergänzt |
| rpgtex ([DND-5e-LaTeX-Template](https://github.com/rpgtex/DND-5e-LaTeX-Template)) inkl. `paper.jpg`, `footerscroll` | Image + Submodule | [MIT](https://github.com/rpgtex/DND-5e-LaTeX-Template/blob/master/LICENSE) | ✓ | Lizenzdatei liegt im Image (`vendor/dnd/LICENSE`), in NOTICE genannt |
| Fonts von rpgtex: `bookman` (URW), `gillius2`, `kpfonts`, `Royal`/`cfr-initials` | Image | freie TeX-Live-Lizenzen (GPL mit Font-Exception bzw. LPPL, laut CTAN; nicht jede einzeln nachgelesen) | ✓ | keine. Es sind **keine** WotC-Schriften, nur ähnlich wirkende freie Fonts. Font-Exception erlaubt das Einbetten ins PDF |
| Handschrift `augie` (Charakterbogen) | Image | Teil von TeX Live, freie Lizenz laut CTAN (nicht im Einzelnen nachgelesen) | ✓ | keine |
| Solbera-Fonts (D&D-Nachbauten) | nur in `docs/farbpalette.md` erwähnt | [CC BY-SA 4.0](https://github.com/jonathonf/solbera-dnd-fonts) | ✓ | nicht enthalten, nichts zu tun |
| Icons: `fontawesome5` | Image | [Font Awesome Free](https://fontawesome.com/license/free): Fonts SIL OFL 1.1, Icons CC BY 4.0, LaTeX-Code LPPL | ✓ | Attribution steckt in den Paketdateien; in NOTICE genannt |
| Übrige TeX-Pakete (tcolorbox, titlesec, …) | Image | LPPL u. a., alles frei ([TeX-Live-Richtlinien](https://ftp.math.utah.edu/pub/tex/historic/systems/texlive/2025/web/copying.html)) | ✓ | in NOTICE gelistet |
| Pandoc | Image (Basis) | GPL-2.0-or-later | ✓ mit Hinweis | Weitergabe von GPL-Binaries braucht Zugang zum Quelltext: Link auf [jgm/pandoc](https://github.com/jgm/pandoc) und [pandoc/dockerfiles](https://github.com/pandoc/dockerfiles) in NOTICE. Üblich und ausreichend für ein unverändertes Upstream-Image, streng genommen aber ein Graubereich |
| Ubuntu-Basis | Image (Basis) | diverse freie Lizenzen | ✓ | `/usr/share/doc/*/copyright` bleibt im Image |
| `just` | Image | CC0-1.0 | ✓ | keine |
| Beispiel-Vault: Texte, Abenteuer, NPCs, Zauber, Gegenstände, Bilder | Repo | eigene → CC BY 4.0 | ✓ | `examples/vault/LICENSE` ergänzt (passt zum SRD, das selbst CC BY 4.0 ist) |
| Beispiel-Vault: `Kellerratten-Schwarm` | Repo | ist der *Swarm of Rats* aus dem [SRD 5.1](https://dnd.wizards.com/resources/systems-reference-document), CC BY 4.0 | ✓ mit Attribution | SRD-Quellenangabe in NOTICE, README und `examples/vault/LICENSE`. Vorher stand im Vault-README „keine offiziellen Monster“, das war falsch und ist korrigiert |
| SRD-Bausteine: *Nimble Escape*, *Keen Smell*, Standardtext legendärer Aktionen, Zaubernamen (*minor illusion*, *thaumaturgy*, Feuerball, Schild …), deutsche Regelbegriffe (RK, TP, HG) | Repo | SRD 5.1 bzw. [deutsche SRD 5.1](https://media.wizards.com/2023/downloads/dnd/SRD_CC_v5.1_DE.pdf), CC BY 4.0 | ✓ mit Attribution | wie oben. *hex* ist ein Zaubername aus dem PHB; ein bloßer Name ist unkritisch |
| `scripts/srd-import.py` | Repo | eigener Code, MIT | ✓ | Enthält keine Monster oder Zauber, sondern liest sie beim Nutzer aus dem offiziellen PDF des SRD 5.2.1 (CC BY 4.0). Die erzeugten Notizen gehören nicht in dieses Repo; die Quellenangabe legt das Skript als `SRD-Lizenz.md` mit an |
| Product Identity / Setting-Namen (Beholder, Mind Flayer, Forgotten Realms, …) | – | – | ✓ | per Suche geprüft: kommt nicht vor |
| Stat Block 2024 (`[!monster\|2024]`) | Image + Repo | eigene LaTeX-Umsetzung | ✓ (geringes Restrisiko) | Kein kopiertes Material, nur ähnliches Layout. Gestaltung („trade dress“) ist kaum geschützt; rpgtex macht seit Jahren dasselbe für 2014 |
| Farbpalette `Pal*` | Repo + Image | Farbwerte, eigene Messung | ✓ | Farbwerte sind nicht schutzfähig. Die Buch-Scans selbst sind nicht im Repo (Git-Historie geprüft) |
| Bilder `examples/vault/assets`, `docs/img`, `tests/vault/img` | Repo | eigene (per `_generate.py` erzeugt) | ✓ | keine |
| Name „D&D“ in Projekt- und Action-Name, README | Repo, Action, Image | Marke von WotC | ⚠ geringes Risiko | beschreibende Nennung ist üblich. Disclaimer „inoffiziell, nicht verbunden“ in README, NOTICE und Image-Label ergänzt. Vorsichtiger wäre ein Action-Name ohne „D&D“ (z. B. „Homebrewer“) |

## Fazit

Das Image darf öffentlich bleiben. Im Image steckt kein Material von Wizards of the Coast, alle Drittkomponenten sind frei weitergebbar. Was fehlte, waren Papiere: eine Lizenz fürs Repo (Code MIT, Beispiel-Vault CC BY 4.0), eine NOTICE-Datei mit Drittlizenzen und die SRD-Quellenangabe für den Beispiel-Vault. Das ist jetzt ergänzt.

Für eigene Bücher gilt: Die Toolchain ist neutral. Wer damit Monster oder Texte aus nicht-SRD-Büchern setzt und veröffentlicht, braucht dafür eigene Rechte.

## Quellen

- rpgtex-Lizenz: <https://github.com/rpgtex/DND-5e-LaTeX-Template/blob/master/LICENSE>
- SRD 5.1 (CC BY 4.0) und Pflicht-Attribution: <https://dnd.wizards.com/resources/systems-reference-document>
- SRD 5.1 Deutsch: <https://media.wizards.com/2023/downloads/dnd/SRD_CC_v5.1_DE.pdf>
- SRD 5.2: <https://dndbeyond.com/srd>
- WotC Fan Content Policy: <https://company.wizards.com/en/legal/fancontentpolicy>
- Font Awesome Free: <https://fontawesome.com/license/free>
- TeX Live, Lizenzen: <https://ftp.math.utah.edu/pub/tex/historic/systems/texlive/2025/web/copying.html>
- Pandoc-Images: <https://github.com/pandoc/dockerfiles>
