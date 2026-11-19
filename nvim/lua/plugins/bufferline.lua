-- Transparent buffer tabs to match vesper's `transparent = true`: bufferline
-- derives its own solid backgrounds, so clear bg on every group it defines.
--
-- Plus a thin grey line under the tab bar, shown only while the tab bar is
-- (LazyVim hides it with a single buffer) and only on the windows right
-- under it. It's those windows' winbar (top row) filled with ─.
local function update_line()
  local tabline_shown = vim.o.showtabline == 2 or (vim.o.showtabline == 1 and #vim.api.nvim_list_tabpages() > 1)
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.api.nvim_win_get_config(win).relative == "" then
      local at_top = vim.fn.win_screenpos(win)[1] == 2 -- row 1 is the tab bar
      local want = (tabline_shown and at_top) and "%=" or ""
      if vim.wo[win].winbar ~= want then
        pcall(function()
          vim.wo[win].winbar = want
        end)
      end
    end
  end
end

return {
  {
    "akinsho/bufferline.nvim",
    init = function()
      vim.opt.fillchars:append({ wbr = "─" })
      vim.api.nvim_create_autocmd(
        { "VimEnter", "BufAdd", "BufDelete", "BufWinEnter", "WinNew", "WinClosed", "WinResized", "TabEnter" },
        { group = vim.api.nvim_create_augroup("tabline_line", { clear = true }), callback = vim.schedule_wrap(update_line) }
      )
      -- bufferline shows/hides itself by flipping 'showtabline'
      vim.api.nvim_create_autocmd("OptionSet", {
        group = "tabline_line",
        pattern = "showtabline",
        callback = vim.schedule_wrap(update_line),
      })
    end,
    opts = {
      highlights = function(defaults)
        local hls = {}
        for name, hl in pairs(defaults.highlights) do
          hls[name] = vim.tbl_extend("force", hl, { bg = "NONE" })
        end
        return hls
      end,
    },
  },
}
