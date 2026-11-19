-- Named sessions, replacing LazyVim's automatic per-directory ones
-- (persistence.nvim is disabled in plugins/sessions.lua):
--   <leader>qs  save the current session under a name (prompts)
--   <leader>qS  pick a named session: <CR> loads it, <C-d> deletes it
--   <leader>ql  load the most recently used named session
--   <leader>qd  stop auto-saving the current named session
--   :SessionSave <name> / :SessionLoad <name>  same thing, Tab completes names
-- The active named session is re-saved when you quit or switch to another one,
-- so saving once is enough. `s` on the dashboard opens the picker.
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

local function load_last()
  local last = names()[1] -- newest first; auto-save on quit keeps this current
  if not last then
    vim.notify("No named sessions yet: <leader>qs saves one")
  elseif last == current then
    vim.notify("Already in session '" .. last .. "'")
  else
    load(last)
  end
end

local function detach()
  if not current then
    vim.notify("No named session is active")
    return
  end
  vim.notify("Session '" .. current .. "' won't be saved again unless you save it")
  current = nil
end

vim.keymap.set("n", "<leader>qs", prompt_save, { desc = "Save Session" })
vim.keymap.set("n", "<leader>qS", pick, { desc = "Select Session" })
vim.keymap.set("n", "<leader>ql", load_last, { desc = "Restore Last Session" })
vim.keymap.set("n", "<leader>qd", detach, { desc = "Don't Save Current Session" })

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

return { pick = pick, save = prompt_save, last = load_last }
