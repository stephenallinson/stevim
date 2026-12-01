-- mini.surround on the s prefix, with Vim's verbs: a(dd), d(elete), c(hange).
-- (mini's default for change is `sr`; Stephen reads r as Vim's replace-a-character.)
--   saiw"   add " around inner word      (visual: select, then sa")
--   sd"     delete surrounding "         sdq / sdb  any quote / any bracket
--   sc"'    change " to '                scb]  any bracket -> []
--   saiwf   wrap in a function call (prompts for the name)
--   sf/sF   find surrounding right/left  sh  highlight it
--   ( adds inner spaces, ) doesn't.  n / l after the action = next / last (sdn").
-- Replaces Vim's own `s` (substitute a character); `cl` does the same.
require("config.pack").add({ "nvim-mini/mini.surround" })

require("mini.surround").setup({
	mappings = { replace = "sc" },
})

-- mini labels it "Replace surrounding"; keep the same mapping, relabel it for which-key.
local change = vim.fn.maparg("sc", "n", false, true)
change.desc = "Change surrounding"
vim.fn.mapset(change)
