-- Pandoc Custom Reader für Obsidian-Notizen mit Homebrewery-artigen Callouts.
-- Bereitet den Rohtext zeilenweise auf und übergibt ihn dann an Pandocs Markdown-Reader.
-- Grund: Homebrewery wertet Zeile für Zeile aus, Pandoc absatzweise. Ohne Aufbereitung
-- würde ein Monster-Callout zu einem einzigen Absatz, und Tabellen darin gingen verloren.
--
-- Zeilen-Syntax (auch im Callout), wird zu Markdown, das die Filter erkennen:
--   :  ::  :::          Abstand            → \vspace
--   :-: Text / -: Text  Ausrichtung        → [Text]{.center} / [Text]{.right}
--   Begriff :: Text     Definition         → [Begriff]{.dt} Text
--   $[name]             Variable           → [name]{.var}
--   :fas_dice_d20:      Icon               → \faIcon{dice-d20}

local M = {}

M.extensions = "markdown+wikilinks_title_after_pipe+mark-implicit_figures"

-- Obsidian-Kommentare %% … %% (auch mehrzeilig) entfernen.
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

-- Gibt die umgeschriebene Zeile zurück und ob sie ein eigener Absatz sein muss.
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

-- Jede Zeile einzeln umschreiben; im Callout Leerzeilen zwischen Inhaltszeilen einfügen,
-- damit jede Homebrewery-Zeile ein eigener Absatz wird. Tabellenzeilen bleiben zusammen.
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
          -- Callout im Callout: im inneren bleiben, sonst zerfällt es nach der Kopfzeile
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

-- "datei:zeile: " der ersten noch nicht gemeldeten Stelle, an der eine der Zeichenketten steht, sonst "".
-- files: gelesene Notizen in Buchreihenfolge. Kommentare zählen nicht, sie kommen nicht ins Buch.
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

-- Einstiegspunkt für `pandoc -f obsidian-reader.lua`
function Reader(input, opts)
  return M.read(tostring(input), opts)
end

return M
