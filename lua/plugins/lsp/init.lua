-- LSP Configuration using Neovim 0.11 APIs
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
    'williamboman/mason.nvim',
    cmd = 'Mason',
    build = ':MasonUpdate',
    opts = {},
  },

  -- Mason-lspconfig bridge
  {
    'williamboman/mason-lspconfig.nvim',
    event = { 'BufReadPre', 'BufNewFile' },
    dependencies = {
      'williamboman/mason.nvim',
      'neovim/nvim-lspconfig',
    },
    config = function()
      local servers = require('lsp.servers')
      local lsp_keymaps = require('lsp.keymaps')

      require('mason-lspconfig').setup({
        ensure_installed = vim.tbl_keys(servers),
        automatic_installation = true,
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
        virtual_text = {
          source = 'if_many',
          spacing = 2,
        },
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
            vim.api.nvim_create_autocmd('LspDetach', {
              group = vim.api.nvim_create_augroup('lsp-detach', { clear = true }),
              callback = function(event2)
                vim.lsp.buf.clear_references()
                vim.api.nvim_clear_autocmds({ group = 'lsp-highlight', buffer = event2.buf })
              end,
            })
          end

          -- Svelte-specific handling
          if client and client.name == 'svelte' then
            vim.api.nvim_create_autocmd('BufWritePost', {
              pattern = { '*.js', '*.ts' },
              group = vim.api.nvim_create_augroup('svelte_ondidchangetsorjsfile', { clear = true }),
              callback = function(ctx)
                client:notify('$/onDidChangeTsOrJsFile', { uri = ctx.match })
              end,
            })
          end
        end,
      })

      -- Setup each server using lspconfig (compatible with mason-lspconfig)
      local lspconfig = require('lspconfig')
      local blink_capabilities = require('blink.cmp').get_lsp_capabilities()

      require('mason-lspconfig').setup_handlers({
        function(server_name)
          local server_config = servers[server_name] or {}
          server_config.capabilities = vim.tbl_deep_extend(
            'force',
            {},
            blink_capabilities,
            server_config.capabilities or {}
          )
          lspconfig[server_name].setup(server_config)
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
