# stevim rebuild plan

Rebuilding Stephen's own Neovim config to replace LazyVim. LazyVim stays the daily
driver until the switchover in Phase 6.

## Decisions

Settled. Revisit one only if Stephen raises it.

| Decision | Choice | Why |
|---|---|---|
| Plugin manager | `vim.pack` (built in, Neovim 0.12) | Built into Neovim, so it won't be abandoned. Kickstart moved to it. Has a lockfile. Doesn't lazy-load. |
| Picker | `snacks.picker` | We already depend on snacks. Replaces telescope and its 7 extensions. Snacks has had no commits since 2026-05-25 (Folke is working on other things), so keymaps go through our own wrappers and switching to fzf-lua stays a one-file change. |
| Pinning | `nvim-pack-lock.json` in git. No update checker, no auto-updating tools. | Same rule as the homelab: nothing updates itself. |
| Updates | Monthly, done on purpose: `vim.pack.update()`, review the lockfile diff, commit. | Each update is a commit we can revert. |
| Plugin rule | A plugin goes in only after Stephen misses it. | Keeps the config small and the effort low. |
| Defaults first | When Neovim has a built-in (keymap, feature), use it over LazyVim habits. Recommend it even if it means relearning. | Built-ins work in any Neovim, cost no config and can't break. Stephen asked for this explicitly (2026-11-30). |
| Borders | `vim.o.winborder = "rounded"` (in `options.lua`) is the only place a border is set. Plugins inherit it; any plugin that ignores it gets `border = vim.o.winborder`. Check this for every plugin we add. Exception: buffer_manager (plenary `borderchars`, default rounded set). | Stephen wants all borders consistent. Neovim floats, mason and blink already default to `winborder` (checked in their source). |
| LSP keymaps | Neovim defaults (`grr`, `grn`, `gra`, `gri`, `grt`, `gO`, `K`) plus `gd` = definition | Follows *Defaults first*. Plain `gd` (Vim's local declaration) is useless once an LSP is attached. |
| LSP stack | mason + mason-tool-installer + nvim-lspconfig, servers listed in `vim.lsp.enable()`. No mason-lspconfig. | Since Neovim 0.11, mason-lspconfig only translates names and auto-enables servers (its README). An explicit list is clearer. |
| Statusline | Hand-written (`lua/config/statusline.lua`), one global line: mode, git, diagnostics, then exceptions only (recording, fmt off, spell, odd encoding/fileformat, LSP progress), position. No plugin. | Built-ins first; 0.12 statusline helpers do the hard parts. LSP progress is tracked from `LspProgress` because `vim.ui.progress_status()` only sees `Progress` events, which LSP doesn't send (runtime `lsp/handlers.lua:81`). |
| Breadcrumbs | dropbar.nvim in each window's winbar (parent folder > file, then treesitter scopes) + nvim-treesitter-context (max 3 pinned lines, outer trimmed). | Stephen needs to see which `if`/`for` he's in, not just the function. navic/LSP symbols stop at functions. Path is just parent folder > file (`max_depth = 2`), never abbreviated like `~/c/q/config.py`. Scope list trimmed to scopes so the bar stays short. |
| Picker coverage | Undo: snacks `undo` picker on `<leader>su` plus Neovim 0.12's built-in `:Undotree` (`packadd nvim.undotree`) on `<leader>uu`, which replaces the mbbill/undotree plugin. Images: `snacks.image` on, as in LazyVim (picker previews, image files, markdown links in a float). `registers` covers neoclip only partly (no yank history); add when missed. | Checked in snacks `picker/config/sources.lua` (2026-11-30). |
| Messages | Neovim 0.12 `ui2` (`lua/config/messages.lua`), not noice: messages in a bottom-right float that fades after 4 s, command line stays at the bottom, `cmdheight=0`. Search count moved to the statusline (ui2 always puts it in the hidden cmdline row). | Core and maintained; noice last committed 2025-11-03 and hooks internals. Stephen wanted commands in the command line anyway. ui2 only activates with a real UI attached, so test it in a detached tmux pane (`tmux new -d` + `capture-pane`), not headless. |
| Side-by-side | `NVIM_APPNAME=stevim`, fish alias `sv`, `~/.config/stevim` symlinked to this repo | Separate config, data, state and cache dirs, so LazyVim is untouched. `vim.pack`'s plugin dir and lockfile follow `stdpath()`. |

References: [kickstart.nvim](https://github.com/nvim-lua/kickstart.nvim) (main reference,
uses vim.pack), [MiniMax](https://github.com/nvim-mini/MiniMax) (vim.pack idioms from
its author), LazyVim source (glue and keymaps Stephen is used to). The old config lives
at tag `archive/lazy` (created in Phase 0) and `~/.config/nvim`.

## Phases

One to three short sessions per phase. Every session ends with `sv` booting cleanly and a commit.

- [x] **0. Interview and setup**
  - [x] MVP interview: walk through `~/.config/nvim` with Stephen and record his priorities under *MVP* below.
  - [x] Tag the current `main` as `archive/lazy`, then clear `main` down to `PLAN.md`, `CLAUDE.md`, `.gitignore`.
  - [x] Symlink `~/.config/stevim` to this repo.
  - [x] Add a headless smoke test (`scripts/smoke`) that fails on any startup error or message.
  - Done when: `sv` opens an empty config without errors, and the smoke test passes.
- [x] **1. Foundation**: options, keymaps and autocmds (drop anything that's now a Neovim default or duplicated), plus the colorscheme. Done when Stephen can edit a file in `sv` without missing anything basic.
- [x] **2. Code editing**: treesitter (`main` branch), LSP (`vim.lsp.config` plus mason), completion, conform, nvim-lint. Done when Python, Go, Lua, Bash and compose files get diagnostics, completion and format-on-save, and the final colour of every character in `~/.config/qtile/config.py` (treesitter + LSP semantic tokens) matches LazyVim's. Stephen saw a mismatch on this file before treesitter and LSP were in.
- [x] **3. Navigation**: snacks.picker (through our wrappers), oil, harpoon, buffer_manager, which-key, vim-tmux-navigator, mini.surround.
- [x] **4. UI**: statusline, breadcrumbs, gitsigns, messages (ui2), dashboard.
- [ ] **5. Writing**: markdown, render-markdown, obsidian, spell.
- [ ] **6. Switchover**: `sv` becomes `~/.config/nvim`, decide how yadm fits, retire LazyVim.

## MVP

_Filled in by the Phase 0 interview: what has to work before Stephen uses `sv` daily._

**Core editing (round 1, 2026-11-30)**
- Leader layout: follow LazyVim's groups for what Stephen uses. Stevim's word-under-cursor replace moves into the `<leader>s` group.
- Surround (mini.surround: add/delete/replace brackets and quotes): Stephen forgets these keys. Give it one prefix with which-key labels, kept away from flash's `s`.
- Windows: `<C-h/j/k/l>` through vim-tmux-navigator (still on tmux; may move to Rex once there's a Linux client). Quickfix: `grr` focuses the list, then `j`/`k` to pick, `Enter` jumps and closes the list, `q` closes without jumping. Built-in `]q`/`[q` step through items from the code window. `<C-j>`/`<C-k>` belong to tmux-navigator.
- Keep every stevim core remap: `U` redo, `<C-a>` select all, `j`/`k` → `gj`/`gk`, `<C-c>` Esc, Backspace / F12 for previous/next buffer (Stephen's choice: F10/F11/F12/Backspace form one movement cluster), F10/F11 indent, `Q` off, visual `p` keeps the register.
- `clipboard=unnamedplus`, drop the `<leader>y`/`<leader>Y` maps, `hlsearch` off.

**Code editing (round 2)**
- MVP languages: Python, Go, Lua, Bash/fish, Docker/compose/YAML/TOML. PowerShell and web (JS/TS/HTML/CSS) come later.
- Format on save stays on, with buffer and global toggles (LazyVim's `<leader>uf`/`<leader>uF`).
- Completion: blink.cmp with Stephen's current keymaps. No snippet libraries (he has never used them). LSP placeholders expand quietly, with no keymaps dedicated to them.
- Tools come from Mason with auto-update off. Updates happen during the monthly update.

**Navigation and UI (round 3)**
- Explorer: oil only, floating on `<leader>e`, with `-` for the parent directory. No tree.
- Switching files: harpoon and buffer_manager. No tab/buffer line, no flash, so `s` belongs to mini.surround (`sa`/`sd`/`sr`).
- UI: lualine, which-key, breadcrumbs (navic), fancy messages (try `ui2` before noice), start dashboard, gitsigns.
- Tools: undotree, trouble, todo-comments. Lazygit and zen/no-neck-pain are out.

**Writing and extras (round 4)**
- Markdown: render-markdown, obsidian commands, auto-save on BufLeave/FocusLost.
- Spell check: Stephen finds Vim's spell checker too strict (it flags every non-dictionary word). Turn it off by default and add a toggle (`<leader>us`). Look for something better after the MVP.
- Colorscheme: keep the current look, but own it. No existing Flexoki theme has been good enough. Phase 1 approach: dump the highlight groups from the running LazyVim config and write them out as a flat `colors/` file in this repo, keeping only the groups for plugins we use. That gives the same look without the tokyonight engine or its derived-palette workarounds.
- Keep cloak and sessions (persistence). Drop project.nvim, screenkey/showkeys, pomo, tabby/bufferline, telescope and its extensions, nvim-snippets/friendly-snippets, lazygit.nvim.
- Debugging and testing (dap, neotest): dropped entirely. Stephen never uses them in Neovim.

## Open checks

Verify against primary sources when the relevant phase starts. Never assume.

- None right now.

## Session log

Newest first. One or two lines: what was done, and what's next.

- 2026-11-30: Phase 5 step 2: obsidian.nvim (`lua/plugins/obsidian.lua`), v3 release, JCA Personal vault, snacks picker, `ui.enable = false`. Old bug explained: lazy.nvim `keys` made `gf` (and `<leader>of`) global, overriding Vim's gf everywhere and calling :Obsidian outside the vault (the gf rhs also lacked `<CR>`). Now links use obsidian's in-process LSP (`gd` follow, `grr` backlinks, `grn` rename) and `<CR>` smart action; Vim's gf is untouched. Vault-wide keys global (`<leader>on/of/oq`), note keys buffer-local on `ObsidianNoteEnter` (`oo/op/oc`). Dashboard `o` = `:Obsidian new`. Checked in tmux (vault read-only, nothing written): gf unmapped outside, `<leader>of` works from anywhere, obsidian-ls attaches in the vault, `gd` and `<CR>` follow `[[sortspec]]`. Next: spell.
- 2026-11-30: Dashboard `o` is now "Obsidian vault": opens oil (float) at the vault, since `:Obsidian new` names files with generated IDs. Vault path lives once in `obsidian.lua` (returned as `M.vault`). Checked in tmux from /tmp.
- 2026-11-30: Removed `<leader>on` (`:Obsidian new` gives generated-ID filenames). New notes are made in oil.
- 2026-11-30: Dashboard icons were blank: private-use Nerd Font glyphs (U+Exxx/Fxxx) were dropped when the file was written; only the U+F0xxx one survived. Icons are now `\u{...}` escapes (codepoints checked against nerd-fonts glyphnames.json and installed fonts). Write Nerd Font icons as escapes from now on.
- 2026-11-30: Dashboard: `s` Search notes (`:Obsidian search`, same as `<leader>of`). Checked in tmux from /tmp: opens Grep notes over the vault.
- 2026-11-30: Phase 5 step 1: render-markdown (`lua/plugins/markdown.lua`) with Stephen's LazyVim settings unchanged; `<leader>um` toggles it. `:checkhealth render-markdown`: config valid on v8.14, uses mini.icons. Checked in tmux on a sample note: headings, bullets, checkboxes, quote, heavy table, cursor line raw. When obsidian.nvim lands keep its `ui.enable = false` (render-markdown draws). Next: obsidian.nvim.
- 2026-11-30: Phase 4 done. Dashboard: snacks.dashboard (no new plugin; colours already in the colorscheme). Keys: n new, f find, r recent, g grep, o new Obsidian note (prompts for a title, creates it in the vault; Phase 5 swaps in obsidian.nvim), e oil, c config, q quit, plus the 5 most recent files in the cwd. snacks setup moved to `lua/plugins/snacks.lua`; `picker.lua` returns `pick` so the dashboard uses the wrapper. Snacks hides the statusline while the dashboard is up (by design). Checked in tmux: renders; r, o, n work. Next: Phase 5 (markdown, render-markdown, obsidian, spell).
- 2026-11-30: Tried row guides on the dashboard menu (boxed table, full-row rules, underlined rows); none looked good, so reverted to snacks' plain `keys` section. Don't retry without a new idea.
- 2026-11-30: Messages: ui2 with `targets = "msg"` and `cmdheight=0`. Checked in a real TUI (detached tmux): echo lands in a rounded bottom-right float that fades, `:` shows the cmdline, `:ls` and 40-line output need no ENTER, `g<` opens the pager. Search count added to the statusline (`[3/18]` while on a match). `scripts/smoke` still catches startup messages under ui2. Next: start screen (dashboard) decision, then Phase 5.
- 2026-11-30: Phase 3 done. mini.surround (`lua/plugins/surround.lua`) with its default `s` keys (as in Stephen's LazyVim), cheat sheet in the file header, which-key group `s` = surround. Every example in the header checked headless (`saiw"`, `saiw)`/`(`, `sd"`, `sr"'`, `srb]`, `sdnq`, `saiwf`, visual `sa]`). Vim's `s` is given up; `cl` does the same. Next: rest of Phase 4 (ui2 vs noice, dashboard).
- 2026-11-30: Surround change moved from `sr` to `sc` (Stephen reads `r` as Vim's replace-a-character; `c` is Vim's change verb). Offered the vim-surround layout (`ys`/`ds`/`cs`); he kept the `s` prefix. Label relabelled to "Change surrounding" with `mapset()`. Re-checked `sc"'`, `scb]`.
- 2026-11-30: Markdown: winbar shows the path only (no heading breadcrumbs) and no pinned headings (Stephen's call; the filename has to stay visible). dropbar's markdown sources = path; treesitter-context `on_attach` skips markdown. Checked: PLAN.md winbar is just `PLAN.md`, no pinned lines; qtile config.py keeps both. Obsidian is in Phase 5. Next: mini.surround (closes Phase 3).
- 2026-11-30: Phase 3 step 5: vim-tmux-navigator (`lua/plugins/tmux.lua`), no config: its default maps are exactly Stephen's old ones (`<C-h/j/k/l>`, plus `<C-\\>` previous). tmux side is his tpm plugin, which detects the `nvim` process, so `sv` works. Checked outside tmux: moves between splits in all four directions. Inside tmux untested here (agent shell isn't in tmux): Stephen to try. Next: mini.surround (closes Phase 3).
- 2026-11-30: Phase 3 step 4: harpoon + buffer_manager (`lua/plugins/buffers.lua`). Moved harpoon to the `harpoon2` branch (master is deprecated upstream) with Stephen's Alt keys (`<M-a>`, ``<M-`>``, `<M-1..4>`). `<M-Tab>` is now Vim's alternate file (`:buffer #`, same as `CTRL-^`) in `keymaps.lua`: Stephen meant it as a toggle with the most recent file; harpoon v1's `nav_next` only looked like one with two marks. harpoon2's menu gets `border = vim.o.winborder` (defaults to single). buffer_manager on `<leader>bb`; it uses plenary borderchars (default set = rounded), the one border exception, so change it if winborder changes. Dropped two highlight settings that pointed at undefined groups. buffer_manager's ratio width needs a UI, so headless tests must set a fixed width. Checked over RPC: add/menu/slots/next-wrap, buffer list + dd. Next: vim-tmux-navigator, then mini.surround.
- 2026-11-30: Undo history: `<leader>su` snacks undo picker, `<leader>uu` built-in `:Undotree` (no plugin; mbbill/undotree dropped from the MVP list). `snacks.image` enabled with Stephen's LazyVim settings (tmux passthrough already on in his tmux.conf; snacks also sets it per pane). Checked over RPC: tree opens/rewinds/closes, picker lists states. Images untested headless: Stephen to try. Next: harpoon + buffer_manager.
- 2026-11-30: Phase 3 step 3: snacks.picker (`lua/plugins/picker.lua`), all calls through one `pick` table. Stephen's telescope keys: `<leader><leader>` pickers, `ff/fg/fo/fh/fk`, `sw` (also visual), `sd`, `s/`; resume moved to `<leader>sR` (`sr` is replace word). Also takes over `vim.ui.select`. Borders from winborder (`border = true` reads it, snacks win.lua). Checked over RPC: find, live grep, open, `<C-c>` close. `:checkhealth snacks` warnings are for modules we don't enable. Next: harpoon + buffer_manager, then tmux-navigator and mini.surround.
- 2026-11-30: Phase 3 step 2: which-key (`lua/plugins/whichkey.lua`), helix preset as in LazyVim, border set from winborder (the preset hard-codes rounded). Group labels only for prefixes that have keys (code, git, hunks, search, terminal, ui, [, ], g, z); add a group when its first key lands (surround labels come with mini.surround). `<leader>?` = buffer keymaps. `:checkhealth which-key` clean (no overlaps/duplicates). Stephen tests plugins one at a time from here. Next: snacks.picker.
- 2026-11-30: Phase 3 step 1: oil (`lua/plugins/explorer.lua`) with Stephen's LazyVim settings, floating on `<leader>e`; `-`/`<BS>` parent, `q` close. Icons from mini.icons (oil's README default; colours already in the colorscheme), which also stands in for nvim-web-devicons. Dropped `border = "rounded"` (oil uses winborder on 0.11+) and `<C-.>` (oil's default `g.` does it). `-` outside oil stays Vim's motion. Checked over RPC: float + delete confirmation have rounded borders, rename/create/trash work, renaming renames the open buffer. Next: which-key or snacks.picker.
- 2026-11-30: Fixed statusline colours (Stephen's screenshot): diff counts fell back to the StatusLine background inside the git section. `%#Grp#` draws over StatusLine, not the previous group; `%$Grp$` stacking (documented in `:help 'statusline'`) didn't inherit in 0.12.6's `nvim_eval_statusline`, so the counts use their own groups with bg3 (`StlAdded/Changed/Removed`). Checked every segment's resolved bg.
- 2026-11-30: gitsigns (`lua/plugins/git.lua`) with Stephen's LazyVim signs and `<leader>gh` keys, minus `ghu` (gitsigns v2 deprecates `undo_stage_hunk`; staging a staged hunk unstages it). Preview/blame popups inherit winborder. The statusline now redraws on `User GitSignsUpdate`, since gitsigns doesn't redraw itself. Checked in a scratch clone: signs, `main +1 ~1`, `]h`, `<leader>ghs` and the rounded popup border. Next: Phase 3 (oil first), or the rest of Phase 4.
- 2026-11-30: Reopened files now land centred (`zz` after restoring the last cursor position; neither old config did this). Checked headless: line 300 of a 48-line window opens with topline 277.
- 2026-11-30: Phase 4 started early (Stephen missed it most). Surveyed statuslines (0.12 default, mini.statusline in kickstart/MiniMax, lualine in LazyVim, heirline in AstroNvim, NvChad's own). Built a hand-written global statusline and added dropbar + treesitter-context for breadcrumbs (`lua/plugins/breadcrumbs.lua`; `<leader>;` pick, `[;`/`];`, `<leader>ut` toggle context). Checked headless: crumbs show `def > for > if > if` on qtile config.py, REC/fmt off/spell/dos/LSP progress render, dropbar menus use winborder. Git slot stays empty until gitsigns. Next: Stephen tries it; then gitsigns, or Phase 3 (oil first).
- 2026-11-30: Phase 2 done. Step 5: nvim-lint (`lua/plugins/linting.lua`) runs only fish, golangcilint and yamllint. shellcheck (bashls already runs it) and ruff (its LSP already lints) were dropped, so nothing reports twice. Bug found and fixed: linting on `BufReadPost` never matched a linter because our autocmd fires before filetype detection; it now triggers on `FileType`. Checked from the repo directory: broken fish/compose/go files each get diagnostics on open, and sh/py come from a single source. Next: Phase 3 (snacks.picker, oil, harpoon, buffer_manager, which-key, tmux-navigator).
- 2026-11-30: Stephen's choice: Python saves run only `ruff_format` + `ruff_organize_imports` (I001, reorders only). `ruff_fix` is gone, because ruff treats removing unused imports (F401) as a safe fix, so every save deleted imports he hadn't used yet. Checked: unused imports survive a save, and `gra` offers "Remove unused import" and "Fix all".
- 2026-11-30: Phase 2 step 4: conform (`lua/plugins/formatting.lua`). Same formatters as LazyVim's effective config, limited to MVP languages, LSP formatting as fallback, 3 s timeout. `<leader>cf` formats, `<leader>uf` toggles global and `<leader>uF` buffer (buffer setting beats global), `gq` uses conform. Checked: save formats py/go/lua/sh/fish/toml/compose, and all four toggle combinations behave. `goimports-reviser` needs a `go.mod` (fine in real projects; a loose .go file reports "Formatter failed"). Ran stylua over the repo once so first saves don't produce surprise diffs. Testing note: headless `:normal` doesn't trigger leader maps; use `nvim_feedkeys(..., "mx")`. Next: nvim-lint.
- 2026-11-30: Phase 2 step 3: blink.cmp (`lua/plugins/completion.lua`), `version = vim.version.range("1.*")`, which checked out v1.10.2 with the prebuilt Rust matcher. The keymap is blink's plain default preset: Stephen's old overrides were identical to it apart from Shift-J/K doc scroll, which he never used (his `K K j/k` habit is the normal-mode LSP hover, unaffected). Kept from LazyVim's effective config: docs auto-show after 200 ms, `:` cmdline menu with ghost text, rounded borders, treesitter-coloured LSP labels. Checked: pyright completion returns items, `snippetSupport=true`. Next: conform.
- 2026-11-30: Phase 2 step 2: LSP (`lua/plugins/lsp.lua`). 8 servers and 10 formatters/linters through Mason (installed in 23 s). Diagnostics styled like LazyVim. Ruff's hover is off (pyright's is used). Checked: every server attaches to a real file (python, go, lua, sh, compose, dockerfile, toml). Per-character colours match LazyVim: `qtile/config.py` has 0 differences (pyright sends no semantic tokens in either config), and two Lua files have 0 differences once LazyVim's `vim` built-in query was copied to `queries/lua/highlights.scm`. Next: blink.cmp, then conform, then nvim-lint.
- 2026-11-30: Phase 2 step 1: vim.pack setup (`lua/config/pack.lua`: TSUpdate build hook, `add()` helper without the confirmation prompt) and treesitter (`lua/plugins/treesitter.lua`, `main` branch, 23 parsers, other languages install on first use, TS indent where queries exist). Verified: tree-sitter-cli 0.26.9 meets the ≥0.26.1 requirement (nvim-treesitter README); incremental selection is built into 0.12 (`v_an`/`v_in`, `:help treesitter-incremental-selection`), so there's no mapping. Treesitter colours per character on `qtile/config.py` match LazyVim (52,748 chars, 0 differences). Next: LSP.
- 2026-11-30: Phase 1 step 2: colorscheme `colors/stevim.lua` + palette `lua/stevim/palette.lua`, exported from LazyVim's live highlights (all plugins force-loaded, compared against `colorscheme default` so only theme-set groups are kept, plugin-derived `default` groups and dropped plugins removed). 536 groups. Checked: every group matches LazyVim except 20 deliberate fixes, where stock tokyonight colours had leaked through (markdown headings 5-8, RenderMarkdownH*Fg, SnacksIndent1-8). Lualine colours for Phase 4: mode section `a` = mode colour bg with `bg0` fg, bold (normal green, insert blue, visual purple, replace red, command yellow, terminal cyan); `b` = `bg3`/`fg`; `c` = `bg1`/`fg`; inactive = `bg1`/`grey`. Next: Stephen compares `sv` and `nvim` side by side.
- 2026-11-30: Phase 1 step 1: options, keymaps and autocmds ported (`lua/config/`), spell word list restored from the archive, `.luarc.json` added for lua_ls. Changes from stevim: visual `p` is now plain `P` (the old `"_dP"` mapping had a stray quote), `j`/`k` respect counts, `<C-j>`/`<C-k>` and `<leader>j`/`<leader>k` dropped in favour of the built-in `]q`/`]l`, `q` no longer closes buffers with no filetype. Next: colorscheme.
- 2026-11-30: Phase 0 done. Old config tagged `archive/lazy` (tag is local; not pushed). `main` cleared, symlink in place, `scripts/smoke` checked passing on a clean config and failing on an error or a message. Next: Phase 1, starting with options/keymaps/autocmds.
- 2026-11-30: MVP interview done (4 rounds, recorded under *MVP*). Dropped Phase 6 (dap/neotest). Next: rest of Phase 0 (archive tag, clear `main`, symlink, smoke test).
- 2026-11-30: Reviewed both configs and researched the landscape. Settled the decisions above.
