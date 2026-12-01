-- Autocommands that don't belong to a plugin. Groups are named stevim_<name>, so
-- :autocmd stevim_<name> shows one of them.
local function augroup(name)
	return vim.api.nvim_create_augroup("stevim_" .. name, { clear = true })
end
local autocmd = vim.api.nvim_create_autocmd

-- Enter or o on a comment line doesn't start another comment. Runs on BufWinEnter because
-- filetype plugins would otherwise switch it back on.
autocmd("BufWinEnter", {
	group = augroup("no_comment_continuation"),
	callback = function()
		vim.opt_local.formatoptions:remove({ "c", "r", "o" })
	end,
})

-- q closes help, man pages, checkhealth and similar windows; they stay out of the buffer list
autocmd("FileType", {
	group = augroup("q_to_close"),
	pattern = { "checkhealth", "git", "help", "lspinfo", "man", "qf", "query", "startuptime" },
	callback = function(ev)
		vim.bo[ev.buf].buflisted = false
		vim.keymap.set("n", "q", "<cmd>close!<CR>", { buffer = ev.buf, silent = true })
	end,
})

-- Quickfix and location lists: Enter jumps to the entry and closes the list (q closes without
-- jumping). Both use the qf filetype; a location list needs :lclose, not :cclose.
autocmd("FileType", {
	group = augroup("quickfix_enter"),
	pattern = "qf",
	callback = function(ev)
		local is_loclist = vim.fn.getwininfo(vim.api.nvim_get_current_win())[1].loclist == 1
		local close = is_loclist and "lclose" or "cclose"
		vim.keymap.set("n", "<CR>", "<CR><cmd>" .. close .. "<CR>", { buffer = ev.buf, desc = "Jump and close list" })
	end,
})

-- Close the command-line window (q:) straight away: it is almost always a mistyped :q
autocmd("CmdwinEnter", {
	group = augroup("close_cmdwin"),
	command = "quit",
})

-- Equalise splits in every tab when the terminal is resized, then return to the current tab
autocmd("VimResized", {
	group = augroup("resize_splits"),
	callback = function()
		local tab = vim.fn.tabpagenr()
		vim.cmd("tabdo wincmd =")
		vim.cmd("tabnext " .. tab)
	end,
})

-- Reload files changed outside Neovim
autocmd({ "FocusGained", "TermClose", "TermLeave", "BufWinEnter" }, {
	group = augroup("checktime"),
	callback = function()
		if vim.o.buftype ~= "nofile" then
			vim.cmd("checktime")
		end
	end,
})

-- Briefly highlight yanked text
autocmd("TextYankPost", {
	group = augroup("highlight_yank"),
	callback = function()
		vim.hl.on_yank()
	end,
})

-- Markdown and commit messages: wrap at word boundaries, hide markup, no line-length guide
autocmd("FileType", {
	group = augroup("prose"),
	pattern = { "gitcommit", "markdown" },
	callback = function()
		local o = vim.opt_local
		o.wrap = true
		o.linebreak = true
		o.conceallevel = 2
		o.colorcolumn = ""
	end,
})

-- Save markdown when Neovim loses focus, so Obsidian Sync picks up the change. Not on BufLeave:
-- that also fires on :q! and :bd!, and would save changes you meant to throw away.
autocmd("FocusLost", {
	group = augroup("markdown_autosave"),
	pattern = "*.md",
	callback = function()
		if vim.bo.modified and not vim.bo.readonly and vim.fn.expand("%") ~= "" and vim.bo.buftype == "" then
			vim.cmd("silent update")
		end
	end,
})

-- Reopen files at the last cursor position, centred (like zz)
autocmd("BufReadPost", {
	group = augroup("restore_cursor"),
	callback = function(ev)
		if vim.bo[ev.buf].filetype == "gitcommit" then
			return
		end
		local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
		if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(ev.buf) then
			if pcall(vim.api.nvim_win_set_cursor, 0, mark) then
				vim.cmd("normal! zz")
			end
		end
	end,
})

-- JSON: show the quotes, which conceal would otherwise hide
autocmd("FileType", {
	group = augroup("json_conceal"),
	pattern = { "json", "jsonc", "json5" },
	callback = function()
		vim.opt_local.conceallevel = 0
	end,
})

-- Terminal windows: no line numbers, and <Esc><Esc> returns to normal mode
autocmd("TermOpen", {
	group = augroup("terminal"),
	callback = function(ev)
		local o = vim.opt_local
		o.number = false
		o.relativenumber = false
		o.scrolloff = 0
		vim.keymap.set("t", "<Esc><Esc>", [[<C-\><C-n>]], { buffer = ev.buf })
	end,
})
