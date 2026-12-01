-- vim-tmux-navigator: <C-h/j/k/l> move between Neovim splits and tmux panes alike,
-- <C-\> goes to the previous one. The plugin's default mappings are exactly these;
-- the tmux side is the tpm plugin in ~/.tmux.conf (it detects the `nvim` process, so `sv` works).
-- Outside tmux the keys just move between splits.
require("config.pack").add({ "christoomey/vim-tmux-navigator" })
