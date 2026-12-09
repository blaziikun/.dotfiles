# Decisions

Each choice, what it beat, and why. Newest at the bottom.

## chezmoi, not Stow or a bare repo

- **Picked:** chezmoi. One repo for three systems. It knows which OS it's on, skips what doesn't belong there, fills in per-machine details from templates and runs the install scripts.
- **GNU Stow:** simpler (one folder of symlinks per app), but it has no idea which OS it's on and is awkward on Windows.
- **A bare git repo in `~`:** no per-OS handling at all, and one `git add .` away from committing the whole home folder.

## Copies, not symlinks

chezmoi copies files into place. Programs read real files and never see the repo. The cost is remembering `chezmoi re-add` after an edit. Worth it: nothing breaks if the repo folder moves.

## Name and email asked per machine

`.chezmoi.toml.tmpl` asks once and keeps the answer on that machine, so no email ever sits in a public repo. The answer is the GitHub noreply address.

## Everything in `~/.config`, Windows too

Windows apps normally keep config in `AppData`. Setting `XDG_CONFIG_HOME` once makes nvim read `~/.config/nvim` like the Mac and Arch do, so the repo needs one copy instead of an OS-specific path. The rest follows the same rule:

- **WezTerm** reads `~/.config/wezterm/wezterm.lua` on every OS, so it moved there from `~/.wezterm.lua`.
- **starship** gets `STARSHIP_CONFIG`, set once.
- **PowerShell** only reads its profile from `Documents`, which OneDrive can move. So my profile lives in `~/.config/powershell`, and the one-time script adds a single line to PowerShell's own profile that loads it. Anything already in that file stays.

Only `.zshrc` and `.gitconfig` stay in `~`, because that's the only place zsh and git look.

## Local scripts allowed on Windows

Windows blocks every `.ps1` by default, which stops chezmoi's scripts and every PowerShell profile. `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` lets scripts made on the machine run and still blocks unsigned ones downloaded from the internet. `Bypass` would allow both, and nothing here needs that.

## Package lists, one per OS

`brew bundle`, `pacman` and `winget` can't share a list, so each OS has its own in `packages/`. Each install script embeds its list's hash, so chezmoi only runs it again when the list changes. The Arch list is my terminal and Neovim tools only; the system itself (bootloader, Hyprland, drivers) belongs in a separate `arch-setup` repo.

## Lists from the machine, not from memory

The Brewfile started as a `brew bundle dump` of my real Mac. The Arch and Windows lists started from my Neovim guide, so they get checked against the machines before their first `apply`: `tools/scan-*` compares what's installed with what the list says. Read-only, and it swaps the username and machine name for placeholders before writing anything.

## AeroSpace on Ctrl+Alt

AeroSpace's default config moves window focus with `Alt+h/j/k/l`, the same keys nvim uses to move between splits, and AeroSpace grabs them before the terminal sees them. Focus moved to `Ctrl+Alt+h/j/k/l`; nothing else changed from its default. The file is AeroSpace's own default with those four lines swapped, so a `diff` against the copy inside the app shows exactly what's mine.

## user@host only over SSH

The prompt used to show my username and machine name all the time. Now it's starship's default: only over SSH, where knowing which machine I'm on actually matters. A screenshot is safe without editing.

## Zed: settings in, the rest out

`settings.json` is config and holds nothing personal. Its theme comes from an extension, so the settings list it in `auto_install_extensions` and a new machine installs it by itself. Zed's other folders aren't config and stay on the machine.

## What's kept out

- **Guides:** the Arch guide is its own repo (`arch-guide`).
- **Private notes and guides:** private repos, never here.
- **`~/.local/bin`:** only links into private projects for now, so none of it is here.
- **Secrets:** SSH keys, tokens, the private-words list live in Bitwarden. The guard workflow and gitleaks check every push.
- **Plugin folders** (`~/.local/share/nvim`, `nvim-data`): rebuilt from `lazy-lock.json`.

## Fresh history

My old dotfiles repo was sorted by OS (`mac/`, `windows/`, `shared/`) and copied by hand. This one started from scratch, with none of the old history.

## git settings that differ per machine

`~/.gitconfig` comes from a template, so anything written into it by hand gets overwritten on the next `apply`. Two ways round that: the GitHub sign-in (`gh auth setup-git`) is in the template whenever `gh` is installed, and anything else machine-only goes in `~/.gitconfig.local`, which the template includes and chezmoi never touches.
