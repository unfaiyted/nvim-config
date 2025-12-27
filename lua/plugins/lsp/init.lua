-- LSP Configuration using Neovim 0.11+ native APIs
-- See: https://github.com/mason-org/mason-lspconfig.nvim
-- See: https://neovim.io/doc/user/lsp.html
return {
  -- Lazydev for Neovim Lua development
  {
    'folke/lazydev.nvim',
    ft = 'lua',
    opts = {
      library = {
        { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
      },
    },
  },

  -- Mason for LSP server management
  {
    'mason-org/mason.nvim',
    cmd = 'Mason',
    build = ':MasonUpdate',
    opts = {},
  },

  -- Mason-lspconfig bridge (v2 - uses vim.lsp.config/enable)
  {
    'mason-org/mason-lspconfig.nvim',
    lazy = false,
    dependencies = {
      'mason-org/mason.nvim',
      'neovim/nvim-lspconfig',
    },
    opts = {
      ensure_installed = {
        'lua_ls',
        'vtsls',
        'gopls',
        'svelte',
        'cssls',
        'terraformls',
        'ansiblels',
        'docker_compose_language_service',
        'dockerls',
      },
      -- Automatically enable installed servers
      automatic_enable = true,
    },
  },

  -- nvim-lspconfig (provides server configurations)
  {
    'neovim/nvim-lspconfig',
    lazy = false,
    config = function()
      local lsp_keymaps = require('lsp.keymaps')

      -- Get blink.cmp capabilities
      local has_blink, blink = pcall(require, 'blink.cmp')
      local capabilities = has_blink and blink.get_lsp_capabilities() or {}

      -- Configure LSP servers using vim.lsp.config (Neovim 0.11+)
      vim.lsp.config('lua_ls', {
        capabilities = capabilities,
        settings = {
          Lua = {
            completion = { callSnippet = 'Replace' },
            diagnostics = { globals = { 'vim' } },
          },
        },
      })

      vim.lsp.config('vtsls', {
        capabilities = capabilities,
        settings = {
          autoUseWorkspaceTsdk = true,
          typescript = {
            preferences = { includeCompletionsForImportStatements = true },
            inlayHints = {
              parameterNames = { enabled = 'all' },
              variableTypes = { enabled = true },
              functionLikeReturnTypes = { enabled = true },
            },
          },
        },
      })

      vim.lsp.config('gopls', { capabilities = capabilities })
      vim.lsp.config('svelte', { capabilities = capabilities })
      vim.lsp.config('terraformls', { capabilities = capabilities })
      vim.lsp.config('ansiblels', {
        capabilities = capabilities,
        filetypes = { 'yaml.ansible', 'ansible' },
        root_markers = {
          'ansible.cfg',
          '.ansible-lint',
          'playbooks/',
          'roles/',
        },
        settings = {
          ansible = {
            ansible = {
              useFullyQualifiedCollectionNames = true,
            },
            validation = {
              enabled = false, -- Disable validation (requires ansible)
              lint = { enabled = false },
            },
            executionEnvironment = {
              enabled = false,
            },
          },
        },
      })

      vim.lsp.config('cssls', {
        capabilities = capabilities,
        settings = {
          css = { validate = true },
          scss = { validate = true },
        },
      })

      -- Docker Compose LSP (install via: npm i -g @microsoft/compose-language-service)
      vim.lsp.config('docker_compose_language_service', {
        capabilities = capabilities,
        cmd = { 'docker-compose-langserver', '--stdio' },
        filetypes = { 'yaml.docker-compose' },
        root_markers = { 'docker-compose.yaml', 'docker-compose.yml', 'compose.yaml', 'compose.yml' },
        single_file_support = true,
      })

      -- Docker LSP for Dockerfiles
      vim.lsp.config('dockerls', {
        capabilities = capabilities,
      })

      -- Diagnostic configuration
      vim.diagnostic.config({
        severity_sort = true,
        float = { border = 'rounded', source = 'if_many' },
        underline = { severity = vim.diagnostic.severity.ERROR },
        signs = vim.g.have_nerd_font and {
          text = {
            [vim.diagnostic.severity.ERROR] = '󰅚 ',
            [vim.diagnostic.severity.WARN] = '󰀪 ',
            [vim.diagnostic.severity.INFO] = '󰋽 ',
            [vim.diagnostic.severity.HINT] = '󰌶 ',
          },
        } or {},
        virtual_text = { source = 'if_many', spacing = 2 },
      })

      -- LspAttach autocmd for keymaps and features
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('lsp-attach', { clear = true }),
        callback = function(event)
          local client = vim.lsp.get_client_by_id(event.data.client_id)
          lsp_keymaps.on_attach(client, event.buf)

          -- Document highlight on hover
          if client and client:supports_method('textDocument/documentHighlight') then
            local highlight_augroup = vim.api.nvim_create_augroup('lsp-highlight', { clear = false })
            vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
              buffer = event.buf,
              group = highlight_augroup,
              callback = vim.lsp.buf.document_highlight,
            })
            vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
              buffer = event.buf,
              group = highlight_augroup,
              callback = vim.lsp.buf.clear_references,
            })
          end
        end,
      })
    end,
  },

  -- LSP progress indicator
  {
    'j-hui/fidget.nvim',
    event = 'LspAttach',
    opts = {},
  },
}
