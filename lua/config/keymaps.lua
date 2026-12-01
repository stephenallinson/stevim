-- Keymaps that don't belong to a plugin. Plugin keys live in that plugin's file.
local map = vim.keymap.set

-- Long-standing habits, carried over from the old config
map("n", "U", "<C-r>", { desc = "Redo" })
map("n", "<C-a>", "ggVG", { desc = "Select all" })
-- <C-c> leaves insert mode like <Esc>; on its own it skips InsertLeave (:help i_CTRL-C)
map("i", "<C-c>", "<Esc>")
map("n", "<C-s>", "<cmd>update<CR>", { desc = "Save" })
map("n", "Q", "<nop>") -- no accidental Ex mode

-- j/k move by visual line, unless given a count (so relative jumps like 5j still work)
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })

-- Keep the cursor in the middle of the screen when jumping
map("n", "<C-d>", "<C-d>zz")
map("n", "<C-u>", "<C-u>zz")
map("n", "n", "nzzzv")
map("n", "N", "Nzzzv")

-- Visual mode: J/K move the selected lines, < and > keep the selection, and pasting over a
-- selection keeps what you copied
map("v", "J", ":m '>+1<CR>gv=gv", { silent = true, desc = "Move lines down" })
map("v", "K", ":m '<-2<CR>gv=gv", { silent = true, desc = "Move lines up" })
map("v", "<", "<gv")
map("v", ">", ">gv")
map("x", "p", "P", { desc = "Paste without yanking the replaced text" })
-- With clipboard=unnamedplus every delete overwrites the clipboard. Small edits shouldn't:
-- x/X and c (cc, ciw, cw, C...) use the black hole register. y yanks and d still cuts.
map("n", "x", '"_x', { desc = "Delete char (keep clipboard)" })
map("n", "X", '"_X', { desc = "Delete char before (keep clipboard)" })
map({ "n", "x" }, "c", '"_c', { desc = "Change (keep clipboard)" })
map({ "n", "x" }, "C", '"_C', { desc = "Change to end (keep clipboard)" })

-- F10/F11 outdent/indent the current line or selection
map("n", "<F10>", "<<")
map("n", "<F11>", ">>")
map("v", "<F10>", "<gv")
map("v", "<F11>", ">gv")

-- Buffers and windows. Quickfix and location lists use Neovim's own ]q [q ]l [l.
map("n", "<Backspace>", "<cmd>bprevious<CR>", { desc = "Previous buffer" })
map("n", "<F12>", "<cmd>bnext<CR>", { desc = "Next buffer" })
-- <M-Tab> switches back and forth with the most recent file (Vim's alternate file,
-- same as CTRL-^), from insert mode too
map({ "n", "i" }, "<M-Tab>", "<cmd>buffer #<CR>", { desc = "Most recent file" })
-- Arrow keys move between windows
map("n", "<Up>", "<C-w><Up>")
map("n", "<Down>", "<C-w><Down>")
map("n", "<Left>", "<C-w><Left>")
map("n", "<Right>", "<C-w><Right>")

-- Leader keys, grouped as in LazyVim: s = search, u = toggles, t = terminal
-- <leader>sr starts :%s on the word under the cursor, ready to type the replacement
map("n", "<leader>sr", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], { desc = "Replace word under cursor" })
map("n", "<leader>us", function()
	vim.wo.spell = not vim.wo.spell
	vim.notify("Spell " .. (vim.wo.spell and "on" or "off"))
end, { desc = "Toggle spelling" })
-- Neovim 0.12's built-in undo tree (:help package-undotree): moving in it rewinds the file
map("n", "<leader>uu", function()
	vim.cmd.packadd("nvim.undotree")
	require("undotree").open()
end, { desc = "Toggle undo tree" })
-- Make the current file executable. chmod gets the path as one argument, without a shell,
-- so spaces and ; in file names are safe.
map("n", "<leader>X", function()
	local file = vim.api.nvim_buf_get_name(0)
	if file == "" then
		return vim.notify("No file to make executable", vim.log.levels.WARN)
	end
	local result = vim.system({ "chmod", "+x", "--", file }, { text = true }):wait()
	if result.code ~= 0 then
		vim.notify("chmod failed: " .. vim.trim(result.stderr), vim.log.levels.ERROR)
	else
		vim.notify("Executable: " .. vim.fn.fnamemodify(file, ":~:."))
	end
end, { desc = "Make file executable" })
-- A 12-line terminal across the bottom of the screen
map("n", "<leader>ts", function()
	vim.cmd.new()
	vim.cmd.wincmd("J")
	vim.api.nvim_win_set_height(0, 12)
	vim.wo.winfixheight = true
	vim.cmd.term()
end, { desc = "Terminal split" })
