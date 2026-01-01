local config = require("stm.config")

local M = {}

---@class StmState
---@field bufnr number|nil Buffer number of the terminal
---@field winid number|nil Window ID of the STM window
---@field tabnr number|nil Tab number if opened in a tab
---@field layout string|nil Current layout: "float", "vsplit", "tab"

---@type StmState
local state = {
  bufnr = nil,
  winid = nil,
  tabnr = nil,
  layout = nil,
}

---Check if the STM window is currently open and valid
---@return boolean
function M.is_open()
  return state.bufnr ~= nil
    and vim.api.nvim_buf_is_valid(state.bufnr)
    and state.winid ~= nil
    and vim.api.nvim_win_is_valid(state.winid)
end

---Get the current state
---@return StmState
function M.get_state()
  return state
end

---Clear the state
local function clear_state()
  state.bufnr = nil
  state.winid = nil
  state.tabnr = nil
  state.layout = nil
end

---Calculate floating window dimensions
---@param opts StmFloatConfig
---@return number width, number height, number row, number col
local function calc_float_dimensions(opts)
  local editor_width = vim.o.columns
  local editor_height = vim.o.lines - vim.o.cmdheight

  local width = opts.width
  local height = opts.height

  -- Convert percentage to absolute
  if width <= 1 then
    width = math.floor(editor_width * width)
  end
  if height <= 1 then
    height = math.floor(editor_height * height)
  end

  -- Center the window
  local row = math.floor((editor_height - height) / 2)
  local col = math.floor((editor_width - width) / 2)

  return width, height, row, col
end

---Create a floating window
---@return number winid
local function create_float_window()
  local opts = config.get().float
  local width, height, row, col = calc_float_dimensions(opts)

  -- Create a scratch buffer
  local buf = vim.api.nvim_create_buf(false, true)

  local win_opts = {
    relative = "editor",
    width = width,
    height = height,
    row = row,
    col = col,
    style = "minimal",
    border = opts.border,
  }

  local winid = vim.api.nvim_open_win(buf, true, win_opts)
  state.bufnr = buf
  state.winid = winid
  state.layout = "float"

  return winid
end

---Create a vertical split window
---@return number winid
local function create_vsplit_window()
  local opts = config.get().vsplit

  -- Create the split
  if opts.position == "left" then
    vim.cmd("topleft " .. opts.size .. "vnew")
  else
    vim.cmd("botright " .. opts.size .. "vnew")
  end

  local winid = vim.api.nvim_get_current_win()
  local buf = vim.api.nvim_get_current_buf()

  state.bufnr = buf
  state.winid = winid
  state.layout = "vsplit"

  return winid
end

---Create a new tab
---@return number winid
local function create_tab_window()
  vim.cmd("tabnew")

  local winid = vim.api.nvim_get_current_win()
  local buf = vim.api.nvim_get_current_buf()

  state.bufnr = buf
  state.winid = winid
  state.tabnr = vim.api.nvim_tabpage_get_number(0)
  state.layout = "tab"

  return winid
end

---Set up autocommands for the terminal buffer
---@param bufnr number
local function setup_autocmds(bufnr)
  local cfg = config.get()

  local augroup = vim.api.nvim_create_augroup("StmTerminal", { clear = true })

  -- Handle terminal close
  vim.api.nvim_create_autocmd("TermClose", {
    group = augroup,
    buffer = bufnr,
    callback = function()
      if cfg.close_on_exit then
        vim.schedule(function()
          M.close()
        end)
      else
        clear_state()
      end
    end,
  })

  -- Handle window close (user closes it manually)
  vim.api.nvim_create_autocmd("WinClosed", {
    group = augroup,
    pattern = tostring(state.winid),
    callback = function()
      vim.schedule(function()
        -- Clean up buffer if it still exists
        if state.bufnr and vim.api.nvim_buf_is_valid(state.bufnr) then
          vim.api.nvim_buf_delete(state.bufnr, { force = true })
        end
        clear_state()
      end)
    end,
  })
end

---Open STM in the specified layout
---@param layout? string "float", "vsplit", or "tab"
function M.open(layout)
  local cfg = config.get()
  layout = layout or cfg.default_layout

  -- If already open, just focus it
  if M.is_open() then
    -- If in a different tab, switch to it
    if state.layout == "tab" and state.tabnr then
      vim.cmd("tabnext " .. state.tabnr)
    end
    vim.api.nvim_set_current_win(state.winid)
    if cfg.start_insert then
      vim.cmd("startinsert")
    end
    return
  end

  -- Create the window based on layout
  if layout == "float" then
    create_float_window()
  elseif layout == "vsplit" then
    create_vsplit_window()
  elseif layout == "tab" then
    create_tab_window()
  else
    vim.notify("stm.nvim: Unknown layout '" .. layout .. "'", vim.log.levels.ERROR)
    return
  end

  -- Open terminal with stm
  vim.fn.termopen(cfg.cmd, {
    on_exit = function()
      -- Terminal closed, cleanup handled by autocmd
    end,
  })

  -- Set up autocmds
  setup_autocmds(state.bufnr)

  -- Set buffer options
  vim.bo[state.bufnr].buflisted = false
  vim.bo[state.bufnr].filetype = "stm"

  -- Enter insert mode if configured
  if cfg.start_insert then
    vim.cmd("startinsert")
  end
end

---Close the STM window
function M.close()
  if not M.is_open() then
    return
  end

  -- Close the window
  if state.winid and vim.api.nvim_win_is_valid(state.winid) then
    vim.api.nvim_win_close(state.winid, true)
  end

  -- Delete the buffer
  if state.bufnr and vim.api.nvim_buf_is_valid(state.bufnr) then
    vim.api.nvim_buf_delete(state.bufnr, { force = true })
  end

  clear_state()
end

---Toggle STM window
---@param layout? string "float", "vsplit", or "tab"
function M.toggle(layout)
  if M.is_open() then
    M.close()
  else
    M.open(layout)
  end
end

return M
