return {
  {
    "folke/snacks.nvim",
    opts = function(_, opts)
      opts.dashboard = opts.dashboard or {}
      opts.dashboard.preset = opts.dashboard.preset or {}
      opts.dashboard.preset.header = [[
       _   _   _                      _                    _           
 _   _| |_| |_| | ____ _ _ __ _______| |__      _ ____   _(_)_ __ ___  
| | | | __| __| |/ / _` | '__|_  / __| '_ \    | '_ \ \ / / | '_ ` _ \ 
| |_| | |_| |_|   < (_| | |   / /\__ \ | | |  _| | | \ V /| | | | | | |
 \__,_|\__|\__|_|\_\__,_|_|  /___|___/_| |_| (_)_| |_|\_/ |_|_| |_| |_|
      ]]
      -- "s" restored LazyVim's automatic session; open the named-session picker
      opts.dashboard.preset.keys = opts.dashboard.preset.keys or {}
      local keys = opts.dashboard.preset.keys
      for i, key in ipairs(keys) do
        if key.key == "s" then
          key.desc = "Sessions"
          key.section = nil
          key.action = function()
            require("config.sessions").pick()
          end
          -- LeetCode right under Sessions. :Leet needs no file buffers open,
          -- which is true on the dashboard (plugins/leetcode.lua).
          table.insert(keys, i + 1, { icon = "\u{f121} ", key = "L", desc = "LeetCode", action = ":Leet" })
          break
        end
      end
    end,
  },
}
