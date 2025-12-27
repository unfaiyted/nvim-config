-- Global keymaps (non-plugin)

local map = vim.keymap.set

-- Clear search highlights
map('n', '<Esc>', '<cmd>nohlsearch<CR>')

-- Diagnostic quickfix
map('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic quickfix list' })

-- Exit terminal mode
map('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- Window navigation
map('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus left' })
map('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus right' })
map('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus down' })
map('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus up' })

-- Line navigation
map('n', '<A-h>', '^', { desc = 'Go to start of line' })
map('n', '<A-l>', '$', { desc = 'Go to end of line' })
map('v', '<A-h>', '^', { desc = 'Go to start of line' })
map('v', '<A-l>', '$', { desc = 'Go to end of line' })

-- Split creation
map('n', '<leader>-', ':split<CR>', { desc = 'Horizontal split' })
map('n', '<leader>_', ':vsplit<CR>', { desc = 'Vertical split' })
map('n', '<leader>\\', ':vsplit<CR>', { desc = 'Vertical split' })

-- Fast vertical movement
map('n', '<A-S-j>', '12j', { noremap = true, silent = true })
map('n', '<A-S-k>', '12k', { noremap = true, silent = true })

-- Jump history
map('n', 'gb', '<C-o>', { noremap = true, desc = 'Go back in jump list' })
map('n', 'gf', '<C-i>', { noremap = true, desc = 'Go forward in jump list' })

-- Go to next error/diagnostic
map('n', 'ge', function()
  local has_errors = false
  for _, diagnostic in ipairs(vim.diagnostic.get(0)) do
    if diagnostic.severity == vim.diagnostic.severity.ERROR then
      has_errors = true
      break
    end
  end
  if has_errors then
    vim.diagnostic.goto_next({ severity = vim.diagnostic.severity.ERROR })
  else
    vim.diagnostic.goto_next()
  end
end, { desc = 'Go to next error or diagnostic' })

-- Copy current line diagnostic
map('n', '<leader>ce', function()
  local diagnostics = vim.diagnostic.get(0, { lnum = vim.fn.line('.') - 1 })
  if #diagnostics > 0 then
    local message = diagnostics[1].message
    vim.fn.setreg('+', message)
    print('Diagnostic copied: ' .. message)
  else
    print('No diagnostic at current line')
  end
end, { desc = 'Copy current line diagnostic' })

