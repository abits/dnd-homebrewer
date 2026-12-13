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

-- Callout > [!table|frame wide Farbe]: erste Überschrift wird Tabellentitel.
-- shortcut: "frame" wird ignoriert (DndTable hat keinen Rahmen), bis Phase 2 einen baut
local function table_callout(bq)
  local first = bq.content[1]
  if not first or first.t ~= "Para" then return nil end
  local kind, args = pandoc.utils.stringify(first):match("^%[!(%w+)|?(.-)%]$")
  if kind ~= "table" then return nil end
  local opts = {}
  for w in args:gmatch("[^%s|]+") do
    if w == "wide" then opts.wide = true elseif w ~= "frame" then opts.color = w end
  end
  local out = {}
  for i = 2, #bq.content do
    local b = bq.content[i]
    if b.t == "Header" and not opts.header then
      opts.header = b.content
    elseif b.t == "Table" then
      out[#out + 1] = dndtable(b, opts)
      opts.header = nil
    else
      out[#out + 1] = b
    end
  end
  return out
end

-- Erster Textabsatz nach einer Überschrift ohne Einzug, wie in den offiziellen Büchern.
-- Bilder dazwischen zählen nicht. Embeds stecken in Divs, darum läuft der Zustand durch sie hindurch.
local function is_image_block(b)
  if b.t == "Figure" then return true end
  if b.t == "RawBlock" then return b.text:find("\\includegraphics") ~= nil end
  if b.t ~= "Para" and b.t ~= "Plain" then return false end
  local img = false
  for _, il in ipairs(b.content) do
    if il.t == "Image" then img = true
    elseif il.t ~= "Space" and il.t ~= "SoftBreak" and il.t ~= "LineBreak" then return false end
  end
  return img
end

local after_header = false
local function noindent(blocks)
  for _, b in ipairs(blocks) do
    if b.t == "Header" then
      after_header = true
    elseif b.t == "Div" then
      noindent(b.content)
    elseif is_image_block(b) then
      -- Zustand bleibt
    elseif b.t == "Para" and after_header then
      b.content:insert(1, pandoc.RawInline("latex", "\\noindent "))
      after_header = false
    else
      after_header = false
    end
  end
end

-- Erst Callouts (brauchen die Tabelle noch als Pandoc-Element), dann freie Tabellen, zuletzt Einzüge
return {
  { BlockQuote = table_callout },
  { Table = dndtable },
  { Pandoc = function(doc) noindent(doc.blocks); return doc end },
}
