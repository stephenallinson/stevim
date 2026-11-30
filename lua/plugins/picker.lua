-- Picker: snacks.picker, with Stephen's telescope keys.
-- Everything goes through `pick` below, so swapping to fzf-lua means editing this file only
-- (snacks has had no commits since 2026-05-25; see PLAN.md).
-- Also replaces vim.ui.select (code actions etc.). Borders come from winborder (snacks win.lua).
-- In the picker (snacks defaults): type to filter, <C-j>/<C-k> move, <CR> open,
-- <C-c> close (<Esc> goes to normal mode first; then <Esc> or q closes, ? lists keys),
-- <C-v>/<C-s> vsplit/split, <Tab> mark, <C-q> marked (or all) to quickfix,
-- <A-h>/<A-i> show hidden/ignored files.
require("config.pack").add({ "folke/snacks.nvim" })

require("snacks").setup({
	picker = { enabled = true },
	-- Images in the terminal (Ghostty's graphics protocol; works in tmux with passthrough):
	-- picker previews, image files, and markdown image links in a float under the cursor.
	image = {
		enabled = true,
		doc = { inline = false, float = true, max_width = 60, max_height = 30 },
	},
})

local P = require("snacks").picker
local pick = {
	files = function()
		P.files()
	end,
	grep = function()
		P.grep()
	end,
	recent = function()
		P.recent()
	end,
	help = function()
		P.help()
	end,
	keymaps = function()
		P.keymaps()
	end,
	word = function()
		P.grep_word()
	end,
	diagnostics = function()
		P.diagnostics()
	end,
	grep_open = function()
		P.grep_buffers()
	end,
	resume = function()
		P.resume()
	end,
	pickers = function()
		P.pickers()
	end,
	undo = function()
		P.undo()
	end,
}

local map = vim.keymap.set
map("n", "<leader><leader>", pick.pickers, { desc = "All pickers" })
map("n", "<leader>ff", pick.files, { desc = "Find files" })
map("n", "<leader>fg", pick.grep, { desc = "Find by grep" })
map("n", "<leader>fo", pick.recent, { desc = "Find old (recent) files" })
map("n", "<leader>fh", pick.help, { desc = "Find help" })
map("n", "<leader>fk", pick.keymaps, { desc = "Find keymaps" })
map({ "n", "x" }, "<leader>sw", pick.word, { desc = "Search word / selection" })
map("n", "<leader>sd", pick.diagnostics, { desc = "Search diagnostics" })
map("n", "<leader>s/", pick.grep_open, { desc = "Search in open files" })
map("n", "<leader>su", pick.undo, { desc = "Search undo history" })
map("n", "<leader>sR", pick.resume, { desc = "Resume last picker" }) -- <leader>sr is replace word
