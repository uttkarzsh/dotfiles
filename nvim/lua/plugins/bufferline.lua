-- Transparent buffer tabs to match vesper's `transparent = true`: bufferline
-- derives its own solid backgrounds, so clear bg on every group it defines.
return {
  {
    "akinsho/bufferline.nvim",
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
