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
      -- Lines added around each solution for local editing only: they are
      -- never sent on :Leet run / :Leet submit.
      injector = {
        ["cpp"] = {
          -- The plugin's default here is <bits/stdc++.h>, which is GCC-only:
          -- Apple clang doesn't ship it, so clangd failed on it and flagged
          -- every vector/string as unknown. Use the standard headers instead
          -- (returning a new list replaces the default rather than adding to it).
          imports = function()
            return {
              "#include <algorithm>",
              "#include <array>",
              "#include <bitset>",
              "#include <climits>",
              "#include <cmath>",
              "#include <deque>",
              "#include <functional>",
              "#include <iostream>",
              "#include <map>",
              "#include <numeric>",
              "#include <queue>",
              "#include <set>",
              "#include <sstream>",
              "#include <stack>",
              "#include <string>",
              "#include <unordered_map>",
              "#include <unordered_set>",
              "#include <utility>",
              "#include <vector>",
              "using namespace std;",
            }
          end,
          after = "int main() {}",
        },
      },
    },
  },
}
