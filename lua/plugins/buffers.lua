-- Jumping between files:
--   harpoon (harpoon2 branch; master is deprecated upstream) - a short pinned list per project
--     <M-a> add file   <M-`> menu   <M-1>..<M-4> go to slot
--     In the menu: edit lines to reorder/remove, <CR> open, q or <Esc> close.
--   buffer_manager - every open buffer in an editable list
--     <leader>bb menu. In it: <CR> or 1-9 open, dd closes a buffer, q or <Esc> close.
require("config.pack").add({
	"nvim-lua/plenary.nvim",
	{ src = "ThePrimeagen/harpoon", version = "harpoon2" },
	"j-morano/buffer_manager.nvim",
})

local harpoon = require("harpoon")
harpoon:setup({ settings = { save_on_toggle = true } }) -- menu edits apply on close

local function list()
	return harpoon:list()
end
local function menu()
	-- harpoon2 defaults to a "single" border; pass ours
	harpoon.ui:toggle_quick_menu(list(), { border = vim.o.winborder, title_pos = "center", ui_width_ratio = 0.6 })
end

local map = vim.keymap.set
map({ "n", "i" }, "<M-a>", function()
	list():add()
end, { desc = "Harpoon add file" })
map({ "n", "i" }, "<M-`>", menu, { desc = "Harpoon menu" })
for i = 1, 4 do
	map("n", "<M-" .. i .. ">", function()
		list():select(i)
	end, { desc = "Harpoon " .. i })
end

-- buffer_manager draws with plenary's borderchars, not winborder. Its default is the
-- rounded set, which matches winborder = "rounded"; change both together.
require("buffer_manager").setup({ width = 0.6 })
map("n", "<leader>bb", require("buffer_manager.ui").toggle_quick_menu, { desc = "Buffer list" })