-- Copy all buffer diagnostics
map('n', '<leader>cd', function()
  local diagnostics = vim.diagnostic.get(0)
  local lines = {}
  for _, diagnostic in ipairs(diagnostics) do
    local line = string.format('L%d:%d: %s', diagnostic.lnum + 1, diagnostic.col + 1, diagnostic.message)
    table.insert(lines, line)
  end
  vim.fn.setreg('+', table.concat(lines, '\n'))
  print(string.format('Copied %d diagnostics', #diagnostics))
end, { desc = 'Copy buffer diagnostics' })

-- Toggle mouse
local function toggle_mouse()
  if vim.o.mouse == '' then
    vim.o.mouse = 'a'
    vim.notify('Mouse enabled', vim.log.levels.INFO)
  else
    vim.o.mouse = ''
    vim.notify('Mouse disabled', vim.log.levels.INFO)
  end
end
map('n', '<leader>tm', toggle_mouse, { desc = 'Toggle mouse' })

-- Window resizing
map('n', '<C-w>h', '<cmd>vertical resize -5<CR>', { desc = 'Decrease window width', silent = true })
map('n', '<C-w>l', '<cmd>vertical resize +5<CR>', { desc = 'Increase window width', silent = true })
map('n', '<C-w>j', '<cmd>resize -3<CR>', { desc = 'Decrease window height', silent = true })
map('n', '<C-w>k', '<cmd>resize +3<CR>', { desc = 'Increase window height', silent = true })

-- Window maximize toggle
local maximized = false
function ToggleMaximize()
  if maximized then
    vim.cmd('wincmd =')
    maximized = false
  else
    vim.cmd('wincmd _|wincmd |')
    maximized = true
  end
end
map('n', '<C-w>+', ToggleMaximize, { desc = 'Toggle window maximize', silent = true })
map('n', '+', ToggleMaximize, { desc = 'Toggle window maximize', silent = true })

-- Panel resize with Alt
map('n', '<A-;>', '<cmd>vertical resize -5<CR>', { desc = 'Move panel divider left', silent = true })
map('n', "<A-'>", '<cmd>vertical resize +5<CR>', { desc = 'Move panel divider right', silent = true })
map('n', '<leader>=', '<C-w>=', { desc = 'Equalize window sizes', silent = true })

-- Select entire buffer
map('n', '<leader>a', 'ggVG', { desc = 'Select entire buffer' })

-- Markdown code block motions
map('n', 'vic', function()
  local cur_line = vim.fn.line('.')
  local start_line = cur_line
  while start_line > 0 do
    local line = vim.fn.getline(start_line)
    if line:match('^```') then break end
    start_line = start_line - 1
  end
  local end_line = cur_line
  local last_line = vim.fn.line('$')
  while end_line <= last_line do
    local line = vim.fn.getline(end_line)
    if end_line > start_line and line:match('^```') then break end
    end_line = end_line + 1
  end
  if start_line < end_line then
    vim.cmd(string.format('normal! %dGV%dG', start_line + 1, end_line - 1))
  end
end, { desc = 'Select inside markdown code block' })

map('n', 'vac', function()
  local cur_line = vim.fn.line('.')
  local start_line = cur_line
  while start_line > 0 do
    local line = vim.fn.getline(start_line)
    if line:match('^```') then break end
    start_line = start_line - 1
  end
  local end_line = cur_line
  local last_line = vim.fn.line('$')
  while end_line <= last_line do
    local line = vim.fn.getline(end_line)
    if end_line > start_line and line:match('^```') then break end
    end_line = end_line + 1
  end
  if start_line < end_line then
    vim.cmd(string.format('normal! %dGV%dG', start_line, end_line))
  end
end, { desc = 'Select around markdown code block' })

map('n', 'yic', function()
  local cur_line = vim.fn.line('.')
  local start_line = cur_line
  while start_line > 0 do
    local line = vim.fn.getline(start_line)
    if line:match('^```') then break end
    start_line = start_line - 1
  end
  local end_line = cur_line
  local last_line = vim.fn.line('$')
  while end_line <= last_line do
    local line = vim.fn.getline(end_line)
    if end_line > start_line and line:match('^```') then break end
    end_line = end_line + 1
  end
  if start_line < end_line then
    vim.cmd(string.format('normal! %dGV%dGy', start_line + 1, end_line - 1))
    vim.notify(string.format('Yanked %d lines from code block', end_line - start_line - 1), vim.log.levels.INFO)
  end
end, { desc = 'Yank inside markdown code block' })

-- Copy current buffer path
map('n', '<leader>cp', function()
  local path = vim.fn.expand('%:p')
  vim.fn.setreg('+', path)
  vim.notify('Copied: ' .. path, vim.log.levels.INFO)
end, { desc = 'Copy current buffer path' })

-- Open file explorer (Nautilus)
map('n', '<leader>oe', function()
  local dir = vim.fn.expand('%:p:h')
  vim.fn.jobstart('GDK_BACKEND=x11 nautilus ' .. vim.fn.shellescape(dir))
  vim.notify('Opening Nautilus in: ' .. dir, vim.log.levels.INFO)
end, { desc = 'Open explorer in buffer directory' })

-- Open Zen browser
map('n', '<leader>oz', function()
  local path = vim.fn.expand('%:p')
  vim.fn.jobstart('~/Applications/Zen.AppImage ' .. vim.fn.shellescape(path))
  vim.notify('Opening Zen file: ' .. path, vim.log.levels.INFO)
end, { desc = 'Open Zen browser' })

-- Escape in insert mode
map('i', '<C-s>', '<Esc>', { noremap = true })

-- Window mode (timeout-based resize mode)
local window_mode = {
  active = false,
  timer_id = nil,
  timeout = 3000,
  original_mappings = {},
}

local function reset_window_timer()
  if window_mode.timer_id then
    vim.fn.timer_stop(window_mode.timer_id)
  end
  window_mode.timer_id = vim.fn.timer_start(window_mode.timeout, function()
    _G.exit_window_mode()
  end)
end

function _G.exit_window_mode()
  if not window_mode.active then return end
  window_mode.active = false
  if window_mode.timer_id then
    vim.fn.timer_stop(window_mode.timer_id)
    window_mode.timer_id = nil
  end
  vim.cmd('echo ""')
  local keys = { 'h', 'l', 'j', 'k', '=', '+', '<Esc>', 'q' }
  for _, key in ipairs(keys) do
    pcall(function() vim.keymap.del('n', key) end)
    if window_mode.original_mappings[key] then
      local m = window_mode.original_mappings[key]
      vim.keymap.set(m.mode, m.lhs, m.rhs, {
        silent = m.silent == 1,
        expr = m.expr == 1,
        nowait = m.nowait == 1,
      })
    end
  end
  window_mode.original_mappings = {}
end

local function enter_window_mode()
  if window_mode.active then
    if window_mode.timer_id then vim.fn.timer_stop(window_mode.timer_id) end
  else
    window_mode.active = true
    vim.api.nvim_echo({ { ' WINDOW MODE ', 'IncSearch' } }, false, {})
    local keys = { 'h', 'l', 'j', 'k', '=', '+', '<Esc>', 'q' }
    for _, key in ipairs(keys) do
      local existing = vim.fn.maparg(key, 'n', false, true)
      if existing and existing.rhs and existing.rhs ~= '' then
        window_mode.original_mappings[key] = existing
      end
      pcall(function() vim.keymap.del('n', key) end)
    end
    map('n', 'h', function() vim.cmd('vertical resize -5') reset_window_timer() end, { nowait = true, silent = true })
    map('n', 'l', function() vim.cmd('vertical resize +5') reset_window_timer() end, { nowait = true, silent = true })
    map('n', 'j', function() vim.cmd('resize -3') reset_window_timer() end, { nowait = true, silent = true })
    map('n', 'k', function() vim.cmd('resize +3') reset_window_timer() end, { nowait = true, silent = true })
    map('n', '=', function() vim.cmd('wincmd =') reset_window_timer() end, { nowait = true, silent = true })
    map('n', '+', function() ToggleMaximize() reset_window_timer() end, { nowait = true, silent = true })
    map('n', '<Esc>', _G.exit_window_mode, { nowait = true, silent = true })
    map('n', 'q', _G.exit_window_mode, { nowait = true, silent = true })
    vim.api.nvim_create_autocmd({ 'BufLeave', 'WinLeave' }, {
      callback = function()
        if window_mode.active then _G.exit_window_mode() end
      end,
      group = vim.api.nvim_create_augroup('WindowModeAutoExit', { clear = true }),
    })
  end
  reset_window_timer()
end

map('n', '<C-w><C-w>', enter_window_mode, { desc = 'Enter window mode' })
