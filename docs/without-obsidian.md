# Working without Obsidian

The toolchain does not need the Obsidian app. A vault is just a folder of Markdown files, and everything Obsidian offers while writing (following links, preview, spotting errors) exists in other editors too. This page shows the workflow with [Neovim](https://neovim.io); the same applies to other editors, only the plugins have different names.

## Setting the vault root

The toolchain looks for notes and images in the whole vault by file name. It recognizes where the vault starts by the folder `.obsidian`. Without Obsidian, just create it as an empty folder:

```sh
cd my-vault
mkdir .obsidian
```

Git does not store empty folders. That does no harm: in the GitHub Action, the whole repo counts as the vault when there is no `.obsidian`.

Instead of the folder, you can use the environment variable `DND_VAULT`:

```sh
DND_VAULT=. dnd-build --watch books/turm-der-asche.md
```

Without `.obsidian` and without `DND_VAULT`, the folder of the book note is the root. The toolchain then only finds what is in `books/`, and `just check` reports `Embed nicht gefunden` (embed not found) for every chapter.

## What you write by hand

You type everything yourself that Obsidian would complete for you. The syntax is the same as in [Usage](usage.md#embeds-and-links) and [Layout features](layout-features.md):

| What | Syntax |
| --- | --- |
| Embed a note | `![[02 Aschenfurt]]`, `![[Gerüchte#Gerüchte in der Taverne]]` |
| Embed an image | `![[region-karte.png]]` |
| Reference with page number | `[[Goblin-Hexer]]`, `[[02 Aschenfurt#Rabenkreuz\|Rabenkreuz]]` |
| Box, stat block, spell | `> [!monster\|frame]`, `> [!spell]`, `> [!note]` etc. |
| Note for the game master | `%% … %%` |

Links and embeds only contain the **file name without `.md`**, never the folder. So new notes need a name that does not exist in the vault yet.

## Write, build, view

Two terminals (or two windows in tmux), plus a PDF viewer:

```sh
# Terminal 1: editor
nvim books/turm-der-asche.md

# Terminal 2: live preview, rebuilds on every :w
just watch books/turm-der-asche.md

# PDF viewer, reloads changes by itself
zathura _build/turm-der-asche.pdf &
```

[zathura](https://pwmt.org/projects/zathura) reloads the PDF as soon as it changes and has Vim keys. Other viewers with auto-reload are listed under [Live preview](usage.md#live-preview).

If you prefer to stay in the editor, start the preview inside Neovim: `:vsplit | terminal just watch books/turm-der-asche.md`.

### Checking instead of building

`just check` is the linter for the vault: broken links and embeds, missing images, unknown variables and stat block labels, in seconds and without LaTeX.

```sh
just check books/turm-der-asche.md
dnd-build --watch --check books/turm-der-asche.md   # checks on every save
```

A typo in `[[Goblin-Hexr]]` then looks like this ("link target not found", "1 problem found"):

```text
==> books/turm-der-asche.md
adventures/turm-der-asche/02 Aschenfurt.md:12: [obsidian] Link-Ziel nicht gefunden: [[Goblin-Hexr]]
1 Problem(e) gefunden.
```

The file and line come first. In Neovim, `:cexpr system('just check books/turm-der-asche.md')` fills the quickfix list with them, and `:cnext` jumps to the next spot. All messages are explained under [Messages](usage.md#messages).

## Neovim plugins (optional)

Everything above works without a plugin. These make writing more comfortable. For the links, take **one of the first two**, not both: they offer the same completion twice.

| Plugin | What it does | When |
| --- | --- | --- |
| [marksman](https://github.com/artempyanykh/marksman) | Language server (LSP): completion for `[[`, jump to the link target, warnings for broken wikilinks, renaming | Lean, a single binary, hardly any configuration. **Recommended** |
| [obsidian.nvim](https://github.com/obsidian-nvim/obsidian.nvim) | Obsidian comfort without the app: follow links, backlinks, rename a note including all links, insert images | If you want more of the Obsidian feel |
| [render-markdown.nvim](https://github.com/MeanderingProgrammer/render-markdown.nvim) | Shows headings, tables and callouts formatted in the editor | Replaces the CSS snippet from Obsidian, goes with either |

### marksman

Install it (e.g. `brew install marksman`, or with [mason.nvim](https://github.com/mason-org/mason.nvim)) and turn it on with `vim.lsp.enable("marksman")` if you have [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig). Then add a `.marksman.toml` to the vault root:

```toml
[core]
# Find notes by file name like Obsidian and the toolchain, not by the first heading
title_from_heading = false
```

Without this line, marksman uses the first `#` heading as the name of the note ([docs](https://github.com/artempyanykh/marksman/blob/main/docs/features.md#wiki-links)). marksman does not check images; `just check` does that.

### obsidian.nvim

This means the community fork [obsidian-nvim/obsidian.nvim](https://github.com/obsidian-nvim/obsidian.nvim); the original by epwalsh is no longer maintained. Version 3.16 needs Neovim 0.11 or newer and [ripgrep](https://github.com/BurntSushi/ripgrep). With lazy.nvim:

```lua
{
  "obsidian-nvim/obsidian.nvim",
  version = "*",
  opts = {
    legacy_commands = false,
    workspaces = { { name = "dnd", path = "~/vaults/my-vault" } },
    -- Name new notes after their title, not after a random ID
    note_id_func = function(title) return title end,
    -- No automatic frontmatter (id, aliases, tags) on save
    frontmatter = { enabled = false },
  },
}
```

The last two settings matter: by default, obsidian.nvim gives new notes random IDs as file names and writes frontmatter into every note on save ([defaults](https://github.com/obsidian-nvim/obsidian.nvim/blob/v3.16.10/lua/obsidian/config/default.lua)). In the book note, these fields would otherwise become variables.

obsidian.nvim does not need the folder `.obsidian`; the vault is the path under `workspaces`.

### render-markdown.nvim

Knows the standard callouts of Obsidian and GitHub (`[!note]`, `[!quote]` …). Without configuration, the toolchain's D&D callouts appear as normal quotes, which is good enough for writing. You get your own label and color like this:

```lua
require("render-markdown").setup({
  callout = {
    monster = { raw = "[!monster]", rendered = "Monster", highlight = "RenderMarkdownError" },
    spell   = { raw = "[!spell]",   rendered = "Spell",   highlight = "RenderMarkdownInfo" },
  },
})
```

`raw` must match exactly (upper and lower case do not matter): `[!monster|frame]` needs its own entry.

## In short

1. `mkdir .obsidian` in the vault root, or set `DND_VAULT`.
2. Write embeds and links by hand, file names only.
3. `just watch` in the second terminal, zathura next to it.
4. `just check` before the commit; optionally marksman for warnings while you type.
