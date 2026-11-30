local function augroup(name)
	return vim.api.nvim_create_augroup("stevim_" .. name, { clear = true })
end
local autocmd = vim.api.nvim_create_autocmd

-- New lines don't continue comments (runs after ftplugins, which would re-add it)
autocmd("BufWinEnter", {
	group = augroup("no_comment_continuation"),
	callback = function()
		vim.opt_local.formatoptions:remove({ "c", "r", "o" })
	end,
})

-- q closes utility windows
autocmd("FileType", {
	group = augroup("q_to_close"),
	pattern = { "checkhealth", "git", "help", "lspinfo", "man", "qf", "query", "startuptime" },
	callback = function(ev)
		vim.bo[ev.buf].buflisted = false
		vim.keymap.set("n", "q", "<cmd>close!<CR>", { buffer = ev.buf, silent = true })
	end,
})

-- Quickfix list: Enter jumps to the entry and closes the list (q closes without jumping)
autocmd("FileType", {
	group = augroup("quickfix_enter"),
	pattern = "qf",
	callback = function(ev)
		vim.keymap.set("n", "<CR>", "<CR><cmd>cclose<CR>", { buffer = ev.buf, desc = "Jump and close list" })
	end,
})

-- Close the command-line window (q:) straight away; it usually opens from a typo of :q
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

-- Prose settings for markdown and commit messages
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

-- Save markdown when leaving the buffer or when Neovim loses focus (works with obsidian-sync)
autocmd({ "BufLeave", "FocusLost" }, {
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

-- Show quotes in JSON
autocmd("FileType", {
	group = augroup("json_conceal"),
	pattern = { "json", "jsonc", "json5" },
	callback = function()
		vim.opt_local.conceallevel = 0
	end,
})

-- Terminal buffers: no line numbers, <Esc><Esc> leaves terminal mode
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

-- Kill terminal buffers on quit, so :qa doesn't stop to ask about them
autocmd("QuitPre", {
	group = augroup("close_terminals"),
	callback = function()
		for _, buf in ipairs(vim.api.nvim_list_bufs()) do
			if vim.bo[buf].buftype == "terminal" then
				vim.api.nvim_buf_delete(buf, { force = true })
			end
		end
	end,
})
