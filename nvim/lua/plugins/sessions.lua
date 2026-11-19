-- Sessions are named ones only (config/sessions.lua owns <leader>qs/qS/ql/qd),
-- so turn off LazyVim's automatic per-directory sessions.
return {
  { "folke/persistence.nvim", enabled = false },
}
