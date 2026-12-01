-- Messages and the command line: Neovim 0.12's ui2 (:help ui2). Still marked experimental,
-- but part of Neovim itself.
-- - No "Press ENTER" prompts. Long output collapses to a [+N] marker; g< shows all of it,
--   and :messages opens as an ordinary buffer.
-- - Messages appear in a small window in the bottom-right that fades after 4 seconds.
-- - The command line only appears while you type : or / (cmdheight=0), so the statusline
--   is the last line. The search count ([3/12]) is on the statusline for the same reason.
require("vim._core.ui2").enable({
	msg = { targets = "msg" },
})
vim.o.cmdheight = 0
