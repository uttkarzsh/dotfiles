-- Command line (`:`) in a square-cornered box titled "karzsh" at the top left
-- (other modes untitled). Colours stay noice's own (NoiceCmdlinePopup*).
-- While typing a `:` command, the code behind it is dimmed by a dark
-- see-through layer (a full-screen float with winblend) under the popup.
-- Its colour #010101 is made see-through by `transparent_background_colors`
-- in kitty/kitty.conf (keep them matching), drawn at the same opacity as the
-- normal background, so only the text dims and the wallpaper looks unchanged.
-- Outside kitty the background goes solid black instead.
local dim = { blend = 65 } -- how much text brightness is kept: 0 = black, 100 = no dimming

-- nvim blends the layer's colour with what's underneath (a transparent
-- background counts as black), so pick the layer colour that comes out as
-- exactly #010101 after blending: v * (100 - blend) / 100 == 1.
local function dim_bg()
  local v = math.ceil(100 / (100 - dim.blend))
  return string.format("#%02x%02x%02x", v, v, v)
end

local function dim_open()
  if dim.win or vim.fn.getcmdtype() ~= ":" then
    return
  end
  vim.api.nvim_set_hl(0, "CmdlineBackdrop", { bg = dim_bg() })
  dim.buf = dim.buf and vim.api.nvim_buf_is_valid(dim.buf) and dim.buf or vim.api.nvim_create_buf(false, true)
  dim.win = vim.api.nvim_open_win(dim.buf, false, {
    relative = "editor",
    row = 0,
    col = 0,
    width = vim.o.columns,
    height = vim.o.lines,
    style = "minimal",
    border = "none",
    focusable = false,
    zindex = 150, -- above normal floats, below noice's popup (200) and blink's menu
    noautocmd = true,
  })
  vim.wo[dim.win].winblend = dim.blend
  vim.wo[dim.win].winhighlight = "Normal:CmdlineBackdrop"
end

local function dim_close()
  if dim.win and vim.api.nvim_win_is_valid(dim.win) then
    vim.api.nvim_win_close(dim.win, true)
  end
  dim.win = nil
end

return {
  {
    "folke/noice.nvim",
    init = function()
      local group = vim.api.nvim_create_augroup("cmdline_dim", { clear = true })
      vim.api.nvim_create_autocmd("CmdlineEnter", { group = group, callback = dim_open })
      vim.api.nvim_create_autocmd("CmdlineLeave", { group = group, callback = dim_close })
    end,
    opts = function(_, opts)
      -- empty title hides the label in every mode (:, /, ?, :lua, :help, ...)
      local formats = { "cmdline", "search_down", "search_up", "filter", "lua", "help", "calculator", "input" }
      opts.cmdline = opts.cmdline or {}
      opts.cmdline.format = opts.cmdline.format or {}
      for _, name in ipairs(formats) do
        opts.cmdline.format[name] = vim.tbl_extend("force", opts.cmdline.format[name] or {}, { title = "" })
      end
      opts.cmdline.format.cmdline.title = " karzsh "

      opts.views = vim.tbl_deep_extend("force", opts.views or {}, {
        cmdline_popup = {
          border = { style = "single", padding = { 0, 1 }, text = { top_align = "left" } },
        },
      })
    end,
  },
  -- `:` completions come from blink.cmp, whose menu opens on the row right
  -- under the prompt, i.e. on top of the box's bottom edge. Drop it one row
  -- lower while noice's popup is showing (vim.g.ui_cmdline_pos is set by noice).
  {
    "saghen/blink.cmp",
    optional = true,
    opts = {
      completion = {
        menu = {
          cmdline_position = function()
            if vim.g.ui_cmdline_pos ~= nil then
              local pos = vim.g.ui_cmdline_pos -- (1, 0)-indexed
              return { pos[1], pos[2] } -- blink's default is pos[1] - 1
            end
            local height = (vim.o.cmdheight == 0) and 1 or vim.o.cmdheight
            return { vim.o.lines - height, 0 }
          end,
        },
      },
    },
  },
}
