-- Layout for rpgtex:
--   tables → DndTable (also [!table|frame wide Color])
--   # Title {.part}, ### Title {.area}, #### Title {.subarea} → \part, \DndArea, \DndSubArea
--   [Term]{.dt} text, [text]{.center}, [text]{.right} (from the reader) → bold, center, flushright
--   dropcap: true → drop cap in the first paragraph of every chapter

-- Cell content as LaTeX on one line
local function cell_tex(cell)
  local tex = pandoc.write(pandoc.Pandoc(cell.contents), "latex")
  return (tex:gsub("%s*\n%s*", " "):gsub("^%s+", ""):gsub("%s+$", ""))
end

-- Columns up to this text length get their natural width, longer ones wrap (X)
local NARROW = 14

local narrow_spec = { AlignCenter = "c", AlignRight = "r" }
local wide_spec = {
  AlignCenter = "Y",
  AlignRight = ">{\\raggedleft\\arraybackslash}X",
}

-- Pandoc table → DndTable: column widths, zebra stripes, title from "Table: …"
-- opts: header (inlines), color (color name), wide (across both columns)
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
    -- without a long column, the last one stretches the table to the column width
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
  if opts.frame then tex = "\\begin{DndFrame}\n" .. tex .. "\n\\end{DndFrame}" end
  if opts.wide then tex = "\\DndWideBegin\n" .. tex .. "\n\\DndWideEnd" end
  return pandoc.RawBlock("latex", tex)
end

-- Callout > [!table|frame wide Color]: the first heading becomes the table title.
local function table_callout(bq)
  local first = bq.content[1]
  if not first or first.t ~= "Para" then return nil end
  local kind, args = pandoc.utils.stringify(first):match("^%[!(%w+)|?(.-)%]$")
  if kind ~= "table" then return nil end
  local opts = {}
  for w in args:gmatch("[^%s|]+") do
    if w == "wide" or w == "frame" then opts[w] = true elseif w ~= "gm" and w ~= "sl" then opts.color = w end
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

local function tex(inlines)
  return (pandoc.write(pandoc.Pandoc { pandoc.Plain(inlines) }, "latex"):gsub("%s+$", ""))
end

local function label(h)
  return h.identifier ~= "" and ("\\label{" .. h.identifier .. "}") or ""
end

local function header(h)
  if h.classes:includes("part") then
    -- rpgtex adds "Part 1:" itself, so a "Part I:" in the title would be a duplicate
    local title = pandoc.Inlines(h.content)
    local s = pandoc.utils.stringify(title)
    local prefix = s:match("^%a+%s+[%w]+[:.]%s*")
    if prefix and (s:match("^Teil") or s:match("^Part")) then
      title = pandoc.Inlines(s:sub(#prefix + 1))
    end
    return pandoc.RawBlock("latex", "\\DndColsEnd\n\\part{" .. tex(title) .. "}" .. label(h) .. "\n\\DndColsBegin")
  elseif h.level == 1 then
    -- Chapters span the full width; in the mode "wide: here", close the columns before and open them after
    return { pandoc.RawBlock("latex", "\\DndColsEnd"), h, pandoc.RawBlock("latex", "\\DndColsBegin") }
  elseif h.classes:includes("area") then
    return pandoc.RawBlock("latex", "\\DndArea{" .. tex(h.content) .. "}" .. label(h))
  elseif h.classes:includes("subarea") then
    return pandoc.RawBlock("latex", "\\DndSubArea{" .. tex(h.content) .. "}" .. label(h))
  end
end

local ALIGN = { center = "center", right = "flushright" }

local para
para = function(p)
  -- skip a leading \noindent (noindent_after_headings)
  local lead = p.content[1]
  if lead and lead.t == "RawInline" and lead.text:match("^\\noindent") and p.content[2] then
    local rest = pandoc.Para { table.unpack(p.content, 2) }
    return para(rest) or nil
  end
  local first = p.content[1]
  if not (first and first.t == "Span") then return nil end
  if first.classes:includes("dt") then
    local out = pandoc.Inlines { pandoc.RawInline("latex", "\\noindent"), pandoc.Space(), pandoc.Strong(first.content) }
    for i = 2, #p.content do out:insert(p.content[i]) end
    return pandoc.Para(out)
  end
  for cls, envname in pairs(ALIGN) do
    if #p.content == 1 and first.classes:includes(cls) then
      return {
        pandoc.RawBlock("latex", "\\begin{" .. envname .. "}"),
        pandoc.Para(first.content),
        pandoc.RawBlock("latex", "\\end{" .. envname .. "}"),
      }
    end
  end
end

-- Drop cap: first words of the first paragraph after a chapter heading
local DROP_WORDS = 3

local function dropcap(p)
  local first = p.content[1]
  if not (first and first.t == "Str") then return nil end
  local letter = first.text:match("^[%z\1-\127\194-\244][\128-\191]*")
  if not letter or not letter:match("^[%a\195]") then return nil end
  local words, i = { first.text:sub(#letter + 1) }, 2
  while #words < DROP_WORDS and p.content[i] and p.content[i].t == "Space"
        and p.content[i + 1] and p.content[i + 1].t == "Str" do
    words[#words + 1] = p.content[i + 1].text
    i = i + 2
  end
  local line = tex(pandoc.Inlines(table.concat(words, " ")))
  local out = pandoc.Inlines { pandoc.RawInline("latex", "\\DndDropCapLine{" .. tex(pandoc.Inlines(letter)) .. "}{" .. line .. "}") }
  for j = i, #p.content do out:insert(p.content[j]) end
  return pandoc.Para(out)
end

local function add_dropcaps(blocks)
  local pending = false
  local function visit(bs)
    for i, b in ipairs(bs) do
      if b.t == "Header" then
        pending = b.level == 1 and not b.classes:includes("part")
      elseif b.t == "Div" then
        visit(b.content)
      elseif b.t == "Para" and pending then
        bs[i] = dropcap(b) or b
        pending = false
      end
    end
  end
  visit(blocks)
  return blocks
end

-- No indent for the first text paragraph after a heading. LaTeX does this itself,
-- but loses it if an image or float comes first; embeds (Divs) are walked through.
local function noindent_after_headings(doc)
  local pending = false
  local function walk(blocks)
    for _, b in ipairs(blocks) do
      if b.t == "Header" then
        pending = true
      elseif b.t == "Div" then
        walk(b.content)
      elseif b.t == "Para" or b.t == "Plain" then
        -- paragraphs with nothing but an image do not count as the first paragraph
        if pending and pandoc.utils.stringify(b) ~= "" then
          b.content:insert(1, pandoc.RawInline("latex", "\\noindent "))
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

-- First callouts (they need the table as a Pandoc element), then free tables,
-- then drop caps and \noindent (before the headings are rebuilt), finally headings and paragraphs
return {
  { BlockQuote = table_callout },
  { Table = dndtable },
  {
    Pandoc = function(doc)
      local dc = doc.meta.dropcap
      if dc == true or (dc and pandoc.utils.stringify(dc) == "true") then doc.blocks = add_dropcaps(doc.blocks) end
      return doc
    end,
  },
  { Pandoc = noindent_after_headings },
  { Header = header, Para = para },
}
