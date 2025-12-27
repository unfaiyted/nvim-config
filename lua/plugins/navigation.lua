-- Navigation plugins
return {
  -- Snacks (dashboard, indent, picker)
  {
    'folke/snacks.nvim',
    priority = 1000,
    lazy = false,
    ---@type snacks.Config
    opts = {
      dashboard = { enabled = true },
      indent = { enabled = true },
    },
    keys = {
      { '<leader><space>', function() require('snacks').picker.smart() end, desc = 'Find Files Smart' },
      { '<leader>fs', function() require('snacks').picker.lsp_workspace_symbols() end, desc = 'Find Workspace Symbols' },
      { '<leader>fe', function() require('snacks').picker.explorer() end, desc = 'Find Explorer' },
      { '<leader>fb', function() require('snacks').picker.buffers() end, desc = 'Find Buffers' },
    },
  },

  -- Flash for quick navigation
  {
    'folke/flash.nvim',
    event = 'VeryLazy',
    opts = {},
    keys = {
      { 's', function() require('flash').jump() end, mode = { 'n', 'x', 'o' }, desc = 'Flash' },
      { 'S', function() require('flash').treesitter() end, mode = { 'n', 'x', 'o' }, desc = 'Flash Treesitter' },
      { 'r', function() require('flash').remote() end, mode = 'o', desc = 'Remote Flash' },
      { 'R', function() require('flash').treesitter_search() end, mode = { 'o', 'x' }, desc = 'Treesitter Search' },
    },
  },

  -- Oil for directory editing
  {
    'stevearc/oil.nvim',
    lazy = false,
    dependencies = { 'echasnovski/mini.icons' },
    opts = {
      use_default_keymaps = false,
      keymaps = {
        ['g?'] = 'actions.show_help',
        ['<CR>'] = 'actions.select',
        ['ov'] = { 'actions.select', opts = { vertical = true } },
        ['oh'] = { 'actions.select', opts = { horizontal = true } },
        ['op'] = 'actions.preview',
        ['-'] = 'actions.parent',
        ['gr'] = 'actions.refresh',
        ['g.'] = 'actions.toggle_hidden',
      },
    },
    keys = {
      { '-', '<cmd>Oil<cr>', desc = 'Open parent directory' },
    },
  },

  -- Neo-tree for tree explorer
  {
    'nvim-neo-tree/neo-tree.nvim',
    cmd = 'Neotree',
    dependencies = {
      'nvim-lua/plenary.nvim',
      'nvim-tree/nvim-web-devicons',
      'MunifTanjim/nui.nvim',
    },
    keys = {
      { '<leader>e', '<cmd>Neotree source=filesystem position=float<cr>', desc = 'File Explorer' },
      { '<leader>ge', function() require('neo-tree.command').execute({ source = 'git_status', toggle = true }) end, desc = 'Git Explorer' },
      { '<leader>be', function() require('neo-tree.command').execute({ position = 'float', source = 'buffers', toggle = true }) end, desc = 'Buffer Explorer' },
    },
    opts = {
      sources = { 'filesystem', 'buffers', 'git_status' },
      filesystem = {
        follow_current_file = { enabled = true },
        use_libuv_file_watcher = true,
        window = {
          mappings = {
            ['l'] = 'open',
            ['h'] = 'close_node',
            ['<space>'] = 'none',
          },
        },
      },
    },
  },

  -- FZF-lua for fuzzy finding
  {
    'ibhagwan/fzf-lua',
    cmd = 'FzfLua',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    keys = {
      { '<leader>ff', function() require('fzf-lua').files() end, desc = 'Find Files' },
      { '<leader>fg', function() require('fzf-lua').live_grep() end, desc = 'Find Grep' },
      { '<leader>fh', function() require('fzf-lua').help_tags() end, desc = 'Find Help' },
      { '<leader>fw', function() require('fzf-lua').grep_cword() end, desc = 'Find Word' },
      { '<leader>fo', function() require('fzf-lua').oldfiles() end, desc = 'Find Old Files' },
      { '<leader>fr', function() require('fzf-lua').resume() end, desc = 'Resume Search' },
      { '<leader>/', function() require('fzf-lua').blines() end, desc = 'Search in Buffer' },
      { '<leader>fp', function() require('fzf-lua').live_grep() end, desc = 'Find text in Project' },
      { '<leader>ss', function() require('fzf-lua').grep_cword() end, desc = 'Search String' },
    },
    config = function()
      local fzf = require('fzf-lua')
      fzf.setup({})

      -- Visual mode: search selected text
      vim.keymap.set('x', '<leader>fp', function()
        local saved = vim.fn.getreg('"')
        vim.cmd([[normal! "xy]])
        local text = vim.fn.getreg('x')
        vim.fn.setreg('"', saved)
        fzf.live_grep({ search = text })
      end, { desc = 'Find selected text in project' })

      -- Visual mode: substitution helper
      vim.keymap.set('x', '<leader>r', function()
        local saved = vim.fn.getreg('"')
        vim.cmd([[normal! "xy]])
        local text = vim.fn.getreg('x')
        vim.fn.setreg('"', saved)
        local escaped = vim.fn.escape(text, '/\\.*$^~[]')
        vim.fn.feedkeys(':%s/' .. escaped .. '/', 'n')
      end, { noremap = true, desc = 'Substitute visual selection' })
    end,
  },

  -- Tmux navigator
  {
    'christoomey/vim-tmux-navigator',
    cmd = { 'TmuxNavigateLeft', 'TmuxNavigateDown', 'TmuxNavigateUp', 'TmuxNavigateRight' },
    keys = {
      { '<C-h>', '<cmd>TmuxNavigateLeft<cr>' },
      { '<C-j>', '<cmd>TmuxNavigateDown<cr>' },
      { '<C-k>', '<cmd>TmuxNavigateUp<cr>' },
      { '<C-l>', '<cmd>TmuxNavigateRight<cr>' },
    },
  },
}
