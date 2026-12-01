-- Lists: trouble.nvim (diagnostics, quickfix, loclist, references, todos in a bottom panel)
-- and todo-comments.nvim (highlights TODO/FIX/... and finds them).
--   <leader>xx  diagnostics            <leader>xX  diagnostics, this buffer
--   <leader>xq  quickfix list          <leader>xl  location list
--   <leader>xR  LSP references         <leader>xt  todos
--   ]t / [t     next / previous todo   <leader>st  search todos (picker)
-- trouble tracks `main`: its winborder fix (c5fd07b) came after the last release.
require("config.pack").add({
	{ src = "folke/trouble.nvim", version = "main" },
	"folke/todo-comments.nvim", -- needs plenary (already installed for harpoon) and rg
})

require("trouble").setup({})

local function trouble(mode)
	return function()
		vim.cmd("Trouble " .. mode .. " toggle focus=true")
	end
end
local map = vim.keymap.set
map("n", "<leader>xx", trouble("diagnostics"), { desc = "Diagnostics (trouble)" })
map("n", "<leader>xX", trouble("diagnostics filter.buf=0"), { desc = "Buffer diagnostics (trouble)" })
map("n", "<leader>xq", trouble("qflist"), { desc = "Quickfix list (trouble)" })
map("n", "<leader>xl", trouble("loclist"), { desc = "Location list (trouble)" })
map("n", "<leader>xR", trouble("lsp_references"), { desc = "References (trouble)" })
map("n", "<leader>xt", trouble("todo"), { desc = "Todos (trouble)" })

-- Keywords, patterns and colours carried over from Stephen's LazyVim config; the colours are
-- the same Flexoki shades, now from the palette. Matches `TODO:` and `#TODO` anywhere
-- (comments_only = false), so it also works in markdown notes.
local p = require("stevim.palette")
require("todo-comments").setup({
	merge_keywords = true,
	keywords = {
		FIX = { icon = "\u{f188} ", color = "error", alt = { "FIXME", "BUG", "FIXIT", "ISSUE" } },
		TODO = { icon = "\u{f00c} ", color = "info", alt = { "todo" } },
		HACK = { icon = "\u{f490} ", color = "warning" },
		WARN = { icon = "\u{f071} ", color = "warning", alt = { "WARNING", "XXX" } },
		PERF = { icon = "\u{f12c6} ", alt = { "OPTIM", "PERFORMANCE", "OPTIMIZE" } },
		NOTE = { icon = "\u{f039a} ", color = "hint", alt = { "INFO" } },
		TEST = { icon = "\u{f040} ", color = "test", alt = { "TESTING", "PASSED", "FAILED" } },
	},
	gui_style = { fg = "NONE", bg = "BOLD" },
	highlight = {
		comments_only = false,
		multiline = false,
		before = "fg",
		after = "fg",
		pattern = { [[#<(KEYWORDS)\s*]], [[.*<(KEYWORDS)\s*:]] },
	},
	colors = {
		error = { p.dark_red },
		info = { p.dark_blue },
		warning = { p.dark_yellow },
		hint = { p.dark_cyan },
		test = { p.magenta },
		default = { p.dark_purple },
	},
	search = { pattern = [[\b(KEYWORDS):|#(KEYWORDS)\b]] },
})

map("n", "]t", function()
	require("todo-comments").jump_next()
end, { desc = "Next todo comment" })
map("n", "[t", function()
	require("todo-comments").jump_prev()
end, { desc = "Previous todo comment" })
map("n", "<leader>st", require("plugins.picker").todo, { desc = "Search todos" })
