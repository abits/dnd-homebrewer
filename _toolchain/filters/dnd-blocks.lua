-- Homebrewery-Blöcke (als Obsidian-Callouts) → rpgtex.
--   > [!note|PhbMauve wide] Titel    DndComment       (auch tip, info, warning … )
--   > [!descriptive]                 DndReadAloud
--   > [!sidebar|float] Titel         DndSidebar
--   > [!regel] Titel                 DndComment in DmgSlateGray (Regelhinweis, auch [!rule])
--   > [!sl] Titel                    DndComment in PalFackellicht, nur für die Spielleitung (fehlt mit DND_SPIELER=1)
--   > [!quote]                       Zitat, Zeile mit „—“ wird Quelle
--   > [!monster|frame wide]          DndMonster mit allen Unterbefehlen
--   > [!monster|2024 frame]          Stat Block im Layout von 2024 (dnd-extras.sty)
--   > [!spell], [!item], [!feat]     \DndSpellHeader, \DndItemHeader, \DndFeatHeader
--   > [!spelllist] Titel             mehrspaltige Liste
--   > [!placeholder|map wide 8cm] Titel   schraffierter Rahmen für ein fehlendes Bild, Text = Beschreibung
--   > [!charakterbogen]              zweiseitiger Charakterbogen wie im Spielerhandbuch (dnd-extras.sty)
--   > [!charakterbogen|leer]         derselbe Bogen ohne Einträge, als Kopiervorlage
--   > [!raster|hex 1,5cm] Titel      leere Seite mit Quadrat- oder Hexraster, [!raster|14x18] mit fester Anzahl Felder
--   > [!rechtliches|5.2.1]           SRD-Namensnennung und Fan-Inhalt-Hinweis mit dem Buchtitel (Standard: SRD 5.1)
--   > [!rechtliches|nur-srd]         nur die Namensnennung, ohne Fan-Inhalt-Hinweis
-- Außerdem inline: `dice:2d6+3` → \DndDice, $[name] → Frontmatter-Wert, [Begriff]{.idx} → Index.
-- [!table] übernimmt dnd-layout.lua.

local utils = pandoc.utils
local stringify = utils.stringify

local reader = dofile(pandoc.path.join { pandoc.path.directory(PANDOC_SCRIPT_FILE), "..", "reader", "obsidian-reader.lua" })
local sources = {} -- gelesene Notizen (von obsidian.lua)

-- needle: Text der gemeldeten Stelle, für Datei und Zeile
local function message(msg, needle)
  return (needle and reader.locate(sources, { needle }) or "") .. "[dnd-blocks] " .. msg
end
local function fail(msg, needle) error(message(msg, needle), 0) end
local function warn(msg, needle)
  if os.getenv("DND_STRICT") == "1" then fail(msg, needle) end
  io.stderr:write(message(msg, needle) .. "\n")
end

local function raw(s) return pandoc.RawBlock("latex", s) end

