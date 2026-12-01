-- stevim: Stephen's Neovim config (~/.config/nvim is a symlink to this repo). See PLAN.md.

-- Leader must be set before any mapping is defined.
vim.g.mapleader = " "
vim.g.maplocalleader = " "

require("config.options")
require("config.keymaps")
require("config.autocmds")
require("config.statusline")
require("config.messages")

vim.cmd.colorscheme("stevim")

-- Plugins (installed and pinned by vim.pack; see lua/config/pack.lua)
require("plugins.treesitter")
require("plugins.lsp")
require("plugins.completion")
require("plugins.formatting")
require("plugins.linting")
require("plugins.breadcrumbs")
require("plugins.git")
require("plugins.explorer")
require("plugins.picker")
require("plugins.cloak")
require("plugins.sessions")
require("plugins.buffers")
require("plugins.tmux")
require("plugins.surround")
require("plugins.diagnostics")
require("plugins.markdown")
require("plugins.obsidian")
require("plugins.whichkey")
