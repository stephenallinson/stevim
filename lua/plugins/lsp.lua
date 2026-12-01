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
		"docker-language-server", -- Docker's: compose files, plus extras for Dockerfiles
		"dockerfile-language-server", -- dockerls: Dockerfile completion and formatting
		"gopls",
		"harper-ls", -- spelling and grammar: markdown, git commits, plain text
		"lua-language-server",
		"pyright",
		"ruff", -- also the Python formatter and linter
		"taplo", -- TOML; also the formatter
		"yaml-language-server", -- plain YAML (schemas from SchemaStore)
		-- Formatters and linters (used by conform and nvim-lint)
		"gofumpt",
		"goimports",
		"goimports-reviser",
		"golangci-lint",
		"golines",
		"shellcheck",
		"shfmt",
		"stylua",
		"yamlfmt",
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
-- Harper can't skip acronyms, device names or lowercase names, so its spelling hints are
-- filtered here. A flagged word is taken as deliberate, and not shown, when it or the whole
-- name around it (joined by - _ .) has a digit (EC2, rpi-osprey-next06), is all capitals
-- (AMI) or has a capital after the first letter (JCASandbox, iStore). Hints whose only
-- correction is capitalisation (seymour -> Seymour, selma -> Selma) are dropped too.
-- Plain capitalised names (Porthos) still need the dictionary. Also dropped: "unnecessary
-- space" before a dotfile name (the .runner file). Other grammar hints are untouched.
local function deliberate(word)
	return word:find("%d") ~= nil or (#word > 1 and word:upper() == word) or word:sub(2):find("%u") ~= nil
end

local function intended(d, bufnr)
	if (d.code ~= "SpellCheck" and d.code ~= "Spaces") or not vim.api.nvim_buf_is_loaded(bufnr) then
		return false
	end
	local r = d.range
	local line = vim.api.nvim_buf_get_lines(bufnr, r.start.line, r.start.line + 1, false)[1]
	if not line or r["end"].line ~= r.start.line then
		return false
	end
	local s = vim.str_byteindex(line, "utf-16", r.start.character, false) + 1
	local e = vim.str_byteindex(line, "utf-16", r["end"].character, false)
	if d.code == "Spaces" then
		-- "the .runner file": Harper reads the dot of a dotfile/extension as a full stop and
		-- reports the space before it. A letter right after the dot means it's a name.
		return line:sub(e + 1, e + 2):match("^%.[%w_]") ~= nil
	end
	local word = line:sub(s, e)
	while s > 1 and line:sub(s - 1, s - 1):match("[%w%-_%.]") do
		s = s - 1
	end
	while e < #line and line:sub(e + 1, e + 1):match("[%w%-_%.]") do
		e = e + 1
	end
	local name = line:sub(s, e):gsub("^[%-_%.]+", ""):gsub("[%-_%.]+$", "")
	local suggestion = d.message:match("`([^`]+)`")
	-- "Did you mean `Seymour`?" for seymour: same letters, different case. (Unknown words get
	-- "Did you mean to spell `word` this way?", where the backticks hold the word itself.)
	local case_only = suggestion ~= nil and suggestion ~= word and suggestion:lower() == word:lower()
	-- Harper often just says "spell `selma` this way?". If the word is lowercase and its
	-- capitalised form is in Vim's dictionary (Selma, London), it's a case complaint too.
	-- vim.spell.check works with 'spell' off; a real typo isn't known capitalised either.
	if not case_only and word:match("^%l") then
		case_only = #vim.spell.check(word:sub(1, 1):upper() .. word:sub(2)) == 0
	end
	return deliberate(word) or deliberate(name) or case_only
end

vim.lsp.config("harper_ls", {
	filetypes = { "markdown", "gitcommit", "text" },
	handlers = {
		["textDocument/publishDiagnostics"] = function(err, result, ctx)
			if result and result.diagnostics then
				local bufnr = vim.uri_to_bufnr(result.uri)
				result.diagnostics = vim.tbl_filter(function(d)
					return not intended(d, bufnr)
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

-- YAML: plain YAML and compose files get different tools (see PLAN.md, Phase 7a).
-- yamlls handles plain YAML only. On compose files Docker's server already checks the
-- compose schema, and two servers would report every problem twice.
-- Its formatter is off: conform runs yamlfmt (formatting.lua).
vim.lsp.config("yamlls", {
	filetypes = { "yaml", "yaml.gitlab", "yaml.helm-values" },
	settings = { yaml = { format = { enable = false } } },
	on_init = function() end, -- lspconfig's on_init forces the formatting capability back on
})

-- Docker's language server: compose files, plus Dockerfiles alongside dockerls (as its
-- README suggests). removeOverlappingIssues drops its warnings that dockerls already gives.
-- Telemetry is on by default (TELEMETRY.md), so it's turned off in both places it's read:
-- at startup (init_options), and in `docker.lsp` settings, which the server asks for again
-- later; an empty answer there switches telemetry back to "all" (telemetry/client.go).
vim.lsp.config("docker_language_server", {
	filetypes = { "dockerfile", "yaml.docker-compose" },
	init_options = {
		telemetry = "off",
		dockerfileExperimental = { removeOverlappingIssues = true },
	},
	settings = { docker = { lsp = { telemetry = "off" } } },
})

vim.lsp.enable({
	"bashls",
	"docker_language_server",
	"dockerls",
	"gopls",
	"harper_ls",
	"lua_ls",
	"pyright",
	"ruff",
	"taplo",
	"yamlls",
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
