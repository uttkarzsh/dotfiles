-- yazi in a floating window (its look and keys come from ../yazi in this repo).
-- neo-tree stays on <leader>e. The README's suggested keys are avoided because
-- LazyVim uses them: <leader>- splits the window and <C-Up> resizes it.
return {
  {
    "mikavilpas/yazi.nvim",
    version = "*", -- latest stable release
    cmd = "Yazi",
    dependencies = { "nvim-lua/plenary.nvim" },
    keys = {
      { "<leader>y", "<cmd>Yazi<cr>", mode = { "n", "v" }, desc = "Yazi (Current File)" },
      { "<leader>Y", "<cmd>Yazi cwd<cr>", desc = "Yazi (cwd)" },
    },
    opts = {
      keymaps = {
        -- default is <C-o>, which is "back" in yazi/keymap.toml
        open_and_pick_window = false,
      },
    },
  },
}
