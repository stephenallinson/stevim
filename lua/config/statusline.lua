-- Statusline: hand-written, one global line (laststatus=3). The file path and breadcrumbs
-- live in each window's winbar (dropbar), so this line is for mode, git, diagnostics and
-- anything unusual about the buffer or the config.
--
--  NORMAL │  main +3 ~1 -2 │  2  1      REC @q  fmt off  spell  latin1  [3/12]  pyright 40%  │ 42:7 │ 63%
--
-- Exceptions only appear when they apply. Colours: Stl* groups in colors/stevim.lua.
-- `%#Grp#` draws over StatusLine, not over the previous group, so a coloured item inside
-- the git section needs its own group with the section background (StlAdded etc.).
local M = {}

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

local function esc(s)
	return (s:gsub("%%", "%%%%"))
end

-- Branch and diff counts, from gitsigns' buffer variables (empty until gitsigns is in).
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

-- Error/warning/info/hint counts, using the same icons as the sign column.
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

-- LSP progress: latest report per client, cleared when the server says it's done.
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

-- Search count ([3/12]) while the cursor is on a match. ui2 puts it in the cmdline row,
-- which is hidden (cmdheight=0), so it lives here (ui2/messages.lua, kind search_count).
-- searchcount() scans the whole buffer, so: only call it when a match starts at the cursor
-- (checked on the current line only), and reuse the result until pattern, text or cursor change.
local last_key, last_count
local function search_count()
	local pat = vim.fn.getreg("/")
	if pat == "" then
		return nil
	end
	local row, col = unpack(vim.api.nvim_win_get_cursor(0))
	-- stopline = this line (0 would mean no limit, so never pass it)
	local ok, pos = pcall(vim.fn.searchpos, pat, "cnW", math.max(row, 1))
	if not ok or pos[1] ~= row or pos[2] ~= col + 1 then
		return nil
	end
	local key = table.concat({ pat, vim.api.nvim_get_current_buf(), vim.b.changedtick, row, col }, "\0")
	if key ~= last_key then
		local okc, sc = pcall(vim.fn.searchcount, { maxcount = 999, timeout = 50 })
		last_key, last_count = key, nil
		-- incomplete: 1 = timed out (show nothing), 2 = stopped at maxcount, where the numbers
		-- read maxcount + 1 (:help searchcount())
		if okc and sc.total > 0 and sc.incomplete ~= 1 then
			local function n(v)
				return v > sc.maxcount and (">" .. sc.maxcount) or tostring(v)
			end
			last_count = ("[%s/%s]"):format(n(sc.current), n(sc.total))
		end
	end
	return last_count
end

-- Things worth noticing because they're not the usual state.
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

-- Redraw on changes the statusline doesn't otherwise notice.
local group = vim.api.nvim_create_augroup("stevim_statusline", { clear = true })
local function redraw()
	vim.schedule(vim.cmd.redrawstatus) -- reg_recording() updates after RecordingLeave
end
vim.api.nvim_create_autocmd({ "ModeChanged", "RecordingEnter", "RecordingLeave" }, { group = group, callback = redraw })
-- gitsigns updates its counts without redrawing (gitsigns/status.lua)
vim.api.nvim_create_autocmd("User", { group = group, pattern = "GitSignsUpdate", callback = redraw })

return M
