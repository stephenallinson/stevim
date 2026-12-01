-- Editor options. Settings that belong to a plugin live in that plugin's file.
local opt = vim.opt

-- Line numbers and cursor
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.signcolumn = "yes"
opt.scrolloff = 8
opt.colorcolumn = "88" -- ruff's default line length

-- Indentation: 4 spaces
opt.tabstop = 4
opt.softtabstop = 4
opt.shiftwidth = 4
opt.expandtab = true
opt.smartindent = true
opt.breakindent = true

-- Wrapping is off for code; markdown and git commits turn it on (autocmds.lua)
opt.wrap = false

-- Search
opt.hlsearch = false
opt.ignorecase = true
opt.smartcase = true
opt.inccommand = "split" -- live preview of :s in a split

-- Files: no swap or backup files. Undo history survives restarts (~/.local/state/nvim/undo).
opt.swapfile = false
opt.backup = false
opt.undofile = true

-- System integration
opt.shell = "/usr/bin/fish"
opt.mouse = "a"
-- Yanks and deletes use the system clipboard; x and c don't (keymaps.lua)
opt.clipboard = "unnamedplus"

-- UI
opt.termguicolors = true
opt.showmode = false -- the statusline shows the mode
opt.showtabline = 1 -- tab labels only when there are two or more tabs (Neovim's default)
opt.splitbelow = true
opt.splitright = true
opt.winborder = "rounded" -- the one place borders are set: every floating window uses it
opt.conceallevel = 1 -- hidden markup leaves one character behind; markdown uses 2 (autocmds.lua)
opt.virtualedit = "block" -- visual block can extend past line ends
opt.updatetime = 50 -- CursorHold after 50 ms, so things that wait for it react quickly
opt.isfname:append("@-@") -- gf treats @ as part of a path (node_modules/@scope/pkg)

-- Vim's own spell checker stays off: Harper checks prose instead (plugins/lsp.lua).
-- <leader>us turns Vim's on for the current window.
opt.spelllang = "en_us"

-- Docker compose files get their own filetype, for the compose language server
vim.filetype.add({
	filename = {
		["docker-compose.yml"] = "yaml.docker-compose",
		["docker-compose.yaml"] = "yaml.docker-compose",
		["compose.yml"] = "yaml.docker-compose",
		["compose.yaml"] = "yaml.docker-compose",
	},
})
