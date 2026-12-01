-- Statusline: hand-written, one line for the whole screen (laststatus=3). File paths and
-- breadcrumbs are in each window's winbar (dropbar), so this line shows the mode, git,
-- diagnostics, and anything unusual about the current buffer or the config.
--
--  NORMAL │  main +3 ~1 -2 │  2  1      REC @q  fmt off  spell  latin1  [3/12]  pyright 40%  │ 42:7 │ 63%
--
-- The items in the middle only appear when they apply. Colours are the Stl* groups in
-- colors/stevim.lua. A `%#Group#` item is drawn over StatusLine, not over the section it
-- sits in, so coloured text inside the git section needs a group that carries that
-- section's background (StlAdded, StlChanged, StlRemoved).
local M = {}

-- Label and colour group for each mode code from nvim_get_mode() (\22 is CTRL-V, \19 CTRL-S)
local modes = {
	n = { "NORMAL", "Normal" },
	no = { "O-PENDING", "Normal" },
	v = { "VISUAL", "Visual" },
	V = { "V-LINE", "Visual" },
	["\22"] = { "V-BLOCK", "Visual" },
	s = { "SELECT", "Visual" },
	S = { "S-LINE", "Visual" },
	["\19"] = { "S-BLOCK", "Visual" },
	i = { "INSERT", "Insert" },
	R = { "REPLACE", "Replace" },
	c = { "COMMAND", "Command" },
	r = { "PROMPT", "Command" },
	["!"] = { "SHELL", "Terminal" },
	t = { "TERMINAL", "Terminal" },
}

local function mode()
	local m = vim.api.nvim_get_mode().mode
	local entry = modes[m] or modes[m:sub(1, 2)] or modes[m:sub(1, 1)] or { m, "Normal" }
	return entry[1], "%#StlMode" .. entry[2] .. "#"
end

-- % is special in a statusline, so text that may contain one (a branch name) doubles it
local function esc(s)
	return (s:gsub("%%", "%%%%"))
end

