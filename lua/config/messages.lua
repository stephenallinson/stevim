-- Messages and command line: Neovim 0.12's ui2 (:help ui2), experimental but core.
-- No "Press ENTER" prompts: long messages collapse to a [+N] marker; g< shows them all
-- (:messages opens as a normal buffer). Messages appear in a small window in the
-- bottom-right that fades after 4 s. The command line stays at the bottom and appears
-- when you type : or / (cmdheight=0; the statusline is the last line otherwise).
require("vim._core.ui2").enable({
	msg = { targets = "msg" },
})
vim.o.cmdheight = 0
