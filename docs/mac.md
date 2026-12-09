# Rebuilding my Mac

> From a wiped Mac to my whole setup. Most of it is one command ({4}); the rest is signing in and permissions, which no script can do.

Four layers, in this order: the Brewfile (apps and tools), chezmoi (configs), macOS settings (not scripted yet), and the checklist below for everything else.

---

## Keep these up to date {0}

So a rebuild has everything, before anything goes wrong:

- [ ] **`packages/Brewfile` matches the Mac.** After installing something, add its line. Or run `tools/scan-mac.sh`: it lists what's installed but missing from the Brewfile, and the reverse.
- [ ] **Configs saved:** `chezmoi re-add`, then `chezmoi push`.
- [ ] **In Bitwarden, never in this repo:** SSH keys and `~/.ssh/config`, `~/.config/sayel/private-words`, app signing keys in `~/.tauri/`, GitHub recovery codes.
- [ ] **Apps not from brew:** the scan lists `/Applications` too. Anything installed some other way is either a cask in the Brewfile or a line in {9} or {10}.

---

## On the new Mac

### macOS {1}

Sign in to the Apple ID, install updates.

### Apple's developer tools {2}

git, compilers, `make`:

```bash
xcode-select --install
```

### Homebrew {3}

Paste the install line from [brew.sh](https://brew.sh/). When it finishes it prints two or three lines under "Next steps" starting `echo` and `eval`: run them. They put brew on the PATH in `~/.zprofile`; without them {4} can't find `brew`. Check:

```bash
brew --version
```

It should print `Homebrew` and a version number.

### Everything else {4}

```bash
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply blaziikun/.dotfiles
```

- It asks the **git name** (the one my commits use) and **email** (the `…@users.noreply.github.com` one).
- It puts every config in place, then runs `brew bundle` on `packages/Brewfile`. That takes a while. A line or two failing doesn't stop the rest; it says which at the end.
- It leaves `bin/chezmoi` in the folder it ran from. Once brew's own chezmoi is in, `rm -rf ./bin`.

### Passwords first {5}

Open Bitwarden and sign in. Everything after this needs it.

### GitHub {6}

```bash
gh auth login
gh auth setup-git
```

`gh auth login`: GitHub.com → HTTPS → browser, as blaziikun.

### From Bitwarden {7}

Make the folders, copy `~/.ssh`, the private-words file and any app signing keys (`~/.tauri/`) back from Bitwarden, then lock them down:

```bash
mkdir -p ~/.ssh ~/.config/sayel ~/.tauri
chmod 700 ~/.ssh && chmod 600 ~/.ssh/* ~/.config/sayel/private-words
chmod 700 ~/.tauri && chmod 600 ~/.tauri/*
```

The `chmod` line goes after the files are in.

### Neovim {8}

Open `nvim`, wait for the plugins to install, then:

```
:Lazy restore
:checkhealth
```

### Permissions and sign-ins {9}

System Settings → Privacy & Security → Accessibility:

- **AeroSpace:** needs it to move windows. Its keys: [`dot_config/aerospace`](../dot_config/aerospace/aerospace.toml) (focus is `Ctrl+Alt+h/j/k/l`, so nvim keeps `Alt+h/j/k/l`).
- **Ice:** needs it, and Screen Recording, to manage the menu bar.
- **Ghostty:** needed for `Space m s` (Safari split beside nvim).

Then sign in to Zen and Zed, and set up Ice and LaunchOS (their settings live in the apps, not here). Zed installs its theme by itself the first time it opens (`auto_install_extensions` in its settings).

### Tools with their own installers {10}

Two things I use come from their makers' own installers, not brew. Both put themselves on the PATH and update themselves.

**Rust** (the Tauri apps need it): the official installer, accepting the defaults:

```bash
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
```

**Claude Code:**

```bash
curl -fsSL https://claude.ai/install.sh | bash
```

Open a new terminal, then check both: `cargo --version` and `claude --version` each print a version.

### Projects {10.1}

All in one folder in home:

```bash
mkdir -p ~/<projects-folder> && cd ~/<projects-folder>
git clone https://github.com/blaziikun/<project>.git
```

A project that puts something on the machine itself (a command in `~/.local/bin`, say) sets it up from its own repo: its README has the step. Nothing project-specific lives here.

---

## A Mac that already has configs {11}

The first time on my current Mac, everything's already there. Look before chezmoi overwrites anything: {1.3} in [`chezmoi.md`](chezmoi.md) (or {1.1} if the repo isn't on GitHub yet).

Apps installed by hand (Zen, Zed) show as "already installed" when the Brewfile runs. Hand each one to brew once, then run the Brewfile again:

```bash
brew install --cask --adopt zen zed
brew bundle --file="$(chezmoi source-path)/packages/Brewfile"
```

If adopting fails with `Operation not permitted` on `/Applications/Zen.app`, macOS is protecting the app from changes: System Settings → Privacy & Security → App Management → turn on the terminal (Ghostty), open a new tab, run the two lines again.

If `font-ibm-plex-mono` complains the same way, the font's already there and works as it is. Brew only needs it on a fresh Mac.

> macOS settings (Dock, Finder, trackpad, dark mode) are in `run_once_macos-defaults.sh.tmpl`, from the 9 Dec scan. chezmoi runs it once per machine. After changing a setting by hand, run the scan again and copy the new value in.
