-- Flexoki palette (https://stephango.com/flexoki), as used by colors/stevim.lua.
-- Names follow the old onedark/tokyonight mapping so existing notes still make sense.
local M = {
	black = "#100f0f",
	bg0 = "#1c1b1a",
	bg1 = "#31353f",
	bg2 = "#393f4a",
	bg3 = "#3b3f4c",
	bg_d = "#21252b",
	bg9 = "#282726",
	fg = "#cecdc3",
	grey = "#575653",
	light_grey = "#878580",
	purple = "#8b7ec8",
	green = "#879a39",
	orange = "#da702c",
	blue = "#4385be",
	yellow = "#d0a215",
	cyan = "#3aa99f",
	red = "#d14d41",
	dark_cyan = "#24837b",
	dark_red = "#af3029",
	dark_yellow = "#ad8301",
	dark_purple = "#5e409d",
	dark_blue = "#205ea6", -- todo-comments TODO (Flexoki blue-600, as in LazyVim)
	magenta = "#a02f6f", -- todo-comments TEST (Flexoki magenta-600)
	diff_add = "#31392b",
	diff_delete = "#382b2c",
	diff_change = "#1c3448",
	diff_text = "#2c5372",
}

-- Terminal colours 0-15
M.terminal = {
	M.black,
	M.red,
	M.green,
	M.yellow,
	M.blue,
	M.purple,
	M.cyan,
	M.fg,
	M.grey,
	M.red,
	M.green,
	M.yellow,
	M.blue,
	M.purple,
	M.cyan,
	M.fg,
}
return M
