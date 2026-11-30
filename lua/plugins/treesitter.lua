-- Treesitter: parsers and queries from nvim-treesitter (main branch, the rewrite).
-- Highlighting and incremental selection are built into Neovim; this plugin installs
-- parsers and supplies queries. Selection: in visual mode `an` grows, `in` shrinks.
-- Requires tree-sitter-cli (pacman) and a C compiler.
require("config.pack").add({ { src = "nvim-treesitter/nvim-treesitter", version = "main" } })

local ts = require("nvim-treesitter")

-- MVP languages, plus what Neovim and this config need. Others install on first use.
ts.install({
	"bash",
	"diff",
	"dockerfile",
	"fish",
	"git_config",
	"git_rebase",
	"gitcommit",
	"go",
	"gomod",
	"gosum",
	"gowork",
	"json",
	"lua",
	"luadoc",
	"markdown",
	"markdown_inline",
	"python",
	"query",
	"regex",
	"toml",
	"vim",
	"vimdoc",
	"yaml",
})

local function attach(buf, lang)
	if not vim.api.nvim_buf_is_valid(buf) or not vim.treesitter.language.add(lang) then
		return
	end
	vim.treesitter.start(buf, lang)
	-- Treesitter indentation (experimental upstream), only where the language has indent queries
	if vim.treesitter.query.get(lang, "indents") then
		vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
	end
end

local available = ts.get_available()
vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("stevim_treesitter", { clear = true }),
	callback = function(ev)
		local lang = vim.treesitter.language.get_lang(ev.match)
		if not lang then
			return
		end
		if vim.list_contains(ts.get_installed("parsers"), lang) or not vim.list_contains(available, lang) then
			attach(ev.buf, lang)
		else
			ts.install(lang):await(function()
				attach(ev.buf, lang)
			end)
		end
	end,
})
