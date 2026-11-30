-- File explorer: oil (edit a directory like a buffer). Icons: mini.icons.
--   <leader>e  open the current file's directory in a float
--   in oil:    <CR> open   - or <BS> parent   q close   g. toggle hidden   g? all keys
-- `nvim .` / `:e somedir` open oil too (it replaces netrw).
require("config.pack").add({ "nvim-mini/mini.icons", "stevearc/oil.nvim" })

local icons = require("mini.icons")
icons.setup()
-- Plugins that only know nvim-web-devicons get mini.icons' icons instead.
icons.mock_nvim_web_devicons()

require("oil").setup({
	default_file_explorer = true,
	delete_to_trash = true,
	skip_confirm_for_simple_edits = true,
	watch_for_changes = true,
	columns = { "icon" },
	view_options = {
		show_hidden = true,
		natural_order = true,
		is_always_hidden = function(name)
			return name == ".." or name == ".git"
		end,
	},
	-- No border here: oil uses winborder on Neovim 0.11+ (oil config.lua).
	float = { padding = 2, max_width = 90 },
	win_options = { wrap = true },
	keymaps = {
		["q"] = { "actions.close", mode = "n" },
		["<BS>"] = { "actions.parent", mode = "n" },
	},
})

vim.keymap.set("n", "<leader>e", function()
	require("oil").open_float()
end, { desc = "Explorer (oil)" })
