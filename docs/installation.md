# Installation

There are three ways to use the toolchain. For everyday work, one of them is enough.

| Way | What for | What you need |
| --- | --- | --- |
| [GitHub Action](#github-action) | PDFs automatically on every push | A GitHub repo with your vault |
| [Docker](#docker) | Build locally without installing TeX | Docker, optionally `just` |
| [Local](#local-without-docker) | Fastest iteration while writing | Pandoc 3.14, TeX Live, `just` |

In all cases you write in [Obsidian](https://obsidian.md) or another editor ([without Obsidian](without-obsidian.md), e.g. Neovim). You need no plugin and no web server.

## Starter kit for a new vault

[`examples/start`](../examples/start) is a ready-made vault to copy:

```sh
git clone https://github.com/abits/dnd-homebrewer
cp -r dnd-homebrewer/examples/start my-vault
cd my-vault
just pdf books/my-adventure.md     # → _build/my-adventure.pdf
```

It contains a book note with one chapter and one monster, [templates](usage.md#templates) for the most important blocks, the CSS snippet, the workflows for the GitHub Action and a `justfile` with these commands:

| Command | What it does |
| --- | --- |
| `pdf` | builds the book |
| `watch` | rebuilds on every change |
| `check` | only checks, no PDF |
| `print` | print edition |
| `player` | player edition |
| `all` | screen, print and player edition |
| `release` | pre-release check |
| `note` | builds a single note |

The commands start the published image, so you only need Docker and [`just`](https://github.com/casey/just). `just update` fetches the latest 1.x version. The hidden folders `.obsidian` and `.github` belong to the kit.

Open the folder in Obsidian with *Open folder as vault*. The snippet and the template folder are already set up.

## Setting up an existing vault

1. Create a vault or take an existing one. The toolchain recognizes the vault root by the folder `.obsidian`. If it is missing (for example because `.obsidian/` is in `.gitignore`), the GitHub Action treats the whole repo as the vault. Locally, create it as an empty folder or set `DND_VAULT`, see [Without Obsidian](without-obsidian.md#setting-the-vault-root).
2. Copy [`examples/vault/.obsidian/snippets/dnd-callouts.css`](../examples/vault/.obsidian/snippets/dnd-callouts.css) to `<your-vault>/.obsidian/snippets/`.
3. In Obsidian: *Settings → Appearance → CSS snippets* → turn on `dnd-callouts`. Monsters, spells and boxes then look similar in the editor to how they look in the PDF. The colors need Obsidian 1.13 or newer. If the snippet has been in your vault for a while, copy it again: since 1.13, Obsidian no longer shows the colors of the old version.
4. Recommended: *Settings → Files and links → New link format: Shortest path when possible*. Like Obsidian, the toolchain finds files by file name.

## GitHub Action

Create `.github/workflows/pdf.yml` in your vault repo:

```yaml
name: PDF
on: [push]
jobs:
  pdf:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
      - uses: abits/dnd-homebrewer@v1
        with:
          books: books/*.md      # one or more book notes, globs allowed
          output: _build         # default
          # lang: en             # optional: overrides lang in the frontmatter
          # check: true          # optional: only check, no PDF (the job fails on broken links)
          # print: true          # optional: print edition <book>-print.pdf with bleed
          # editions: screen print player   # optional: several editions in one run
          # release: true        # optional: pre-release check, no PDF
          # version: v1.0        # optional: version on the title page
      - uses: actions/upload-artifact@v7
        with:
          name: pdfs
          path: _build/*.pdf
```

After every push, the PDFs are attached to the workflow run under *Artifacts*. `editions: screen print player` builds the screen, print and [player edition](usage.md#player-edition) together. [Publishing an adventure](usage.md#publishing-an-adventure) explains how a tag gets you a draft release with the PDFs. A first step with `check: true` reports all broken links at once before anything is built.

> Requirement: a release `v1.x.y` is tagged in the toolchain repo. Only then does the image `ghcr.io/abits/dnd-homebrewer:v1.x.y` exist, which the action points to. See [Releasing the toolchain image](#releasing-the-toolchain-image).

## Docker

```sh
git clone --recurse-submodules https://github.com/abits/dnd-homebrewer
cd dnd-homebrewer
docker build -t dnd-homebrewer .
```

Then in the folder of your vault:

```sh
docker run --rm -v "$PWD":/data -u "$(id -u):$(id -g)" -e HOME=/tmp dnd-homebrewer books/my-book.md
```

With `just` in the toolchain repo, the same is shorter: `just docker-build`, then `just docker examples/vault/books/tower-of-ash.md`. Live preview in the container: `just docker-watch examples/vault/books/tower-of-ash.md`.

Instead of building the image yourself, you can use the published one: `ghcr.io/abits/dnd-homebrewer:v1`.

## Local without Docker

You need:

- [Pandoc 3.14](https://github.com/jgm/pandoc/releases/tag/3.14) or newer
- TeX Live with `pdflatex` and `latexmk`, plus the packages from the [`Dockerfile`](../Dockerfile) (`tlmgr install …`). The easiest way is `texlive-full`.
- `xindy` for books with an index (`tlmgr install xindy`, on Debian/Ubuntu `apt install xindy`)
- [`just`](https://github.com/casey/just) (optional)

```sh
git clone --recurse-submodules https://github.com/abits/dnd-homebrewer
cd dnd-homebrewer
just example                                        # checks the TeX installation
just pdf examples/vault/books/tower-of-ash.md     # builds the example adventure
just watch examples/vault/books/tower-of-ash.md   # rebuilds on every change
```

Without `just`: `_toolchain/bin/dnd-build <book.md>`. You can also add `_toolchain/bin` to your `PATH` and call `dnd-build` in any vault.

On Debian/Ubuntu with TeX from `apt`: run `sudo updmap-sys` once after the installation, otherwise the Bookman fonts are missing.

## Releasing the toolchain image

For maintainers: a tag `vX.Y.Z` on `main` starts the workflow *Release*. It builds the image, pushes `ghcr.io/abits/dnd-homebrewer:vX.Y.Z` and `:vX`, and moves the Git tag `vX` along.

**Rule: no release without an up-to-date README.** Before every tag, in the same PR as the last change or in a separate one:

1. `README.md`, section *Version*: enter the new version number (`vX.Y.Z`), add a list "New in vX.Y.Z" with the features since the last tag, and shorten the old list to one line.
2. Check the examples for the action (`@v1`, fixed version `@vX.Y.Z`, new inputs).
3. Add links to `docs/` for new features, and update *Status* and *Known limits*.
4. `action.yml`: set `image:` to `ghcr.io/abits/dnd-homebrewer:vX.Y.Z`. This image does not exist until the tag is set; anyone using `@main` has to wait until then.
5. Merge, then tag:

```sh
git checkout main && git pull
git tag v1.2.0 && git push origin v1.2.0
```

As its first step, the workflow *Release* checks that the tag version appears in the README and in `action.yml`. If it is missing, the workflow stops before it builds an image. In that case, update the file, delete the tag (`git push origin :v1.2.0 && git tag -d v1.2.0`) and set it again.

After the release, the workflow *Action-Test* tests the published action (`@v1`) on the example vault: check, build, print edition, German. You can also start it by hand.

For the first release: under *Packages → dnd-homebrewer → Package settings*, set the visibility to *Public*, so that other repos can use the action without logging in.
