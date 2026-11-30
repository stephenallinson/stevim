-- Git: gitsigns. Signs in the sign column, hunk actions, and the branch/diff counts the
-- statusline reads (vim.b.gitsigns_head, vim.b.gitsigns_status_dict).
--   ]h [h  next/prev hunk (]c [c in diff mode)    ]H [H  last/first hunk
--   <leader>gh  hunk actions (s stage/unstage, r reset, p preview, b blame, d diff ...)
--   ih  hunk text object (vih, dih)
require("config.pack").add({ "lewis6991/gitsigns.nvim" })

local bar = { text = "▎" }
local delete = { text = "" }

require("gitsigns").setup({
	signs = {
		add = bar,
		change = bar,
		delete = delete,
		topdelete = delete,
		changedelete = bar,
		untracked = bar,
	},
	signs_staged = { add = bar, change = bar, delete = delete, topdelete = delete, changedelete = bar },
	attach_to_untracked = true,
	on_attach = function(buf)
		local gs = require("gitsigns")
		local function map(mode, lhs, rhs, desc)
			vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc, silent = true })
		end
		local function nav(dir, diff_key)
			return function()
				if vim.wo.diff then
					vim.cmd.normal({ diff_key, bang = true })
				else
					gs.nav_hunk(dir)
				end
			end
		end

		map("n", "]h", nav("next", "]c"), "Next hunk")
		map("n", "[h", nav("prev", "[c"), "Prev hunk")
		map("n", "]H", function()
			gs.nav_hunk("last")
		end, "Last hunk")
		map("n", "[H", function()
			gs.nav_hunk("first")
		end, "First hunk")

		-- Staging a staged hunk unstages it (gitsigns v2 replaced undo_stage_hunk with this).
		map({ "n", "x" }, "<leader>ghs", ":Gitsigns stage_hunk<CR>", "Stage/unstage hunk")
		map({ "n", "x" }, "<leader>ghr", ":Gitsigns reset_hunk<CR>", "Reset hunk")
		map("n", "<leader>ghS", gs.stage_buffer, "Stage buffer")
		map("n", "<leader>ghR", gs.reset_buffer, "Reset buffer")
		map("n", "<leader>ghp", gs.preview_hunk_inline, "Preview hunk inline")
		map("n", "<leader>ghb", function()
			gs.blame_line({ full = true })
		end, "Blame line")
		map("n", "<leader>ghB", gs.blame, "Blame buffer")
		map("n", "<leader>ghd", gs.diffthis, "Diff this")
		map("n", "<leader>ghD", function()
			gs.diffthis("~")
		end, "Diff this ~")
		map({ "o", "x" }, "ih", ":<C-U>Gitsigns select_hunk<CR>", "Hunk")
	end,
})
