-- UI plugins
return {
  -- Rose Pine colorscheme
  {
    'rose-pine/neovim',
    name = 'rose-pine',
    priority = 1000,
    lazy = false,
    config = function()
      require('rose-pine').setup({
        variant = 'auto', -- auto, main, moon, or dawn
        dark_variant = 'main',
        styles = {
          bold = true,
          italic = true,
          transparency = false,
        },
        highlight_groups = {
          WinSeparator = { fg = 'love' },
          -- Better treesitter highlights
          ['@variable'] = { fg = 'text' },
          ['@variable.builtin'] = { fg = 'love' },
          ['@variable.parameter'] = { fg = 'iris', italic = true },
          ['@constant'] = { fg = 'gold' },
          ['@constant.builtin'] = { fg = 'love' },
          ['@function'] = { fg = 'rose' },
          ['@function.builtin'] = { fg = 'love' },
          ['@function.method'] = { fg = 'rose' },
          ['@keyword'] = { fg = 'pine' },
          ['@keyword.function'] = { fg = 'pine' },
          ['@keyword.return'] = { fg = 'pine' },
          ['@keyword.operator'] = { fg = 'subtle' },
          ['@string'] = { fg = 'gold' },
          ['@type'] = { fg = 'foam' },
          ['@type.builtin'] = { fg = 'foam' },
          ['@property'] = { fg = 'iris' },
          ['@field'] = { fg = 'foam' },
          ['@parameter'] = { fg = 'iris', italic = true },
          ['@punctuation.bracket'] = { fg = 'muted' },
          ['@punctuation.delimiter'] = { fg = 'muted' },
          ['@operator'] = { fg = 'subtle' },
          ['@comment'] = { fg = 'muted', italic = true },
          ['@tag'] = { fg = 'foam' },
          ['@tag.attribute'] = { fg = 'iris' },
          ['@tag.delimiter'] = { fg = 'muted' },
          -- Jinja2 template highlighting
          jinjaDelimiter = { fg = 'love', bold = true },
          jinjaVariable = { fg = 'iris' },
          jinjaVarContent = { fg = 'iris' },
          jinjaStatement = { fg = 'pine' },
          jinjaComment = { fg = 'muted', italic = true },
        },
      })
      vim.cmd.colorscheme('rose-pine')
    end,
  },

  -- Noice for enhanced UI
  {
    'folke/noice.nvim',
    event = 'VeryLazy',
    dependencies = { 'MunifTanjim/nui.nvim' },
    opts = {
      lsp = {
        hover = { silent = true },
      },
      presets = {
        bottom_search = true,
        command_palette = true,
        long_message_to_split = true,
      },
    },
  },

  -- Which-key for keybind hints
  {
    'folke/which-key.nvim',
    event = 'VimEnter',
    opts = {
      delay = 0,
      icons = {
        mappings = vim.g.have_nerd_font,
      },
      spec = {
        { '<leader>c', group = 'Code' },
        { '<leader>d', group = 'Document' },
        { '<leader>f', group = 'Find' },
        { '<leader>g', group = 'Git' },
        { '<leader>h', group = 'Hunk' },
        { '<leader>r', group = 'Rename' },
        { '<leader>t', group = 'Toggle' },
        { '<leader>w', group = 'Workspace' },
        { '<leader>a', group = 'AI' },
        { '<leader>q', group = 'Session' },
        { '<leader>o', group = 'Open' },
      },
    },
  },

  -- Mini modules (ai, icons, statusline)
  {
    'echasnovski/mini.nvim',
    event = 'VeryLazy',
    config = function()
      -- Better text objects
      require('mini.ai').setup({ n_lines = 500 })

      -- Icons
      require('mini.icons').setup()

      -- Statusline
      local statusline = require('mini.statusline')
      statusline.setup({ use_icons = vim.g.have_nerd_font })
      statusline.section_location = function()
        return '%2l:%-2v'
      end
    end,
  },

  -- Web dev icons
  {
    'nvim-tree/nvim-web-devicons',
    lazy = true,
  },
}
