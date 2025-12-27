-- LSP Server configurations
-- Each key is a server name, value is the configuration

return {
  lua_ls = {
    settings = {
      Lua = {
        completion = { callSnippet = 'Replace' },
        diagnostics = { globals = { 'vim' } },
      },
    },
  },

  vtsls = {
    settings = {
      autoUseWorkspaceTsdk = true,
      experimental = {
        completion = {
          enableServerSideFuzzyMatch = true,
        },
      },
      typescript = {
        preferences = {
          includeCompletionsForImportStatements = true,
        },
        maxTsServerMemory = 16384,
        inlayHints = {
          parameterNames = { enabled = 'all' },
          variableTypes = { enabled = true },
          propertyDeclarationTypes = { enabled = true },
          functionLikeReturnTypes = { enabled = true },
          chainedCalls = { enabled = true },
        },
      },
    },
  },

  gopls = {},

  svelte = {},

  cssls = {
    settings = {
      css = {
        validate = true,
        lint = { compatibleVendorPrefixes = 'ignore' },
      },
      scss = {
        validate = true,
        lint = { compatibleVendorPrefixes = 'ignore' },
        importStrategy = 'relative',
      },
      less = { validate = true },
    },
  },

  somesass_ls = {
    cmd = { 'some-sass-language-server', '--stdio' },
    filetypes = { 'scss', 'sass', 'css' },
    settings = {
      sass = {
        loadPaths = { 'node_modules', 'src' },
      },
    },
  },

  terraformls = {},

  jinja_lsp = {
    filetypes = { 'jinja', 'j2' },
  },

  ansiblels = {},
}
