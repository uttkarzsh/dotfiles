-- Status line laid out like lualine: only the mode and position blocks are
-- filled, everything between them is grey on transparent.
local MODES = { normal = "NORMAL", select = "VISUAL", unset = "UNSET" }

function Status:mode()
  local mode, style = tostring(self._tab.mode), self:style()
  return ui.Line {
    ui.Span(" " .. (MODES[mode] or mode:upper()) .. " "):style(style.main),
    ui.Span(th.status.sep_left.close):fg(style.main:bg()):bg("reset"),
  }
end

function Status:length()
  local h = self._current.hovered
  return ui.Span(" " .. ya.readable_size(h and h.cha.len or 0) .. " "):style(self:style().alt)
end

function Status:percent()
  local cursor, length = self._current.cursor, #self._current.files
  local text = "Top"
  if cursor > 0 and length > 0 then
    text = cursor + 1 >= length and "Bot" or string.format("%2d%%", math.floor((cursor + 1) * 100 / length))
  end
  return ui.Span("  " .. text .. " "):style(self:style().alt)
end
