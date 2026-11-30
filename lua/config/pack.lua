-- vim.pack setup: build hooks and a helper for adding plugins.
-- Plugins are pinned in nvim-pack-lock.json. Update monthly, on purpose:
--   :lua vim.pack.update()              review in the new tab, :write to apply, :quit to cancel
--   :lua vim.pack.update(nil, { offline = true })   just show the current state
-- Then commit nvim-pack-lock.json. See :help vim.pack.

-- Build steps after install/update. Defined before any vim.pack.add() so they also
-- run when plugins are installed from the lockfile on a new machine.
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

--- Add plugins from GitHub. Each item is "owner/repo" or a vim.pack.Spec with `src = "owner/repo"`.
--- Installs without the confirmation prompt: plugins only get added by editing this config.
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
