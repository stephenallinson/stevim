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
| Spell checking | harper-ls (mason, `vim.lsp.enable`), Canadian dialect, hints. Prose only: markdown, git commits, plain text (code comments dropped after the switchover: 151 hints on qtile config.py). User dictionary `spell/harper.txt` in this repo (seeded from Vim's list); add words with `gra`. Off: SentenceCapitalization, ExpandConfiguration. Vim spell stays off (`<leader>us` still toggles it). | Stephen found Vim spell too strict (every unknown word). Harper checked 2026-11-30: catches typos, a/an, repeated words; leaves identifiers and `colour` alone. |
| Install | `~/.config/nvim` is a symlink to this repo (since Phase 6). LazyVim kept as a fallback under `NVIM_APPNAME=nvim-lazyvim` (fish alias `lv`). yadm doesn't track the nvim config; this repo is its home. | Plain `nvim` is the daily editor. Fresh data dirs (installed from the lockfile), with LazyVim's undo history and shada copied in. |
| YAML vs compose | Plain YAML: yamlls (formatter off) + yamlfmt + yamllint. Compose (`yaml.docker-compose`): Docker's `docker_language_server` only, which is also its only formatter (indentation only), + yamllint. Dockerfiles: dockerls + Docker's server (`removeOverlappingIssues`). Configs in `tools/`; a project's own `.yamlfmt`/`.yamllint` wins. | yamlfix added `---`, removed quotes from ports, made lists inline. Docker's telemetry is off in `init_options` **and** `settings.docker.lsp` (an empty settings answer resets it to "all", `telemetry/client.go`). yamllint finds project configs from its cwd, so it runs from the file's folder. yamlfmt's default 1-space comment padding fights yamllint's 2, so `pad_line_comments: 2`. Verified 2026-12-01. |
| Side-by-side (until Phase 6) | `NVIM_APPNAME=stevim`, fish alias `sv`, `~/.config/stevim` symlinked to this repo | Separate config, data, state and cache dirs, so LazyVim is untouched. `vim.pack`'s plugin dir and lockfile follow `stdpath()`. |

References: [kickstart.nvim](https://github.com/nvim-lua/kickstart.nvim) (main reference,
uses vim.pack), [MiniMax](https://github.com/nvim-mini/MiniMax) (vim.pack idioms from
its author), LazyVim source (glue and keymaps Stephen is used to). The old config lives
at tag `archive/lazy` (created in Phase 0) and `~/.config/nvim`.

## Phases

One to three short sessions per phase. Every session ends with `nvim` booting cleanly and a commit.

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
- [x] **5. Writing**: render-markdown, obsidian, spell (Harper).
- [x] **6. Switchover**: `~/.config/nvim` → this repo, LazyVim kept as `lv`, yadm leaves the nvim config alone.
- [x] **7. Nice-to-haves** (proposal below, approved 2026-12-01): YAML/compose tooling, trouble + todo-comments, cloak, sessions, README. One step per session, in that order.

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

## Phase 7 proposal (draft, 2026-12-01)

Stephen asked for these on 2026-12-01. Each **Rec** is the default he can accept in one
word. Facts were checked on 2026-12-01; sources are linked.

**Approved by Stephen (2026-12-01, round 1):** plain YAML is formatted with yamlfmt;
compose uses Docker's server, which is also its only formatter; sessions use persistence.nvim
with manual restore; cloak goes on `<leader>uc` / `<leader>uC`. Round 2: trouble as proposed **plus `<leader>xR`**
(LSP references in trouble); todo-comments as proposed; README outline as proposed, written
last. Round 3: Dockerfiles run **both** servers, as Docker's README
describes (dockerls + Docker's server with `removeOverlappingIssues`). Proposal approved.

### 7a. YAML and compose: separate tooling

**What's wrong today** (reproduced on a sample `compose.yaml` with the installed tools):
- **yamlfix (formatter on every `.yaml`) rewrites files.** On save it added `---` at the top (`explicit_start` defaults to true), turned block lists into inline lists (`sequence_style` defaults to flow), and removed quotes: `"8080:80"` became `8080:80`. Removing quotes from ports is risky: YAML 1.1 reads unquoted `xx:yy` with numbers under 60 as base-60 numbers (`22:22` becomes 1342), which is why Compose docs quote ports. Defaults per [yamlfix docs](https://lyz-code.github.io/yamlfix/).
- **yamllint's default rules ask for `---` too**: `missing document start "---" (document-start)`, and they flag `on:` in GitHub workflows as a `truthy` value.
- **Plain YAML has no language server.** We only have yamllint, so there's no schema validation, completion or hover.
- **The compose server.** Microsoft's `compose-language-service` repo was archived in July 2026 (GitHub API: `archived: true`, last push 2026-07-20). Its 1.0.0 changelog (28 July 2026) says the code "has been relocated to microsoft/vscode-containers", where it lives on inside the VS Code extension, so the standalone npm package is effectively frozen ([CHANGELOG](https://unpkg.com/@microsoft/compose-language-service@1.0.0/CHANGELOG.md)). Docker's [docker-language-server](https://github.com/docker/docker-language-server) (v0.20.2, 2026-11-19, in Mason as `docker-language-server`, config in nvim-lspconfig as `docker_language_server`) is maintained and does more: completion, hover, diagnostics, formatting, rename, go-to-definition, document links to images, and inlay hints.

**The proposal:**

| | Plain YAML (`yaml`) | Compose (`yaml.docker-compose`, already set by filename in `options.lua`) |
|---|---|---|
| Language server | **Add yamlls** (`yaml-language-server`). Uses SchemaStore schemas by default (GitHub workflows and other known files). Its own formatter is turned off because conform formats. | **docker_language_server replaces docker_compose_language_service.** Set telemetry to `"off"`: it's **on by default** ([TELEMETRY.md](https://github.com/docker/docker-language-server/blob/main/TELEMETRY.md)), and it's turned off with `init_options = { telemetry = "off" }`. yamlls **does not** attach to compose files, so the schema isn't checked twice. |
| Format on save | **yamlfmt replaces yamlfix**, with a config file in this repo: no `---` (`include_document_start` defaults to false), keep blank lines (`retain_line_breaks_single`), no line wrapping. It leaves quotes and list style alone. | **The Docker server formats compose files**, and only it. Its compose formatter only fixes indentation and comment alignment (`internal/compose/formatting.go`): it never touches quotes, lists or `---`. |
| Lint | yamllint, using a config file in this repo: `document-start` off, `truthy` doesn't check keys (`on:` is fine), no line-length limit. | Same yamllint config. |
| Code actions (`gra`) | yamlls quick fixes | Docker server fixes that come attached to its diagnostics |

**Project overrides, without adding files to projects:** both config files live in this repo (`tools/yamllint.yaml`, `tools/yamlfmt.yaml`).
- **yamllint:** we point the `YAMLLINT_CONFIG_FILE` environment variable at our file. yamllint only falls back to it when the project has no `.yamllint` of its own (checked in yamllint 1.38's `cli.py`: the project file comes first, then `$YAMLLINT_CONFIG_FILE`, then `~/.config/yamllint/config`).
- **yamlfmt:** we pass `-conf <ours>` only when no `.yamlfmt` is found above the file. yamlfmt's own lookup goes current directory, then parent folders, then `~/.config/yamlfmt` ([config-file.md](https://github.com/google/yamlfmt/blob/main/docs/config-file.md)).

**Dockerfiles:** keep `dockerls` (completion and formatting). It's not Microsoft's: it's [rcjsuen/dockerfile-language-server](https://github.com/rcjsuen/dockerfile-language-server) by Remy Suen. The repo isn't archived, and npm 0.15.0 came out 2025-10-15. He is also the main author of Docker's server (750 of its commits). Docker's server lists no Dockerfile completion or formatting, and its README expects you to run both side by side (`dockerfileExperimental.removeOverlappingIssues` hides duplicate warnings). The Docker server's Dockerfile extras are BuildKit lint warnings and Docker Scout image hovers, which make network calls. **Stephen's call (round 3): run both**, as Docker's README describes: Docker's server also attaches to `dockerfile` with `dockerfileExperimental.removeOverlappingIssues = true`, so dockerls keeps completion and formatting and Docker's server adds BuildKit lint and Scout hovers.

**Mason changes:**
- add `yaml-language-server`, `docker-language-server`, `yamlfmt`
- remove `docker-compose-language-service`, `yamlfix`

**Done when:** a set of sample files formats with **no change** except indentation:
- a compose file with quoted ports, `<<: *anchor` merges, comments and blank lines
- a GitHub workflow with `on:`
- a plain config YAML

Also:
- `:checkhealth vim.lsp` shows yamlls on plain YAML only, and the Docker server on compose files only.
- yamllint stops asking for `---`, and a project's own `.yamllint` wins over ours.

### 7b. trouble.nvim + todo-comments.nvim (`lua/plugins/diagnostics.lua`)

- **trouble** ([repo](https://github.com/folke/trouble.nvim)): the last release is v3.7.1, and the `winborder` fix (c5fd07b, 2025-10-24) only exists on `main` after that release. **Rec: track `main`** (the lockfile pins the commit anyway). Keys from Stephen's LazyVim config:

  | Key | Opens |
  |---|---|
  | `<leader>xx` | diagnostics |
  | `<leader>xX` | buffer diagnostics |
  | `<leader>xq` | quickfix |
  | `<leader>xl` | loclist |
  | `<leader>xR` | LSP references (kept: Stephen's call, round 2) |

  Changes from the old config:
  - The old trouble call set `focus=true`. Keep it.
  - New which-key group `x` = "trouble".
- **todo-comments** ([repo](https://github.com/folke/todo-comments.nvim)): v1.5.0 (2025-11-10) added a snacks picker source. plenary is already installed (harpoon needs it) and `rg` is installed. Keep Stephen's keywords and patterns, but colours come from `palette.lua`, not the old Flexoki hex codes.

  | Key | Does |
  |---|---|
  | `]t` / `[t` | next / previous todo |
  | `<leader>st` | todo picker (snacks, through our `pick` wrapper) |
  | `<leader>xt` | todos in trouble |

  Stephen's old `<leader>tt` clashes with the `<leader>t` terminal group.

### 7c. cloak.nvim (`lua/plugins/cloak.lua`)

- [repo](https://github.com/laytan/cloak.nvim): the last commit is 2024-06-12, with no releases, but it's small and has no dependencies. It needs checking on 0.12 (see Open checks).
- **Carry over Stephen's patterns:** `.env*` hides everything after `=`. `*.fish` hides `set -gx` values.
- **Add `cloak_on_leave = true`**, so a revealed file hides again when you leave it.
- **Rec keys:** `<leader>uc` toggle, `<leader>uC` reveal the current line only (`:CloakPreviewLine`). The old `<leader>xr` sits in trouble's `x` group.
- **Risk:** cloak only covers Telescope previews (`cloak_telescope`). A snacks picker preview of `.env` would show secrets in plain text. Fix during implementation, either by cloaking the preview buffer or by turning off previews for `.env*`.

### 7d. Sessions (nice to have)

- **Rec: persistence.nvim** ([repo](https://github.com/folke/persistence.nvim)). It's what the MVP list named, and it's small.
  - It writes only to `~/.local/state/nvim/sessions/`, never to the project.
  - It saves on exit, and only when at least one file is open.
  - It **never restores on its own**. We add a dashboard key `l` ("Restore session") and `<leader>qs` / `<leader>ql`.
- **Alternative: auto-session** ([repo](https://github.com/rmagatti/auto-session)), which restores automatically when `nvim` starts with no arguments. That fights the dashboard, and it needs `suppressed_dirs` for `~` and `~/Projects`.
- Set `sessionoptions` so sessions leave out terminals and empty buffers.
- **Skip it** if Stephen would rather not have sessions. Nothing else depends on it.

### 7e. README.md (last, so it documents the finished config)

The outline draws on kickstart (install by platform, dependency list, first-start steps), MiniMax ("What it is not", updating with a backup step) and LazyVim (file layout, how to configure):

1. **What is stevim**: one paragraph, plus what it is not (not a distro, no lazy-loading, nothing updates itself).
2. **Requirements**: Neovim ≥ 0.12, git, tree-sitter-cli ≥ 0.26.1, ripgrep, a Nerd Font, wl-clipboard, and the runtimes Mason needs (node/npm, go, python3, curl/unzip/tar). The exact list gets checked against the Mason packages we install.
3. **Fresh install**:
   1. back up any existing config
   2. clone, then symlink `~/.config/nvim`
   3. first start (vim.pack installs from the lockfile, Mason installs tools on `VimEnter`)
   4. `:checkhealth`
   5. `scripts/smoke`
   6. optional: bring over undo history and shada
4. **Common use**: a table of leader groups and the top keys (find, oil, harpoon, surround, format toggles, trouble, obsidian), plus where to find the rest (`<leader>?`, which-key).
5. **How to customize**: a file map (`init.lua` order, `lua/config`, one `lua/plugins` file per concern, `colors/`). Recipes for adding a plugin (and the lockfile), adding a language (Mason list, `vim.lsp.enable`, conform, nvim-lint), and swapping the picker (`picker.lua` wrapper).
6. **Updates: verification and changes**: the monthly routine (`vim.pack.update()`, review the lockfile diff, `:MasonToolsUpdate`, `scripts/smoke`, commit) and how to roll back (revert the lockfile commit and restore plugins).
7. **Troubleshooting**: smoke test, `:checkhealth`, the `lv` fallback, and known gotchas (tools install on `VimEnter`, test ui2 in tmux).
8. **Credits**: kickstart, MiniMax, LazyVim.

The repo is **public**, so the README has no hostnames, IPs, or paths from the vault or homelab.

## Open checks

Verify against primary sources when the relevant phase starts. Never assume.

- None right now.

## Session log

Newest first. One or two lines: what was done, and what's next.

- 2026-12-01: Phase 7e done: README.md (what it is/isn't, requirements with Arch packages checked against `pacman -Si` and each tool's docs, fresh install, key tables generated from the live keymaps, customize recipes, monthly update + rollback from `:help vim.pack` "Revert plugin after an update", troubleshooting, credits). No hostnames, IPs or vault paths. Found while writing the install steps: without the Obsidian vault, startup errored (`Please specify a valid workspace`); obsidian is now skipped and the dashboard hides `o`/`s` when the vault folder is missing (checked in a worktree with a fake path). Phase 7 complete. Next: daily use; monthly update.

- 2026-12-01: Phase 7d done: persistence.nvim (b20b2a7) behind `lua/plugins/sessions.lua` (`exists`/`restore`/`restore_last`). Saves on exit to `~/.local/state/nvim/sessions/` when a file is open; never auto-restores. Dashboard `l` (shown only when this folder has a session), `<leader>qs`, `<leader>ql`; which-key group `q` = session. `sessionoptions` = default minus blank and terminal. Checked in tmux: a vsplit saves and restores from `l` and from `<leader>ql` in /tmp; quitting from the dashboard doesn't overwrite. Found and fixed: `scripts/smoke file` saved a session for the repo on exit; smoke now ends with `noautocmd qall!`. Next: 7e (README).

- 2026-12-01: Phase 7c done: cloak.nvim (`lua/plugins/cloak.lua`, 648aca6, plain Lua overlay extmarks, fine on 0.12). Stephen's patterns, X x40, `cloak_on_leave`; `<leader>uc` toggle, `<leader>uC` reveal line. Cloak only marks buffer 0, so snacks previews leaked: wrapped `Snacks.picker.preview.file` (sources resolve it by name at picker start, `config/init.lua:199`) to uncloak/recloak inside the preview window. Checked in tmux: file, reveal, toggle, preview of an unloaded `.env` cloaked, next file in the reused preview buffer clean. Still visible: grep result lines when searching hidden files (`.env` is hidden and usually git-ignored, so not searched by default). Next: 7d (sessions).

- 2026-12-01: Phase 7b done: trouble (main @ bd67efe) + todo-comments v1.5.0 in `lua/plugins/diagnostics.lua`. Keys `<leader>xx/xX/xq/xl/xR/xt`, `]t`/`[t`, `<leader>st` (picker wrapper `pick.todo` -> snacks `todo_comments`; todo-comments' own `pick()` asks for a `todo` source that doesn't exist, `config.lua:137` registers `todo_comments`). Old v2 `position/height` dropped: v3 defaults to bottom, 10 lines (`view/window.lua:150`). Colours are the exact Flexoki shades (added `dark_blue`, `magenta` to the palette). Checked in tmux: panels, todo picker, highlights, `]t`; which-key health clean. Next: 7c (cloak).

- 2026-12-01: Phase 7a done: YAML/compose split (see the *YAML vs compose* decision). Mason: added yaml-language-server, docker-language-server, yamlfmt; removed docker-compose-language-service and yamlfix. Checked headless on samples: compose save only fixed a 5-space indent (quotes, `"22:22"`, inline list, anchors, blank lines untouched); GitHub workflow unchanged and yamlls flags `runs-onn` from SchemaStore; plain YAML keeps quotes, no `---`; Dockerfile gets both servers; Docker server hover/rename/completion work, telemetry "off" in init_options and the workspace/configuration answer; project `.yamlfmt` and `.yamllint` win (yamllint even with nvim started from `~`). Next: 7b (trouble + todo-comments).

- 2026-12-01: Drafted the Phase 7 proposal (YAML/compose split, trouble + todo-comments, cloak, sessions, README). No code changes. Reproduced the YAML problems: yamlfix adds `---`, removes quotes from ports and makes lists inline; yamllint's defaults ask for `---`. Microsoft's compose repo was archived in July 2026 (the code moved into vscode-containers), so we switch to Docker's server. Stephen approved rounds 1 and 2. The Dockerfile server is still open. Next: 7a.

- 2026-11-30: Phase 6 done: the swap. LazyVim moved to `nvim-lazyvim` (config, data, state, cache; fish alias `lv`, checked it starts). `~/.config/nvim` symlinked to this repo; plain `nvim` installed fresh from the lockfile (21 plugins, 19 mason tools, 23 parsers; a rename was unsafe: lua-language-server and treesitter queries hold absolute stevim paths). Copied LazyVim's undo history (206 files from ~/.vim/undodir) and shada into ~/.local/state/nvim. Smoke now targets plain nvim. `sv` alias and ~/.config/stevim removed; ~/.local/share|state|cache/stevim left for Stephen to delete. Removed a stray `v:null` file committed in 05d79a2. yadm doesn't track the nvim config (fish config.fish edited, not committed). Next: daily use; monthly `vim.pack.update()`.
- 2026-12-01: Harper: spelling hints for deliberate-looking words are filtered in a `publishDiagnostics` handler (word has a digit, is all caps, or has an inner capital: EC2, AMI, AgcoBaleLink); Harper itself has no such option (spell_check.rs only adjusts suggestion case). Also turned off UseTitleCase (Stephen's headings are sentence case). Checked on a sample note: tech words hidden, `recieve`/repeated word/plain unknown names still flagged.
- 2026-12-01: Harper filter reads the flagged text from the buffer (the message's backticks sometimes hold the suggestion, e.g. JCASandbox -> `Sandbox`), also checks the whole name joined by - _ . (rpi-osprey-next06), and drops capitalisation-only corrections (seymour -> Seymour). Caught and fixed my own bug: "spell `word` this way" messages quote the word itself, so the case check must require a different suggestion. Verified against the unfiltered output from a worktree of the previous commit.
- 2026-12-01: Harper filter: lowercase words whose capitalised form is in Vim's dictionary (`vim.spell.check`, works with 'spell' off) are dropped as case complaints (selma, london), since Harper's message often names no suggestion. Couldn't reproduce Stephen's "Unnecessary space at the end of the sentence" (Harper `Spaces` rule: word, space, punctuation at a sentence end); asked for the exact line if it recurs.
- 2026-12-01: Found it from Stephen's screenshot: dotfile names (`the .runner`) make Harper's `Spaces` rule see a full stop after a space. Filter drops `Spaces` hints when a letter follows the dot; a real `end .` is still flagged. Re-checked the earlier spelling cases.
- 2026-12-01: Clipboard checked in tmux: provider is wl-copy (picked before tmux when WAYLAND_DISPLAY is set), yy/dd/Vy reach `wl-paste`. Likely cause of Stephen's wrong paste: with unnamedplus every delete/change overwrote the clipboard. Now x/X and c/C (cc, ciw, cw) use the black hole register; y yanks, d still cuts, visual p keeps the clipboard. Checked against `wl-paste` in tmux.
- 2026-12-01: Reviewed and rewrote the comments in lua/config (comments only; with comments stripped the code is identical): file headers, reasons for unexplained settings (conceallevel, updatetime, isfname, <C-c> skipping InsertLeave per :help i_CTRL-C), and fixed stale ones (clipboard now excludes x/c, Harper replaces Vim spell, gitsigns note, undo "separate from LazyVim"). Noted: showtabline = 1 is Neovim's default.
- 2026-12-01: Matching brackets: built-in matchparen/matchit were already on but MatchParen was a faint bg3 background; now bold underlined orange. Indent guides: snacks.indent (already installed; no animation), faint `│` (SnacksIndent = bg3) with the current block brighter (SnacksIndentScope = light_grey); `<leader>ug` toggles. LazyVim had run indent-blankline and snacks.indent together. Checked in tmux via terminal colour codes.
- 2026-11-30: Harper limited to markdown, gitcommit and text (Stephen's call): on qtile config.py it gave 151 hints in comments (116 spelling of jargon, 35 style).
- 2026-11-30: Astra's second review, all 4 fixed and re-tested: smoke now registers its check after the config and defers it (catches errors scheduled by VimEnter handlers), compares each plugin's git HEAD with the checkout's lockfile (`vim.pack.get().rev` echoes the lockfile, so it can't be used), and `--self-test` checks its own marker for direct and deferred errors; search count shows `>999` when capped and nothing on timeout; `gd` is removed on LspDetach when no definition-capable server remains (checked for non-current buffers too).
- 2026-11-30: Fixed all 8 findings from Astra's code review, one commit each, each reproduced before and re-tested after: QuitPre handler removed (killed terminal jobs on any :q); markdown autosave on FocusLost only (BufLeave wrote over :q!/:bd!); smoke test checks after VimEnter, tests its own checkout, has `--self-test`; statusline search count gated by a line-limited searchpos() and cached (was ~25 ms/render on 250k lines); `<leader>X` runs chmod without a shell; `gd` mapped only for servers with definition support; InsertLeave lints only stdin linters; Enter closes location lists too. Next: Phase 6 (switchover) after Stephen lives with `sv`.
- 2026-11-30: Phase 5 done. Spell: harper-ls (config in `lsp.lua`), Canadian, `spell/harper.txt` dictionary. Checked on sample files: typos/a-an/repeated words flagged, `colour` and code identifiers not, custom words (Trimble, AGCO, JCA) loaded, `gra` offers add-to-dictionary. Install note: mason-tool-installer runs on VimEnter, so headless `-c` waits never see it install; start `sv` (tmux) to install new tools. Next: Phase 6 (switchover).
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
