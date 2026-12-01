-- Sessions: persistence.nvim. Saves the open files and windows when Neovim exits, one
-- session per working directory (and per git branch other than main/master), into
-- ~/.local/state/nvim/sessions/. Nothing is ever written into the project.
-- Never restores on its own:
--   dashboard l   restore this folder's session (shown only when one exists)
--   <leader>qs    restore this folder's session     <leader>ql  restore the last session
-- Quitting with no files open (the dashboard, a git commit) doesn't save, so it never
-- overwrites a session. Other files call this module, not persistence, so swapping the
-- plugin means editing this file.
require("config.pack").add({ "folke/persistence.nvim" })

-- Neovim's default minus `blank` (empty windows) and `terminal` (dead terminal buffers).
vim.o.sessionoptions = "buffers,curdir,folds,help,tabpages,winsize"

local persistence = require("persistence")
persistence.setup()

local M = {}

function M.exists()
	return vim.fn.filereadable(persistence.current()) == 1
		or vim.fn.filereadable(persistence.current({ branch = false })) == 1
end

function M.restore()
	persistence.load()
end

function M.restore_last()
	persistence.load({ last = true })
end

vim.keymap.set("n", "<leader>qs", M.restore, { desc = "Restore session (this folder)" })
vim.keymap.set("n", "<leader>ql", M.restore_last, { desc = "Restore last session" })

return M
