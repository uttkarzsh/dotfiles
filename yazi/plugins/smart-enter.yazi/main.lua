--- @sync entry
-- `l` like neo-tree: go into a directory, open a file.
return {
  entry = function()
    local h = cx.active.current.hovered
    if h then
      ya.emit(h.cha.is_dir and "enter" or "open", { hovered = true })
    end
  end,
}
