# NeoVim Build Guide w/ Terminal Emulator Setup

> The thought process and every step for my setup, on macOS, Windows and Arch.
>
> If you lose everything: {0} → `chezmoi init --apply blaziikun/.dotfiles` → open nvim → `:Lazy restore`. Everything else in here is the *why*, so it can be fixed and grown without starting over.
>
> It all lives in the `.dotfiles` repo: nvim is `dot_config/nvim`, next to Ghostty, kitty, WezTerm and starship. chezmoi puts each where it goes ({1.8}).

---

## Pre-requisites {0}

What each tool is actually for (so you know what's safe to skip):

| Tool | Why my setup needs it | Skip it? |
| --- | --- | --- |
| `git` | lazy.nvim downloads every plugin with git | NEVER |
| `neovim` **0.12+** | treesitter's `main` branch + `vim.lsp.config` need it | NEVER |
| C compiler + `make` | builds treesitter parsers + telescope-fzf-native | no (no colours in code without it) |
| `tree-sitter-cli` | treesitter uses it to install parsers | no (same reason) |
| `ripgrep` | `<leader>fg` live grep | live grep breaks |
| `fd` | faster `<leader>ff` | fine, telescope falls back |
| `node` | pyright (Python LSP) | lose Python LSP |
| `lazygit` | `<leader>lg` | lose the git UI |
| `glow` | `:Glow`, markdown in the terminal | lose that one command |
| `python3`, `g++` | `<leader>r` runs code | can't run code |
| LaTeX + a PDF viewer | vimtex | only if you do LaTeX |
| IBM Plex Mono | my terminal font (Ghostty + kitty) | falls back to a default font |
| `starship` | the prompt, see {1.7} | yes, the shell just looks plain |
| `chezmoi` | backups across machines, see {1.8} | yes but don't lol |

Checklist:

- [ ] tools installed for your OS ({2.1} Mac, {2.2} Arch, {3} Windows)
- [ ] `nvim --version` says **0.12 or higher**
- [ ] terminal installed (Ghostty on Mac, kitty on Arch, WezTerm on Windows)
- [ ] internet on for the first launch (plugins and language servers download)

> No Nerd Font needed for icons: Ghostty, kitty and WezTerm all have Nerd Font icons built in. IBM Plex Mono is only there because I like how it looks (WezTerm uses its built-in JetBrains Mono).

---

## Universal setup: NeoVim {1}

### The big idea {1.1}

Neovim only ever reads **one file**: `init.lua` in its config folder. Everything else happens because that file (or something it loads) asks for it.

```
init.lua
 │  require("core")          → lua/core/init.lua   (dots = folders, init.lua is the default file)
 │     ├── options            → how the editor behaves
 │     ├── keymaps            → my shortcuts
 │     ├── autocmds           → "when X happens, do Y"
 │     ├── lazy               → installs + loads every file in lua/plugins/ (one plugin each)
 │     ├── commands           → my own :Commands
 │     └── preview            → :Preview, which browser markdown opens in
 │
 │  require("ui.fork")       → saving a theme file re-applies it
 │  require("ui.terminal")   → terminal background follows the theme
 └  colorscheme sayel-night  → colors/sayel-night.lua → builds the theme
```

There are also a few **magic folder names** Neovim scans by itself, no `require` needed:

| Folder | Neovim does this automatically |
| --- | --- |
| `lua/` | where `require("x.y")` looks (`lua/x/y.lua`) |
| `colors/` | every file here = a theme name for `:colorscheme` |
| `after/ftplugin/` | `python.lua` runs every time a Python file opens (after Neovim's own defaults, so mine win) |

That's the whole trick. If something isn't loading, it's either not `require`d or it's in the wrong magic folder.

Where things live per OS:

| | Config (BACK THIS UP) | Plugins / data (auto, NEVER back up) |
| --- | --- | --- |
| Mac / Arch | `~/.config/nvim` | `~/.local/share/nvim` |
| Windows | `~\.config\nvim` (the repo sets this up, see {3}) | `%LOCALAPPDATA%\nvim-data` |

Inside nvim, `:echo stdpath("config")` tells you exactly where it's reading from.

### Folder structure {1.2}

```
~/.config/nvim/                         ← chezmoi puts it here (no chezmoi? YOU PASTE THIS FOLDER HERE)
├── init.lua                            ← the ONE file nvim reads. leader key, then core + theme
├── lazy-lock.json                      ← exact version of every plugin. THIS is what makes a rebuild identical
├── README.md                           ← the one-page map
├── colors/                             ← every theme the pickers can show
│   ├── sayel-night.lua                 ← my custom themes are 1-line stubs: require("ui").load("sayel-night")
│   ├── my-<name>.lua / .vim            ← copies of defaults I own (made by Ctrl+e / :EditColors)
│   └── approved.json                   ← ORDER of <leader>cs + which defaults show + which of mine are hidden
├── after/
│   └── ftplugin/                       ← per-language settings (cpp.lua = 100-col line)
└── lua/
    ├── core/                           ← editor basics, no plugin settings in here
    │   ├── init.lua                    ← just requires the ones below, IN ORDER
    │   ├── options.lua                 ← indent (4 spaces), wrapping, undo history, splits...
    │   ├── keymaps.lua                 ← my shortcuts (keys only one plugin uses live with that plugin)
    │   ├── autocmds.lua
    │   ├── lazy.lua                    ← downloads lazy.nvim itself if missing, then loads plugins/
    │   ├── commands.lua                ← :EditColors :ForkColors :ExportColors :GitBlameLine
    │   └── preview.lua                 ← :Preview [browser], the list of browsers at the top
    ├── plugins/                        ← ONE FILE PER PLUGIN (or a small group). lazy loads them all
    │   ├── telescope.lua               ← fuzzy finder (+ fzf-native)
    │   ├── treesitter.lua              ← syntax parsing (main branch setup)
    │   ├── lsp.lua                     ← mason + language servers
    │   ├── cmp.lua                     ← autocomplete
    │   ├── oil.lua / neo-tree.lua      ← file browsers
    │   ├── lualine.lua / noice.lua     ← status bar / messages + notify
    │   ├── dashboard.lua               ← start screen (Kirby!)
    │   ├── markdown.lua                ← render-markdown, markdown-preview, glow, toc
    │   ├── vimtex.lua                  ← LaTeX (PDF viewer picked per OS)
    │   ├── code-runner.lua             ← <leader>r (works on Windows too)
    │   ├── lazygit.lua
    │   ├── themes.lua                  ← nightfox + ayu (the non-custom themes I use)
    │   └── icons.lua
    └── ui/                             ← everything visual
        ├── init.lua                    ← the theme LOADER (palette + groups → colours on screen)
        ├── palettes/                   ← my colour choices, one file per custom theme
        ├── groups/                     ← the rules: which colour goes where (shared by ALL my themes)
        │   ├── base.lua                ← editor UI: bg, cursor, popups, diagnostics, diffs...
        │   ├── syntax.lua              ← code + markdown colours
        │   └── plugins.lua             ← plugin-specific tweaks (all commented out for now)
        ├── themes.lua                  ← which themes exist, what kind, approved/hidden lists
        ├── picker.lua                  ← the two telescope pickers + their Ctrl keys
        ├── fork.lua                    ← editable copies + live reload on save
        ├── export.lua                  ← snapshots any loaded theme into a file I own
        ├── preview_css.lua             ← :PreviewTheme, builds the preview page's colours from a theme
        ├── terminal.lua                ← tells Ghostty/kitty/WezTerm to match the theme bg
        └── util.lua                    ← colour blending helper
```

The preview page's CSS isn't in here: `preview_css.lua` writes it into nvim's cache folder each time, from whichever theme you pick.

### Load order and why it matters {1.3}

1. **Leader key first** (`init.lua`, top). Any keymap made before this uses the wrong leader.
2. **Homebrew PATH** (Mac only, behind `has("mac")`, so the same file works everywhere).
3. **core** → options, keymaps, autocmds, then **lazy** (plugins), then commands.
4. **Theme last**, so plugins already exist when colours land and lualine/dashboard pick them up.

Rule: if A needs B, B goes higher up. That's it.

### The theme system {1.4}

The part I built myself, so the part most worth understanding.

```
palettes/sayel-night.lua   →  WHAT colours   (bg = "#161616", keyword = "#815bb5", ...)
groups/base|syntax.lua     →  WHERE they go  (Comment = fg_subtle, DiagnosticError = error, ...)
ui/init.lua (the loader)   →  glues them together + applies
colors/sayel-night.lua     →  1 line, so :colorscheme sayel-night works
```

**Why split it like this:** every custom theme shares the same rules. Fix or add a rule in `groups/` once and **all** my themes get it. A new theme = a new palette file, nothing else.

Every palette needs **the same keys** (copy an existing one, never start blank):

`bg bg_popup bg_highlight fg fg_dim fg_subtle border keyword func string type constant variable accent_primary accent_secondary cursor selection_bg selection_fg error warn info hint h1–h6 git_add git_change git_delete`

plus `meta = { background = "dark" | "light", transparent = true | false }`.

**Lessons learned the hard way (don't undo these):**

| Thing | Why |
| --- | --- |
| Loader does `hi clear` → set background → `hi clear` AGAIN → set name | otherwise switching dark ↔ light leaves ~200 groups in the OLD mode's colours (light cyan on white = invisible) |
| Loader clears the `require` cache | otherwise editing a palette needs a restart |
| `transparent = true` sets bg to `NONE`, but the loader still saves `vim.g.theme_bg` | the terminal needs a real colour to tint the blur, or it keeps the previous theme's bg |
| Any group I DON'T set uses Neovim's own colours | that's why `base.lua` is long. If something looks off-theme, it's a missing group |
| Dashboard colours re-applied on every theme change | every `:colorscheme` wipes all highlights first |

**My themes** (`<leader>cs`, in this order, from `colors/approved.json`):

| Theme | Kind | Look | Glass? |
| --- | --- | --- | --- |
| sayel-night | custom | my main one: the sayel terminal colours as an editor theme (see {2}) | yes |
| sayu-light | custom | sayel-night's daytime twin, same colours darkened for light glass | yes |
| ayu-light | plugin (neovim-ayu) | soft cream day theme, my fav default | no |
| lamplight | custom (single file) | ayu-light for night: toffee browns, creme, caramel, honey | no |
| doodelbob | custom | pencil on white paper, monochrome sketch | no |
| chalkbob | custom | doodelbob's night twin: chalk on a blackboard | no |
| icy-winter | custom | Zed's Catppuccin Iced Latte: icy blue-white + navy text | no (solid) |
| default | built-in | Neovim's own | no |
| darkness | custom | opaque near-black void | no |
| wildcharm | built-in | | no |
| quiet | built-in | near-monochrome | no |
| expresso | custom | Catppuccin Mocha-style dark | yes |
| terafox / duskfox / nightfox | plugin (nightfox.nvim) | | no |

**Day / night pairs:** sayu-light ↔ sayel-night · ayu-light ↔ lamplight · doodelbob ↔ chalkbob

**Two ways a custom theme can be built:**

- **Palette theme** (most of mine): `palettes/<name>.lua` + a 1-line `colors/<name>.lua`. Uses the shared `groups/` rules. Best for themes designed from scratch.
- **Single-file theme** (lamplight, anything from `Ctrl+e` / `:ExportColors`): one `colors/<name>.lua` with a palette table `c = { ... }` at the top and every highlight below. Best for themes based on someone else's (keeps their exact layout). Edit the palette at the top, save, done.

**Glass vs solid:** `transparent = true` themes let the terminal's blurred background through, so how see-through they are comes from the TERMINAL (`background-opacity = 0.7` for me), not nvim, and it's the same for every theme. Light themes on 70% glass over a dark wallpaper go grey, which is why icy-winter is solid.

**Finding a missing group:** cursor on the ugly thing → `:Inspect` → it names the group → add it to `groups/base.lua` or `syntax.lua` with a palette key → save (it reloads by itself).

**Picker + commands:**

| Key / Command | Does |
| --- | --- |
| `<leader>cs` | my themes, in the `order` from `colors/approved.json` (move lines to reorder, mind the commas) |
| `<leader>cS` | ALL installed themes, tagged (● = in my list) |
| `Ctrl+e` (in picker) | edit it. If it isn't mine, makes `my-<name>` first and opens that |
| `Ctrl+o` (in picker) | view the original source, read-only |
| `Ctrl+a` (in picker) | approve/unapprove a default · hide/unhide one of mine |
| `:EditColors [name]` | same as Ctrl+e (run it inside a read-only source file to copy THAT one) |
| `:ForkColors new [source]` | copy any theme under a new name (custom → new palette) |
| `:ExportColors name` | snapshot whatever's loaded right now into `colors/name.lua` |

Saving ANY file in `colors/`, `palettes/` or `groups/` re-applies it instantly.

### Plugins (lazy.nvim) {1.5}

- `core/lazy.lua` downloads lazy.nvim itself if it's missing (that's why a fresh machine just works).
- `lua/plugins/` is the list: **every file in it = one plugin** (or a small group), returning `{ "github-user/repo", ...options }`. lazy loads the whole folder by itself (`{ import = "plugins" }` in `core/lazy.lua`).
- `lazy-lock.json` remembers the exact commit of every plugin.

| Command | When |
| --- | --- |
| `:Lazy` | see everything: status, errors |
| `:Lazy restore` | **fresh machine**: install the exact versions from the lockfile |
| `:Lazy update` | grab new versions (then TEST, then back up the new lockfile) |
| `:Lazy sync` | install missing + update + clean removed |
| `:checkhealth` | "why is X broken" (`:checkhealth lazy`, `:checkhealth vim.lsp` etc.) |

> An update broke something? Get the old `lazy-lock.json` back (`chezmoi cd`, `git log`, check it out) → `:Lazy restore`. Back to working in 30 secs.

**What's installed and why:**

| Plugin | Job |
| --- | --- |
| telescope (+ fzf-native) | fuzzy find files / text / themes |
| nvim-treesitter | real syntax understanding → better colours. **`main` branch** (see below) |
| mason + mason-lspconfig + nvim-lspconfig | install + start language servers (clangd, pyright, matlab_ls) |
| nvim-cmp (+ its sources, LuaSnip) | the autocomplete dropdown |
| oil | file browser as a buffer (`-`) |
| neo-tree | sidebar tree (`<leader>b`) |
| lualine | status bar (theme = auto, follows my colours) |
| noice + nvim-notify + nui | nicer messages, cmdline and popups |
| dashboard-nvim | start screen |
| render-markdown / markdown-preview / glow | markdown in the editor / in the browser / in the terminal |
| vim-markdown-toc | table of contents for markdown |
| vimtex | LaTeX |
| code_runner | `<leader>r` runs the current file |
| lazygit.nvim | `<leader>lg` |
| nightfox / neovim-ayu | the non-custom themes I use (nightfox, duskfox, terafox, ayu-light) |

**Treesitter note:** the `main` branch is a rewrite. The old `setup({ ensure_installed, highlight })` does NOTHING on it. Mine uses `.install({...})` + a `FileType` autocmd that runs `vim.treesitter.start()`. Needs nvim 0.12+, `tree-sitter-cli` and a C compiler. Check it works: open a Python file → `:Inspect` on a word should show `@...` groups.

**LSP note:** mason-lspconfig v2 switches installed servers on by itself. `:Mason` to install more, `:checkhealth vim.lsp` if one isn't attaching.

**markdown-preview note:** its server comes ready-made (the build step downloads it), so no node or yarn needed on any OS. `:Lazy build markdown-preview.nvim` if it ever didn't download.

### Keymaps cheat sheet {1.6}

Leader = `Space`

| Keys | Does |
| --- | --- |
| `<leader>ff` / `fg` / `fb` / `fh` | find files / grep text / open buffers / help |
| `<leader>cs` / `cS` | my themes / all themes |
| `-` | Oil sidebar (far left, 30 wide). Inside Oil, `-` = up a folder |
| `<leader>b` | toggle Neo-tree |
| `<leader>t` | terminal along the bottom, 10 tall (`Esc` gets out of terminal mode) |
| `<leader>lg` | LazyGit |
| `<leader>r` | run the file (Python, C++, MATLAB, see `plugins/code-runner.lua`) |
| `<leader>mp` / `ms` / `mt` | markdown preview: default browser / Safari split beside nvim (Mac) / which theme colours the page |
| `Alt + h/j/k/l` | move between windows (works in terminal + insert too) |
| `Ctrl+Space` / `Tab` / `S-Tab` / `Enter` | autocomplete: open / down / up / confirm |

> Mac: Alt keys need two things, both in the repo already. `macos-option-as-alt = true` in Ghostty, or Option types `˙∆˚¬`. And AeroSpace off plain Alt, or it takes `Alt+h/j/k/l` before Ghostty ever sees them (mine is on `Ctrl+Alt`, see {2.1}).

### The shell and the prompt {1.7}

Not nvim, but the terminal around it. The repo sets up each OS's shell:

| | Mac | Arch | Windows |
| --- | --- | --- | --- |
| Shell file | `~/.zshrc` | `~/.zshrc` | `~/.config/powershell/profile.ps1` (loaded by one line in PowerShell's own profile, see {3}) |
| Starts | starship, `EDITOR=nvim` | same | same |

Starship config: `~/.config/starship/starship.toml` on all three, found through `STARSHIP_CONFIG` (set in `.zshrc`; on Windows the repo sets it once). The bits worth knowing:

- `➜` in green instead of `❯`, no blank line between prompts.
- No "via Python/Node/…" and no package versions.
- **user@host only over SSH** (starship's default). On my own machines neither name shows, so a screenshot needs no editing. SSH into the homelab and it's there, where it's actually useful.

> fzf and zoxide are in some of the package lists but no shell file starts them yet. Whether they stay gets decided by the scans ({1.3} of `chezmoi.md`). Arch on bash instead of zsh? The `.zshrc` does nothing there, and a `.bashrc` needs adding.

### Backups with chezmoi {1.8}

This config lives in the `.dotfiles` repo as `dot_config/nvim`, and chezmoi copies it to `~/.config/nvim` on every machine. This IS the "lost everything" plan. Full details in [`chezmoi.md`](chezmoi.md); the short version:

**Brand new machine:**

```bash
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply blaziikun/.dotfiles
nvim
```

then `:Lazy restore` inside nvim.

**Day to day:**

| Command | When |
| --- | --- |
| `chezmoi re-add` | edited files normally, save those changes into chezmoi |
| `chezmoi diff` | what would change if applied |
| `chezmoi apply` | repo → real files |
| `chezmoi update` | pull from GitHub + apply in one go |
| `chezmoi push` | commit + push the repo |

Which file lands on which OS: {3.3} of `chezmoi.md`.

> NEVER ADD `~/.local/share/nvim` OR `nvim-data` (plugins). They're huge and get rebuilt from `lazy-lock.json` anyway.

### How to grow it {1.9}

Recipes, so nobody has to remember where stuff goes:

**New custom theme**

1. `<leader>cs` → highlight the closest theme → `Ctrl+e`... or `:ForkColors sayel-dusk sayel-night`
2. Change hex values in the palette that opens → save → it's live
3. Light theme? `meta.background = "light"`. Glassy? `meta.transparent = true`

**Something is the wrong colour in ALL my themes**

`:Inspect` on it → add that group to `groups/base.lua` / `syntax.lua` with a palette key → save.

**Themed borders for a plugin** (telescope, neo-tree, cmp...)

Uncomment / add in `groups/plugins.lua` (there's a commented template already). Group names come from `:Inspect` or the plugin's README ("highlight groups" section).

**Add a plugin**

1. New file `lua/plugins/name.lua` → `return { "user/repo", opts = {} }` (`opts = {}` = run its setup with defaults; settings go inside `opts`)
2. Needs code, not just settings? `config = function() ... end` instead (see `telescope.lua`)
3. Keys only that plugin uses go in its file as `keys = { ... }` (see `lazygit.lua`), so it only loads when you press them
4. Restart → lazy installs it → back up the new `lazy-lock.json`

**Add a language** (e.g. Rust)

1. `:Mason` → install its LSP → add the name to `ensure_installed` in `plugins/lsp.lua`
2. Add the parser (`"rust"`) to the list in `plugins/treesitter.lua`
3. Language-only settings (different indent, column line): `after/ftplugin/rust.lua`
4. Run command: add it to `filetype = { ... }` in `plugins/code-runner.lua`

**Add a keymap**

`core/keymaps.lua`, always with a `desc = "..."` (shows up in telescope keymaps + makes future me less confused). Check it's free first: `:map <leader>x`.

**Rules of thumb**

- One job per file. If a file starts doing two things, split it.
- Never edit files in the plugins/data folder. Copy the thing into the config and change it there (that's literally what `:EditColors` does for themes).
- Test after every `:Lazy update`, then back up the lockfile.
- Something broke after an edit? `nvim --clean` opens with NO config (proves it's the config), then `:messages` in normal nvim shows the error.

---

## The sayel look: terminals {2}

Same look in all 3 terminals: **sayel colours**, charcoal `#303030` background at **70% glass + blur**, golden cursor, tight padding.

| | Mac: Ghostty | Arch: kitty | Windows: WezTerm |
| --- | --- | --- | --- |
| Config | `~/.config/ghostty/config.ghostty` | `~/.config/kitty/kitty.conf` | `~/.config/wezterm/wezterm.lua` |
| Colours | `themes/sayel` file | inside `kitty.conf` | `config.colors` |
| Background | `303030` @ 0.7 + blur | `#303030` @ 0.7 + blur | `#303030` @ 0.7 + Acrylic |
| Font | IBM Plex Mono Light 13 | IBM Plex Mono Light 13 | JetBrains Mono 13 (built in) |
| Reload | `Cmd+Shift+,` | `Ctrl+Shift+F5` | saving reloads it |

**The sayel family:** my terminal colours and my nvim theme are the SAME palette. sayel-night's colours are literally my 16 terminal colours:

| # | Name | Hex | In sayel-night it's... |
| --- | --- | --- | --- |
| 0 | haxor blue | `#010921` | h6 heading (why h6 is nearly invisible on dark!) |
| 1 | mona lisa | `#9b291c` | h5 heading |
| 2 | djangorebornagain | `#41a83e` | constants, h4 |
| 3 | belafante day | `#97522c` | types |
| 4 | underthesea | `#00599d` | (not used) |
| 5 | purple rain | `#815bb5` | keywords |
| 6 | neobones-light | `#3b8992` | operators, search, links, h1 |
| 7 | ryuuko | `#ececec` | variables |
| 8 | sayel charcoal | `#101010` | |
| 9 | haxor red | `#ff1010` | errors |
| 10 | matrix | `#90d762` | strings, h2 |
| 11 | belafante night | `#eaa549` | current line number, warnings |
| 12 | spring | `#1dd3ee` | info |
| 13 | pro light | `#ff7eff` | functions |
| 14 | ayu-light | `#7ff1cb` | hints, h3 |
| 15 | solarised-dark patched | `#fcf4dc` | |
| | cursor / text | `#e3bf21` / `#577d8d` | cursor |
| | selection | `#4d5e65` / `#b7cbcb` | selection |

Change a colour? Change it in all three terminal configs AND `palettes/sayel-night.lua` so they stay twins.

**How nvim and the terminal background talk:** every theme switch, `ui/terminal.lua` sends the theme's bg colour to the terminal (escape code `OSC 11`), and puts `#303030` back when nvim quits.

- **Glass themes** (`transparent = true`): nvim draws no background, so the terminal's 70% glass shows through, tinted with the theme's bg.
- **Solid themes**: nvim paints its own background over the glass.

### MacOS: Ghostty {2.1}

`brew bundle` installs everything from `packages/Brewfile` ({4} of `mac.md`). By hand, the nvim part:

```bash
xcode-select --install
brew install neovim ripgrep fd fzf tree-sitter-cli node lazygit glow chezmoi starship
brew install --cask ghostty font-ibm-plex-mono
brew install --cask mactex-no-gui skim
```

The last line is LaTeX, only if you need it.

```
~/.config/ghostty/
├── config                 ← main settings
└── themes/
    └── sayel              ← my colours, no file extension (`theme = sayel` loads it)
```

The lines in [`config.ghostty`](../dot_config/ghostty/config.ghostty) that matter:

| Line | Why |
| --- | --- |
| `theme = sayel` | loads `themes/sayel` |
| `background = 303030`, `background-opacity = 0.7`, `background-blur = true` | the glass. Wins over the theme file's own `background = #ffffff`, which never shows |
| `font-family = "IBM Plex Mono"`, `font-size = 13`, `font-style = Light`, `adjust-cell-height = 10%` | the font |
| `macos-titlebar-style = transparent` | colours go right to the top |
| `macos-option-as-alt = true` | Option acts as Alt, so nvim's `Alt+h/j/k/l` work |

**AeroSpace** (the tiling window manager) is on the Mac too, and out of the box it takes `Alt+h/j/k/l` for itself, globally, before Ghostty sees them. [`dot_config/aerospace/aerospace.toml`](../dot_config/aerospace/aerospace.toml) is its default config with focus moved to `Ctrl+Alt+h/j/k/l`. After changing it: `aerospace reload-config`.

- [ ] `macos-option-as-alt = true` in Ghostty (Alt keymaps!)
- [ ] AeroSpace focus on `Ctrl+Alt`: `:vsplit` in nvim, then `Alt+l` / `Alt+h` should hop between the two halves
- [ ] IBM Plex Mono installed (`brew install --cask font-ibm-plex-mono`)
- [ ] Finder hides `~/.config`: `open ~/.config/ghostty`, or `Cmd+Shift+.`
- [ ] LaTeX viewer on Mac is Skim (already set in `plugins/vimtex.lua`)

### Arch: kitty {2.2}

`chezmoi apply` installs `packages/pacman.txt`, once that list has been checked against the machine. By hand:

```bash
sudo pacman -S --needed base-devel git neovim ripgrep fd fzf tree-sitter-cli nodejs npm lazygit glow chezmoi starship python kitty ttf-ibm-plex
sudo pacman -S --needed texlive zathura zathura-pdf-mupdf
```

The second line is LaTeX + a viewer, only if you need it.

[`~/.config/kitty/kitty.conf`](../dot_config/kitty/kitty.conf) is my Ghostty setup translated: same colours, glass and font, with the Ghostty equivalent in each section's heading.

- [ ] `background_blur` only works on KDE Plasma. On Hyprland and other tiling WMs the compositor does the blur
- [ ] Nerd Font icons are built into kitty (0.36+), and Alt+hjkl just works on Linux
- [ ] The Homebrew PATH line in `init.lua` skips itself off the Mac, nothing to delete

---

## Win 11: WezTerm {3}

**Before anything**, let local scripts run (chezmoi's setup scripts and every PowerShell profile need it; `CurrentUser` = no admin):

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

`chezmoi apply` installs `packages/winget.txt`, once that list has been checked against the PC. By hand:

```powershell
winget install Neovim.Neovim Git.Git BurntSushi.ripgrep.MSVC sharkdp.fd junegunn.fzf
winget install tree-sitter.tree-sitter-cli OpenJS.NodeJS.LTS Python.Python.3.12
winget install JesseDuffield.lazygit charmbracelet.glow twpayne.chezmoi Starship.Starship
winget install wez.wezterm Microsoft.PowerShell
```

C compiler (treesitter parsers need it, the annoying one): install **Visual Studio Build Tools** → tick **"Desktop development with C++"**. Restart the terminal after.

**The same-folder trick:** Windows nvim reads `%LOCALAPPDATA%\nvim` by default, BUT it respects `XDG_CONFIG_HOME` like Mac and Linux do. The repo's one-time script (`run_once_windows-env.ps1`) sets it, so every OS uses `~/.config/nvim` and the repo needs ONE copy. It also sets `STARSHIP_CONFIG` and hooks up the PowerShell profile. Check, in a **new** terminal:

```powershell
nvim --headless "+echo stdpath('config')" +q
```

It should print `C:\Users\{YOU}\.config\nvim`.

```
C:\Users\{YOU}\
├── .config\
│   ├── nvim\                ← same nvim folder as Mac/Arch
│   ├── starship\            ← same prompt
│   ├── wezterm\
│   │   └── wezterm.lua      ← WezTerm config
│   └── powershell\
│       └── profile.ps1      ← starship + EDITOR (my profile)
├── Documents\               (OneDrive may have moved this, the script finds it either way)
│   ├── PowerShell\
│   │   └── profile.ps1      ← one line that loads ~\.config\powershell\profile.ps1
│   └── WindowsPowerShell\
│       └── profile.ps1      ← same line, for the old blue PowerShell
└── AppData\
    └── Local\
        └── nvim-data\       ← plugins (auto-made, never back up)
```

[`wezterm.lua`](../dot_config/wezterm/wezterm.lua) checks which OS it's on, so it works on a Mac too. Notes on it:

- `window_decorations = 'RESIZE'` hides the title bar on Windows too, so there's nothing to drag. Want the normal min/max/close buttons? `'INTEGRATED_BUTTONS|RESIZE'`.
- Font: JetBrains Mono is built into WezTerm. Same look as Ghostty → install IBM Plex Mono and use `wezterm.font('IBM Plex Mono', { weight = 'Light' })`.
- `pwsh.exe` = PowerShell 7 (`winget install Microsoft.PowerShell`), not the old blue Windows PowerShell.

**Where WezTerm looks for its config** (first one found wins):

1. `wezterm.lua` next to `wezterm.exe` (e.g. `C:\Program Files\WezTerm\`) ← an update or reinstall can WIPE this one
2. `%XDG_CONFIG_HOME%\wezterm\wezterm.lua` (set by the repo, so this is mine)
3. `C:\Users\{YOU}\.config\wezterm\wezterm.lua` (same file)
4. `C:\Users\{YOU}\.wezterm.lua` ← where mine used to live. An old copy here does nothing now

> WezTerm "reset itself"? Either the config has an error (WezTerm shows a red error and falls back to its DEFAULTS, so it looks reset but the file's still there: `Ctrl+Shift+L` opens the debug log), or a `wezterm.lua` next to `wezterm.exe` is winning over mine. The scan lists every one of those paths.

**Windows notes for MY nvim config** (already handled, just so you know):

| Thing | What happens |
| --- | --- |
| `telescope-fzf-native` needs `make` | skips itself if `make` is missing, telescope still works (slightly slower) |
| `<leader>r` Python | `plugins/code-runner.lua` uses `python` instead of `python3` on Windows |
| `<leader>r` C++ | compiles with `g++` and adds `.exe`. Visual Studio Build Tools has no `g++`, so C++ needs MinGW too. Haven't checked what the PC has: the scan lists every compiler |
| vimtex viewer | SumatraPDF on Windows (`winget install SumatraPDF.SumatraPDF`), Skim on Mac, Zathura on Arch |
| `:Preview` | the default browser on Windows and Arch (the Safari split is Mac only) |

---

## Troubleshooting {4}

| Problem | Fix |
| --- | --- |
| Error wall on first launch | normal-ish, plugins still installing. Wait, `:Lazy` to watch, restart |
| Plugin versions different from before | `:Lazy restore` (uses `lazy-lock.json`) |
| No syntax colours in Python/C++ | `nvim --version` ≥ 0.12? `tree-sitter --version` works? compiler installed? then restart |
| LSP not doing anything | `:checkhealth vim.lsp`, `:Mason` to see if the server's installed |
| Theme looks half-applied / wrong mode | `:Inspect` the bad bit → missing group, add it to `groups/` |
| Light theme on a dark terminal bg | check `meta.background` in the palette + that `ui.terminal` is set up in `init.lua` |
| Alt+hjkl types weird symbols (Mac) | `macos-option-as-alt = true` in Ghostty |
| Alt+hjkl does nothing in nvim but windows jump around (Mac) | AeroSpace has them: its focus keys belong on `Ctrl+Alt` ({2.1}), then `aerospace reload-config` |
| Glass theme looks grey / washed out | that's the terminal's opacity (0.7) over the wallpaper. Make the theme solid (`transparent = false`) or raise the opacity |
| Terminal bg stays a theme colour after quitting nvim | nvim crashed before it could reset it. Open + quit nvim again, or restart the terminal |
| WezTerm suddenly back to defaults | config error (it falls back to defaults) or a `wezterm.lua` next to `wezterm.exe`, see {3} |
| No starship prompt on Windows | new terminal; then {8} of `chezmoi.md` |
| Edited a palette, nothing changed | save inside nvim (live reload is on save), or `:colorscheme <name>` |
| markdown-preview won't open | its server didn't download: `:Lazy build markdown-preview.nvim` (needs internet, no node/yarn) |
| Everything broken | `nvim --clean` works? → it's the config. `:messages` shows the first error |

---

## Quick reference: commands {5}

| Command | Does |
| --- | --- |
| `:Lazy` / `:Lazy restore` / `:Lazy update` | plugins: view / exact rebuild / update |
| `:Mason` | install language servers |
| `:checkhealth` | diagnose anything |
| `:Inspect` | which highlight group is under the cursor |
| `:EditColors` / `:ForkColors` / `:ExportColors` | theme editing (see {1.4}) |
| `:GitBlameLine` | who wrote this line |
| `:RunCode` | run the current file |
| `:Preview [browser]` / `:PreviewTheme` | markdown in a browser / which theme colours it |
| `:MarkdownPreview` / `:Glow` | markdown in the browser / in the terminal |
| `:Oil` / `:Neotree toggle` / `:LazyGit` | files / tree / git |
| `:echo stdpath("config")` | where nvim is reading the config from |

---

- First written: October 23rd 2026 · Last updated: November 21st 2026 (everything in `~/.config` on Windows too, PowerShell profile, AeroSpace off Alt, prompt names only over SSH)
