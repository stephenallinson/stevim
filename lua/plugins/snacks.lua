-- snacks.nvim: one setup for the modules we use. Picker keys live in plugins/picker.lua.
--   picker     fuzzy finder (see picker.lua)
--   image      images in the terminal (Ghostty's graphics protocol; works in tmux with
--              passthrough): picker previews, image files, markdown image links in a float
--   dashboard  start screen for a bare `sv` (no file arguments)
require("config.pack").add({ "folke/snacks.nvim" })

-- Obsidian vault (Phase 5 swaps the dashboard's "new note" for obsidian.nvim's command).
local vault = vim.fn.expand("~/Documents/JCA Personal")

local function pick(name)
	return function()
		require("plugins.picker")[name]()
	end
end

local function new_note()
	vim.ui.input({ prompt = "New note: " }, function(title)
		if title and title ~= "" then
			vim.cmd.edit(vim.fn.fnameescape(vault .. "/" .. title .. ".md"))
		end
	end)
end

-- The dashboard menu: snacks' layout (description left, key right), each row underlined
-- in faint grey so the key lines up with its entry. The padding is part of each piece's
-- text, so the underline runs the full row. Colours: SnacksDashboardRow* in the colorscheme.
local function menu(entries)
	local items = { padding = 1, gap = 1 }
	for _, e in ipairs(entries) do
		items[#items + 1] = {
			key = e[3],
			action = e[4],
			align = "center",
			text = {
				{ e[1], hl = "SnacksDashboardRowIcon", width = 3 },
				{ e[2], hl = "SnacksDashboardRowDesc", width = 56 }, -- 3 + 56 + 1 = dashboard width 60
				{ e[3], hl = "SnacksDashboardRowKey" },
			},
		}
	end
	return items
end

require("snacks").setup({
	picker = { enabled = true },
	image = {
		enabled = true,
		doc = { inline = false, float = true, max_width = 60, max_height = 30 },
	},
	dashboard = {
		enabled = true,
		preset = {
			header = [[
███████╗████████╗███████╗██╗   ██╗██╗███╗   ███╗
██╔════╝╚══██╔══╝██╔════╝██║   ██║██║████╗ ████║
███████╗   ██║   █████╗  ██║   ██║██║██╔████╔██║
╚════██║   ██║   ██╔══╝  ╚██╗ ██╔╝██║██║╚██╔╝██║
███████║   ██║   ███████╗ ╚████╔╝ ██║██║ ╚═╝ ██║
╚══════╝   ╚═╝   ╚══════╝  ╚═══╝  ╚═╝╚═╝     ╚═╝]],
		},
		sections = {
			{ section = "header" },
			menu({
				{ " ", "New file", "n", ":ene | startinsert" },
				{ " ", "Find file", "f", pick("files") },
				{ " ", "Recent files", "r", pick("recent") },
				{ " ", "Find text", "g", pick("grep") },
				{ "󰠮 ", "New Obsidian note", "o", new_note },
				{ " ", "Explorer", "e", ":lua require('oil').open_float()" },
				{ " ", "Config", "c", pick("config") },
				{ " ", "Quit", "q", ":qa" },
			}),
			{ icon = " ", title = "Recent files here", section = "recent_files", cwd = true, limit = 5, indent = 2 },
		},
	},
})
