-- Cloak: hides secret values (X X X) in .env files and fish config.
--   <leader>uc  toggle cloak        <leader>uC  reveal the current line until the cursor moves
-- A revealed file is hidden again when it leaves its window (cloak_on_leave).
-- Patterns are Stephen's from LazyVim: after `=` in both, and `set -gx ...` values in fish.
require("config.pack").add({ "laytan/cloak.nvim" })

local cloak = require("cloak")
cloak.setup({
	cloak_character = "X",
	highlight_group = "Comment",
	cloak_length = 40, -- same length for every value, so it doesn't hint at the secret's size
	cloak_on_leave = true,
	cloak_telescope = false, -- we use snacks; handled below
	patterns = {
		{ file_pattern = { ".env*", "*.fish" }, cloak_pattern = { "=.+", "gx.+" } },
	},
})

vim.keymap.set("n", "<leader>uc", cloak.toggle, { desc = "Toggle cloak" })
vim.keymap.set("n", "<leader>uC", cloak.uncloak_line, { desc = "Reveal line (cloak)" })

-- Picker previews: cloak only ever covers the current buffer, so a snacks preview of .env
-- would show the secrets. Wrap snacks' file previewer (sources look it up by name when a
-- picker opens, snacks picker/config/init.lua) and cloak the preview buffer as it's drawn.
-- uncloak first: snacks reuses one scratch buffer for every previewed file.
local previewers = require("snacks.picker.preview")
local file_preview = previewers.file
previewers.file = function(ctx)
	local ret = file_preview(ctx)
	local path = require("snacks").picker.util.path(ctx.item)
	if path and ctx.win and vim.api.nvim_win_is_valid(ctx.win) then
		vim.api.nvim_win_call(ctx.win, function()
			cloak.uncloak()
			if cloak.opts.enabled then
				cloak.recloak_file(path)
			end
		end)
	end
	return ret
end
