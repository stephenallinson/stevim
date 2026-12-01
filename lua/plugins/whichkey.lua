-- which-key: shows what keys can follow a prefix (<leader>, g, z, [, ] ...).
-- Labels come from each mapping's `desc`; groups below name the prefixes.
-- Only groups that have mappings in this config are listed; add one when its first key lands.
--   <leader>?  keys for this buffer only
require("config.pack").add({ "folke/which-key.nvim" })

local wk = require("which-key")
wk.setup({
	preset = "helix", -- narrow column in the bottom-right, as in LazyVim
	win = { border = vim.o.winborder }, -- the helix preset hard-codes "rounded"
	spec = {
		{
			mode = { "n", "x" },
			{ "<leader>b", group = "buffer" },
			{ "<leader>c", group = "code" },
			{ "<leader>f", group = "find" },
			{ "<leader>g", group = "git" },
			{ "<leader>o", group = "obsidian" },
			{ "<leader>q", group = "session" },
			{ "<leader>gh", group = "hunks" },
			{ "<leader>s", group = "search" },
			{ "<leader>t", group = "terminal" },
			{ "<leader>u", group = "ui" },
			{ "<leader>x", group = "trouble" },
			{ "s", group = "surround" },
			{ "[", group = "prev" },
			{ "]", group = "next" },
			{ "g", group = "goto" },
			{ "z", group = "fold" },
		},
	},
})

vim.keymap.set("n", "<leader>?", function()
	wk.show({ global = false })
end, { desc = "Buffer keymaps" })
