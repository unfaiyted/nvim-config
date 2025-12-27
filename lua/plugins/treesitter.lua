-- Treesitter configuration (Neovim 0.11+ / nvim-treesitter 1.0+)
-- See: https://github.com/nvim-treesitter/nvim-treesitter
return {
  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    lazy = false,
    build = ':TSUpdate',
    config = function()
      -- Parsers to install
      local parsers = {
        'lua', 'luadoc', 'vim', 'vimdoc',
        'markdown', 'markdown_inline',
        'typescript', 'javascript', 'tsx', 'svelte', 'vue',
        'go', 'gomod', 'gowork', 'gosum',
        'html', 'css', 'scss', 'json', 'yaml',
        'python', 'bash', 'terraform', 'hcl',
        'dockerfile', 'docker_compose', 'jinja',
        'diff', 'regex', 'query', 'http',
      }

      -- Install parsers asynchronously
      local ts = require('nvim-treesitter')
      vim.schedule(function()
        ts.install(parsers)
      end)

      -- Enable treesitter highlighting for all buffers
      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('treesitter-start', { clear = true }),
        callback = function(args)
          local buf = args.buf
          local ft = vim.bo[buf].filetype

          -- Skip special buffers
          if ft == '' or vim.bo[buf].buftype ~= '' then
            return
          end

          -- Handle compound filetypes (e.g., yaml.ansible -> yaml)
          local lang = ft:match('^([^.]+)')

          -- Try to start treesitter highlighting with explicit language
          local ok = pcall(vim.treesitter.start, buf, lang)
          if ok then
            -- Enable treesitter-based indentation
            vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })

      -- Also enable for current buffer on startup
      vim.schedule(function()
        local buf = vim.api.nvim_get_current_buf()
        local ft = vim.bo[buf].filetype
        local lang = ft:match('^([^.]+)')
        pcall(vim.treesitter.start, buf, lang ~= '' and lang or nil)
      end)
    end,
  },

  -- Treesitter context (shows current function/class at top)
  {
    'nvim-treesitter/nvim-treesitter-context',
    event = 'BufReadPost',
    opts = {
      enable = true,
      max_lines = 3,
      mode = 'cursor',
    },
  },
}
