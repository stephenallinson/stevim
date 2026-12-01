-- Linting: nvim-lint, only for linters no language server already runs.
-- Not here on purpose: shellcheck (bashls runs it) and ruff (the ruff language server lints).
-- Compound filetypes fall back to their parts (yaml.docker-compose gets yamllint).
require("config.pack").add({ "mfussenegger/nvim-lint" })

local lint = require("lint")

-- yamllint: our rules (tools/yamllint.yaml: no `---` demand, `on:` allowed, no line limit)
-- unless the project has its own .yamllint, which yamllint checks before this variable.
vim.env.YAMLLINT_CONFIG_FILE = vim.fn.stdpath("config") .. "/tools/yamllint.yaml"
-- yamllint looks for .yamllint upward from its working directory, which would be Neovim's
-- cwd; run it from the file's folder so a project's config is found from anywhere.
local yamllint = lint.linters.yamllint --[[@as lint.Linter]]
lint.linters.yamllint = function()
	return vim.tbl_extend("force", yamllint, { cwd = vim.fn.expand("%:p:h") })
end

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
