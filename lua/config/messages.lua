-- Messages and the command line: Neovim 0.12's ui2 (:help ui2). Still marked experimental,
-- but part of Neovim itself.
-- Messages show in bottom left
-- Show full messages output: g<
-- :messages shows in a new buffer
require("vim._core.ui2").enable({
	msg = { targets = "msg" },
})
vim.o.cmdheight = 0
