-- Autocommands

local augroup = vim.api.nvim_create_augroup
local autocmd = vim.api.nvim_create_autocmd

-- Docker Compose filetype detection for better highlighting
vim.filetype.add({
  filename = {
    ['docker-compose.yml'] = 'yaml.docker-compose',
    ['docker-compose.yaml'] = 'yaml.docker-compose',
    ['compose.yml'] = 'yaml.docker-compose',
    ['compose.yaml'] = 'yaml.docker-compose',
  },
  pattern = {
    ['docker%-compose%..*%.ya?ml'] = 'yaml.docker-compose',
  },
})

-- Ansible filetype detection
vim.filetype.add({
  filename = {
    ['playbook.yml'] = 'yaml.ansible',
    ['playbook.yaml'] = 'yaml.ansible',
    ['site.yml'] = 'yaml.ansible',
    ['site.yaml'] = 'yaml.ansible',
    ['main.yml'] = 'yaml.ansible',
    ['main.yaml'] = 'yaml.ansible',
  },
  pattern = {
    ['.*/playbooks/.*%.ya?ml'] = 'yaml.ansible',
    ['.*/roles/.*/tasks/.*%.ya?ml'] = 'yaml.ansible',
    ['.*/roles/.*/handlers/.*%.ya?ml'] = 'yaml.ansible',
    ['.*/roles/.*/vars/.*%.ya?ml'] = 'yaml.ansible',
    ['.*/roles/.*/defaults/.*%.ya?ml'] = 'yaml.ansible',
    ['.*/roles/.*/meta/.*%.ya?ml'] = 'yaml.ansible',
    ['.*/group_vars/.*%.ya?ml'] = 'yaml.ansible',
    ['.*/host_vars/.*%.ya?ml'] = 'yaml.ansible',
    ['.*ansible.*%.ya?ml'] = 'yaml.ansible',
  },
})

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

-- Jinja2 variable highlighting in YAML files (works with treesitter)
autocmd('FileType', {
  pattern = { 'yaml', 'yaml.ansible', 'yaml.docker-compose', 'yaml.jinja2' },
  group = augroup('jinja-highlight', { clear = true }),
  callback = function()
    -- Define highlight groups if not already defined
    vim.api.nvim_set_hl(0, 'JinjaDelimiter', { fg = '#eb6f92', bold = true }) -- love/red
    vim.api.nvim_set_hl(0, 'JinjaVariable', { fg = '#c4a7e7' }) -- iris/purple

    -- Match jinja variable delimiters {{ }}
    vim.fn.matchadd('JinjaDelimiter', '{{\\|}}')
    -- Match jinja variable content (between {{ and }})
    vim.fn.matchadd('JinjaVariable', '{{\\s*\\zs[^}]\\+\\ze\\s*}}')
    -- Match jinja statement delimiters {% %}
    vim.fn.matchadd('JinjaDelimiter', '{%\\|%}')
    -- Match jinja comment delimiters {# #}
    vim.fn.matchadd('JinjaDelimiter', '{#\\|#}')
  end,
})
