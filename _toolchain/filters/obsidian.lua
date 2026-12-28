-- Resolve Obsidian features for the PDF:
--   ![[Note]], ![[Note#Section]], ![[Note#^block]]       → content is embedded (recursively)
--   ![[image.png]], ![[image.png|300]], ![[image.png|wide]], ![[image.png|landscape]] → image from the vault
--   [[Note]], [[Note#Section|text]]                      → cross-reference with page number if in the book, else text
--   #tags, ^block-ids, ==highlight==                     → removed, or bold
--   > [!appendix|monster], > [!appendix|item]            → all linked monsters/items that are not embedded yet
--   > [!gm], |gm on blocks, images and embeds, {.gm} on headings → left out with DND_PLAYER=1 (player edition)
--   cover, cover-logo, logo: image.png in the frontmatter → path in the vault
-- The older German names anhang and sl still work.
-- As in Obsidian, files are found by file name, no matter which folder they are in.

local path, system, utils = pandoc.path, pandoc.system, pandoc.utils
local reader = dofile(path.join { path.directory(PANDOC_SCRIPT_FILE), "..", "reader", "obsidian-reader.lua" })

local IMAGE_EXT = { png = true, jpg = true, jpeg = true, pdf = true }
local index      -- lower-case file name -> list of paths
-- Texts the toolchain itself writes into the PDF, depending on lang: of the book note (default: English)
local TEXT = { de = { page = "S.", missing = "Fehlt" }, en = { page = "p.", missing = "Missing" } }
local T = TEXT.en
local ids = {}   -- link targets that exist in the book -> label to link to (or true: the ID itself)
local stack = {} -- current chain of embeds, to detect cycles
local sources = {} -- all notes read, in book order, for messages with file and line

-- With DND_STRICT=1 (e.g. in CI), a missing embed or image stops the build.
-- needles: text of the spot to find, files: notes that may contain it (default: all notes read).
local function warn(msg, needles, files)
  msg = (needles and reader.locate(files or sources, needles) or "") .. "[obsidian] " .. msg
  if os.getenv("DND_STRICT") == "1" then error(msg, 0) end
  io.stderr:write(msg .. "\n")
end

-- Spellings of a wikilink or embed in the source, with and without alias (in tables \|)
local function wikilink(target) return { "[[" .. target .. "]]", "[[" .. target .. "|", "[[" .. target .. "\\|" } end

local function slug(s)
  s = pandoc.text.lower(s)
  for from, to in pairs { ["ä"] = "ae", ["ö"] = "oe", ["ü"] = "ue", ["ß"] = "ss" } do s = s:gsub(from, to) end
  return (s:gsub("[^%w]+", "-"):gsub("^%-+", ""):gsub("%-+$", ""))
end

local function is_dir(p) return (pcall(system.list_directory, p)) end

local function abs(p)
  return path.is_absolute(p) and p or path.normalize(path.join { system.get_working_directory(), p })
end

-- Vault root: $DND_VAULT (set by dnd-build) or the first folder above the book note that contains .obsidian.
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
    if not name:match("^[%._]") then -- skip hidden folders, _build, _generate.py etc.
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

-- Find a file by name (like Obsidian). Without an extension, .md is assumed.
local function resolve(name)
  local base = path.filename(name)
  if not base:match("%.%w+$") then base = base .. ".md" end
  local hits = index[pandoc.text.lower(base)]
  if not hits then return nil end
  if #hits > 1 then
    error("[obsidian] Name not unique: '" .. base .. "' exists more than once:\n  " .. table.concat(hits, "\n  "))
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

-- Player edition: remove GM content as soon as a note is read, so that no embed, link,
-- index or appendix can reach it. A section marked {.gm} therefore ends at the end of its note at the latest.
local player = (os.getenv("DND_PLAYER") or "") ~= ""
local GM_KINDS = { gm = true, sl = true, monster = true, appendix = true, anhang = true }
local shown = {} -- images in the book, for the overview of the player edition

local function has_gm(s)
  s = " " .. pandoc.text.lower(s):gsub("|", " ") .. " "
  return (s:find(" gm ", 1, true) or s:find(" sl ", 1, true)) ~= nil
end

local function gm_callout(b)
  local first = b.t == "BlockQuote" and b.content[1]
  if not first or (first.t ~= "Para" and first.t ~= "Plain") then return false end
  local kind, opts = pandoc.text.lower(utils.stringify(first)):match("^%[!([%w%-]+)|?(.-)%]")
  return kind ~= nil and (GM_KINDS[kind] or has_gm(opts))
end

local function strip_gm(blocks)
  if not player then return blocks end
  return blocks:walk {
    Inlines = function(ils)
      return ils:filter(function(il)
        if il.t ~= "Image" or not il.classes:includes("wikilink") then return true end
        local alias = utils.stringify(il.caption)
        return alias == il.src or not has_gm(alias)
      end)
    end,
    Blocks = function(bs)
      local out, level = pandoc.Blocks {}, nil
      for _, b in ipairs(bs) do
        if b.t == "Header" then
          if level and b.level <= level then level = nil end
          if not level and has_gm(table.concat(b.classes, " ")) then level = b.level end
          -- Keep counting areas, otherwise the numbers no longer match the map
          -- shortcut: areas in notes embedded by a GM section are not counted
          if level and b.classes:includes("area") then
            out:insert(pandoc.RawBlock("latex", "\\stepcounter{DndAreaCounter}"))
          elseif level and b.classes:includes("subarea") then
            out:insert(pandoc.RawBlock("latex", "\\stepcounter{DndSubAreaCounter}"))
          end
        end
        local empty = (b.t == "Para" or b.t == "Plain") and #b.content == 0
        if not level and not empty and not gm_callout(b) then out:insert(b) end
      end
      return out
    end,
  }
end

local note_kind -- forward declaration

local process -- forward declaration (recursion)

-- Blocks below a heading up to the next one of the same or a higher level.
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

-- Paragraph that ends with " ^id".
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
  warn("Embed not found: " .. target, wikilink(target), { stack[#stack] })
  return pandoc.Blocks { pandoc.Para { pandoc.Strong { pandoc.Str("[" .. T.missing .. ": " .. target .. "]") } } }
end

local function embed_note(target)
  local note, frag = target:match("^([^#]*)#?(.*)$")
  local file = resolve(note)
  if not file then return missing(target) end
  for _, f in ipairs(stack) do
    if f == file then error("[obsidian] Circular embed: " .. table.concat(stack, " -> ") .. " -> " .. file) end
  end

  local fh = assert(io.open(file, "r"))
  local doc = reader.read(fh:read("a"))
  fh:close()

  local nslug = slug(path.filename(file):gsub("%.md$", ""))
  if player and note_kind(file) == "monster" then return pandoc.Blocks {} end -- including its image and text
  local all = doc.blocks
  local blocks = strip_gm(all):walk {
    Header = function(h)
      h.identifier = "n-" .. nslug .. "--" .. slug(utils.stringify(h))
      return h
    end,
  }

  local function pick(bs)
    if frag:match("^%^") then return block_ref(bs, frag:sub(2)) end
    return section(bs, frag)
  end
  if frag ~= "" then blocks = pick(blocks) end
  if not blocks then
    if player and pick(all) then return pandoc.Blocks {} end -- exists, but only for the GM
    return missing(target)
  end

  -- Link targets only for headings that are really embedded, and only the first time
  blocks = blocks:walk {
    Header = function(h)
      if ids[h.identifier] then h.identifier = "" else ids[h.identifier] = true end
      return h
    end,
  }

  table.insert(stack, file)
  table.insert(sources, file)
  blocks = process(blocks)
  table.remove(stack)

  local nid = "n-" .. nslug
  if frag == "" and not ids[nid] then
    -- The label of the Div comes before the page break of a chapter, so links go to the heading
    local h = blocks[1]
    ids[nid] = h and h.t == "Header" and h.identifier ~= "" and h.identifier or true
    return pandoc.Blocks { pandoc.Div(blocks, pandoc.Attr(nid)) }
  end
  return blocks
end

-- Turn an image wikilink into a normal image. With |wide, returns a block.
local function image(img)
  local file = resolve(img.src)
  if not file then
    warn("Image not found: " .. img.src, wikilink(img.src), { stack[#stack] })
    return pandoc.Strong { pandoc.Str("[" .. T.missing .. ": " .. img.src .. "]") }
  end
  shown[#shown + 1] = path.filename(file)
  local opt = utils.stringify(img.caption):gsub("%f[%w]sl%f[%W]", ""):gsub("%f[%w]gm%f[%W]", ""):gsub("^%s+", ""):gsub("%s+$", "")
  img.src, img.caption, img.classes = file, {}, {}
  if opt == "wide" then
    return nil, pandoc.RawBlock("latex",
      "\\DndWideBegin\\centering\\includegraphics[width=\\textwidth,height=0.45\\textheight,keepaspectratio]{"
      .. file .. "}\\DndWideEnd")
  end
  if opt == "landscape" then return nil, pandoc.RawBlock("latex", "\\DndLandscape{" .. file .. "}") end
  local w = opt:match("^(%d+)")
  if w then img.attributes.width = w .. "px" end
  return img
end

local function is_note_embed(il)
  return il.t == "Image" and il.classes:includes("wikilink") and not IMAGE_EXT[ext_of(il.src)]
end

-- Split a paragraph with embeds into several blocks; resolve image wikilinks.
local function expand(par)
  local out, cur, changed = pandoc.Blocks {}, pandoc.Inlines {}, false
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
      local inline, block = image(il)
      if block then flush(); out:insert(block) else cur:insert(inline) end
    else
      cur:insert(il)
    end
  end
  if not changed then return nil end
  flush()
  -- Paragraph with nothing but a column image: no indent, centered, with space above and below
  if #out == 1 and out[1].t == "Para" and #out[1].content == 1 and out[1].content[1].t == "Image" then
    return { pandoc.RawBlock("latex", "\\DndImageBegin"), pandoc.Plain(out[1].content), pandoc.RawBlock("latex", "\\DndImageEnd") }
  end
  return out
end

process = function(blocks)
  return blocks:walk { Para = expand, Plain = expand }
end

-- Does the section or block ID exist in the note? (for links to notes that are not in the book)
local notes = {} -- file -> blocks read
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

-- First word of a callout, e.g. "[!monster|frame]" (otherwise "")
local function callout_word(bq)
  local il = bq.content[1] and bq.content[1].content and bq.content[1].content[1]
  return il and il.t == "Str" and pandoc.text.lower(il.text) or ""
end

-- "monster" or "item" if the note has such a callout before its first heading.
-- Chapters with a stat block somewhere in the middle do not count, or the whole chapter would land in the appendix.
note_kind = function(file)
  if ext_of(file) ~= "md" then return nil end
  for _, b in ipairs(note_blocks(file)) do
    if b.t == "Header" then return nil end
    local kind = b.t == "BlockQuote" and callout_word(b):match("^%[!(%w+)")
    if kind == "monster" or kind == "item" then return kind end
  end
end

-- [!appendix|monster] → "monster", "appendix"; nil for any other callout
local function appendix_box(bq)
  local name, rest = callout_word(bq):match("^%[!(%a+)(.*)$")
  if name == "appendix" or name == "anhang" then return rest:match("^|(%w+)%]$") or "", name end
end

-- Fill [!appendix|monster] and [!appendix|item] with linked notes that are not in the book as a whole yet.
local function fill_appendix(blocks)
  local found = {} -- kind -> list of { key, blocks }, only for kinds with an appendix box
  blocks:walk {
    BlockQuote = function(bq)
      local kind, name = appendix_box(bq)
      if not kind then return nil end
      if kind == "monster" or kind == "item" then
        found[kind] = {}
      else
        warn("Appendix box needs monster or item, e.g. [!appendix|monster]", { "[!" .. name })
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
        collect(embedded) -- also what the appendix notes themselves link to
      end,
    }
  end
  collect(blocks)

  return blocks:walk {
    BlockQuote = function(bq)
      local kind = appendix_box(bq)
      if not kind then return nil end
      local list = found[kind] or {}
      found[kind] = nil -- a second box of the same kind stays empty
      table.sort(list, function(a, b) return a.key < b.key end)
      local out = pandoc.Blocks {}
      for _, e in ipairs(list) do out:extend(e.blocks) end
      return out
    end,
  }
end

-- Second pass: links, tags, block IDs, highlights.
local function link(l)
  if not l.classes:includes("wikilink") then return nil end
  local note, frag = l.target:match("^([^#]*)#?(.*)$")
  local file = resolve(note)
  -- shortcut: [[#Section]] within the same note is not checked (the second pass does not know the source note)
  if note == "" then -- nothing to check
  elseif not file then
    warn("Link target not found: [[" .. l.target .. "]]", wikilink(l.target))
  elseif frag ~= "" and not has_fragment(file, frag) then
    warn("Section not found: [[" .. l.target .. "]]", wikilink(l.target))
  end
  local nslug = file and slug(path.filename(file):gsub("%.md$", "")) or slug(note)
  local id = "n-" .. nslug
  if frag ~= "" and not frag:match("^%^") then id = id .. "--" .. slug(frag) end
  -- Without an alias, Obsidian shows "Note > Section"; we use the section or the note name
  local text = l.content
  if utils.stringify(text) == l.target then
    text = pandoc.Inlines { pandoc.Str(frag ~= "" and frag:gsub("^%^", "") or path.filename(note)) }
  end
  if not ids[id] then return text end -- not in the book: text only
  if ids[id] ~= true then id = ids[id] end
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

-- What the player edition contains, for proofreading: forgotten marks show up here.
-- Written to the file $DND_CONTENTS, otherwise to stderr.
local function list_contents(blocks)
  local out = { "The player edition contains these headings:" }
  blocks:walk {
    Header = function(h) out[#out + 1] = ("  "):rep(h.level) .. utils.stringify(h) end,
  }
  out[#out + 1] = "and these images: " .. (#shown > 0 and table.concat(shown, ", ") or "none")
  local text = table.concat(out, "\n") .. "\n"
  local file = os.getenv("DND_CONTENTS")
  if not file or file == "" then io.stderr:write(text) return end
  local fh = assert(io.open(file, "w"))
  fh:write(text)
  fh:close()
end

function Pandoc(doc)
  T = utils.stringify(doc.meta.lang or ""):match("^de") and TEXT.de or TEXT.en
  index = scan(find_vault_root(), {})
  local book = PANDOC_STATE.input_files[1]
  if book then
    table.insert(stack, abs(book))
    table.insert(sources, abs(book))
  end
  -- Find cover image and logo by file name like an embed; raw, so that LaTeX does not escape the path
  for key, label in pairs { cover = "Cover image", logo = "Logo", ["cover-logo"] = "Cover logo" } do
    if doc.meta[key] then
      local name = utils.stringify(doc.meta[key])
      local file = resolve(name)
      if file then
        doc.meta[key] = pandoc.MetaInlines { pandoc.RawInline("latex", file) }
      else
        warn(label .. " not found: " .. name, { key .. ":" })
        doc.meta[key] = nil
      end
    end
  end
  for _, key in ipairs { "logo", "logo-text" } do
    if doc.meta[key] and not doc.meta["chapter-right"] then
      warn(key .. " needs chapter-right: true, otherwise there is no blank page for it", { key .. ":" })
    end
  end
  doc.blocks = fill_appendix(process(strip_gm(doc.blocks)))
  doc.blocks = doc.blocks:walk {
    Link = link,
    Str = function(s) if s.text:match("^#[%a_][%w_/%-]*$") then return {} end end,
    Span = function(s) if s.classes:includes("mark") then return pandoc.Strong(s.content) end end,
    Para = strip_markers,
    Plain = strip_markers,
  }
  if player then list_contents(doc.blocks) end
  doc.meta["dnd-sources"] = pandoc.MetaList(sources) -- for the messages in dnd-blocks.lua
  return doc
end
