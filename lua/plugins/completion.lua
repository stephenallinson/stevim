-- Completion: blink.cmp, v1 release tags (a tag is what gets the prebuilt fuzzy matcher).
-- Keymap is blink's default preset (insert mode, menu open):
--   <C-y> accept   <C-n>/<C-p> or arrows select   <C-space> show / toggle docs
--   <C-e> cancel   <C-b>/<C-f> scroll docs        <C-k> signature help
-- No snippet libraries; LSP placeholders still expand, and <Tab>/<S-Tab> jump through them.
-- blink sets LSP capabilities itself (vim.lsp.config("*") in its plugin/ file).
require("config.pack").add({ { src = "saghen/blink.cmp", version = vim.version.range("1.*") } })

require("blink.cmp").setup({
	keymap = { preset = "default" },
	sources = { default = { "lsp", "path", "buffer" } },
	completion = {
		menu = { border = "rounded", draw = { treesitter = { "lsp" } } },
		documentation = { auto_show = true, auto_show_delay_ms = 200, window = { border = "rounded" } },
		ghost_text = { enabled = false },
	},
	signature = { enabled = true, window = { border = "rounded" } },
	-- Command line: menu pops up for : commands (not / searches), with ghost text
	cmdline = {
		keymap = { preset = "cmdline", ["<Left>"] = false, ["<Right>"] = false },
		completion = {
			list = { selection = { preselect = false } },
			menu = {
				auto_show = function()
					return vim.fn.getcmdtype() == ":"
				end,
			},
			ghost_text = { enabled = true },
		},
	},
	fuzzy = { implementation = "prefer_rust_with_warning" },
})
