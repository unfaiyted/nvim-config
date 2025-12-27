-- Core Neovim options
-- See :help vim.opt

-- Line numbers
vim.opt.number = true
vim.opt.relativenumber = true

-- Disable mouse by default (toggle with <leader>tm)
vim.opt.mouse = ''

-- Don't show mode (shown in statusline)
vim.opt.showmode = false

-- Sync clipboard with OS
vim.schedule(function()
  vim.opt.clipboard = 'unnamedplus'
end)

-- Disable line wrapping
vim.opt.wrap = false
vim.opt.breakindent = true

-- Persistent undo
vim.opt.undofile = true

-- Case-insensitive search unless \C or capital letters
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- Signcolumn off by default
vim.opt.signcolumn = 'no'

-- Faster updates
vim.opt.updatetime = 250
vim.opt.timeoutlen = 300

-- Split behavior
vim.opt.splitright = true
vim.opt.splitbelow = true

-- Whitespace characters
vim.opt.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

-- Live substitution preview
vim.opt.inccommand = 'split'

-- Highlight cursor line
vim.opt.cursorline = true

-- Keep context when scrolling
vim.opt.scrolloff = 10

-- Indentation (2 spaces)
vim.opt.tabstop = 2
vim.opt.softtabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true

-- Disable swapfile
vim.opt.swapfile = false

-- Disable fold column
vim.opt.foldcolumn = '0'

-- Custom filetypes
vim.filetype.add({
  extension = {
    ['http'] = 'http',
  },
})
