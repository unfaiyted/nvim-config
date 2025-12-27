-- LSP Keymaps
-- Neovim 0.11 provides default keymaps: grn, grr, gra, gri, gO, [d, ]d
-- We add custom ones that use fzf-lua for better UI

local M = {}

function M.on_attach(client, bufnr)
  local map = function(keys, func, desc, mode)
    mode = mode or 'n'
    vim.keymap.set(mode, keys, func, { buffer = bufnr, desc = 'LSP: ' .. desc })
  end

  -- Navigation using fzf-lua
  map('gd', function() require('fzf-lua').lsp_definitions() end, 'Goto Definition')
  map('gr', function() require('fzf-lua').lsp_references() end, 'Goto References')
  map('gI', function() require('fzf-lua').lsp_implementations() end, 'Goto Implementation')
  map('<leader>D', function() require('fzf-lua').lsp_typedefs() end, 'Type Definition')
  map('<leader>ds', function() require('fzf-lua').lsp_document_symbols() end, 'Document Symbols')
  map('<leader>ws', function() require('fzf-lua').lsp_workspace_symbols() end, 'Workspace Symbols')

  -- Definition in split
  map('<leader>gdr', function()
    vim.cmd('vsplit')
    require('fzf-lua').lsp_definitions()
  end, 'Definition in right split')

  map('<leader>gdb', function()
    vim.cmd('split')
    require('fzf-lua').lsp_definitions()
  end, 'Definition in bottom split')

  -- Declaration (not definition)
  map('gD', vim.lsp.buf.declaration, 'Goto Declaration')

  -- Toggle inlay hints (Neovim 0.11 native)
  if client and client:supports_method('textDocument/inlayHint') then
    map('<leader>th', function()
      vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr }))
    end, 'Toggle Inlay Hints')
  end
end

return M
