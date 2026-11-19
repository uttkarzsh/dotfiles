-- Flash jump on `zk` instead of LazyVim's `s` (which goes back to Vim's
-- built-in "substitute character"). Replaces Vim's own `zk` (move to the end
-- of the previous fold). `S`, `r`, `R` and <c-s> keep LazyVim's defaults.
return {
  {
    "folke/flash.nvim",
    keys = {
      { "s", mode = { "n", "x", "o" }, false },
      {
        "zk",
        mode = { "n", "x", "o" },
        function()
          require("flash").jump()
        end,
        desc = "Flash",
      },
    },
  },
}
