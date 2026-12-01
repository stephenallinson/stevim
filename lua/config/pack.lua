-- Plugin management with vim.pack: build steps, and a helper for adding plugins.
-- Every plugin is pinned in nvim-pack-lock.json. Update once a month, on purpose:
--   :lua vim.pack.update()   review the changes in the new tab; :write applies, :quit cancels
--   :lua vim.pack.update(nil, { offline = true })   only show what is installed
-- Then run scripts/smoke and commit nvim-pack-lock.json. See :help vim.pack.

-- Build steps after a plugin is installed or updated. Defined before any vim.pack.add(), so
-- they also run when a new machine installs everything from the lockfile.
vim.api.nvim_create_autocmd("PackChanged", {
	group = vim.api.nvim_create_augroup("stevim_pack_build", { clear = true }),
	callback = function(ev)
		local name, kind = ev.data.spec.name, ev.data.kind
		if kind ~= "install" and kind ~= "update" then
			return
		end
		if name == "nvim-treesitter" then
			-- Parsers must match the plugin version, so update them together.
			if not ev.data.active then
				vim.cmd.packadd("nvim-treesitter")
			end
			vim.cmd("TSUpdate")
		end
	end,
})

local M = {}

--- Add plugins from GitHub. Each item is "owner/repo" or a vim.pack.Spec with src = "owner/repo".
--- Skips vim.pack's confirmation prompt: plugins are only ever added by editing this config.
---@param specs (string|vim.pack.Spec)[]
function M.add(specs)
	local full = {}
	for _, spec in ipairs(specs) do
		if type(spec) == "string" then
			spec = { src = spec }
		end
		full[#full + 1] = vim.tbl_extend("force", spec, { src = "https://github.com/" .. spec.src })
	end
	vim.pack.add(full, { confirm = false })
end

return M
