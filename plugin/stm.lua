-- stm.nvim - Neovim plugin for STM (Simple Task Manager)
-- Auto-loaded on startup to register commands and keymaps

if vim.g.loaded_stm then
  return
end
vim.g.loaded_stm = true

-- Register :STM command
vim.api.nvim_create_user_command("STM", function(opts)
  local stm = require("stm")
  local arg = opts.args ~= "" and opts.args or nil

  -- Validate layout argument
  if arg and not vim.tbl_contains({ "float", "vsplit", "tab" }, arg) then
    vim.notify(
      "stm.nvim: Invalid layout '" .. arg .. "'. Use 'float', 'vsplit', or 'tab'.",
      vim.log.levels.ERROR
    )
    return
  end

  stm.toggle(arg)
end, {
  nargs = "?",
  complete = function()
    return { "float", "vsplit", "tab" }
  end,
  desc = "Toggle STM (Simple Task Manager)",
})

-- Set up default keymap after VimEnter to allow user config to override
vim.api.nvim_create_autocmd("VimEnter", {
  callback = function()
    local config = require("stm.config").get()

    if config.keymap and config.keymap ~= "" then
      -- Only set if not already mapped
      local existing = vim.fn.maparg(config.keymap, "n")
      if existing == "" then
        vim.keymap.set("n", config.keymap, "<cmd>STM<cr>", {
          desc = "Toggle Task Manager",
          silent = true,
        })
      end
    end
  end,
  once = true,
})
