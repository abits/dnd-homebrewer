-- Obsidian-Features für das PDF auflösen:
--   ![[Notiz]], ![[Notiz#Abschnitt]], ![[Notiz#^block]]  → Inhalt wird eingebettet (rekursiv)
--   ![[bild.png]], ![[bild.png|300]], ![[bild.png|wide]]  → Grafik aus dem Vault
--   ![[bild.png|wide|Text]]                              → dazu eine Bildunterschrift
--   [[Notiz]], [[Notiz#Abschnitt|Text]]                  → Querverweis mit Seitenzahl, wenn im Buch, sonst Text
--   #tags, ^block-ids, ==markiert==                        → entfernt bzw. fett
--   > [!anhang|monster], > [!anhang|item]                  → alle verlinkten, noch nicht eingebetteten Monster/Gegenstände
--   cover: bild.jpg im Frontmatter                         → Pfad im Vault
-- Dateien werden wie in Obsidian über den Dateinamen gefunden, egal in welchem Ordner.

local path, system, utils = pandoc.path, pandoc.system, pandoc.utils
local reader = dofile(path.join { path.directory(PANDOC_SCRIPT_FILE), "..", "reader", "obsidian-reader.lua" })

local IMAGE_EXT = { png = true, jpg = true, jpeg = true, pdf = true }
local index      -- kleingeschriebener Dateiname -> Liste von Pfaden
-- Texte, die die Toolchain selbst ins PDF schreibt, je nach lang: der Buch-Notiz (Standard Englisch)
local TEXT = { de = { page = "S.", missing = "Fehlt" }, en = { page = "p.", missing = "Missing" } }
local T = TEXT.en
local ids = {}   -- im Buch vorhandene Sprungziele
local stack = {} -- aktuelle Einbettungskette, gegen Zyklen

-- Mit DND_STRICT=1 (z. B. in CI) bricht ein fehlendes Embed oder Bild den Build ab.
local function warn(msg)
  if os.getenv("DND_STRICT") == "1" then error("[obsidian] " .. msg) end
  io.stderr:write("[obsidian] " .. msg .. "\n")
end

local function slug(s)
  s = pandoc.text.lower(s)
  for from, to in pairs { ["ä"] = "ae", ["ö"] = "oe", ["ü"] = "ue", ["ß"] = "ss" } do s = s:gsub(from, to) end
  return (s:gsub("[^%w]+", "-"):gsub("^%-+", ""):gsub("%-+$", ""))
end

local function is_dir(p) return (pcall(system.list_directory, p)) end

local function abs(p)
  return path.is_absolute(p) and p or path.normalize(path.join { system.get_working_directory(), p })
end

-- Vault-Wurzel: $DND_VAULT (setzt dnd-build) oder erster Ordner oberhalb der Buch-Notiz, der .obsidian enthält.
local function find_vault_root()
  local env = os.getenv("DND_VAULT")
  if env and env ~= "" then return abs(env) end
  local input = PANDOC_STATE.input_files[1]
  local dir = path.directory(abs(input or "."))
  local d = dir
  while true do
    if is_dir(path.join { d, ".obsidian" }) then return d end
    local parent = path.directory(d)
    if parent == d then return dir end
    d = parent
  end
end

local function scan(dir, acc)
  for _, name in ipairs(system.list_directory(dir)) do
    if not name:match("^[%._]") then -- versteckte Ordner, _build, _generate.py usw. überspringen
      local p = path.join { dir, name }
      if is_dir(p) then
        scan(p, acc)
      else
        local key = pandoc.text.lower(name)
        acc[key] = acc[key] or {}
        table.insert(acc[key], p)
      end
    end
  end
  return acc
end

-- Datei per Name finden (wie Obsidian). Ohne Endung wird .md angenommen.
local function resolve(name)
  local base = path.filename(name)
  if not base:match("%.%w+$") then base = base .. ".md" end
  local hits = index[pandoc.text.lower(base)]
  if not hits then return nil end
  if #hits > 1 then
    error("[obsidian] Name nicht eindeutig: '" .. base .. "' gibt es mehrfach:\n  " .. table.concat(hits, "\n  "))
  end
  return hits[1]
end

local function ext_of(name) return (name:match("%.(%w+)$") or ""):lower() end

local function has_content(inlines)
  for _, il in ipairs(inlines) do
    if il.t ~= "Space" and il.t ~= "SoftBreak" and il.t ~= "LineBreak" then return true end
  end
  return false
end

local process -- vorwärts deklariert (Rekursion)

-- Blöcke unter einer Überschrift bis zur nächsten gleich- oder höherrangigen.
local function section(blocks, heading)
  local out, level = pandoc.Blocks {}, nil
  for _, b in ipairs(blocks) do
    if level then
      if b.t == "Header" and b.level <= level then break end
      out:insert(b)
    elseif b.t == "Header" and pandoc.text.lower(utils.stringify(b)) == pandoc.text.lower(heading) then
      level = b.level
      out:insert(b)
    end
  end
  return level and out or nil
end

-- Absatz, der mit " ^id" endet.
local function block_ref(blocks, id)
  local found
  blocks:walk {
    Para = function(p)
      local last = p.content[#p.content]
      if not found and last and last.t == "Str" and last.text == "^" .. id then found = p end
    end,
  }
  return found and pandoc.Blocks { found } or nil
end

local function missing(target)
  warn("Embed nicht gefunden: " .. target)
  return pandoc.Blocks { pandoc.Para { pandoc.Strong { pandoc.Str("[" .. T.missing .. ": " .. target .. "]") } } }
end

local function embed_note(target)
  local note, frag = target:match("^([^#]*)#?(.*)$")
  local file = resolve(note)
  if not file then return missing(target) end
  for _, f in ipairs(stack) do
    if f == file then error("[obsidian] Zyklische Einbettung: " .. table.concat(stack, " -> ") .. " -> " .. file) end
  end

  local fh = assert(io.open(file, "r"))
  local doc = reader.read(fh:read("a"))
  fh:close()

  local nslug = slug(path.filename(file):gsub("%.md$", ""))
  local blocks = doc.blocks:walk {
    Header = function(h)
      h.identifier = "n-" .. nslug .. "--" .. slug(utils.stringify(h))
      return h
    end,
  }

  if frag:match("^%^") then
    blocks = block_ref(blocks, frag:sub(2))
  elseif frag ~= "" then
    blocks = section(blocks, frag)
  end
  if not blocks then return missing(target) end

  -- Sprungziele nur für tatsächlich eingebettete Überschriften, und nur beim ersten Mal
  blocks = blocks:walk {
    Header = function(h)
      if ids[h.identifier] then h.identifier = "" else ids[h.identifier] = true end
      return h
    end,
  }

  table.insert(stack, file)
  blocks = process(blocks)
  table.remove(stack)

  local nid = "n-" .. nslug
  if frag == "" and not ids[nid] then
    ids[nid] = true
    return pandoc.Blocks { pandoc.Div(blocks, pandoc.Attr(nid)) }
  end
  return blocks
end

-- Teile hinter dem Dateinamen: "wide", eine Breite in px (300 oder 300x200), alles andere ist die Bildunterschrift.
local function image_options(opt)
  local wide, width, caption = false, nil, {}
  for part in (opt .. "|"):gmatch("([^|]*)|") do
    local w = part:match("^%s*(%d+)%s*$") or part:match("^%s*(%d+)x%d+%s*$")
    if part:match("^%s*wide%s*$") then wide = true
    elseif w then width = w
    elseif part:match("%S") then table.insert(caption, part) end
  end
  if #caption == 0 then return wide, width, "" end
  local latex = pandoc.write(pandoc.read(table.concat(caption, "|"), "markdown"), "latex")
  return wide, width, "\\DndImageCaption{" .. latex:gsub("%s+$", "") .. "}"
end

-- Bild-Wikilink in eine normale Grafik umwandeln. Gibt bei |wide einen Block zurück, sonst Bild, nil, Unterschrift.
local function image(img)
  local file = resolve(img.src)
  if not file then
    warn("Bild nicht gefunden: " .. img.src)
    return pandoc.Strong { pandoc.Str("[" .. T.missing .. ": " .. img.src .. "]") }
  end
  local opt = utils.stringify(img.caption)
  if opt == img.src then opt = "" end -- ohne | setzt Pandoc den Dateinamen als Beschriftung ein
  local wide, width, caption = image_options(opt)
  img.src, img.caption, img.classes = file, {}, {}
  if wide then
    return nil, pandoc.RawBlock("latex",
      "\\DndWideBegin\\centering\\includegraphics[width=\\textwidth,height=0.45\\textheight,keepaspectratio]{"
      .. file .. "}" .. caption .. "\\DndWideEnd")
  end
  if width then img.attributes.width = width .. "px" end
  return img, nil, caption
end

local function is_note_embed(il)
  return il.t == "Image" and il.classes:includes("wikilink") and not IMAGE_EXT[ext_of(il.src)]
end

-- Absatz mit Embeds in mehrere Blöcke aufteilen; Bild-Wikilinks auflösen.
local function expand(par)
  local out, cur, changed, caption = pandoc.Blocks {}, pandoc.Inlines {}, false, ""
  local function flush()
    if has_content(cur) then out:insert(pandoc.Para(cur)) end
    cur = pandoc.Inlines {}
  end
  for _, il in ipairs(par.content) do
    if is_note_embed(il) then
      changed = true
      flush()
      out:extend(embed_note(il.src))
    elseif il.t == "Image" and il.classes:includes("wikilink") then
      changed = true
      local inline, block
      inline, block, caption = image(il)
      if block then flush(); out:insert(block) else cur:insert(inline) end
    else
      cur:insert(il)
    end
  end
  if not changed then return nil end
  flush()
  -- Absatz nur aus einem Spaltenbild: ohne Einzug, zentriert, mit Abstand oben und unten, ggf. mit Unterschrift
  if #out == 1 and out[1].t == "Para" and #out[1].content == 1 and out[1].content[1].t == "Image" then
    return { pandoc.RawBlock("latex", "\\DndImageBegin"), pandoc.Plain(out[1].content), pandoc.RawBlock("latex", caption .. "\\DndImageEnd") }
  end
  return out
end

process = function(blocks)
  return blocks:walk { Para = expand, Plain = expand }
end

-- Gibt es den Abschnitt bzw. die Block-ID in der Notiz? (für Links auf Notizen, die nicht im Buch stehen)
local notes = {} -- Datei -> gelesene Blöcke
local function note_blocks(file)
  if not notes[file] then
    local fh = assert(io.open(file, "r"))
    notes[file] = reader.read(fh:read("a")).blocks
    fh:close()
  end
  return notes[file]
end

local function has_fragment(file, frag)
  local blocks = note_blocks(file)
  if frag:match("^%^") then return block_ref(blocks, frag:sub(2)) ~= nil end
  return section(blocks, frag) ~= nil
end

-- Erstes Wort eines Callouts, z. B. "[!monster|frame]" (sonst "")
local function callout_word(bq)
  local il = bq.content[1] and bq.content[1].content and bq.content[1].content[1]
  return il and il.t == "Str" and pandoc.text.lower(il.text) or ""
end

-- "monster" bzw. "item", wenn die Notiz so ein Callout vor der ersten Überschrift hat.
-- Kapitel mit Stat Block mittendrin zählen nicht, sonst käme das ganze Kapitel in den Anhang.
local function note_kind(file)
  if ext_of(file) ~= "md" then return nil end
  for _, b in ipairs(note_blocks(file)) do
    if b.t == "Header" then return nil end
    local kind = b.t == "BlockQuote" and callout_word(b):match("^%[!(%w+)")
    if kind == "monster" or kind == "item" then return kind end
  end
end

-- [!anhang|monster] und [!anhang|item] mit verlinkten Notizen füllen, die noch nicht ganz im Buch stehen.
local function fill_appendix(blocks)
  local found = {} -- Art -> Liste von { key, blocks }, nur für Arten mit Anhang-Box
  blocks:walk {
    BlockQuote = function(bq)
      local word = callout_word(bq)
      if not word:match("^%[!anhang") then return nil end
      local kind = word:match("^%[!anhang|(%w+)%]$")
      if kind == "monster" or kind == "item" then
        found[kind] = {}
      else
        warn("Anhang-Box braucht monster oder item, z. B. [!anhang|monster]")
      end
    end,
  }

  local function collect(bs)
    bs:walk {
      Link = function(l)
        if not l.classes:includes("wikilink") then return nil end
        local file = resolve(l.target:match("^[^#]*"))
        if not file then return nil end
        local name = path.filename(file)
        local key = slug((name:gsub("%.md$", "")))
        local list = not ids["n-" .. key] and found[note_kind(file)]
        if not list then return nil end
        local embedded = embed_note(name)
        table.insert(list, { key = key, blocks = embedded })
        collect(embedded) -- auch Verlinktes in den Anhang-Notizen selbst
      end,
    }
  end
  collect(blocks)

  return blocks:walk {
    BlockQuote = function(bq)
      local word = callout_word(bq)
      if not word:match("^%[!anhang") then return nil end
      local kind = word:match("^%[!anhang|(%w+)%]$") or ""
      local list = found[kind] or {}
      found[kind] = nil -- eine zweite Box derselben Art bleibt leer
      table.sort(list, function(a, b) return a.key < b.key end)
      local out = pandoc.Blocks {}
      for _, e in ipairs(list) do out:extend(e.blocks) end
      return out
    end,
  }
end

-- Zweiter Durchgang: Links, Tags, Block-IDs, Markierungen.
local function link(l)
  if not l.classes:includes("wikilink") then return nil end
  local note, frag = l.target:match("^([^#]*)#?(.*)$")
  local file = resolve(note)
  -- shortcut: [[#Abschnitt]] in derselben Notiz wird nicht geprüft (im zweiten Durchgang ist die Quellnotiz unbekannt)
  if note == "" then -- nichts prüfen
  elseif not file then
    warn("Link-Ziel nicht gefunden: [[" .. l.target .. "]]")
  elseif frag ~= "" and not has_fragment(file, frag) then
    warn("Abschnitt nicht gefunden: [[" .. l.target .. "]]")
  end
  local nslug = file and slug(path.filename(file):gsub("%.md$", "")) or slug(note)
  local id = "n-" .. nslug
  if frag ~= "" and not frag:match("^%^") then id = id .. "--" .. slug(frag) end
  -- Ohne Alias zeigt Obsidian "Notiz > Abschnitt"; wir nehmen den Abschnitt bzw. den Notiznamen
  local text = l.content
  if utils.stringify(text) == l.target then
    text = pandoc.Inlines { pandoc.Str(frag ~= "" and frag:gsub("^%^", "") or path.filename(note)) }
  end
  if not ids[id] then return text end -- nicht im Buch: nur Text
  return pandoc.Inlines {
    pandoc.Link(text, "#" .. id),
    pandoc.RawInline("latex", "~(" .. T.page .. "~\\pageref{" .. id .. "})"),
  }
end

local function strip_markers(el)
  local c = el.content
  local last = c[#c]
  if last and last.t == "Str" and last.text:match("^%^[%w%-]+$") then
    c:remove(#c)
    if c[#c] and c[#c].t == "Space" then c:remove(#c) end
    return el
  end
end

function Pandoc(doc)
  T = utils.stringify(doc.meta.lang or ""):match("^de") and TEXT.de or TEXT.en
  index = scan(find_vault_root(), {})
  -- Coverbild wie ein Embed über den Dateinamen suchen; roh, damit LaTeX den Pfad nicht maskiert
  if doc.meta.cover then
    local name = utils.stringify(doc.meta.cover)
    local file = resolve(name)
    if file then
      doc.meta.cover = pandoc.MetaInlines { pandoc.RawInline("latex", file) }
    else
      warn("Coverbild nicht gefunden: " .. name)
      doc.meta.cover = nil
    end
  end
  local book = PANDOC_STATE.input_files[1]
  if book then table.insert(stack, abs(book)) end
  doc.blocks = fill_appendix(process(doc.blocks))
  doc.blocks = doc.blocks:walk {
    Link = link,
    Str = function(s) if s.text:match("^#[%a_][%w_/%-]*$") then return {} end end,
    Span = function(s) if s.classes:includes("mark") then return pandoc.Strong(s.content) end end,
    Para = strip_markers,
    Plain = strip_markers,
  }
  return doc
end
