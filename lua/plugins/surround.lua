-- mini.surround with its default keys (as in Stephen's LazyVim). Grammar: s + action + target.
--   saiw"   add " around inner word      (visual: select, then sa")
--   sd"     delete surrounding "         sdq / sdb  any quote / any bracket
--   sr"'    replace " with '             srb]  any bracket -> []
--   saiwf   wrap in a function call (prompts for the name)
--   sf/sF   find surrounding right/left  sh  highlight it
--   ( adds inner spaces, ) doesn't.  n / l after the action = next / last (sdn").
-- Replaces Vim's own `s` (substitute a character); `cl` does the same.
require("config.pack").add({ "nvim-mini/mini.surround" })

require("mini.surround").setup()
