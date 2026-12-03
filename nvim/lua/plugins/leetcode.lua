-- Solve LeetCode problems inside nvim. `:Leet` opens its menu (first run asks
-- for your leetcode.com session cookie).
return {
  {
    "kawre/leetcode.nvim",
    cmd = "Leet",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "MunifTanjim/nui.nvim",
    },
    opts = {
      lang = "cpp",
    },
  },
}
