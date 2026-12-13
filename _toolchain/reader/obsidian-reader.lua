-- Pandoc Custom Reader für Obsidian-Notizen mit Homebrewery-artigen Callouts.
-- Bereitet den Rohtext zeilenweise auf und übergibt ihn dann an Pandocs Markdown-Reader.
-- Grund: Homebrewery wertet Zeile für Zeile aus, Pandoc absatzweise. Ohne Aufbereitung
-- würde ein Monster-Callout zu einem einzigen Absatz, und Tabellen darin gingen verloren.

local M = {}

M.extensions = "markdown+wikilinks_title_after_pipe+mark-implicit_figures"

-- Obsidian-Kommentare %% … %% (auch mehrzeilig) entfernen.
local function strip_comments(text)
  return (text:gsub("%%%%.-%%%%", ""))
end

-- In Callouts eine leere Zitatzeile zwischen zwei Inhaltszeilen einfügen,
-- damit jede Homebrewery-Zeile ein eigener Absatz wird. Tabellenzeilen bleiben zusammen.
local function split_callout_lines(text)
  local out, prev = {}, nil
  local in_fence = false
  for line in (text .. "\n"):gmatch("(.-)\r?\n") do
    if line:match("^%s*```") or line:match("^%s*~~~") then in_fence = not in_fence end
    local q = (not in_fence) and line:match("^>%s?(.*)$") or nil
    if q and prev and q ~= "" and prev ~= ""
       and not (q:match("^|") and prev:match("^|")) then
      out[#out + 1] = ">"
    end
    out[#out + 1] = line
    prev = q
  end
  return table.concat(out, "\n")
end

function M.preprocess(text)
  return split_callout_lines(strip_comments(text))
end

function M.read(text, opts)
  return pandoc.read(M.preprocess(text), M.extensions, opts)
end

-- Einstiegspunkt für `pandoc -f obsidian-reader.lua`
function Reader(input, opts)
  return M.read(tostring(input), opts)
end

return M
