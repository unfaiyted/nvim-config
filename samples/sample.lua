-- Lua Sample - Plugin Configuration Module

local M = {}

-- Default configuration
M.defaults = {
  enabled = true,
  debug = false,
  log_level = "info",
  mappings = {
    toggle = "<leader>t",
    next = "]t",
    prev = "[t",
  },
  ui = {
    border = "rounded",
    width = 0.8,
    height = 0.6,
  },
}

-- Private state
local state = {
  initialized = false,
  config = nil,
  buffers = {},
}

-- Utility functions
local function deep_merge(t1, t2)
  local result = vim.deepcopy(t1)
  for k, v in pairs(t2) do
    if type(v) == "table" and type(result[k]) == "table" then
      result[k] = deep_merge(result[k], v)
    else
      result[k] = v
    end
  end
  return result
end

local function log(level, msg, ...)
  if not state.config or not state.config.debug then
    return
  end
  local formatted = string.format(msg, ...)
  vim.notify(string.format("[MyPlugin] %s", formatted), vim.log.levels[level:upper()])
end

-- Create floating window
local function create_float(opts)
  opts = opts or {}

  local width = math.floor(vim.o.columns * (opts.width or state.config.ui.width))
  local height = math.floor(vim.o.lines * (opts.height or state.config.ui.height))
  local row = math.floor((vim.o.lines - height) / 2)
  local col = math.floor((vim.o.columns - width) / 2)

  local buf = vim.api.nvim_create_buf(false, true)

  local win_opts = {
    relative = "editor",
    width = width,
    height = height,
    row = row,
    col = col,
    style = "minimal",
    border = state.config.ui.border,
  }

  local win = vim.api.nvim_open_win(buf, true, win_opts)

  -- Set buffer options
  vim.api.nvim_buf_set_option(buf, "bufhidden", "wipe")
  vim.api.nvim_buf_set_option(buf, "filetype", "myplugin")

  -- Close on escape
  vim.keymap.set("n", "<Esc>", function()
    vim.api.nvim_win_close(win, true)
  end, { buffer = buf })

  return buf, win
end

-- Public API
function M.setup(opts)
  opts = opts or {}
  state.config = deep_merge(M.defaults, opts)
  state.initialized = true

  log("info", "Plugin initialized with config: %s", vim.inspect(state.config))

  -- Set up keymaps
  if state.config.mappings.toggle then
    vim.keymap.set("n", state.config.mappings.toggle, function()
      M.toggle()
    end, { desc = "Toggle MyPlugin" })
  end

  -- Create autocommands
  local group = vim.api.nvim_create_augroup("MyPlugin", { clear = true })

  vim.api.nvim_create_autocmd("BufEnter", {
    group = group,
    callback = function(args)
      if state.buffers[args.buf] then
        log("debug", "Entering tracked buffer: %d", args.buf)
      end
    end,
  })
end

function M.toggle()
  if not state.initialized then
    vim.notify("MyPlugin not initialized. Call setup() first.", vim.log.levels.ERROR)
    return
  end

  local buf, win = create_float()
  state.buffers[buf] = true

  -- Set some content
  local lines = {
    "MyPlugin Window",
    string.rep("-", 40),
    "",
    "Press <Esc> to close",
    "",
    string.format("Debug mode: %s", state.config.debug and "enabled" or "disabled"),
    string.format("Log level: %s", state.config.log_level),
  }

  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.api.nvim_buf_set_option(buf, "modifiable", false)

  log("info", "Opened float window: buf=%d, win=%d", buf, win)
end

function M.is_enabled()
  return state.initialized and state.config.enabled
end

function M.get_config()
  return vim.deepcopy(state.config)
end

return M
