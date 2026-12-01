-- LSP: Neovim's built-in client (vim.lsp.config / vim.lsp.enable).
-- nvim-lspconfig supplies server configs; Mason installs servers and tools (no auto-update,
-- update during the monthly update with :MasonToolsUpdate).
-- Keymaps are Neovim's defaults (:help lsp-defaults): grr references, grn rename,
-- gra code action, gri implementation, grt type definition, gO symbols, K hover.
-- Only addition: gd = go to definition.
require("config.pack").add({
	"mason-org/mason.nvim",
	"WhoIsSethDaniel/mason-tool-installer.nvim",
	"neovim/nvim-lspconfig",
})

require("mason").setup() -- also puts Mason's bin dir on PATH, for conform and nvim-lint

require("mason-tool-installer").setup({
	ensure_installed = {
		-- Language servers
		"bash-language-server",
		"docker-compose-language-service",
		"dockerfile-language-server",
		"gopls",
		"harper-ls", -- spelling and grammar: markdown, git commits, plain text
		"lua-language-server",
		"pyright",
		"ruff", -- also the Python formatter and linter
		"taplo", -- TOML; also the formatter
		-- Formatters and linters (used by conform and nvim-lint)
		"gofumpt",
		"goimports",
		"goimports-reviser",
		"golangci-lint",
		"golines",
		"shellcheck",
		"shfmt",
		"stylua",
		"yamlfix",
		"yamllint",
	},
	auto_update = false,
	run_on_start = true, -- installs anything missing; never updates
	integrations = { ["mason-lspconfig"] = false, ["mason-null-ls"] = false, ["mason-nvim-dap"] = false },
})

-- Spell checking: Harper, in Canadian English, for prose only: markdown, git commits and
-- plain text (code comments gave ~150 hints per file, mostly jargon). Shows as hints.
-- Add a word with gra -> "Add to user dictionary"; the dictionary is spell/harper.txt in
-- this repo (seeded from Vim's spell/en.utf-8.add).
-- Off: SentenceCapitalization (Harper's docs call it a hair-trigger for programmers),
-- ExpandConfiguration ("use configuration instead of config") and UseTitleCase (Stephen's
-- headings are sentence case).
-- Harper can't skip acronyms or CamelCase names, so its spelling hints are filtered here:
-- a flagged word with a digit (EC2, S3), in all capitals (AMI, SSO) or with a capital
-- after the first letter (AgcoBaleLink, iStore) is taken as deliberate and not shown.
-- Plain capitalised names (Porthos) still need the dictionary. Grammar hints are untouched.
local function deliberate(word)
	return word:find("%d") ~= nil or (#word > 1 and word:upper() == word) or word:sub(2):find("%u") ~= nil
end

vim.lsp.config("harper_ls", {
	filetypes = { "markdown", "gitcommit", "text" },
	handlers = {
		["textDocument/publishDiagnostics"] = function(err, result, ctx)
			if result and result.diagnostics then
				result.diagnostics = vim.tbl_filter(function(d)
					local word = d.code == "SpellCheck" and d.message:match("`([^`]+)`")
					return not (word and deliberate(word))
				end, result.diagnostics)
			end
			return vim.lsp.diagnostic.on_publish_diagnostics(err, result, ctx)
		end,
	},
	settings = {
		["harper-ls"] = {
			dialect = "Canadian",
			userDictPath = vim.fn.stdpath("config") .. "/spell/harper.txt",
			linters = { SentenceCapitalization = false, ExpandConfiguration = false, UseTitleCase = false },
		},
	},
})

vim.lsp.enable({
	"bashls",
	"docker_compose_language_service",
	"dockerls",
	"gopls",
	"harper_ls",
	"lua_ls",
	"pyright",
	"ruff",
	"taplo",
})

-- Diagnostics, matching LazyVim's look
local icon = { "\u{f057} ", "\u{f071} ", "\u{f05a} ", "\u{f0eb} " } -- error, warn, info, hint
vim.diagnostic.config({
	severity_sort = true,
	underline = true,
	update_in_insert = false,
	virtual_text = { spacing = 4, source = "if_many", prefix = "●" },
	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = icon[1],
			[vim.diagnostic.severity.WARN] = icon[2],
			[vim.diagnostic.severity.INFO] = icon[3],
			[vim.diagnostic.severity.HINT] = icon[4],
		},
	},
})

local lsp_group = vim.api.nvim_create_augroup("stevim_lsp", { clear = true })

vim.api.nvim_create_autocmd("LspAttach", {
	group = lsp_group,
	callback = function(ev)
		local client = vim.lsp.get_client_by_id(ev.data.client_id)
		if not client then
			return
		end
		-- pyright answers hover in Python; ruff's hover only repeats lint rules
		if client.name == "ruff" then
			client.server_capabilities.hoverProvider = false
		end
		-- Only for servers that can answer it: Harper attaches to plain markdown and can't,
		-- and then Vim's own gd is the better key. Obsidian's server can (links in the vault).
		if client:supports_method("textDocument/definition", ev.buf) then
			vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = ev.buf, desc = "Go to definition" })
		end
	end,
})

-- When the last server that can answer gd leaves the buffer, give gd back to Vim.
vim.api.nvim_create_autocmd("LspDetach", {
	group = lsp_group,
	callback = function(ev)
		for _, c in ipairs(vim.lsp.get_clients({ bufnr = ev.buf })) do
			if c.id ~= ev.data.client_id and c:supports_method("textDocument/definition", ev.buf) then
				return
			end
		end
		for _, m in ipairs(vim.api.nvim_buf_get_keymap(ev.buf, "n")) do
			if m.lhs == "gd" and m.callback == vim.lsp.buf.definition then -- ours, not a replacement
				vim.keymap.del("n", "gd", { buffer = ev.buf })
			end
		end
	end,
})
