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

-- Files and undo: persistent undo in stdpath("state"), separate from LazyVim
opt.swapfile = false
opt.backup = false
opt.undofile = true

-- System integration
opt.shell = "/usr/bin/fish"
opt.mouse = "a"
opt.clipboard = "unnamedplus" -- every yank and delete goes to the system clipboard

-- UI
opt.termguicolors = true
opt.showmode = false -- the statusline shows the mode
opt.showtabline = 1
opt.splitbelow = true
opt.splitright = true
opt.winborder = "rounded" -- border on all floating windows (hover, signature, diagnostics)
opt.conceallevel = 1
opt.virtualedit = "block" -- visual block can extend past line ends
opt.updatetime = 50
opt.isfname:append("@-@")

-- Spelling is off by default (too strict for notes); toggle with <leader>us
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
