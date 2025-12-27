-- Completion configuration (blink.cmp)
return {
  {
    'saghen/blink.cmp',
    lazy = false,
    dependencies = {
      {
        'L3MON4D3/LuaSnip',
        build = 'make install_jsregexp',
        keys = {},
        config = function()
          require('luasnip.loaders.from_snipmate').load()
          require('luasnip.loaders.from_lua').load({
            paths = { vim.fn.stdpath('config') .. '/snippets' },
          })
        end,
      },
    },
    version = '*',
    ---@module 'blink.cmp'
    ---@type blink.cmp.Config
    opts = {
      snippets = { preset = 'luasnip' },
      signature = { enabled = true },
      completion = {
        menu = { max_height = 18 },
        list = {
          selection = {
            preselect = function(ctx)
              return ctx.mode == 'default'
            end,
          },
        },
      },
      keymap = {
        preset = 'default',
        ['<C-j>'] = { 'select_next', 'fallback' },
        ['<C-k>'] = { 'select_prev', 'fallback' },
        ['<CR>'] = { 'accept', 'fallback' },
      },
      appearance = {
        use_nvim_cmp_as_default = true,
        nerd_font_variant = 'mono',
      },
      sources = {
        default = { 'lsp', 'snippets', 'path', 'buffer' },
        providers = {
          lsp = {
            transform_items = function(_, items)
              -- Filter out lucide icons from completion
              return vim.tbl_filter(function(item)
                return not (item.labelDetails and item.labelDetails.description
                  and string.find(item.labelDetails.description, 'lucide'))
              end, items)
            end,
            async = true,
            name = 'LSP',
            module = 'blink.cmp.sources.lsp',
          },
        },
      },
    },
    opts_extend = { 'sources.default' },
  },
}
