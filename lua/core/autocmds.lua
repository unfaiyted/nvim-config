-- Autocommands

local augroup = vim.api.nvim_create_augroup
local autocmd = vim.api.nvim_create_autocmd

-- Highlight on yank
autocmd('TextYankPost', {
  desc = 'Highlight when yanking text',
  group = augroup('highlight-yank', { clear = true }),
  callback = function()
    vim.highlight.on_yank()
  end,
})

-- Jinja2 filetype detection
autocmd({ 'BufNewFile', 'BufRead' }, {
  pattern = { '*.yml.j2', '*.yaml.j2' },
  callback = function()
    vim.bo.filetype = 'yaml.jinja2'
  end,
})

-- Terraform auto-format
autocmd('BufWritePre', {
  pattern = { '*.tf', '*.tfvars' },
  callback = function()
    vim.lsp.buf.format()
  end,
})
