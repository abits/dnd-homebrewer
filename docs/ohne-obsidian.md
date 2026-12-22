# Ohne Obsidian arbeiten

Die Toolchain braucht die Obsidian-App nicht. Ein Vault ist nur ein Ordner mit Markdown-Dateien, und alles, was Obsidian beim Schreiben bietet (Links folgen, Vorschau, Fehler sehen), gibt es auch in anderen Editoren. Diese Seite zeigt den Ablauf mit [Neovim](https://neovim.io); für andere Editoren gilt dasselbe, nur die Plugins heißen anders.

## Vault-Wurzel festlegen

Die Toolchain sucht Notizen und Bilder im ganzen Vault über den Dateinamen. Wo der Vault anfängt, erkennt sie am Ordner `.obsidian`. Ohne Obsidian legst du ihn einfach leer an:

```sh
cd mein-vault
mkdir .obsidian
```

Git speichert leere Ordner nicht. Das macht nichts: In der GitHub Action gilt ohne `.obsidian` das ganze Repo als Vault.

Statt des Ordners geht auch die Umgebungsvariable `DND_VAULT`:

```sh
DND_VAULT=. dnd-build --watch books/turm-der-asche.md
```

Ohne `.obsidian` und ohne `DND_VAULT` ist der Ordner der Buch-Notiz die Wurzel. Dann findet die Toolchain nur, was in `books/` liegt, und `just check` meldet `Embed nicht gefunden` für jedes Kapitel.

## Was du von Hand schreibst

Alles, was Obsidian beim Tippen ergänzt, schreibst du selbst. Die Syntax ist dieselbe wie in [Verwendung](verwendung.md#embeds-und-links) und [Layout-Features](layout-features.md):

| Was | Schreibweise |
| --- | --- |
| Notiz einbetten | `![[02 Aschenfurt]]`, `![[Gerüchte#Gerüchte in der Taverne]]` |
| Bild einbetten | `![[region-karte.png]]` |
| Verweis mit Seitenzahl | `[[Goblin-Hexer]]`, `[[02 Aschenfurt#Rabenkreuz\|Rabenkreuz]]` |
| Box, Stat Block, Zauber | `> [!monster\|frame]`, `> [!spell]`, `> [!note]` usw. |
| Notiz für die Spielleitung | `%% … %%` |

Links und Embeds nennen nur den **Dateinamen ohne `.md`**, nie den Ordner. Neue Notizen brauchen deshalb einen Namen, den es im Vault noch nicht gibt.

## Schreiben, bauen, ansehen

Zwei Terminals (oder zwei Fenster in tmux), dazu ein PDF-Viewer:

```sh
# Terminal 1: Editor
nvim books/turm-der-asche.md

# Terminal 2: Live-Vorschau, baut bei jedem :w neu
just watch books/turm-der-asche.md

# PDF-Viewer, lädt Änderungen selbst neu
zathura _build/turm-der-asche.pdf &
```

[zathura](https://pwmt.org/projects/zathura) lädt das PDF neu, sobald es sich ändert, und lässt sich mit Vim-Tasten bedienen. Andere Viewer mit Auto-Reload stehen unter [Live-Vorschau](verwendung.md#live-vorschau).

Wer lieber im Editor bleibt, startet die Vorschau in Neovim selbst: `:vsplit | terminal just watch books/turm-der-asche.md`.

### Prüfen statt bauen

`just check` ist der Linter für den Vault: kaputte Links und Embeds, fehlende Bilder, unbekannte Variablen und Stat-Block-Labels, in Sekunden und ohne LaTeX.

```sh
just check books/turm-der-asche.md
dnd-build --watch --check books/turm-der-asche.md   # prüft bei jedem Speichern
```

Ein Tippfehler in `[[Goblin-Hexr]]` sieht dann so aus:

```text
==> books/turm-der-asche.md
adventures/turm-der-asche/02 Aschenfurt.md:12: [obsidian] Link-Ziel nicht gefunden: [[Goblin-Hexr]]
1 Problem(e) gefunden.
```

Datei und Zeile stehen vorn. In Neovim füllt `:cexpr system('just check books/turm-der-asche.md')` damit die Quickfix-Liste, und `:cnext` springt zur nächsten Stelle.

## Neovim-Plugins (optional)

Ohne Plugin funktioniert alles oben schon. Diese machen das Schreiben bequemer. Nimm **eins von beiden** für die Links, nicht beide: Sie bieten dieselbe Vervollständigung doppelt an.

| Plugin | Was es bringt | Wann |
| --- | --- | --- |
| [marksman](https://github.com/artempyanykh/marksman) | Sprachserver (LSP): Vervollständigung für `[[`, Sprung zum Link-Ziel, Warnungen bei kaputten Wikilinks, Umbenennen | Schlank, ein Binary, kaum Konfiguration. **Empfehlung** |
| [obsidian.nvim](https://github.com/obsidian-nvim/obsidian.nvim) | Obsidian-Komfort ohne die App: Links folgen, Backlinks, Notiz umbenennen samt aller Links, Bilder einfügen | Wenn du mehr Obsidian-Gefühl willst |
| [render-markdown.nvim](https://github.com/MeanderingProgrammer/render-markdown.nvim) | Zeigt Überschriften, Tabellen und Callouts im Editor formatiert an | Ersatz für das CSS-Snippet aus Obsidian, passt zu beiden |

### marksman

Installieren (z. B. `brew install marksman`, oder über [mason.nvim](https://github.com/mason-org/mason.nvim)) und mit `vim.lsp.enable("marksman")` einschalten, wenn du [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig) hast. Dazu eine `.marksman.toml` in die Vault-Wurzel:

```toml
[core]
# Notizen über den Dateinamen finden wie Obsidian und die Toolchain, nicht über die erste Überschrift
title_from_heading = false
```

Ohne diese Zeile nimmt marksman die erste `#`-Überschrift als Namen der Notiz ([Doku](https://github.com/artempyanykh/marksman/blob/main/docs/features.md#wiki-links)). Bilder prüft marksman nicht, das übernimmt `just check`.

### obsidian.nvim

Gemeint ist der Community-Fork [obsidian-nvim/obsidian.nvim](https://github.com/obsidian-nvim/obsidian.nvim), das Original von epwalsh wird nicht mehr gepflegt. Version 3.16 braucht Neovim 0.11 oder neuer und [ripgrep](https://github.com/BurntSushi/ripgrep). Mit lazy.nvim:

```lua
{
  "obsidian-nvim/obsidian.nvim",
  version = "*",
  opts = {
    legacy_commands = false,
    workspaces = { { name = "dnd", path = "~/vaults/mein-vault" } },
    -- Neue Notizen heißen wie ihr Titel, nicht nach einer Zufalls-ID
    note_id_func = function(title) return title end,
    -- Kein automatisches Frontmatter (id, aliases, tags) beim Speichern
    frontmatter = { enabled = false },
  },
}
```

Die beiden letzten Einstellungen sind wichtig: Standardmäßig vergibt obsidian.nvim neuen Notizen Zufalls-IDs als Dateinamen und schreibt beim Speichern Frontmatter in jede Notiz ([Standardwerte](https://github.com/obsidian-nvim/obsidian.nvim/blob/v3.16.10/lua/obsidian/config/default.lua)). In der Buch-Notiz würden diese Felder sonst zu Variablen.

Den Ordner `.obsidian` braucht obsidian.nvim nicht, der Vault ist der Pfad unter `workspaces`.

### render-markdown.nvim

Kennt die Standard-Callouts von Obsidian und GitHub (`[!note]`, `[!quote]` …). Die D&D-Callouts der Toolchain erscheinen ohne Einstellung als normales Zitat, was zum Schreiben reicht. Eigene Beschriftung und Farbe bekommst du so:

```lua
require("render-markdown").setup({
  callout = {
    monster = { raw = "[!monster]", rendered = "Monster", highlight = "RenderMarkdownError" },
    spell   = { raw = "[!spell]",   rendered = "Zauber",  highlight = "RenderMarkdownInfo" },
  },
})
```

`raw` muss genau passen (Groß-/Kleinschreibung egal): `[!monster|frame]` braucht einen eigenen Eintrag.

## Kurz

1. `mkdir .obsidian` in der Vault-Wurzel, oder `DND_VAULT` setzen.
2. Embeds und Links von Hand schreiben, nur Dateinamen.
3. `just watch` im zweiten Terminal, zathura daneben.
4. `just check` vor dem Commit; optional marksman für Warnungen schon beim Tippen.
