-- Named sessions, on top of LazyVim's automatic per-directory ones (<leader>qs/qS):
--   <leader>qn  save the current session under a name (prompts)
--   <leader>qo  pick a named session: <CR> loads it, <C-d> deletes it
--   :SessionSave <name> / :SessionLoad <name>  same thing, Tab completes names
-- The active named session is re-saved when you quit or switch to another one,
-- so saving once is enough.
-- Kept in their own folder: the <leader>qS picker reads every file in the main
-- sessions folder as an encoded directory path, so it can't open named ones.
local dir = vim.fn.stdpath("state") .. "/sessions/named/"
local current ---@type string? name of the named session in use, if any

local function path(name)
  return dir .. name .. ".vim"
end

-- newest first
local function names()
  local files = vim.fn.glob(dir .. "*.vim", true, true)
  table.sort(files, function(a, b)
    return vim.fn.getftime(a) > vim.fn.getftime(b)
  end)
  return vim.tbl_map(function(f)
    return vim.fn.fnamemodify(f, ":t:r")
  end, files)
end

local function valid(name)
  if not name or vim.trim(name) == "" then
    return false
  end
  if name:find("[/\\]") then
    vim.notify("Session names can't contain slashes", vim.log.levels.ERROR)
    return false
  end
  return true
end

local function save(name, quiet)
  if not valid(name) then
    return
  end
  vim.fn.mkdir(dir, "p")
  -- neo-tree would be restored as an empty window, so leave it out
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "neo-tree" and #vim.api.nvim_list_wins() > 1 then
      vim.api.nvim_win_close(win, false)
    end
  end
  vim.cmd("mksession! " .. vim.fn.fnameescape(path(name)))
  current = name
  if not quiet then
    vim.notify("Saved session '" .. name .. "'")
  end
end

local function load(name)
  if not valid(name) then
    return
  end
  local file = path(name)
  if vim.fn.filereadable(file) == 0 then
    vim.notify("No session named '" .. name .. "'", vim.log.levels.ERROR)
    return
  end
  -- loading replaces all buffers, so never throw away unsaved work
  for _, b in ipairs(vim.api.nvim_list_bufs()) do
    if vim.bo[b].modified then
      vim.notify("Unsaved changes in " .. vim.fn.bufname(b) .. ": save or discard them first", vim.log.levels.WARN)
      return
    end
  end
  if current and current ~= name then
    save(current, true) -- keep the session we're leaving up to date
  end
  vim.cmd("silent! %bwipeout!")
  vim.cmd("silent! source " .. vim.fn.fnameescape(file))
end

local function delete(name)
  vim.fn.delete(path(name))
  if current == name then
    current = nil
  end
  vim.notify("Deleted session '" .. name .. "'")
end

local function prompt_save()
  local default = current or vim.fn.fnamemodify(vim.fn.getcwd(), ":t")
  vim.ui.input({ prompt = "Save session as: ", default = default }, save)
end

local function pick()
  if #names() == 0 then
    vim.notify("No named sessions yet: <leader>qn saves one")
    return
  end
  local actions = require("telescope.actions")
  local state = require("telescope.actions.state")
  local finders = require("telescope.finders")
  local function finder()
    return finders.new_table({ results = names() })
  end
  require("telescope.pickers")
    .new({}, {
      prompt_title = "Named Sessions  (<CR> load · <C-d> delete)",
      finder = finder(),
      sorter = require("telescope.config").values.generic_sorter({}),
      attach_mappings = function(bufnr, map)
        actions.select_default:replace(function()
          local entry = state.get_selected_entry()
          actions.close(bufnr)
          if entry then
            load(entry[1])
          end
        end)
        map({ "i", "n" }, "<C-d>", function()
          local entry = state.get_selected_entry()
          if entry then
            delete(entry[1])
            state.get_current_picker(bufnr):refresh(finder(), { reset_prompt = false })
          end
        end)
        return true
      end,
    })
    :find()
end

-- Track which named session is active, however it was loaded (our commands,
-- `nvim -S`, or LazyVim's <leader>qs, which clears it).
vim.api.nvim_create_autocmd("SessionLoadPost", {
  callback = function()
    local file = vim.v.this_session
    current = vim.startswith(file, dir) and vim.fn.fnamemodify(file, ":t:r") or nil
  end,
})
vim.api.nvim_create_autocmd("VimLeavePre", {
  callback = function()
    if current then
      save(current, true)
    end
  end,
})

vim.keymap.set("n", "<leader>qn", prompt_save, { desc = "Save Named Session" })
vim.keymap.set("n", "<leader>qo", pick, { desc = "Open Named Session" })

local function complete(lead)
  return vim.tbl_filter(function(n)
    return vim.startswith(n, lead)
  end, names())
end
vim.api.nvim_create_user_command("SessionSave", function(o)
  save(o.args)
end, { nargs = 1, complete = complete, desc = "Save the current session under a name" })
vim.api.nvim_create_user_command("SessionLoad", function(o)
  load(o.args)
end, { nargs = 1, complete = complete, desc = "Load a named session" })
