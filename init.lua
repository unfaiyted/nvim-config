-- Neovim 0.11 Configuration
-- Modular structure with native LSP APIs

-- Leader keys (must be set before plugins load)
vim.g.mapleader = ' '
vim.g.maplocalleader = '\\'

-- Nerd Font support
vim.g.have_nerd_font = true

-- Load core modules
require('core')
