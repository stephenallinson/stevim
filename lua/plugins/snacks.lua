-- snacks.nvim: one setup for the modules we use. Picker keys live in plugins/picker.lua.
--   picker     fuzzy finder (see picker.lua)
--   image      images in the terminal (Ghostty's graphics protocol; works in tmux with
--              passthrough): picker previews, image files, markdown image links in a float
--   dashboard  start screen for a bare `nvim` (no file arguments)
--   indent     │ indent guides; the guide of the block the cursor is in is brighter.
--              <leader>ug toggles them. Colours: SnacksIndent, SnacksIndentScope.
require("config.pack").add({ "folke/snacks.nvim" })

local function pick(name)
	return function()
		require("plugins.picker")[name]()
	end
end

-- Obsidian vault in oil (path from plugins/obsidian.lua).
local function open_vault()
	require("oil").open_float(require("plugins.obsidian").vault)
end
local function have_vault()
	return require("plugins.obsidian").present
end

require("snacks").setup({
	picker = { enabled = true },
	indent = { enabled = true, animate = { enabled = false } },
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
			-- Icons as \u{} escapes (Nerd Font codepoints): raw private-use glyphs get lost in edits.
			keys = {
				{ icon = "\u{f15b} ", key = "n", desc = "New file", action = ":ene | startinsert" },
				{ icon = "\u{f002} ", key = "f", desc = "Find file", action = pick("files") },
				{ icon = "\u{f0c5} ", key = "r", desc = "Recent files", action = pick("recent") },
				{ icon = "\u{f022} ", key = "g", desc = "Find text", action = pick("grep") },
				{ icon = "\u{f082e} ", key = "o", desc = "Obsidian vault", action = open_vault, enabled = have_vault },
				{
					icon = "\u{f1653} ",
					key = "s",
					desc = "Search notes",
					action = ":Obsidian search",
					enabled = have_vault,
				},
				{ icon = "\u{f07c} ", key = "e", desc = "Explorer", action = ":lua require('oil').open_float()" },
				{ icon = "\u{f423} ", key = "c", desc = "Config", action = pick("config") },
				{
					icon = "\u{f0e2} ",
					key = "l",
					desc = "Restore session",
					action = function()
						require("plugins.sessions").restore()
					end,
					enabled = function()
						return require("plugins.sessions").exists()
					end,
				},
				{ icon = "\u{f426} ", key = "q", desc = "Quit", action = ":qa" },
			},
		},
		sections = {
			{ section = "header" },
			{ section = "keys", gap = 1, padding = 1 },
			{
				icon = "\u{f0c5} ",
				title = "Recent files here",
				section = "recent_files",
				cwd = true,
				limit = 5,
				indent = 2,
			},
		},
	},
})

vim.keymap.set("n", "<leader>ug", function()
	local indent = require("snacks").indent
	if indent.enabled then
		indent.disable()
	else
		indent.enable()
	end
	vim.notify("Indent guides: " .. (indent.enabled and "on" or "off"))
end, { desc = "Toggle indent guides" })
