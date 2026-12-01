# stevim

A personal Neovim config for Neovim 0.12, built on the built-in plugin manager
(`vim.pack`). It replaced a LazyVim setup and keeps its habits where they earned their
place, but leans on Neovim's own defaults wherever they exist.

- [What is stevim](#what-is-stevim)
- [Requirements](#requirements)
- [Fresh install](#fresh-install)
- [Common use](#common-use)
- [How to customize](#how-to-customize)
- [Updates: verification and changes](#updates-verification-and-changes)
- [Troubleshooting](#troubleshooting)
- [Credits](#credits)

## What is stevim

One person's daily editor for Python, Go, Lua, shell/fish, Docker/compose, YAML, TOML and
Markdown notes (Obsidian). About 25 plugins, each added only after it was missed.

- **Built-ins first.** Neovim's own LSP client and keymaps (`grr`, `grn`, `gra`, `K`, ...),
  `vim.pack`, the `ui2` message area, the built-in undo tree, a hand-written statusline.
- **Pinned.** Every plugin revision is in `nvim-pack-lock.json`, in git. Mason tools never
  auto-update. Updates happen once a month, on purpose, as a commit you can revert.
- **Tested.** `scripts/smoke` starts the config headless and fails on any error or message.

What it is not:

- **Not a distribution.** There's no options layer or extras system. You change it by
  editing the Lua files, which are short and commented.
- **No lazy-loading.** `vim.pack` loads everything at startup, and that's fast enough.
- **Nothing updates itself.** Not plugins, not language servers, not formatters.

`PLAN.md` holds the decisions behind all of this, with sources, plus a session log of
every change.

## Requirements

| Need | Why | Arch package |
|---|---|---|
| Neovim **0.12** or later | `vim.pack`, `ui2`, `vim.lsp.config` | `neovim` |
| git | `vim.pack` clones plugins | `git` |
| tree-sitter CLI **0.26.1+** (not from npm), a C compiler, `curl`, `tar` | nvim-treesitter builds parsers ([its requirements](https://github.com/nvim-treesitter/nvim-treesitter#requirements)) | `tree-sitter-cli` `gcc` `curl` `tar` |
| ripgrep, fd | picker grep and file search, todo search | `ripgrep` `fd` |
| A [Nerd Font](https://www.nerdfonts.com/), set in your terminal | icons everywhere | e.g. `ttf-jetbrains-mono-nerd` |
| Clipboard tool | `clipboard=unnamedplus`. Wayland: wl-clipboard (X11: xclip) | `wl-clipboard` |
| node + npm | Mason installs bash, Dockerfile, Python (pyright) and YAML servers with npm | `nodejs` `npm` |
| Go | Mason builds gopls, gofumpt, goimports, golines with `go install` | `go` |
| Python 3 (with venv) | Mason installs yamllint with pip | `python` |
| `unzip`, `gzip` | Mason unpacks GitHub release downloads | `unzip` `gzip` |
| Optional: fish | fish syntax check and `fish_indent` formatting | `fish` |
| Optional: Ghostty or kitty, ImageMagick | images in pickers and markdown (`snacks.image`) | `imagemagick` |

On Arch/EndeavourOS, all at once:

```sh
sudo pacman -S --needed neovim git tree-sitter-cli gcc curl tar ripgrep fd wl-clipboard \
  nodejs npm go python unzip gzip fish imagemagick ttf-jetbrains-mono-nerd
```

## Fresh install

1. **Back up anything already there.** Neovim keeps config, data, state and cache in four
   places:

   ```sh
   for d in ~/.config/nvim ~/.local/share/nvim ~/.local/state/nvim ~/.cache/nvim; do
     [ -e "$d" ] && mv "$d" "$d.bak"
   done
   ```

   To keep an old config runnable, move it under another name instead, e.g.
   `~/.config/nvim-old`, and start it with `NVIM_APPNAME=nvim-old nvim`.

2. **Clone and link.** `~/.config/nvim` is a symlink to the clone, so the lockfile
   `vim.pack` writes lands in the repo.

   ```sh
   git clone https://github.com/stephenallinson/stevim.git ~/Projects/stevim
   ln -s ~/Projects/stevim ~/.config/nvim
   ```

3. **First start.** Run `nvim` in a real terminal (not `--headless`):
   1. `vim.pack` installs every plugin at the revision in `nvim-pack-lock.json` (no
      prompt), then nvim-treesitter builds its parsers.
   2. Once the editor is up, Mason installs the language servers, formatters and linters in
      the background. This takes about half a minute; watch it with `:Mason`.
   3. Restart when both are done.

4. **Check.**

   ```sh
   cd ~/Projects/stevim && scripts/smoke   # prints "smoke: ok"
   ```

   Then in Neovim, `:checkhealth vim.pack vim.lsp snacks which-key`.

5. **Machine-specific bits.**
   - **Obsidian:** the vault path is at the top of `lua/plugins/obsidian.lua`. If that
     folder doesn't exist, obsidian.nvim is skipped and the dashboard hides its vault keys.
   - **Undo history and marks from another machine:** copy `~/.local/state/nvim/undo/` and
     `~/.local/state/nvim/shada/` across.

## Common use

`<leader>` is Space. Press it and wait to see every group (which-key). `<leader>?` lists
the keys for the current buffer, and `<leader>fk` searches all of them.

**Start screen** (plain `nvim`): `n` new file, `f` find, `r` recent, `g` grep, `o` Obsidian
vault, `s` search notes, `e` explorer, `c` this config, `l` restore session (only shown
when one exists), `q` quit.

**Files and buffers**

| Key | Does |
|---|---|
| `<leader>ff` / `fg` / `fo` | find files / grep / recent files |
| `<leader><leader>` | list all pickers |
| `<leader>e` | file explorer (oil, floating). `-` goes up a folder, `q` closes |
| `<M-a>`, ``<M-`>``, `<M-1>` to `<M-4>` | harpoon: add file, menu, jump to slot |
| `<M-Tab>` | most recent file |
| `<BS>` / `<F12>` | previous / next buffer |
| `<leader>bb` | buffer list (`dd` closes one) |
| `<C-h/j/k/l>` | move between windows and tmux panes |

**Code** (LSP keys are Neovim's defaults)

| Key | Does |
|---|---|
| `gd`, `grr`, `gri`, `grt` | definition, references, implementation, type definition |
| `grn`, `gra`, `K`, `gO` | rename, code action, hover, symbols |
| `]d` / `[d` | next / previous diagnostic |
| `<leader>xx` / `xX` | all diagnostics / this buffer's, in trouble |
| `<leader>xq` / `xl` / `xR` | quickfix / loclist / references, in trouble |
| `]t` / `[t`, `<leader>st`, `<leader>xt` | todo comments: jump, search, list |
| `<leader>cf` | format now (format on save is on) |
| `<leader>uf` / `uF` | format on save off/on: everywhere / this buffer |
| `gc`, `gcc` | comment |
| `sa`, `sd`, `sc` | surround: add (`saiw"`), delete (`sd"`), change (`sc"'`) |
| `v` then `an` / `in` | grow / shrink the selection by syntax node |
| `<leader>sw`, `<leader>sr` | grep the word under the cursor / replace it in the file |

**Toggles** (`<leader>u`): `f`/`F` format on save, `c` cloak (`C` reveals one line),
`g` indent guides, `m` markdown rendering, `s` spelling, `t` pinned context lines,
`u` undo tree.

**Other**

| Key | Does |
|---|---|
| `<leader>qs` / `ql` | restore this folder's session / the last one |
| `<leader>su` | undo history picker |
| `<leader>of` / `oq` | search notes / switch note (Obsidian) |
| `<leader>ts` | terminal split |
| `<leader>X` | make the current file executable |
| `U` | redo |

Editing notes:
- `x`, `c` and `C` don't overwrite the clipboard. `y` copies and `d` cuts.
- Pasting over a selection keeps what you pasted.
- Sessions are saved on exit (when a file is open) into `~/.local/state/nvim/sessions/`,
  never into the project, and are only restored when you ask.

## How to customize

```
init.lua                 load order: options, keymaps, ..., then one require per plugin file
lua/config/              no plugins: options, keymaps, autocmds, statusline, messages (ui2)
lua/config/pack.lua      vim.pack helper and build hooks (treesitter's :TSUpdate)
lua/plugins/<topic>.lua  one file per concern: lsp, formatting, linting, picker, ...
lua/stevim/palette.lua   the colours
colors/stevim.lua        the colorscheme (flat list of highlight groups)
tools/                   yamlfmt and yamllint settings (a project's own config wins)
queries/                 treesitter query overrides
spell/harper.txt         spelling dictionary (add words with gra on a flagged word)
scripts/smoke            startup test
```

**Add a plugin**
1. Create `lua/plugins/<topic>.lua`:

   ```lua
   require("config.pack").add({ "owner/repo" })   -- or { src = "owner/repo", version = "main" }
   require("repo").setup({})
   ```

2. Add `require("plugins.<topic>")` to `init.lua`.
3. Start `nvim` once. It installs the plugin and records it in `nvim-pack-lock.json`.
4. Run `scripts/smoke`, then commit the file, `init.lua` and the lockfile together.

Borders come from `vim.o.winborder` in `options.lua`. If a plugin ignores it, pass
`border = vim.o.winborder`.

**Remove a plugin.** Delete its file and its line in `init.lua`, restart, then
`:lua vim.pack.del({ "repo" })`, and commit the lockfile.

**Add a language**
1. In `lua/plugins/lsp.lua`, add the server and tools to Mason's `ensure_installed` and the
   server to `vim.lsp.enable({...})`. Put any settings in a `vim.lsp.config("name", {...})`.
   Server names are nvim-lspconfig's (`:help lspconfig-all`).
2. Formatter: `formatters_by_ft` in `lua/plugins/formatting.lua`. Without one, the
   language server formats.
3. Linter, only if no server already lints: `linters_by_ft` in `lua/plugins/linting.lua`.
4. Parser: add it to the list in `lua/plugins/treesitter.lua` (others install when first
   opened).

**Swap the picker.** Every picker call goes through the `pick` table in
`lua/plugins/picker.lua`. Moving to another picker means editing that one file. Sessions
work the same way through `lua/plugins/sessions.lua`.

## Updates: verification and changes

Once a month, on purpose:

1. **Plugins.** `:lua vim.pack.update()` opens a tab listing each plugin's new commits.
   Read it. `:write` applies the updates, `:quit` cancels.
2. **Tools.** `:MasonToolsUpdate`, then check `:Mason` for what changed.
3. **Parsers** update automatically when nvim-treesitter itself updates.
4. **Verify.** Run `scripts/smoke`, then open a file of each language you use: check that
   diagnostics show, `K` works, and saving formats.
5. **Commit.**

   ```sh
   git diff nvim-pack-lock.json      # which plugins moved, and to what
   git commit -am "Monthly update: <date>"
   ```

**Roll back** a bad plugin update (from `:help vim.pack`, "Revert plugin after an update"):

```sh
git checkout HEAD~1 -- nvim-pack-lock.json   # or git revert the update commit
```

Then restart Neovim, run `:lua vim.pack.update(nil, { offline = true, target = "lockfile" })`,
review the list, and `:write`. If the lockfile and the installed plugins ever disagree,
`scripts/smoke` says so and prints this same command.

**Roll back a tool:** `:MasonInstall <name>@<version>`, e.g.
`:MasonInstall lua-language-server@v3.0.0`.

**Inspect without changing anything:** `:lua vim.pack.update(nil, { offline = true })`
lists the installed plugins and their revisions.

## Troubleshooting

- **First check:** `scripts/smoke` prints exactly what went wrong at startup. Pass files to
  test them too: `scripts/smoke foo.py`.
- **Health checks:** `:checkhealth`, or `:checkhealth vim.lsp` to see which servers attach
  to the current buffer.
- **Old messages:** `g<` shows the last command's output, and `:messages` shows the history.
- **Mason tools missing after a fresh install:** tools install when Neovim starts in a real
  terminal, not with `--headless`. Run `nvim`, then `:Mason` to watch.
- **A broken update:** roll back (above), or start a known-good config with
  `NVIM_APPNAME=<other> nvim` while you look into it.
- **Testing the UI by script:** `ui2` only draws with a real UI attached. Use a detached
  tmux pane (`tmux new -d`, then `tmux capture-pane -p`), not `--headless`.

## Credits

- [kickstart.nvim](https://github.com/nvim-lua/kickstart.nvim): the main reference, and
  also built on `vim.pack`.
- [MiniMax](https://github.com/nvim-mini/MiniMax): `vim.pack` idioms.
- [LazyVim](https://github.com/LazyVim/LazyVim): many keymaps and glue, from years of
  daily use.
- Colours: [Flexoki](https://stephango.com/flexoki), by way of the old setup.
