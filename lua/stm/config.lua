local M = {}

---@class StmFloatConfig
---@field width number Width as percentage (0-1) or absolute columns
---@field height number Height as percentage (0-1) or absolute rows
---@field border string Border style: "none", "single", "double", "rounded", "shadow"

---@class StmVsplitConfig
---@field size number Width in columns
---@field position string "left" or "right"

---@class StmConfig
---@field cmd string Path to stm binary
---@field default_layout string Default layout: "float", "vsplit", "tab"
---@field float StmFloatConfig Floating window options
---@field vsplit StmVsplitConfig Vertical split options
---@field close_on_exit boolean Auto-close window when stm exits
---@field start_insert boolean Start in terminal insert mode
---@field keymap string|false Default keymap to toggle STM, or false to disable

---@type StmConfig
M.defaults = {
  cmd = "stm",
  default_layout = "float",
  float = {
    width = 0.5,
    height = 0.5,
    border = "rounded",
  },
  vsplit = {
    size = 47,
    position = "right",
  },
  close_on_exit = true,
  start_insert = true,
  keymap = "<leader>tm",
}

---@type StmConfig
M.options = {}

---Merge user options with defaults
---@param opts? table
---@return StmConfig
function M.setup(opts)
  opts = opts or {}
  M.options = vim.tbl_deep_extend("force", {}, M.defaults, opts)
  return M.options
end

---Get current config
---@return StmConfig
function M.get()
  if vim.tbl_isempty(M.options) then
    return M.defaults
  end
  return M.options
end

return M
