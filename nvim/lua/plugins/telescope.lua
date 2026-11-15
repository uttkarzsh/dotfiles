-- Show dotfiles and gitignored files (model weights, data, build output, ...)
-- in file search and grep, but always skip the heavy junk dirs below.
local exclude = { ".git", ".venv", "venv", "node_modules", "__pycache__", ".cache", ".DS_Store", "target" }

local globs = {}
for _, dir in ipairs(exclude) do
  vim.list_extend(globs, { "-g", "!" .. dir })
end

local function rg_args(base)
  return vim.list_extend(base, vim.deepcopy(globs))
end

return {
  {
    "nvim-telescope/telescope.nvim",
    keys = {
      -- LazyVim binds this to git_files; <leader>ff still finds files.
      { "<leader>fg", LazyVim.pick("live_grep"), desc = "Grep (Root Dir)" },
    },
    opts = {
      pickers = {
        find_files = {
          find_command = rg_args({ "rg", "--files", "--color", "never", "--hidden", "--no-ignore" }),
        },
        live_grep = { additional_args = rg_args({ "--hidden", "--no-ignore" }) },
        grep_string = { additional_args = rg_args({ "--hidden", "--no-ignore" }) },
      },
    },
  },
}
