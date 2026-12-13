-- Layout-Anpassungen für rpgtex. Wächst in Phase 2 (Umbrüche, Areas, Drop Caps …).

-- Zellinhalt als LaTeX in einer Zeile
local function cell_tex(cell)
  local tex = pandoc.write(pandoc.Pandoc(cell.contents), "latex")
  return (tex:gsub("%s*\n%s*", " "):gsub("^%s+", ""):gsub("%s+$", ""))
end

-- Spalten bis zu dieser Textlänge bekommen natürliche Breite, längere umbrechen (X)
local NARROW = 14

local narrow_spec = { AlignCenter = "c", AlignRight = "r" }
local wide_spec = {
  AlignCenter = "Y",
  AlignRight = ">{\\raggedleft\\arraybackslash}X",
}

-- Pandoc-Tabelle → DndTable: Spaltenbreite, Zebrastreifen, Titel aus "Table: …"
-- opts: header (Inlines), color (Farbname), wide (über beide Spalten)
local function dndtable(t, opts)
  opts = opts or {}
  local rows = {}
  for _, r in ipairs(t.head.rows) do rows[#rows + 1] = r end
  for _, body in ipairs(t.bodies) do
    for _, r in ipairs(body.head) do rows[#rows + 1] = r end
    for _, r in ipairs(body.body) do rows[#rows + 1] = r end
  end
  for _, r in ipairs(t.foot.rows) do rows[#rows + 1] = r end

  local ncols = #t.colspecs
  local maxlen, lines = {}, {}
  for c = 1, ncols do maxlen[c] = 0 end
  for _, r in ipairs(rows) do
    local cells = {}
    for c, cell in ipairs(r.cells) do
      maxlen[c] = math.max(maxlen[c], utf8.len(pandoc.utils.stringify(cell.contents)) or 0)
      cells[#cells + 1] = cell_tex(cell)
    end
    lines[#lines + 1] = table.concat(cells, " & ") .. " \\\\"
  end

  local any_wide = false
  for c = 1, ncols do any_wide = any_wide or maxlen[c] > NARROW end
  local spec = {}
  for c, cs in ipairs(t.colspecs) do
    local align = cs[1]
    -- ohne lange Spalte dehnt die letzte die Tabelle auf Spaltenbreite
    if maxlen[c] > NARROW or (not any_wide and c == ncols) then
      spec[c] = wide_spec[align] or ">{\\raggedright\\arraybackslash}X"
    else
      spec[c] = narrow_spec[align] or "l"
    end
  end

  local keys = {}
  local header = opts.header or (t.caption.long[1] and t.caption.long[1].content)
  if header and #header > 0 then
    keys[#keys + 1] = "header={" .. pandoc.write(pandoc.Pandoc { pandoc.Plain(header) }, "latex"):gsub("%s+$", "") .. "}"
  end
  if opts.color then keys[#keys + 1] = "color=" .. opts.color end
  local opt = #keys > 0 and ("[" .. table.concat(keys, ",") .. "]") or ""

  local tex = "\\begin{DndTable}" .. opt .. "{" .. table.concat(spec) .. "}\n"
    .. table.concat(lines, "\n") .. "\n\\end{DndTable}"
  if opts.wide then tex = "\\begin{strip}\n" .. tex .. "\n\\end{strip}" end
  return pandoc.RawBlock("latex", tex)
end

local function raw(tex) return pandoc.RawBlock("latex", tex) end

-- Teilliste von i bis j (pandoc.List kennt kein slice)
local function slice(list, i, j)
  local out = pandoc.List {}
  for k = i, j or #list do out:insert(list[k]) end
  return out
end

local function inlines_tex(inl)
  return (pandoc.write(pandoc.Pandoc { pandoc.Plain(inl) }, "latex"):gsub("%s+$", ""))
end

-- Rahmen um Tabellen (Homebrewery frame)
local FRAME_BEGIN = "\\begin{tcolorbox}[enhanced,interior hidden,frame code={\\draw[titlered,line width=0.8pt]"
  .. " (frame.south west) rectangle (frame.north east);},left=4pt,right=4pt,top=0pt,bottom=2pt]"

local function table_callout(blocks, opts)
  local out = {}
  for _, b in ipairs(blocks) do
    if b.t == "Header" and not opts.header then
      opts.header = b.content
    elseif b.t == "Table" then
      local tex = dndtable(b, { header = opts.header, color = opts.color }).text
      if opts.frame then tex = FRAME_BEGIN .. "\n" .. tex .. "\n\\end{tcolorbox}" end
      if opts.wide then tex = "\\begin{strip}\n" .. tex .. "\n\\end{strip}" end
      out[#out + 1] = raw(tex)
      opts.header = nil
    else
      out[#out + 1] = b
    end
  end
  return out
end

-- Obsidian-Typ → rpgtex-Umgebung. Andere Typen (tip, warning …) werden Kommentarboxen.
local BOXES = {
  note = "DndComment", descriptive = "DndReadAloud", readaloud = "DndReadAloud",
  sidebar = "DndSidebar",
}
-- shortcut: Phase-3-Typen zeigen bis dahin nur ihren Inhalt, ohne Box
local PHASE3 = { monster = true, spell = true, spelllist = true, item = true, feat = true }

-- Zitat: kursiv, Quellenzeile (— …) rechtsbündig aufrecht
local function quote_blocks(blocks)
  local out = pandoc.List { raw("\\begin{quote}\\itshape") }
  for _, b in ipairs(blocks) do
    local txt = pandoc.utils.stringify(b)
    if b.t == "Para" and (txt:match("^—") or txt:match("^–")) then
      out[#out + 1] = raw("{\\raggedleft\\upshape")
      out[#out + 1] = b
      out[#out + 1] = raw("\\par}")
    else
      out[#out + 1] = b
    end
  end
  out[#out + 1] = raw("\\end{quote}")
  return out
end

-- > [!typ|optionen] Titel  →  Box. Optionen: wide, frame, float, Farbname.
local function callout(bq)
  local first = bq.content[1]
  if not first or first.t ~= "Para" then return nil end
  local kind, args = pandoc.utils.stringify(first):match("^%[!([%w-]+)|?([^%]]*)%][+-]?")
  if not kind then return nil end
  kind = kind:lower()

  -- Titel = alles nach dem Marker (der kann über mehrere Str gehen: "[!table|frame wide]")
  local title, seen = pandoc.Inlines {}, false
  for _, il in ipairs(first.content) do
    if seen then title:insert(il)
    elseif il.t == "Str" and il.text:match("%][+-]?$") then seen = true end
  end
  while title[1] and (title[1].t == "Space" or title[1].t == "SoftBreak") do title:remove(1) end

  local opts = {}
  for w in args:gmatch("[^%s|]+") do
    if w == "wide" or w == "frame" or w == "float" then opts[w] = true else opts.color = w end
  end
  local body = slice(bq.content, 2)

  if kind == "table" then return table_callout(body, opts) end
  if PHASE3[kind] then return body end

  local out
  if kind == "quote" then
    out = quote_blocks(body)
  else
    local env = BOXES[kind] or "DndComment"
    -- ohne Titel hinter dem Marker zählt eine Überschrift am Anfang als Titel
    if #title == 0 and body[1] and body[1].t == "Header" then
      title = body[1].content
      body = slice(body, 2)
    end
    local keys = {}
    if opts.color then keys[#keys + 1] = "color=" .. opts.color end
    if opts.float then keys[#keys + 1] = "float=!b" end
    local begin = "\\begin{" .. env .. "}[" .. table.concat(keys, ",") .. "]"
    if env ~= "DndReadAloud" then begin = begin .. "{" .. inlines_tex(title) .. "}" end
    out = pandoc.List { raw(begin) }
    out:extend(body)
    out:insert(raw("\\end{" .. env .. "}"))
  end
  if opts.wide then
    out:insert(1, raw("\\begin{strip}"))
    out:insert(raw("\\end{strip}"))
  end
  return out
end

-- Homebrewery-Zeilen in Absätzen: ":" Abstand, ":-:" zentriert, "-:" rechtsbündig,
-- "Begriff :: Text" Definition. Jede solche Zeile wird ein eigener Block.
local function split_lines(inl)
  local lines, cur = {}, pandoc.Inlines {}
  for _, il in ipairs(inl) do
    if il.t == "SoftBreak" or il.t == "LineBreak" then
      lines[#lines + 1] = cur
      cur = pandoc.Inlines {}
    else
      cur:insert(il)
    end
  end
  lines[#lines + 1] = cur
  return lines
end

local function rest_after(line, n)
  local r = pandoc.Inlines(slice(line, n + 1))
  while r[1] and r[1].t == "Space" do r:remove(1) end
  return r
end

local function line_block(line)
  local f = line[1]
  if not f then return nil end
  local ft = f.t == "Str" and f.text or ""
  if #line == 1 and ft:match("^:+$") then
    return raw("\\vspace{" .. #ft .. "\\baselineskip}")
  elseif ft == ":-:" then
    return { raw("\\begin{center}"), pandoc.Plain(rest_after(line, 1)), raw("\\end{center}") }
  elseif ft == "-:" then
    return { raw("\\begin{flushright}"), pandoc.Plain(rest_after(line, 1)), raw("\\end{flushright}") }
  end
  for i, il in ipairs(line) do
    if il.t == "Str" and il.text == "::" and i > 1 then
      local term = pandoc.Inlines(slice(line, 1, i - 1))
      while term[#term] and term[#term].t == "Space" do term:remove(#term) end
      if not (#term == 1 and term[1].t == "Strong") then term = { pandoc.Strong(term) } end
      local inl = pandoc.Inlines { pandoc.RawInline("latex", "\\noindent ") }
      inl:extend(term)
      inl:insert(pandoc.Space())
      inl:extend(rest_after(line, i))
      return pandoc.Para(inl)
    end
  end
  return nil
end

local function homebrewery_lines(para)
  local lines = split_lines(para.content)
  local out, pending, special = pandoc.Blocks {}, pandoc.Inlines {}, false
  local function flush()
    if #pending > 0 then out:insert(pandoc.Para(pending)) end
    pending = pandoc.Inlines {}
  end
  for _, line in ipairs(lines) do
    local b = line_block(line)
    if b then
      special = true
      flush()
      out:extend(b.t and { b } or b)
    else
      if #pending > 0 then pending:insert(pandoc.SoftBreak()) end
      pending:extend(line)
    end
  end
  if not special then return nil end
  flush()
  return out
end

-- Überschriften: {.part} → Teil, {.area}/{.subarea} → nummerierte Bereiche
local function header(h)
  local cmd = h.classes:includes("part") and "part"
    or h.classes:includes("area") and "DndArea"
    or h.classes:includes("subarea") and "DndSubArea"
  if not cmd then return nil end
  local label = h.identifier ~= "" and ("\\label{" .. h.identifier .. "}") or ""
  return raw("\\" .. cmd .. "{" .. inlines_tex(h.content) .. "}" .. label)
end

-- Initiale (dropcap: true): erster Buchstabe groß, Rest des ersten Worts in Kapitälchen
local function dropcap(para)
  local f = para.content[1]
  if not f or f.t ~= "Str" then return false end
  local first = f.text:match("^[%z\1-\127\194-\244][\128-\191]*")
  if not first or not first:match("^[%a\194-\244]") then return false end
  local rest = f.text:sub(#first + 1)
  para.content[1] = pandoc.RawInline("latex",
    "\\DndDropCapLine{" .. first .. "}{" .. inlines_tex { pandoc.Str(rest) } .. "}")
  return true
end

-- Erster Textabsatz nach einer Überschrift ohne Einzug. LaTeX macht das selbst,
-- verliert es aber, wenn erst ein Bild oder Float kommt; Embeds (Divs) werden durchlaufen.
local function first_paragraphs(doc)
  local use_dropcap = doc.meta.dropcap == true
  local pending, chapter = false, false
  local function walk(blocks)
    for _, b in ipairs(blocks) do
      if b.t == "Header" then
        pending, chapter = true, b.level == 1
      elseif b.t == "Div" then
        walk(b.content)
      elseif b.t == "Para" or b.t == "Plain" then
        -- reine Bild-Absätze zählen nicht als erster Absatz
        if pending and pandoc.utils.stringify(b) ~= "" then
          if not (chapter and use_dropcap and dropcap(b)) then
            b.content:insert(1, pandoc.RawInline("latex", "\\noindent "))
          end
          pending = false
        end
      elseif b.t ~= "RawBlock" then
        pending = false
      end
    end
  end
  walk(doc.blocks)
  return doc
end

-- Reihenfolge: Callouts brauchen Tabellen noch als Pandoc-Element; Zeilen danach,
-- damit auch der Inhalt von Boxen erfasst wird.
return {
  { BlockQuote = callout },
  { Para = homebrewery_lines },
  { Header = header },
  { Table = dndtable },
  { Pandoc = first_paragraphs },
}
