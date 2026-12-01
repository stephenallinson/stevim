# stevim

Stephen's own Neovim config, being rebuilt on Neovim 0.12 + `vim.pack` to replace LazyVim.

**Start every session by reading `PLAN.md`.** It holds the settled decisions, the
current phase, open checks, and the session log. Pick up from the newest log entry.

## Working style

Stephen loses momentum on big solo config work, so the effort sits on Claude's side:

- Bring each choice to Stephen with a recommended default he can accept in one word.
  He makes the taste calls: feel, keymaps, looks. Claude does the research, the glue
  code and the verification.
- Keep sessions small. Each one ends with `nvim` booting cleanly, a commit, and a
  session-log entry in `PLAN.md`. A session cut short still leaves a working config.
- A plugin goes in only after Stephen misses it.
- Prefer Neovim built-ins and well-integrated plugins over hand-written integration.
  Keep plugin-specific calls behind our own wrappers, so swapping a plugin means
  editing one file.
- Check plugin and Neovim behaviour against `:help`, the plugin's own docs, or its
  source, and cite them. Record anything verified under the decisions in `PLAN.md`.

## Testing

- This is Stephen's daily editor: `~/.config/nvim` is a symlink to this repo, so the lockfile
  `nvim-pack-lock.json` lands here. Changes go live the next time he starts `nvim`.
- Run `scripts/smoke` before asking Stephen to try anything, and before every commit.
  It fails on any startup error or message. Pass files to open them too, e.g.
  `scripts/smoke test.py`. It tests the checkout it lives in and checks after `VimEnter`;
  after editing the script, run `scripts/smoke --self-test`.
- The old LazyVim config is at `~/.config/nvim-lazyvim` (run it with `lv`). Reference only.
