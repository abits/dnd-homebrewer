-- Pandoc custom reader for Obsidian notes with Homebrewery-style callouts.
-- Prepares the raw text line by line and then passes it to Pandoc's Markdown reader.
-- Reason: Homebrewery works line by line, Pandoc paragraph by paragraph. Without this step
-- a monster callout would become a single paragraph, and tables inside it would be lost.
--
-- Line syntax (also inside callouts), turned into Markdown that the filters recognize:
--   :  ::  :::          spacing            → \vspace
--   :-: Text / -: Text  alignment          → [Text]{.center} / [Text]{.right}
--   Term :: text        definition         → [Term]{.dt} text
--   $[name]             variable           → [name]{.var}
--   :fas_dice_d20:      icon               → \faIcon{dice-d20}

local M = {}

M.extensions = "markdown+wikilinks_title_after_pipe+mark-implicit_figures"

-- Remove Obsidian comments %% … %% (also across several lines).
local function strip_comments(text)
  return (text:gsub("%%%%.-%%%%", ""))
end

local ICON_STYLE = { fas = "", far = "[regular]", fab = "" }

local function inline_syntax(s)
  s = s:gsub("%$%[([%w_%-]+)%]", "[%1]{.var}")
  s = s:gsub(":(fa[srb])_([%w_]+):", function(style, name)
    return "`\\faIcon" .. ICON_STYLE[style] .. "{" .. name:gsub("_", "-") .. "}`{=latex}"
  end)
  return s
end

-- Returns the rewritten line and whether it must be a paragraph of its own.
local function line_syntax(s)
  local colons = s:match("^%s*(:+)%s*$")
  if colons then return "`\\vspace{" .. #colons .. "\\baselineskip}`{=latex}", true end
  local c = s:match("^:%-:%s+(.*)$")
  if c then return "[" .. c .. "]{.center}", true end
  local r = s:match("^%-:%s+(.*)$")
  if r then return "[" .. r .. "]{.right}", true end
  if not s:match("^%s*|") then
    local term, def = s:match("^(%S.-)%s+::%s+(.+)$")
    if term then return "[" .. term .. "]{.dt} " .. def, true end
  end
  return s, false
end

-- Rewrite each line; inside a callout, insert blank lines between content lines
-- so that every Homebrewery line becomes its own paragraph. Table rows stay together.
local function process_lines(text)
  local out, prev = {}, nil
  local in_fence = false
  for line in (text .. "\n"):gmatch("(.-)\r?\n") do
    if line:match("^%s*```") or line:match("^%s*~~~") then in_fence = not in_fence end
    if in_fence then
      out[#out + 1] = line
      prev = nil
    else
      local q = line:match("^>%s?(.*)$")
      local body = q or line
      local own
      body, own = line_syntax(inline_syntax(body))
      if q then
        if prev and body ~= "" and prev ~= "" and not (body:match("^|") and prev:match("^|")) then
          -- Callout inside a callout: stay in the inner one, otherwise it falls apart after its head line
          out[#out + 1] = body:match("^>") and prev:match("^>") and "> >" or ">"
        end
        out[#out + 1] = "> " .. body
        prev = body
      else
        if own then out[#out + 1] = "" end
        out[#out + 1] = body
        if own then out[#out + 1] = "" end
        prev = nil
      end
    end
  end
  return table.concat(out, "\n")
end

function M.preprocess(text)
  return process_lines(strip_comments(text))
end

function M.read(text, opts)
  return pandoc.read(M.preprocess(text), M.extensions, opts)
end

-- "file:line: " of the first spot not reported yet that contains one of the strings, otherwise "".
-- files: notes read, in book order. Comments do not count, they are not in the book.
local reported = {}
function M.locate(files, needles)
  local last = ""
  for _, file in ipairs(files) do
    local fh = io.open(file, "r")
    if fh then
      local text = fh:read("a"):gsub("%%%%.-%%%%", function(c) return (c:gsub("[^\n]", "")) end)
      fh:close()
      local n = 0
      for line in (text .. "\n"):gmatch("(.-)\n") do
        n = n + 1
        for _, needle in ipairs(needles) do
          if line:find(needle, 1, true) then
            local pos = pandoc.path.make_relative(file, pandoc.system.get_working_directory()) .. ":" .. n .. ": "
            local key = pos .. needle
            if not reported[key] then
              reported[key] = true
              return pos
            end
            if last == "" then last = pos end
          end
        end
      end
    end
  end
  return last
end

-- Entry point for `pandoc -f obsidian-reader.lua`
function Reader(input, opts)
  return M.read(tostring(input), opts)
end

return M
