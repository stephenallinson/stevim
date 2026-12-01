-- snacks.nvim: one setup for the modules we use. Picker keys live in plugins/picker.lua.
--   picker     fuzzy finder (see picker.lua)
--   image      images in the terminal (Ghostty's graphics protocol; works in tmux with
--              passthrough): picker previews, image files, markdown image links in a float
--   dashboard  start screen for a bare `sv` (no file arguments)
require("config.pack").add({ "folke/snacks.nvim" })

local function pick(name)
	return function()
		require("plugins.picker")[name]()
	end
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
			keys = {
				{ icon = " ", key = "n", desc = "New file", action = ":ene | startinsert" },
				{ icon = " ", key = "f", desc = "Find file", action = pick("files") },
				{ icon = " ", key = "r", desc = "Recent files", action = pick("recent") },
				{ icon = " ", key = "g", desc = "Find text", action = pick("grep") },
				{ icon = "󰠮 ", key = "o", desc = "New Obsidian note", action = ":Obsidian new" },
				{ icon = " ", key = "s", desc = "Search notes", action = ":Obsidian search" },
				{ icon = " ", key = "e", desc = "Explorer", action = ":lua require('oil').open_float()" },
				{ icon = " ", key = "c", desc = "Config", action = pick("config") },
				{ icon = " ", key = "q", desc = "Quit", action = ":qa" },
			},
		},
		sections = {
			{ section = "header" },
			{ section = "keys", gap = 1, padding = 1 },
			{ icon = " ", title = "Recent files here", section = "recent_files", cwd = true, limit = 5, indent = 2 },
		},
	},
})
