-- Formatting: conform.nvim, format on save (LSP formatting as fallback).
--   <leader>cf  format now          <leader>uf  toggle format-on-save (global)
--   <leader>uF  toggle for this buffer
-- Compound filetypes fall back to their parts (yaml.docker-compose uses yaml's formatter).
require("config.pack").add({ "stevearc/conform.nvim" })

local conform = require("conform")

-- Format on save is on unless turned off: a buffer setting beats the global one.
local function autoformat_enabled(buf)
	if vim.b[buf].autoformat ~= nil then
		return vim.b[buf].autoformat
	end
	return vim.g.autoformat ~= false
end

conform.setup({
	formatters_by_ft = {
		bash = { "shfmt" },
		fish = { "fish_indent" },
		go = { "goimports-reviser", "golines", "gofmt", "gofumpt" },
		lua = { "stylua" },
		-- Format and sort imports only (I001). No ruff --fix on save: it deletes imports you
		-- haven't used yet. Clean up deliberately with gra -> Ruff: Fix all / Remove unused import.
		python = { "ruff_format", "ruff_organize_imports" },
		sh = { "shfmt" },
		toml = { "taplo" },
		yaml = { "yamlfix" },
	},
	default_format_opts = { lsp_format = "fallback", timeout_ms = 3000 },
	format_on_save = function(buf)
		return autoformat_enabled(buf) and {} or nil
	end,
})

-- gq uses conform too
vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"

vim.keymap.set({ "n", "x" }, "<leader>cf", function()
	conform.format()
end, { desc = "Format" })

vim.keymap.set("n", "<leader>uf", function()
	vim.g.autoformat = vim.g.autoformat == false
	vim.notify("Format on save (global): " .. (vim.g.autoformat and "on" or "off"))
end, { desc = "Toggle format on save (global)" })
vim.keymap.set("n", "<leader>uF", function()
	vim.b.autoformat = not autoformat_enabled(0)
	vim.notify("Format on save (buffer): " .. (vim.b.autoformat and "on" or "off"))
end, { desc = "Toggle format on save (buffer)" })

-- The statusline reads this to show "fmt off".
return { autoformat_enabled = autoformat_enabled }
