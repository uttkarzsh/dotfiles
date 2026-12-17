-- Readable view of .jsonl files (one JSON record per line), e.g. agent traces:
--   <leader>cj  in a .jsonl buffer, open the view (q goes back to the file)
--   :JsonlView  same thing
-- Short fields share the heading line, and strings with line breaks are shown as
-- real lines. It is a read-only scratch buffer, so the file itself never changes.
local ns = vim.api.nvim_create_namespace("jsonl_view")
local SHORT = 40 -- longest value that still goes on the heading line

local function to_text(value)
  if type(value) == "table" then
    return vim.json.encode(value)
  end
  return tostring(value)
end

-- Appends one record to `lines`, and { line, start_col, end_col, group } entries to `marks`.
local function render(n, raw, lines, marks)
  local ok, record = pcall(vim.json.decode, raw)
  if not ok or type(record) ~= "table" then
    table.insert(lines, n .. "  " .. raw)
    table.insert(marks, { #lines - 1, 0, #lines[#lines], "DiagnosticError" })
    table.insert(lines, "")
    return
  end

  local keys = vim.tbl_keys(record)
  table.sort(keys, function(a, b)
    return tostring(a) < tostring(b)
  end)

  local heading, long = { tostring(n) }, {}
  for _, key in ipairs(keys) do
    local value = record[key]
    local empty = value == vim.NIL or value == "" or (type(value) == "table" and next(value) == nil)
    if not empty then
      local text = to_text(value)
      if #text <= SHORT and not text:find("\n") then
        table.insert(heading, key .. "=" .. text)
      else
        table.insert(long, { key = tostring(key), text = text })
      end
    end
  end

  table.insert(lines, table.concat(heading, "  "))
  table.insert(marks, { #lines - 1, 0, #lines[#lines], "Title" })
  for _, field in ipairs(long) do
    table.insert(lines, field.key .. ":")
    table.insert(marks, { #lines - 1, 0, #field.key + 1, "Identifier" })
    for _, line in ipairs(vim.split(field.text, "\n", { plain = true })) do
      table.insert(lines, line == "" and "" or "  " .. line)
    end
  end
  table.insert(lines, "")
end

local function view()
  local source, win = vim.api.nvim_get_current_buf(), vim.api.nvim_get_current_win()
  local lines, marks = {}, {}
  for n, raw in ipairs(vim.api.nvim_buf_get_lines(source, 0, -1, false)) do
    if vim.trim(raw) ~= "" then
      render(n, raw, lines, marks)
    end
  end

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  for _, m in ipairs(marks) do
    vim.api.nvim_buf_set_extmark(buf, ns, m[1], m[2], { end_col = m[3], hl_group = m[4] })
  end
  vim.bo[buf].modifiable = false
  vim.bo[buf].bufhidden = "wipe"
  vim.keymap.set("n", "q", function()
    if vim.api.nvim_buf_is_valid(source) then
      vim.api.nvim_win_set_buf(0, source)
    end
  end, { buffer = buf, desc = "Back to the .jsonl file" })
  vim.api.nvim_win_set_buf(win, buf)
  vim.api.nvim_set_option_value("wrap", true, { scope = "local", win = win })
end

vim.api.nvim_create_user_command("JsonlView", view, { desc = "Readable view of a .jsonl file" })
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("jsonl_view", { clear = true }),
  pattern = "jsonl",
  callback = function(ev)
    vim.keymap.set("n", "<leader>cj", view, { buffer = ev.buf, desc = "Readable JSONL view" })
  end,
})
