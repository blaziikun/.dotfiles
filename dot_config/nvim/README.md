# nvim

My Neovim config: one file per job, my own theme engine, and live markdown preview. Same
config on Mac, Windows and Arch. The full guide (why it works, rebuilding it, fixes) is
[`docs/nvim.md`](../../docs/nvim.md).

## What's where

| Path | What it does |
|---|---|
| `init.lua` | Leader key, `core`, the theme. Nothing else lives here |
| `lazy-lock.json` | Exact plugin versions. `:Lazy restore` goes back to them |
| `lua/core/` | Options, keymaps, autocmds, my commands, the plugin manager, the preview browser |
| `lua/plugins/` | One file per plugin, named after what it does |
| `lua/ui/` | The theme engine: loader, picker, fork/edit, export, terminal background, preview colours |
| `lua/ui/palettes/` | One palette per custom theme (the colours) |
| `lua/ui/groups/` | Which colour each highlight group gets, shared by every palette |
| `colors/` | One small file per theme, plus `approved.json` (my picker's list and order) |
| `after/ftplugin/` | Per-language settings: C++, markdown, Python, TeX |

## Keys I use most

Leader is `Space`.

| Keys | Does |
|---|---|
| `Space f f` / `f g` / `f b` | Find files / search text / open buffers |
| `Ctrl+^` | Back to the last file |
| `Space b` | Neo-tree sidebar |
| `-` | Oil as a narrow sidebar (rename and delete by editing text) |
| `Space t` | Terminal along the bottom (`Esc` leaves terminal mode) |
| `Alt+h/j/k/l` | Move between splits, from insert and terminal mode too |
| `Space c s` / `c S` | Theme picker: mine / every installed theme |
| `Space m p` / `m s` | Markdown preview in the default browser / in Safari, split beside nvim (Mac) |
| `Space m t` | Which theme colours the preview |
| `Space l g` | lazygit |
| `Space r` | Run the current file |

How: `init.lua` loads `core`, `core` loads every file in `lua/plugins`, and the theme comes
last so the plugins are there to be coloured. A custom theme is a palette plus the shared
rules in `groups/`, so one fix there reaches all of them.

## Adding things

- **A plugin:** a new file in `lua/plugins/` returning its spec. lazy.nvim picks it up.
- **A theme:** `Space c s`, highlight the closest one, `Ctrl+e`. Or `:ForkColors <new> <from>`.
  Saving the palette re-applies it.
- **A theme to my picker:** `Ctrl+a` in `Space c S`. The order lives in `colors/approved.json`.
- **A browser for `:Preview`:** a line in `browsers` at the top of `lua/core/preview.lua`.
