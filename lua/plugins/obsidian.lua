-- Obsidian: obsidian.nvim on the JCA Personal vault. render-markdown does the drawing
-- (ui.enable = false). Inside the vault, notes get obsidian's built-in language server, so
-- the usual keys work on links: gd follow, grr backlinks, grn rename note (updates links),
-- <CR> follows a link or toggles a checkbox, ]o / [o next/prev link. Vim's own gf is untouched.
--   anywhere:    <leader>of search notes   <leader>oq quick switch
--   new notes: create them in oil (dashboard o opens the vault)
--   in a note:   <leader>oo open in the Obsidian app   <leader>op paste image
--                <leader>oc cycle checkbox
require("config.pack").add({ { src = "obsidian-nvim/obsidian.nvim", version = vim.version.range("*") } })

local M = { vault = vim.fn.expand("~/Documents/JCA Personal") } -- the dashboard reads this
M.present = vim.fn.isdirectory(M.vault) == 1
-- On a machine without the vault, skip obsidian entirely (its setup errors on a missing
-- workspace) and the dashboard hides its vault keys.
if not M.present then
	return M
end

require("obsidian").setup({
	legacy_commands = false,
	workspaces = { { name = "JCA Personal", path = M.vault } },
	picker = { name = "snacks.picker" },
	ui = { enable = false },
	checkbox = { create_new = true, order = { " ", "x", ">", "~", "" } },
})

local map = vim.keymap.set
map("n", "<leader>of", "<cmd>Obsidian search<CR>", { desc = "Search notes" })
map("n", "<leader>oq", "<cmd>Obsidian quick_switch<CR>", { desc = "Quick switch note" })

-- Note-only keys, set when obsidian enters a note in the vault.
vim.api.nvim_create_autocmd("User", {
	group = vim.api.nvim_create_augroup("stevim_obsidian", { clear = true }),
	pattern = "ObsidianNoteEnter",
	callback = function(ev)
		local function note_map(lhs, cmd, desc)
			map("n", lhs, "<cmd>Obsidian " .. cmd .. "<CR>", { buffer = ev.buf, desc = desc })
		end
		note_map("<leader>oo", "open", "Open in Obsidian app")
		note_map("<leader>op", "paste_img", "Paste image")
		note_map("<leader>oc", "toggle_checkbox", "Cycle checkbox")
	end,
})

return M