local function tex(inlines)
  local s = pandoc.write(pandoc.Pandoc { pandoc.Plain(inlines) }, "latex")
  return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function trim_inlines(ils)
  ils = pandoc.Inlines(ils)
  while ils[1] and (ils[1].t == "Space" or ils[1].t == "SoftBreak") do ils:remove(1) end
  while ils[#ils] and (ils[#ils].t == "Space" or ils[#ils].t == "SoftBreak") do ils:remove(#ils) end
  return ils
end

local function lower(s) return pandoc.text.lower(s) end

-- Callout-Kopf "[!typ|opt opt] Titel" → typ, { opt = true, color = … }, Titel-Inlines
local function callout_head(bq)
  local first = bq.content[1]
  if not first or (first.t ~= "Para" and first.t ~= "Plain") then return nil end
  local ils = first.content
  if not (ils[1] and ils[1].t == "Str" and ils[1].text:match("^%[!")) then return nil end
  local head, i = "", 1
  while ils[i] do
    local il = ils[i]
    head = head .. (il.t == "Str" and il.text or " ")
    i = i + 1
    if il.t == "Str" and il.text:match("%]$") then break end
  end
  local kind, args = head:match("^%[!([%w%-]+)|?(.-)%][%-+]?$")
  if not kind then return nil end
  local opts = {}
  for w in args:gmatch("[^%s|]+") do
    if w:match("^%u%a+$") then opts.color = w else opts[lower(w)] = true end
  end
  local title = trim_inlines(pandoc.Inlines { table.unpack(ils, i) })
  local rest = pandoc.Blocks { table.unpack(bq.content, 2) }
  return lower(kind), opts, title, rest
end

-- Farbe und volle Breite um einen fertigen Block legen
local function wrap(blocks, opts)
  local out = pandoc.Blocks {}
  if opts.wide then out:insert(raw("\\DndWideBegin")) end
  if opts.color then out:insert(raw("\\begingroup\\DndSetThemeColor[" .. opts.color .. "]")) end
  out:extend(blocks)
  if opts.color then out:insert(raw("\\endgroup")) end
  if opts.wide then out:insert(raw("\\DndWideEnd")) end
  return out
end

local function env(name, args, body)
  local out = pandoc.Blocks { raw("\\begin{" .. name .. "}" .. args) }
  out:extend(body)
  out:insert(raw("\\end{" .. name .. "}"))
  return out
end

-- Absatz, der nur aus *Kursivtext* besteht (Typzeile unter dem Namen)
local function emph_line(b)
  return b and b.t == "Para" and #b.content == 1 and b.content[1].t == "Emph" and b.content[1].content
end

-- [Begriff]{.dt} Text  → "Begriff", Text-Inlines
local function dt(b)
  if not (b and (b.t == "Para" or b.t == "Plain")) then return nil end
  local first = b.content[1]
  if not (first and first.t == "Span" and first.classes:includes("dt")) then return nil end
  return first.content, trim_inlines(pandoc.Inlines { table.unpack(b.content, 2) })
end

-- ***Name.*** Text → Name (ohne Punkt), Text-Inlines
local function action(b)
  if not (b and b.t == "Para") then return nil end
  local f = b.content[1]
  if not (f and (f.t == "Strong" or f.t == "Emph") and #f.content == 1) then return nil end
  local inner = f.content[1]
  if not ((f.t == "Strong" and inner.t == "Emph") or (f.t == "Emph" and inner.t == "Strong")) then return nil end
  local name = pandoc.Inlines(inner.content)
  local last = name[#name]
  if last and last.t == "Str" then
    local stripped = last.text:gsub("[.:]$", "")
    if stripped == "" then name:remove(#name) else name[#name] = pandoc.Str(stripped) end
  end
  return trim_inlines(name), trim_inlines(pandoc.Inlines { table.unpack(b.content, 2) })
end

---------------------------------------------------------------------------
-- Boxen

local BOXES = {
  descriptive = "readaloud", readaloud = "readaloud", ["read-aloud"] = "readaloud",
  sidebar = "sidebar", quote = "quote",
}

-- Boxtypen mit eigener Standardfarbe (eine Farboption am Block geht vor)
local BOX_COLORS = { sl = "PalFackellicht", regel = "DmgSlateGray", rule = "DmgSlateGray" }

local function quote_box(body)
  local out = pandoc.Blocks {}
  for _, b in ipairs(body) do
    local s = b.t == "Para" and stringify(b) or ""
    if s:match("^—") or s:match("^–") or s:match("^%-%-") then
      out:extend { raw("\\begin{flushright}\\upshape"), b, raw("\\end{flushright}") }
    else
      out:insert(b)
    end
  end
  return env("quote", "\\itshape", out)
end

local function box(kind, opts, title, body)
  local style = BOXES[kind] or "comment"
  opts.color = opts.color or BOX_COLORS[kind]
  local out
  if style == "readaloud" then
    out = env("DndReadAloud", "", body)
  elseif style == "sidebar" then
    out = env("DndSidebar", (opts.float and "[dnd float]" or "") .. "{" .. tex(title) .. "}", body)
  elseif style == "quote" then
    out = quote_box(body)
  else
    out = env("DndComment", "{" .. tex(title) .. "}", body)
  end
  return wrap(out, opts)
end

---------------------------------------------------------------------------
-- Monster

local BASICS = {
  ["armor class"] = "armor-class", ["rüstungsklasse"] = "armor-class",
  ["hit points"] = "hit-points", ["trefferpunkte"] = "hit-points",
  ["speed"] = "speed", ["bewegungsrate"] = "speed", ["geschwindigkeit"] = "speed",
}
local DETAILS = {
  ["saving throws"] = "saving-throws", ["rettungswürfe"] = "saving-throws",
  ["skills"] = "skills", ["fertigkeiten"] = "skills",
  ["damage vulnerabilities"] = "damage-vulnerabilities", ["schadensanfälligkeiten"] = "damage-vulnerabilities",
  ["damage resistances"] = "damage-resistances", ["schadensresistenzen"] = "damage-resistances",
  ["damage immunities"] = "damage-immunities", ["schadensimmunitäten"] = "damage-immunities",
  ["condition immunities"] = "condition-immunities", ["zustandsimmunitäten"] = "condition-immunities",
  ["senses"] = "senses", ["sinne"] = "senses",
  ["languages"] = "languages", ["sprachen"] = "languages",
  ["challenge"] = "challenge", ["herausforderung"] = "challenge", ["herausforderungsgrad"] = "challenge",
  ["proficiency bonus"] = "proficiency-bonus", ["übungsbonus"] = "proficiency-bonus",
}
local DETAIL_ORDER = { "saving-throws", "skills", "damage-vulnerabilities", "damage-resistances",
  "damage-immunities", "condition-immunities", "senses", "languages", "challenge", "proficiency-bonus" }
local ABILITIES = { "str", "dex", "con", "int", "wis", "cha" }
local LEGENDARY = { ["legendary actions"] = true, ["legendäre aktionen"] = true }

local function keyvals(keys, vals)
  local parts = {}
  for _, k in ipairs(keys) do
    if vals[k] then parts[#parts + 1] = "  " .. k .. " = {" .. vals[k] .. "}," end
  end
  return "[\n" .. table.concat(parts, "\n") .. "\n]"
end

local function ability_scores(t)
  local row = t.bodies[1] and t.bodies[1].body[1]
  if not row then fail("Monster: Attributstabelle ohne Werte-Zeile") end
  local vals = {}
  for c, cell in ipairs(row.cells) do
    local s = stringify(cell.contents)
    if ABILITIES[c] then vals[ABILITIES[c]] = s:match("^%s*(%d+)") or s end
  end
  return raw("\\DndMonsterAbilityScores" .. keyvals(ABILITIES, vals))
end

---------------------------------------------------------------------------
-- Monster im Layout von 2024 (> [!monster|2024 frame]). rpgtex kennt nur 2014, das Layout kommt aus dnd-extras.sty.

local KEYS24 = {
  ["armor class"] = "ac", ["ac"] = "ac", ["rüstungsklasse"] = "ac", ["rk"] = "ac",
  ["initiative"] = "init", ["ini"] = "init",
  ["hit points"] = "hp", ["hp"] = "hp", ["trefferpunkte"] = "hp", ["tp"] = "hp",
  ["speed"] = "speed", ["bewegungsrate"] = "speed", ["geschwindigkeit"] = "speed",
  ["saving throws"] = "saves", ["rettungswürfe"] = "saves",
  ["skills"] = "skills", ["fertigkeiten"] = "skills",
  ["vulnerabilities"] = "vuln", ["damage vulnerabilities"] = "vuln", ["anfälligkeiten"] = "vuln", ["schadensanfälligkeiten"] = "vuln",
  ["resistances"] = "res", ["damage resistances"] = "res", ["resistenzen"] = "res", ["schadensresistenzen"] = "res",
  ["immunities"] = "imm", ["damage immunities"] = "imm", ["immunitäten"] = "imm", ["schadensimmunitäten"] = "imm",
  ["condition immunities"] = "cimm", ["zustandsimmunitäten"] = "cimm",
  ["gear"] = "gear", ["ausrüstung"] = "gear",
  ["senses"] = "senses", ["sinne"] = "senses",
  ["languages"] = "lang", ["sprachen"] = "lang",
  ["challenge"] = "cr", ["cr"] = "cr", ["herausforderung"] = "cr", ["herausforderungsgrad"] = "cr", ["hg"] = "cr",
}
local LABELS24 = {
  en = { ac = "AC", init = "Initiative", hp = "HP", speed = "Speed", skills = "Skills", vuln = "Vulnerabilities",
    res = "Resistances", imm = "Immunities", gear = "Gear", senses = "Senses", lang = "Languages", cr = "CR",
    xp = "XP", pb = "PB", mod = "MOD", save = "SAVE", abil = { "Str", "Dex", "Con", "Int", "Wis", "Cha" }, sep = "," },
  de = { ac = "RK", init = "Initiative", hp = "TP", speed = "Bewegungsrate", skills = "Fertigkeiten", vuln = "Anfälligkeiten",
    res = "Resistenzen", imm = "Immunitäten", gear = "Ausrüstung", senses = "Sinne", lang = "Sprachen", cr = "HG",
    xp = "EP", pb = "ÜB", mod = "MOD", save = "RW", abil = { "Str", "Ges", "Kon", "Int", "Wei", "Cha" }, sep = "." },
}
-- Namen in der Rettungswurf-Zeile ("Dex +4, Wis +3") → Spalte der Attributstabelle
local ABIL_IDX = { str = 1, dex = 2, ges = 2, con = 3, kon = 3, int = 4, wis = 5, wei = 5, cha = 6 }
local CR_XP = { ["0"] = 10, ["1/8"] = 25, ["1/4"] = 50, ["1/2"] = 100, ["1"] = 200, ["2"] = 450, ["3"] = 700,
  ["4"] = 1100, ["5"] = 1800, ["6"] = 2300, ["7"] = 2900, ["8"] = 3900, ["9"] = 5000, ["10"] = 5900, ["11"] = 7200,
  ["12"] = 8400, ["13"] = 10000, ["14"] = 11500, ["15"] = 13000, ["16"] = 15000, ["17"] = 18000, ["18"] = 20000,
  ["19"] = 22000, ["20"] = 25000, ["21"] = 33000, ["22"] = 41000, ["23"] = 50000, ["24"] = 62000, ["25"] = 75000,
  ["26"] = 90000, ["27"] = 105000, ["28"] = 120000, ["29"] = 135000, ["30"] = 155000 }

local function signed(n) return n < 0 and ("--" .. -n) or ("+" .. n) end
local function thousands(n, sep) return (tostring(n):reverse():gsub("(%d%d%d)(%d)", "%1" .. sep .. "%2"):reverse()) end

local function cr24(v, L)
  local cr = stringify(v):match("^%s*([%d/]+)%s*$")
  if not (cr and CR_XP[cr]) then return tex(v) end
  local n = cr:match("/") and 0 or tonumber(cr)
  local pb = n < 5 and 2 or math.min(9, 2 + math.ceil((n - 4) / 4))
  return cr .. " (" .. L.xp .. " " .. thousands(CR_XP[cr], L.sep) .. "; " .. L.pb .. " +" .. pb .. ")"
end

-- Attributstabelle 2024: Zelle "Wert" oder "Wert Rettungswurf" (z. B. "15 +4")
local function scores24(t, saves, L)
  local row = t.bodies[1] and t.bodies[1].body[1]
  if not row then fail("Monster: Attributstabelle ohne Werte-Zeile") end
  local cells = {}
  for c = 1, 6 do
    local s = row.cells[c] and stringify(row.cells[c].contents) or "10"
    local score = tonumber(s:match("^%s*(%d+)")) or 10
    local mod = math.floor((score - 10) / 2)
    local save = tonumber((s:match("^%s*%d+%s*%(?[+-]%d+%)?%s+([+-]%d+)") or s:match("^%s*%d+%s+([+-]%d+)%s*$") or ""):gsub("^%+", ""), 10)
    save = save or saves[c] or mod
    cells[c] = "\\DndTFAbil{" .. (c % 3 == 0 and 3 or c % 3) .. "}{" .. (c <= 3 and "P" or "M") .. "}{" .. L.abil[c] .. "}{"
      .. score .. "}{" .. signed(mod) .. "}{" .. signed(save) .. "}"
  end
  return raw("\\begin{DndTFAbilities}{" .. L.mod .. "}{" .. L.save .. "}\n"
    .. cells[1] .. "&" .. cells[2] .. "&" .. cells[3] .. "\\\\\n"
    .. cells[4] .. "&" .. cells[5] .. "&" .. cells[6] .. "\\\\\n\\end{DndTFAbilities}")
end

local meta = {}

-- wide: im Standardmodus ein tcolorbox-Float (float*), mit "wide: here" an Ort und Stelle (dnd-extras.sty)
local function monster_box(opts, name, inner)
  local out = env(opts.frame and "DndMonsterBg" or "DndMonsterNoBg", (opts.wide and "[dnd wide box]" or "[dnd monster]") .. "{" .. tex(name) .. "}", inner)
  out = wrap(out, { color = opts.color })
  -- außerhalb der Farbgruppe, weil der Modus "wide: here" hier die Spalten schließt
  if opts.wide then out:insert(1, raw("\\DndWideBoxBefore")); out:insert(raw("\\DndWideBoxAfter")) end
  return out
end

local function monster24(opts, name, mtype, fields, scores, rest)
  local L = (stringify(meta.lang or ""):match("^de") and LABELS24.de) or LABELS24.en
  local saves = {}
  if fields.saves then
    for ab, n in stringify(fields.saves):gmatch("(%a+)%.?%s*([+-]%d+)") do
      local i = ABIL_IDX[lower(ab):sub(1, 3)]
      if i then saves[i] = tonumber((n:gsub("^%+", ""))) end
    end
  end
  if fields.cimm then
    fields.imm = fields.imm and (fields.imm .. pandoc.Inlines { pandoc.Str(";"), pandoc.Space() } .. fields.cimm) or fields.cimm
  end
  local function attr(k, v) return "\\DndTFAttr{" .. L[k] .. "}{" .. v .. "}" end
  local inner = pandoc.Blocks {}
  if mtype then inner:insert(raw("\\DndMonsterType{" .. tex(mtype) .. "}")) end
  local first = attr("ac", fields.ac and tex(fields.ac) or "10")
  if fields.init then
    local v = stringify(fields.init)
    local n = v:match("^%s*([+-]?%d+)%s*$")
    v = n and (signed(tonumber((n:gsub("^%+", "")))) .. " (" .. (10 + tonumber((n:gsub("^%+", "")))) .. ")") or tex(fields.init)
    first = first .. "\\DndTFGap" .. attr("init", v)
  end
  inner:insert(raw("\\begin{DndTFBlock}\n" .. first .. "\\par\n" .. attr("hp", fields.hp and tex(fields.hp) or "--")
    .. "\\par\n" .. attr("speed", fields.speed and tex(fields.speed) or "--") .. "\n\\end{DndTFBlock}"))
  if scores then inner:insert(scores24(scores, saves, L)) end
  local det = {}
  for _, k in ipairs { "skills", "vuln", "res", "imm", "gear", "senses", "lang" } do
    if fields[k] then det[#det + 1] = attr(k, tex(fields[k])) end
  end
  if fields.cr then det[#det + 1] = attr("cr", cr24(fields.cr, L)) end
  if #det > 0 then inner:insert(raw("\\begin{DndTFBlock}\n" .. table.concat(det, "\\par\n") .. "\n\\end{DndTFBlock}")) end
  inner:extend(rest)
  if opts.wide then inner:insert(1, raw("\\begin{multicols}{2}")); inner:insert(raw("\\end{multicols}")) end
  return monster_box(opts, name, inner)
end

local function monster(opts, body)
  local name, mtype, basics, details, scores = nil, nil, {}, {}, nil
  local fields, tf = {}, opts["2024"]
  local rest = pandoc.Blocks {}
  local list, list_env -- offene Liste (Zauber oder legendäre Aktionen)
  local legendary = false

  local function close_list()
    if list then rest:extend(env(list_env, "", list)); list, list_env = nil, nil end
  end
  local function add_item(kind, block)
    if list_env ~= kind then close_list(); list, list_env = pandoc.Blocks {}, kind end
    list:insert(block)
  end

  for _, b in ipairs(body) do
    local key, val = dt(b)
    local aname, atext = action(b)
    if b.t == "Header" and not name then
      name = b.content
    elseif not mtype and #rest == 0 and emph_line(b) then
      mtype = emph_line(b)
    elseif b.t == "HorizontalRule" then
      -- Trennlinien setzt rpgtex selbst
    elseif b.t == "Table" and not scores then
      scores = tf and b or ability_scores(b)
    elseif tf and key and KEYS24[lower(stringify(key))] and #rest == 0 and not list then
      fields[KEYS24[lower(stringify(key))]] = val
    elseif key and not tf and (BASICS[lower(stringify(key))] or DETAILS[lower(stringify(key))]) and #rest == 0 and not list then
      local k = lower(stringify(key))
      local v = tex(val)
      if BASICS[k] then
        basics[BASICS[k]] = v
      else
        if DETAILS[k] == "challenge" then v = stringify(val):match("^%s*([%d/]+)") or v end
        details[DETAILS[k]] = v
      end
    elseif key then
      if #rest == 0 and not list and not scores then
        fail("Monster '" .. stringify(name or {}) .. "': unbekannter Wert '" .. stringify(key) .. "'", "**" .. stringify(key) .. "**")
      end
      -- Zauberzeile: "1st level (4 slots) :: *fireball*"
      add_item("DndMonsterSpells", raw("\\item[" .. tex(key) .. ":] " .. tex(val)))
    elseif b.t == "Header" then
      close_list()
      legendary = LEGENDARY[lower(stringify(b))] or false
      rest:insert(raw("\\DndMonsterSection{" .. tex(b.content) .. "}"))
    elseif aname and legendary then
      add_item("DndMonsterLegendaryActions",
        raw("\\DndMonsterLegendaryAction{" .. tex(aname) .. "}{" .. tex(atext) .. "}"))
    elseif aname then
      close_list()
      local p = pandoc.Inlines { pandoc.RawInline("latex", "\\DndMonsterAction{" .. tex(aname) .. "}"), pandoc.Space() }
      p:extend(atext)
      rest:insert(pandoc.Para(p))
    else
      close_list()
      rest:insert(b)
    end
  end
  close_list()
  if not name then fail("Monster ohne Namen (erste Überschrift im Callout fehlt)") end
  if tf then return monster24(opts, name, mtype, fields, scores, rest) end

  local inner = pandoc.Blocks {}
  if opts.wide then inner:insert(raw("\\begin{multicols}{2}")) end
  if mtype then inner:insert(raw("\\DndMonsterType{" .. tex(mtype) .. "}")) end
  inner:insert(raw("\\DndMonsterBasics" .. keyvals({ "armor-class", "hit-points", "speed" }, basics)))
  if scores then inner:insert(scores) end
  inner:insert(raw("\\DndMonsterDetails" .. keyvals(DETAIL_ORDER, details)))
  inner:extend(rest)
  if opts.wide then inner:insert(raw("\\end{multicols}")) end
  return monster_box(opts, name, inner)
end

---------------------------------------------------------------------------
-- Zauber, Gegenstände, Talente

local SPELL_KEYS = {
  ["casting time"] = 1, ["zeitaufwand"] = 1, ["zauberzeit"] = 1,
  ["range"] = 2, ["reichweite"] = 2,
  ["components"] = 3, ["komponenten"] = 3,
  ["duration"] = 4, ["wirkungsdauer"] = 4, ["dauer"] = 4,
}

-- Name (erste Überschrift) und Typzeile abtrennen
local function header_parts(body)
  local name, typ, i = nil, nil, 1
  if body[i] and body[i].t == "Header" then name = body[i].content; i = i + 1 end
  if emph_line(body[i]) then typ = emph_line(body[i]); i = i + 1 end
  while body[i] and body[i].t == "HorizontalRule" do i = i + 1 end
  return name, typ, pandoc.Blocks { table.unpack(body, i) }
end

local function spell_fields(list)
  local f = {}
  for n, item in ipairs(list.content) do
    local p = item[1]
    if not p then return nil end
    local ils = pandoc.Inlines(p.content)
    local label = ils[1] and ils[1].t == "Strong" and stringify(ils[1]):gsub(":%s*$", "")
    local idx = label and SPELL_KEYS[lower(label)] or n
    if label then ils:remove(1) end
    f[idx] = tex(trim_inlines(ils))
  end
  return f
end

local function spell(body)
  local name, typ, rest = header_parts(body)
  if not name then fail("Zauber ohne Namen (erste Überschrift im Callout fehlt)") end
  local f = rest[1] and rest[1].t == "BulletList" and spell_fields(rest[1])
  if not f then
    warn("Zauber '" .. stringify(name) .. "': Liste mit Zeitaufwand, Reichweite, Komponenten, Wirkungsdauer fehlt", "# " .. stringify(name))
    return pandoc.Blocks { raw("\\DndItemHeader{" .. tex(name) .. "}{" .. tex(typ or {}) .. "}") } .. rest
  end
  local args = { tex(name), tex(typ or {}), f[1] or "", f[2] or "", f[3] or "", f[4] or "" }
  local out = pandoc.Blocks { raw("\\DndSpellHeader{" .. table.concat(args, "}{") .. "}") }
  out:extend { table.unpack(rest, 2) }
  return out
end

local function item(body)
  local name, typ, rest = header_parts(body)
  if not name then fail("Gegenstand ohne Namen (erste Überschrift im Callout fehlt)") end
  return pandoc.Blocks { raw("\\DndItemHeader{" .. tex(name) .. "}{" .. tex(typ or {}) .. "}") } .. rest
end

local function feat(body)
  local name, typ, rest = header_parts(body)
  if not name then fail("Talent ohne Namen (erste Überschrift im Callout fehlt)") end
  local opt = typ and ("[" .. tex(typ) .. "]") or ""
  return pandoc.Blocks { raw("\\DndFeatHeader{" .. tex(name) .. "}" .. opt) } .. rest
end

local function spelllist(title, body)
  local out = pandoc.Blocks {}
  if #title > 0 then out:insert(raw("\\subsubsection*{" .. tex(title) .. "}")) end
  -- in einer minipage, weil multicols im zweispaltigen Satz sonst über Seiten zerfällt
  out:insert(raw("\\noindent\\begin{minipage}{\\linewidth}"))
  out:extend(env("multicols", "{2}", body))
  out:insert(raw("\\end{minipage}"))
  return out
end

---------------------------------------------------------------------------
-- Platzhalter für Bilder und Karten: > [!placeholder|map wide 8cm] Titel / > [!placeholder|12x6cm] Titel

local placeholders = 0

local function placeholder(opts, title, body)
  local de = stringify(meta.lang or ""):match("^de")
  local width, height = "\\linewidth", "6cm"
  for o in pairs(opts) do
    if type(o) == "string" then
      local o2 = o:gsub(",", ".")
      local w, h, u = o2:match("^(%d+%.?%d*)x(%d+%.?%d*)(c?m?m)$")
      if w then width, height = w .. u, h .. u
      elseif o2:match("^%d+%.?%d*c?m?m$") then height = o2 end
    end
  end
  local label = opts.map and (de and "Karte" or "Map") or (de and "Bild" or "Art")
  local desc = pandoc.write(pandoc.Pandoc(body), "latex"):gsub("^%s+", ""):gsub("%s+$", "")
  placeholders = placeholders + 1
  io.stderr:write(message("Platzhalter: " .. label .. (#title > 0 and (" „" .. stringify(title) .. "“") or ""),
    #title > 0 and stringify(title) or nil) .. "\n")
  return pandoc.Blocks { raw("\\DndPlaceholder{" .. (de and "comma" or "period") .. "}{" .. label .. "}{" .. width
    .. "}{" .. height .. "}{" .. tex(title) .. "}{" .. desc .. "}") }
end

---------------------------------------------------------------------------
-- Charakterbogen (> [!charakterbogen]): zwei Seiten im Aufbau des PHB-Bogens (dnd-extras.sty).
-- Werte als Liste "Schlüssel: Wert", Texte unter ### Überschriften. Modifikatoren, Rettungswürfe,
-- Fertigkeiten, Initiative, passive Wahrnehmung, Zauber-SG und Angriffsbonus rechnet der Filter aus.
-- shortcut: nur deutsche Schlüssel und Beschriftungen, englische bei Bedarf in SHEET_KEYS/SHEET_SECTIONS ergänzen.

local SHEET_ABIL = { { "ST", "Stärke" }, { "GE", "Geschicklichkeit" }, { "KO", "Konstitution" },
  { "IN", "Intelligenz" }, { "WE", "Weisheit" }, { "CH", "Charisma" } }
local SHEET_ABIL_IDX = { st = 1, ge = 2, ko = 3, ["in"] = 4, we = 5, ch = 6,
  ["stärke"] = 1, geschicklichkeit = 2, konstitution = 3, intelligenz = 4, weisheit = 5, charisma = 6 }
local SHEET_SKILLS = { { "Akrobatik", 2 }, { "Arkane Kunde", 4 }, { "Athletik", 1 }, { "Auftreten", 6 },
  { "Einschüchtern", 6 }, { "Fingerfertigkeit", 2 }, { "Geschichte", 4 }, { "Heilkunde", 5 }, { "Heimlichkeit", 2 },
  { "Mit Tieren umgehen", 5 }, { "Motiv erkennen", 5 }, { "Nachforschungen", 4 }, { "Naturkunde", 4 },
  { "Religion", 4 }, { "Täuschen", 6 }, { "Überlebenskunst", 5 }, { "Überzeugen", 6 }, { "Wahrnehmung", 5 } }
local SHEET_KEYS = {
  klasse = "class", hintergrund = "background", spieler = "player", volk = "race", gesinnung = "alignment",
  erfahrung = "xp", erfahrungspunkte = "xp", ep = "xp", attribute = "abilities", ["rettungswürfe"] = "saves",
  fertigkeiten = "skills", expertise = "expertise", ["rüstungsklasse"] = "ac", rk = "ac", initiative = "init",
  trefferpunkte = "hp", tp = "hp", ["trefferwürfel"] = "hd", bewegungsrate = "speed", inspiration = "insp",
  angriff = "attack", ["münzen"] = "coins", alter = "age", ["größe"] = "height", gewicht = "weight",
  augen = "eyes", haut = "skin", haare = "hair", zauberklasse = "spellclass", zauberattribut = "spellability",
  ["zauberplätze"] = "slots",
}
local SHEET_SECTIONS = {
  ["übungen und sprachen"] = "otherprof", ["andere übungen und sprachen"] = "otherprof", ["ausrüstung"] = "equipment",
  ["persönlichkeitsmerkmale"] = "personality", ideale = "ideals", bindungen = "bonds", makel = "flaws",
  ["merkmale und fähigkeiten"] = "features", aussehen = "appearance", hintergrundgeschichte = "backstory",
  ["verbündete und organisationen"] = "allies", ["weitere merkmale"] = "morefeatures", ["schätze"] = "treasure",
  zauber = "spells",
}

local function sheet(body, opts)
  local blank = opts.leer or opts.blank
  local name, f, attacks, sections, cur = nil, {}, {}, {}, nil
  for _, b in ipairs(body) do
    if b.t == "Header" and not name then
      name = tex(b.content)
    elseif b.t == "Header" then
      cur = SHEET_SECTIONS[lower(stringify(b.content))]
      if not cur then warn("Charakterbogen: unbekannter Abschnitt '" .. stringify(b.content) .. "'", "# " .. stringify(b.content)) end
      if cur then sections[cur] = pandoc.Blocks {} end
    elseif cur then
      sections[cur]:insert(b)
    elseif b.t == "BulletList" then
      for _, it in ipairs(b.content) do
        local ils = pandoc.Inlines(it[1] and it[1].content or {})
        local s = stringify(ils)
        local label = s:match("^([^:]+):")
        local key = label and SHEET_KEYS[lower(label:gsub("^%s+", ""):gsub("%s+$", ""))]
        if not key then
          warn("Charakterbogen: unbekannter Eintrag '" .. s .. "'", label or s)
        else
          -- Wert ohne "Label:" (Label auch fett möglich)
          local val = s:gsub("^[^:]+:%s*", "")
          while ils[1] and not (ils[1].t == "Str" and ils[1].text:match(":$")) and ils[1].t ~= "Strong" do ils:remove(1) end
          ils:remove(1)
          local v = { text = val, tex = tex(trim_inlines(ils)) }
          if key == "attack" then attacks[#attacks + 1] = v else f[key] = v end
        end
      end
    end
  end
  if not name and not blank then fail("Charakterbogen ohne Namen (erste Überschrift im Callout fehlt)") end
  name = name or ""
  local function txt(k) return f[k] and f[k].text or "" end

  local level = 0
  for n in txt("class"):gmatch("%d+") do level = level + tonumber(n) end
  local pb = 2 + math.floor((math.max(level, 1) - 1) / 4)
  local mods, scores = {}, {}
  for i = 1, 6 do scores[i] = 10 end
  for a, n in txt("abilities"):gmatch("(%a+)%s*(%d+)") do
    local i = SHEET_ABIL_IDX[lower(a)]
    if i then scores[i] = tonumber(n) else warn("Charakterbogen: unbekanntes Attribut '" .. a .. "'") end
  end
  for i = 1, 6 do mods[i] = math.floor((scores[i] - 10) / 2) end
  local function list(k)
    local set = {}
    for w in txt(k):gmatch("[^,]+") do set[lower(w:gsub("^%s+", ""):gsub("%s+$", ""))] = true end
    return set
  end
  local saves, skills, expertise = list("saves"), list("skills"), list("expertise")
  local known = {}
  for _, s in ipairs(SHEET_SKILLS) do known[lower(s[1])] = true end
  for k in pairs(skills) do if not known[k] then warn("Charakterbogen: unbekannte Fertigkeit '" .. k .. "'") end end

  local out = { "\\DndSheetOpen", "\\begingroup" }
  local function set(k, v) out[#out + 1] = "\\DndSheetSet{" .. k .. "}{" .. v .. "}" end
  set("name", name)
  for _, k in ipairs { "class", "background", "player", "race", "alignment", "xp", "ac", "hp", "hd", "speed",
    "insp", "age", "height", "weight", "eyes", "skin", "hair", "spellclass" } do
    if f[k] then set(k, f[k].tex) end
  end
  -- "Kämpfer 1" → Klasse und Stufe getrennt setzen
  local cname, clevel = txt("class"):match("^(.-)%s+(%d+)$")
  if cname then set("class", "\\DndSheetLevel{" .. tex(pandoc.Inlines(cname)) .. "}{" .. clevel .. "}") end
  if blank then
    -- Kopiervorlage: nichts ausrechnen, alle Felder bleiben zum Ausfüllen leer
    local abil, sv, sk = {}, {}, {}
    for _, a in ipairs(SHEET_ABIL) do
      abil[#abil + 1] = "\\DndSheetAbility{" .. a[2] .. "}{\\strut}{\\strut}"
      sv[#sv + 1] = "\\DndSheetProf{0}{}{" .. a[2] .. "}"
    end
    for _, s in ipairs(SHEET_SKILLS) do
      sk[#sk + 1] = "\\DndSheetProf{0}{}{" .. s[1] .. " \\DndSheetAbbr{" .. SHEET_ABIL[s[2]][1] .. "}}"
    end
    set("abilities", table.concat(abil))
    set("saves", table.concat(sv))
    set("skills", table.concat(sk))
    if not sections.spells then set("spells", "") end  -- leerer Zauberkasten auf Seite 2
  end
  if not blank then
  set("prof", signed(pb))
  local abil, sv = {}, {}
  for i, a in ipairs(SHEET_ABIL) do
    abil[#abil + 1] = "\\DndSheetAbility{" .. a[2] .. "}{" .. signed(mods[i]) .. "}{" .. scores[i] .. "}"
    local p = (saves[lower(a[2])] or saves[lower(a[1])]) and 1 or 0
    sv[#sv + 1] = "\\DndSheetProf{" .. p .. "}{" .. signed(mods[i] + p * pb) .. "}{" .. a[2] .. "}"
  end
  set("abilities", table.concat(abil))
  set("saves", table.concat(sv))
  local sk, perception = {}, mods[5]
  for _, s in ipairs(SHEET_SKILLS) do
    local k = lower(s[1])
    local p = expertise[k] and 2 or (skills[k] and 1 or 0)
    local bonus = mods[s[2]] + p * pb
    if k == "wahrnehmung" then perception = bonus end
    sk[#sk + 1] = "\\DndSheetProf{" .. p .. "}{" .. signed(bonus) .. "}{" .. s[1] .. " \\DndSheetAbbr{" .. SHEET_ABIL[s[2]][1] .. "}}"
  end
  set("skills", table.concat(sk))
  set("passive", tostring(10 + perception))
  set("init", f.init and f.init.tex or signed(mods[2]))
  local rows = {}
  for _, a in ipairs(attacks) do
    local cells = {}
    for c in (a.text .. "|"):gmatch("%s*(.-)%s*|") do cells[#cells + 1] = tex(pandoc.Inlines(c)) end
    -- jede zweite Zeile farbig hinterlegt
    rows[#rows + 1] = (#rows % 2 == 0 and "\\DndSheetRowA " or "") .. table.concat({ cells[1] or "", cells[2] or "", cells[3] or "" }, " & ") .. "\\\\"
  end
  set("attacks", table.concat(rows))
  for c, n in txt("coins"):gmatch("(%a+)%s*(%d+)") do set("coin" .. lower(c), n) end
  local sa = SHEET_ABIL_IDX[lower(txt("spellability"))]
  if sa then
    set("spellability", SHEET_ABIL[sa][2])
    set("spelldc", tostring(8 + pb + mods[sa]))
    set("spellatk", signed(pb + mods[sa]))
  end
  local slots = {}
  for g, n in txt("slots"):gmatch("(%d+)%.?%s*[%a]*%s*:?%s*(%d+)") do slots[#slots + 1] = "\\DndSheetSlots{" .. g .. "}{" .. n .. "}" end
  if #slots > 0 then set("slots", table.concat(slots, "\\quad ")) end
  end
  local keys = {}
  for k in pairs(sections) do keys[#keys + 1] = k end
  table.sort(keys)  -- feste Reihenfolge, damit die Testausgabe stabil bleibt
  for _, k in ipairs(keys) do
    set(k, (pandoc.write(pandoc.Pandoc(sections[k]), "latex"):gsub("^%s+", ""):gsub("%s+$", "")))
  end
  out[#out + 1] = "\\DndSheet"
  out[#out + 1] = "\\endgroup"
  out[#out + 1] = "\\DndSheetClose"
  return pandoc.Blocks { raw(table.concat(out, "\n")) }
end

---------------------------------------------------------------------------
-- Raster (> [!raster|hex 1,5cm] Titel): eine leere Seite mit Quadrat- oder Hexraster als Kopiervorlage.
-- Die Zeilen im Callout stehen klein oben rechts (z. B. der Maßstab).

local function grid(opts, title, body)
  local size, count
  for o in pairs(opts) do
    if type(o) == "string" then
      local o2 = o:gsub(",", "."):gsub("×", "x")
      if o2:match("^[1-9]%d*x[1-9]%d*$") then count = o2 end
      if o2:match("^%d+%.?%d*[cm]m$") or o2:match("^%d+%.?%d*in$") then size = o2 end
    end
  end
  local caption = pandoc.write(pandoc.Pandoc(body), "latex"):gsub("^%s+", ""):gsub("%s+$", "")
  size = size or (count and "\\maxdimen" or "1in") -- nur Anzahl: Felder so groß, wie auf die Seite passt
  return pandoc.Blocks { raw("\\DndGrid" .. (count and "[" .. count .. "]" or "") .. "{" .. (opts.hex and "hex" or "square") .. "}{" .. size .. "}{"
    .. tex(title) .. "}{" .. caption .. "}") }
end

---------------------------------------------------------------------------
-- Rechtliches (> [!rechtliches|5.2.1]): Namensnennung für das SRD und Hinweis zur Fan-Richtlinie.
-- Den Wortlaut je SRD-Version gibt Wizards auf Seite 1 des deutschen SRD vor, nicht umformulieren.
-- shortcut: nur deutscher Text, englischen ergänzen, sobald ein Buch mit lang: en ihn braucht.

local SRD_NOTICE = {
  ["5.1"] = "Dieses Werk enthält Material aus dem Systemreferenzdokument 5.1 („SRD 5.1”) von Wizards of the Coast LLC, "
    .. "das unter \\url{https://dnd.wizards.com/de/resources/systems-reference-document} verfügbar ist. "
    .. "Das SRD 5.1 ist lizenziert gemäß der Lizenz Creative Commons Namensnennung 4.0 International, "
    .. "die unter \\url{https://creativecommons.org/licenses/by/4.0/legalcode.de} verfügbar ist.",
  ["5.2.1"] = "Dieses Werk enthält Material aus dem Systemreferenzdokument 5.2.1 („SRD 5.2.1“) von Wizards of the Coast LLC, "
    .. "verfügbar unter \\url{https://www.dndbeyond.com/srd}. "
    .. "Das SRD 5.2.1 ist lizenziert gemäß Creative Commons Namensnennung 4.0 International Public License "
    .. "(verfügbar unter \\url{https://creativecommons.org/licenses/by/4.0/legalcode.de}).",
}

local srd_named = {} -- im Buch genannte SRD-Versionen, für die Prüfung vor der Veröffentlichung

local function legal(opts, title, body)
  local versions = {}
  for o in pairs(opts) do
    if o:match("^%d") then
      if not SRD_NOTICE[o] then fail("Rechtliches: unbekannte SRD-Version '" .. o .. "' (möglich: 5.1, 5.2.1)") end
      versions[#versions + 1] = o
    end
  end
  table.sort(versions)
  if #versions == 0 then versions[1] = "5.1" end
  local fan = not opts["nur-srd"]
  if fan and not meta.title then warn("Rechtliches: title fehlt im Frontmatter der Buch-Notiz") end
  local out = pandoc.Blocks { raw("\\footnotesize\\urlstyle{same}") }
  for _, v in ipairs(versions) do srd_named[v] = true; out:insert(raw(SRD_NOTICE[v] .. "\\par")) end
  if fan then out:insert(raw((meta.title and tex(pandoc.Inlines(meta.title)) or "Dieses Werk")
    .. " ist ein inoffizieller Fan-Inhalt im Rahmen der Richtlinie für Fan-Inhalte. "
    .. "Nicht von Wizards gefördert/gesponsert. Bestandteile des enthaltenen Materials sind Eigentum von "
    .. "Wizards of the Coast. ©Wizards of the Coast LLC.\\par")) end
  out:extend(body)
  return box("rechtliches", opts, #title > 0 and title or pandoc.Inlines("Rechtliches"), out)
end

---------------------------------------------------------------------------

-- Blöcke der Toolchain, für den Vorschlag bei Tippfehlern
local KNOWN = { "monster", "spell", "item", "feat", "spelllist", "placeholder", "charakterbogen", "character",
  "raster", "grid", "rechtliches", "legal", "anhang", "table",
  "descriptive", "readaloud", "read-aloud", "sidebar", "quote", "regel", "rule", "sl" }
-- Callouts, die Obsidian selbst kennt: nie ein Tippfehler
local OBSIDIAN = {}
for w in ([[note abstract summary tldr info todo tip hint important success check done question help faq
  warning caution attention failure fail missing danger error bug example quote cite]]):gmatch("%S+") do OBSIDIAN[w] = true end

-- Zahl der Tippfehler zwischen zwei Wörtern (Levenshtein)
local function distance(a, b)
  local row = {}
  for j = 0, #b do row[j] = j end
  for i = 1, #a do
    local diag = row[0]
    row[0] = i
    for j = 1, #b do
      local cost = a:byte(i) == b:byte(j) and 0 or 1
      diag, row[j] = row[j], math.min(row[j] + 1, row[j - 1] + 1, diag + cost)
    end
  end
  return row[#b]
end

local function check_kind(kind)
  if OBSIDIAN[kind] then return end
  local best, dist = nil, #kind > 5 and 3 or 2 -- höchstens 2 Tippfehler, bei kurzen Wörtern 1
  for _, k in ipairs(KNOWN) do
    local d = distance(kind, k)
    if d == 0 then return end
    if d < dist then best, dist = k, d end
  end
  if best then warn("Unbekannter Block [!" .. kind .. "], meintest du [!" .. best .. "]?", "[!" .. kind) end
end

local function callout(bq)
  local kind, opts, title, body = callout_head(bq)
  if not kind or kind == "table" then return nil end
  if kind == "monster" then return monster(opts, body) end
  if kind == "spell" then return wrap(spell(body), opts) end
  if kind == "item" then return wrap(item(body), opts) end
  if kind == "feat" then return wrap(feat(body), opts) end
  if kind == "spelllist" then return wrap(spelllist(title, body), opts) end
  if kind == "placeholder" then return wrap(placeholder(opts, title, body), opts) end
  if kind == "charakterbogen" or kind == "character" then return sheet(body, opts) end
  if kind == "raster" or kind == "grid" then return grid(opts, title, body) end
  if kind == "rechtliches" or kind == "legal" then return legal(opts, title, body) end
  check_kind(kind)
  return box(kind, opts, title, body)
end

local used_index = false

local inline_pass = {
  Code = function(c)
    local d = c.text:match("^dice:%s*(.+)$")
    if d then return pandoc.RawInline("latex", "\\DndDice{" .. d .. "}") end
  end,
  Span = function(s)
    if s.classes:includes("var") then
      local name = stringify(s)
      local v = meta[name]
      if v == nil then
        warn("Variable nicht im Frontmatter der Buch-Notiz: $[" .. name .. "]", "$[" .. name .. "]")
        return pandoc.Str("$[" .. name .. "]")
      end
      return utils.type(v) == "Inlines" and v or pandoc.Inlines(stringify(v))
    elseif s.classes:includes("idx") then
      used_index = true
      local term = stringify(s):gsub("[@!|\"]", '"%0')
      local out = pandoc.Inlines(s.content)
      out:insert(pandoc.RawInline("latex", "\\index{" .. term .. "}"))
      return out
    end
  end,
}

-- Prüfung vor der Veröffentlichung (dnd-build --release)
local function check_release()
  for _, key in ipairs { "title", "author" } do
    if not meta[key] or stringify(meta[key]) == "" then warn("Veröffentlichung: " .. key .. " fehlt im Frontmatter der Buch-Notiz") end
  end
  if srd_named["5.2.1"] or stringify(meta.copyright or ""):find("SRD 5.2.1", 1, true) then return end
  local imported
  for _, file in ipairs(sources) do
    if pandoc.path.filename(file) == "SRD-Lizenz.md" then return end
    local fh = not imported and io.open(file, "r")
    if fh then
      -- diese Zeile schreibt scripts/srd-import.py in jede Notiz
      if fh:read("a"):find("Quelle: SRD 5.2.1", 1, true) then imported = file end
      fh:close()
    end
  end
  if imported then
    warn("Veröffentlichung: Texte aus dem SRD 5.2.1 ohne Namensnennung (z. B. " .. pandoc.path.filename(imported)
      .. "), es fehlt > [!rechtliches|5.2.1] oder ![[SRD-Lizenz]]")
  end
end

function Pandoc(doc)
  meta = doc.meta
  for _, f in ipairs(meta["dnd-sources"] or {}) do sources[#sources + 1] = stringify(f) end
  meta["dnd-sources"] = nil
  doc = doc:walk(inline_pass)
  -- Innerste Callouts zuerst (walk arbeitet von innen nach außen)
  doc = doc:walk { BlockQuote = callout }
  if os.getenv("DND_RELEASE") == "1" then check_release() end
  if used_index then doc.meta["index"] = true end
  if meta.wide and stringify(meta.wide) == "here" then doc.meta["wide-here"] = true end
  -- Liste offener Bilder am Buchende, nur wenn es Platzhalter gibt
  if meta["placeholder-list"] and placeholders > 0 then
    doc.meta["placeholder-list"] = stringify(meta.lang or ""):match("^de") and "Offene Bilder" or "Missing Art"
  else
    doc.meta["placeholder-list"] = nil
  end
  return doc
end
