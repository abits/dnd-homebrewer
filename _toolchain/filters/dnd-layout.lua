-- Layout-Anpassungen für rpgtex. Wächst in Phase 2 (Umbrüche, Areas, DndTable, Drop Caps …).

-- shortcut: Tabellentitel (Table: …) als fette Zeile über der Tabelle, bis Phase 2 DndTable[header=…] setzt
function Table(t)
  local cap = pandoc.utils.stringify(t.caption.long)
  if cap == "" then return nil end
  t.caption = pandoc.Caption()
  return { pandoc.Para { pandoc.Strong { pandoc.Str(cap) } }, t }
end
