-- Where am I in the code:
--   dropbar             winbar per window: full path, then treesitter scopes (function > if > for)
--   treesitter-context  pins up to 3 enclosing lines to the top while scrolling deep code
--   <leader>;  pick a crumb    [;  start of current scope    ];  select next scope
--   <leader>ut toggle pinned context
require("config.pack").add({ "Bekaboo/dropbar.nvim", "nvim-treesitter/nvim-treesitter-context" })

local sources = require("dropbar.sources")

require("dropbar").setup({
	bar = {
		-- Treesitter before LSP: LSP symbols stop at functions; treesitter also has if/for blocks.
		sources = function(buf)
			if vim.bo[buf].ft == "markdown" then
				return { sources.path, sources.markdown }
			end
			if vim.bo[buf].buftype == "terminal" then
				return { sources.terminal }
			end
			return { sources.path, require("dropbar.utils").source.fallback({ sources.treesitter, sources.lsp }) }
		end,
	},
	sources = {
		path = {
			-- Relative to the working directory; files elsewhere in home start after ~
			-- (.config > qtile > config.py) instead of home > stephen > ...
			relative_to = function(buf, win)
				local ok, cwd = pcall(vim.fn.getcwd, win)
				cwd = ok and cwd or vim.fn.getcwd()
				local file = vim.api.nvim_buf_get_name(buf)
				if file == "" or vim.startswith(file, cwd .. "/") then
					return cwd
				end
				local home = vim.env.HOME
				return vim.startswith(file, home .. "/") and home or "/"
			end,
		},
		treesitter = {
			-- Scopes only. The defaults also include values (arrays, numbers, calls...),
			-- which is what makes a winbar long and noisy.
			valid_types = {
				"block_mapping_pair", -- YAML keys
				"pair", -- JSON keys
				"table", -- TOML tables
				"class",
				"struct",
				"interface",
				"enum",
				"function",
				"method",
				"if_statement",
				"for_statement",
				"while_statement",
				"switch_statement",
				"case_statement",
				"try_statement",
				"with_statement",
			},
		},
	},
})

local api = require("dropbar.api")
vim.keymap.set("n", "<leader>;", api.pick, { desc = "Pick breadcrumb" })
vim.keymap.set("n", "[;", api.goto_context_start, { desc = "Start of current scope" })
vim.keymap.set("n", "];", api.select_next_context, { desc = "Select next scope" })

local context = require("treesitter-context")
context.setup({
	max_lines = 3, -- never more than 3 pinned lines...
	trim_scope = "outer", -- ...keeping the innermost ones
	multiline_threshold = 1, -- one line per scope, even for multi-line signatures
})
vim.keymap.set("n", "<leader>ut", function()
	context.toggle()
	vim.notify("Pinned context: " .. (context.enabled() and "on" or "off"))
end, { desc = "Toggle pinned context" })
