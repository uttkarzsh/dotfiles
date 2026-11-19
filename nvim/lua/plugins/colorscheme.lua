return {
  {
    "datsfilipe/vesper.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      transparent = true,
      italics = {
        comments = true,
        keywords = true,
        functions = true,
        strings = true,
        variables = true,
      },
      overrides = {
        -- Inline `code` in markdown: vesper's peach on a transparent bg.
        -- Defaults were grey text (Special #65737e) on a grey ColorColumn bg.
        -- (Fenced ``` blocks are made transparent in plugins/markdown.lua.)
        RenderMarkdownCodeInline = { fg = "#FFC799", bg = "NONE" },
        ["@markup.raw.markdown_inline"] = { fg = "#FFC799" },
        -- Tab bar: vesper keeps a solid grey bg here even when transparent, and
        -- nvim paints it behind bufferline's (transparent) tabs. Same fg colours.
        TabLine = { fg = "#65737E", bg = "NONE" },
        TabLineFill = { link = "TabLine" },
        TabLineSel = { fg = "#FEFEFE", bg = "NONE" },
        -- Line under the tab bar (winbar filled with ─, plugins/bufferline.lua):
        -- same grey as popup borders.
        WinBar = { fg = "#505050", bg = "NONE" },
        WinBarNC = { fg = "#505050", bg = "NONE" },
        -- Popups (completion, hover, which-key, :Lazy, ...): transparent like
        -- the editor, with a grey rounded border (vim.o.winborder in
        -- config/options.lua) so they still stand out. Pmenu links NormalFloat.
        NormalFloat = { bg = "NONE" },
        FloatBorder = { fg = "#505050", bg = "NONE" },
        BlinkCmpMenuBorder = { link = "FloatBorder" },
        BlinkCmpDocBorder = { link = "FloatBorder" },
        BlinkCmpSignatureHelpBorder = { link = "FloatBorder" },
        -- Current line: faint instead of vesper's #343434 bar. Also marks the
        -- selected entry in neo-tree and :Lazy, so not removed entirely.
        CursorLine = { bg = "#1C1C1C" },
      },
    },
  },

  -- LazyVim ships these; vesper is the only one used.
  { "folke/tokyonight.nvim", enabled = false },
  { "catppuccin/nvim", name = "catppuccin", enabled = false },

  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "vesper",
    },
  },
}