-- Branch and diff counts, from the buffer variables gitsigns sets
local function git()
	local head = vim.b.gitsigns_head
	if not head or head == "" then
		return ""
	end
	local out = { "\u{e725} " .. esc(head) }
	local d = vim.b.gitsigns_status_dict or {}
	for _, part in ipairs({ { "added", "+", "Added" }, { "changed", "~", "Changed" }, { "removed", "-", "Removed" } }) do
		local n = d[part[1]]
		if n and n > 0 then
			out[#out + 1] = "%#Stl" .. part[3] .. "#" .. part[2] .. n .. "%#StlB#"
		end
	end
	return table.concat(out, " ")
end

-- Error, warning, info and hint counts, with the same icons as the sign column
local function diagnostics()
	local counts = vim.diagnostic.count(0)
	local signs = vim.diagnostic.config().signs
	signs = type(signs) == "table" and signs.text or {}
	local names = { "Error", "Warn", "Info", "Hint" }
	local out = {}
	for sev = 1, 4 do
		if counts[sev] then
			out[#out + 1] = ("%%#Diagnostic%s#%s %d"):format(
				names[sev],
				signs[sev] or names[sev]:sub(1, 1),
				counts[sev]
			)
		end
	end
	return #out > 0 and table.concat(out, " ") .. "%#StatusLine#" or ""
end

-- Language server progress: the latest percentage per server, cleared when it reports done
local progress = {}
vim.api.nvim_create_autocmd("LspProgress", {
	group = vim.api.nvim_create_augroup("stevim_statusline_lsp", { clear = true }),
	callback = function(ev)
		local value = ev.data.params.value
		local client = vim.lsp.get_client_by_id(ev.data.client_id)
		if not client or type(value) ~= "table" then
			return
		end
		progress[client.name] = value.kind ~= "end" and (value.percentage or 0) or nil
		vim.cmd.redrawstatus()
	end,
})

-- Search count ([3/12]) while the cursor is on a match. ui2 shows it in the command-line row,
-- which is hidden (cmdheight=0), so it lives here instead.
-- searchcount() scans the whole buffer, which is slow in big files. So it only runs when a
-- match starts at the cursor (a check limited to the current line), and the result is
-- reused until the pattern, the text or the cursor changes.
local last_key, last_count
local function search_count()
	local pat = vim.fn.getreg("/")
	if pat == "" then
		return nil
	end
	local row, col = unpack(vim.api.nvim_win_get_cursor(0))
	-- Search only this line. A stopline of 0 would mean no limit, hence the max().
	local ok, pos = pcall(vim.fn.searchpos, pat, "cnW", math.max(row, 1))
	if not ok or pos[1] ~= row or pos[2] ~= col + 1 then
		return nil
	end
	local key = table.concat({ pat, vim.api.nvim_get_current_buf(), vim.b.changedtick, row, col }, "\0")
	if key ~= last_key then
		local okc, sc = pcall(vim.fn.searchcount, { maxcount = 999, timeout = 50 })
		last_key, last_count = key, nil
		-- incomplete is 1 when counting timed out (show nothing) and 2 when it stopped at
		-- maxcount, where the numbers read maxcount + 1 (:help searchcount())
		if okc and sc.total > 0 and sc.incomplete ~= 1 then
			local function n(v)
				return v > sc.maxcount and (">" .. sc.maxcount) or tostring(v)
			end
			last_count = ("[%s/%s]"):format(n(sc.current), n(sc.total))
		end
	end
	return last_count
end

-- Things worth noticing because they aren't the usual state: recording a macro, format on
-- save off, spell on, an unusual encoding or line ending, search count, a busy buffer,
-- and language servers still starting up.
local function exceptions()
	local out = {}
	local reg = vim.fn.reg_recording()
	if reg ~= "" then
		out[#out + 1] = "%#StlRecording#REC @" .. reg .. "%#StatusLine#"
	end
	local fmt = package.loaded["plugins.formatting"]
	if type(fmt) == "table" and not fmt.autoformat_enabled(0) then
		out[#out + 1] = "%#StlNotice#fmt off%#StatusLine#"
	end
	if vim.wo.spell then
		out[#out + 1] = "spell"
	end
	local enc = vim.bo.fileencoding
	if enc ~= "" and enc ~= "utf-8" then
		out[#out + 1] = "%#StlNotice#" .. enc .. "%#StatusLine#"
	end
	if vim.bo.fileformat ~= "unix" then
		out[#out + 1] = "%#StlNotice#" .. vim.bo.fileformat .. "%#StatusLine#"
	end
	local count = search_count()
	if count then
		out[#out + 1] = count
	end
	if vim.bo.busy > 0 then
		out[#out + 1] = "◐"
	end
	for name, pct in pairs(progress) do
		out[#out + 1] = "%#StlProgress#" .. name .. " " .. pct .. "%%%#StatusLine#"
	end
	return table.concat(out, "  ")
end

-- Left: mode, git, diagnostics. Right: the exceptions above, a terminal's exit code,
-- line:column, and how far through the file you are.
function M.render()
	local name, mode_hl = mode()
	local left = { mode_hl, " ", name, " " }
	local g = git()
	left[#left + 1] = "%#StlB#" .. (g ~= "" and " " .. g .. " " or "")
	left[#left + 1] = "%#StatusLine# " .. diagnostics()
	local right = {
		exceptions(),
		" %{% v:lua.require('vim._core.util').term_exitcode() %}",
		"%#StlB# %l:%v ",
		mode_hl .. " %P ",
	}
	return table.concat(left) .. "%=" .. table.concat(right)
end

vim.o.laststatus = 3
vim.o.statusline = "%!v:lua.require'config.statusline'.render()"

-- Redraw for changes Neovim doesn't redraw the statusline for on its own
local group = vim.api.nvim_create_augroup("stevim_statusline", { clear = true })
local function redraw()
	vim.schedule(vim.cmd.redrawstatus) -- scheduled: reg_recording() only updates after RecordingLeave
end
vim.api.nvim_create_autocmd({ "ModeChanged", "RecordingEnter", "RecordingLeave" }, { group = group, callback = redraw })
-- gitsigns updates its counts without redrawing (gitsigns/status.lua)
vim.api.nvim_create_autocmd("User", { group = group, pattern = "GitSignsUpdate", callback = redraw })

return M
