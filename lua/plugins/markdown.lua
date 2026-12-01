-- Rendered markdown in the buffer: render-markdown, with Stephen's settings from LazyVim.
-- Renders in normal and command mode; insert mode shows the raw text. The line under the
-- cursor is shown raw too (anti_conceal). LSP hover docs (nofile buffers) render as well.
--   <leader>um  toggle rendering
-- Colours: RenderMarkdown* in colors/stevim.lua.
require("config.pack").add({ "MeanderingProgrammer/render-markdown.nvim" })

require("render-markdown").setup({
	debounce = 100,
	render_modes = { "n", "c" },
	anti_conceal = { enabled = true },
	heading = {
		position = "inline",
		width = "block",
		min_width = 88,
		sign = false,
		icons = { "󰝤 " },
	},
	bullet = {
		enabled = true,
		render_modes = false,
		icons = { "•" },
		ordered_icons = function(ctx)
			local value = vim.trim(ctx.value)
			local index = tonumber(value:sub(1, #value - 1))
			return ("%d."):format(index > 1 and index or ctx.index)
		end,
		left_pad = 0,
		right_pad = 0,
		highlight = "RenderMarkdownBullet",
		scope_highlight = {},
		scope_priority = nil,
	},
	quote = {
		enabled = true,
		icon = "▋",
		highlight = "RenderMarkdownInfo",
	},
	checkbox = {
		checked = { icon = "✔ " },
	},
	code = {
		enabled = true,
		sign = false,
		width = "full",
		min_width = 80,
		left_pad = 0,
		right_pad = 0,
	},
	pipe_table = {
		preset = "heavy",
		head = "RenderMarkdownTableRow",
		min_width = 12,
	},
	html = { enabled = false },
	latex = { enabled = false },
	overrides = {
		buflisted = {},
		buftype = {
			nofile = {
				render_modes = true,
				padding = { highlight = "NormalFloat" },
				sign = { enabled = false },
			},
		},
		filetype = {},
	},
})

vim.keymap.set("n", "<leader>um", function()
	require("render-markdown").toggle()
end, { desc = "Toggle markdown rendering" })
