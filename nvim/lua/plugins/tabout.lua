-- In insert mode, <Tab> jumps past the closing ) ] } " ' ` next to the cursor
-- (<S-Tab> jumps back before the opening one). Anywhere else <Tab> indents as
-- usual, and inside a snippet it still jumps to the next snippet field.
return {
  {
    "abecodes/tabout.nvim",
    event = "InsertEnter",
    opts = {},
  },
  -- blink.cmp's buffer-local <Tab> wins over tabout's own mapping and its
  -- "fallback" sends a plain <Tab>, so chain tabout in explicitly: snippet /
  -- AI actions first (LazyVim's default <Tab>), then tabout.
  {
    "saghen/blink.cmp",
    optional = true,
    opts = function(_, opts)
      -- blink runs keys returned as a string right away (expr mapping), so
      -- they can't end up behind anything typed after <Tab>.
      local function tabout(fn)
        return function()
          return vim.keycode("<Cmd>lua require('tabout')." .. fn .. "()<CR>")
        end
      end
      opts.keymap = opts.keymap or {}
      opts.keymap["<Tab>"] = { LazyVim.cmp.map({ "snippet_forward", "ai_nes", "ai_accept" }), tabout("tabout") }
      opts.keymap["<S-Tab>"] = { "snippet_backward", tabout("taboutBack") }
    end,
  },
}
