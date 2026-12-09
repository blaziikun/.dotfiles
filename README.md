# .dotfiles

My terminal, shell, editor and Neovim setup for macOS, Windows and Arch. One repo,
put in place by [chezmoi](https://www.chezmoi.io/).

<!-- screenshot: Ghostty + nvim in sayel-night. The prompt hides user@host off SSH
     already; strip the image's metadata first (exiftool -all=). -->

## What's here

| | Mac | Windows | Arch |
|---|---|---|---|
| **Neovim** (`dot_config/nvim`) | ✓ | ✓ | ✓ |
| **Terminal** | Ghostty | WezTerm | kitty |
| **Prompt:** starship (`dot_config/starship`) | ✓ | ✓ | ✓ |
| **Shell config** | `.zshrc` | PowerShell profile | `.zshrc` |
| **Zed** (`dot_config/zed`) | ✓ | | |
| **AeroSpace** (`dot_config/aerospace`) | ✓ | | |
| **git** (`dot_gitconfig.tmpl`) | ✓ | ✓ | ✓ |
| **Packages** (`packages/`) | Brewfile | winget.txt | pacman.txt |

All three terminals share the sayel colours and the same glass background. The
Neovim config has its own map: [`dot_config/nvim/README.md`](dot_config/nvim/README.md).

## Install

**Mac or Arch:**
```sh
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply blaziikun/.dotfiles
```

**Windows** (PowerShell). The first line lets local scripts run, which chezmoi's
setup scripts and every PowerShell profile need:
```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
iex "&{$(irm 'https://get.chezmoi.io/ps1')} -- init --apply blaziikun/.dotfiles"
```

It asks for a git name and email once, puts every config in place and installs that
OS's packages. On Windows it also points nvim, starship and PowerShell at `~/.config`.
Then open `nvim` once so the plugins install.

A Mac needs Homebrew first: [`docs/mac.md`](docs/mac.md). A machine that already has
configs should look before it overwrites anything: [`docs/chezmoi.md`](docs/chezmoi.md) {1.3}.

## Borrowing from it

It's my setup, so the install line above brings my apps and my git prompts with it.
To take one part instead:

- **Neovim:** copy `dot_config/nvim` to `~/.config/nvim` and open `nvim`; the plugins
  install themselves. Its map: [`dot_config/nvim/README.md`](dot_config/nvim/README.md).
- **A theme:** each one is a palette in `dot_config/nvim/lua/ui/palettes/` plus a
  two-line file in `colors/`. The terminal versions are in `dot_config/ghostty/themes`.
- **Everything, but look first:** `chezmoi init blaziikun/.dotfiles`, then
  `chezmoi diff`. Nothing changes until `chezmoi apply`.

## Day to day

| I've… | Then |
|---|---|
| changed a config | `chezmoi re-add`, then `chezmoi push` |
| pulled changes on another machine | `chezmoi update` |
| want to see what would change | `chezmoi diff` |
| want everything up to date | `topgrade` |

Everything else (templates, scripts, fixes) is in [`docs/chezmoi.md`](docs/chezmoi.md).

## How it's laid out

Configs live in `dot_config/`, which lands as `~/.config` on all three systems, Windows
included. Only `.zshrc` and `.gitconfig` sit in `~` itself (`dot_` becomes `.`).
`.chezmoiignore` skips what an OS doesn't use, and the `run_` scripts install packages.
`docs/`, `packages/` and `tools/` stay in the repo. Why it's built this way: [`docs/decisions.md`](docs/decisions.md).

## License

[MIT](LICENSE)
