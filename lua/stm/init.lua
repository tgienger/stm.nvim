local config = require("stm.config")
local terminal = require("stm.terminal")

local M = {}

---Set up the plugin with user options
---@param opts? table User configuration options
function M.setup(opts)
  config.setup(opts)
end

---Toggle the STM window (open if closed, close if open)
---@param layout? string Layout to use: "float", "vsplit", "tab"
function M.toggle(layout)
  terminal.toggle(layout)
end

---Open the STM window
---@param layout? string Layout to use: "float", "vsplit", "tab"
function M.open(layout)
  terminal.open(layout)
end

---Close the STM window
function M.close()
  terminal.close()
end

---Check if STM is currently open
---@return boolean
function M.is_open()
  return terminal.is_open()
end

return M
