-- Linting: nvim-lint, only for linters no language server already runs.
-- Not here on purpose: shellcheck (bashls runs it) and ruff (the ruff language server lints).
-- Compound filetypes fall back to their parts (yaml.docker-compose gets yamllint).
require("config.pack").add({ "mfussenegger/nvim-lint" })

local lint = require("lint")

lint.linters_by_ft = {
	fish = { "fish" }, -- fish -n syntax check
	go = { "golangcilint" },
	yaml = { "yamllint" },
}

-- On open and save: every linter. FileType rather than BufReadPost: this autocmd is created
-- before filetype detection's, so on BufReadPost the filetype is still empty.
local group = vim.api.nvim_create_augroup("stevim_lint", { clear = true })
vim.api.nvim_create_autocmd({ "FileType", "BufWritePost" }, {
	group = group,
	callback = function()
		lint.try_lint()
	end,
})
-- On leaving insert mode: only linters that read the unsaved buffer (stdin). fish and
-- golangci-lint read the file on disk, so they'd just re-lint the last save.
vim.api.nvim_create_autocmd("InsertLeave", {
	group = group,
	callback = function()
		lint.try_lint(nil, { filter = "stdin" })
	end,
})
