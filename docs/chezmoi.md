# chezmoi: how my dotfiles get onto a machine

> How this repo gets onto a Mac, a Windows PC or an Arch install, and how changes get back into it.
>
> If you only remember one thing: **chezmoi copies, it never syncs by itself.** Edit the real file, `chezmoi re-add` copies the change into the repo, `chezmoi push` sends it to GitHub, `chezmoi update` brings it to another machine.

Written for chezmoi 2.74. Its own docs: [chezmoi.io](https://www.chezmoi.io/).

---

## The idea {0}

Every config exists three times:

```
  GitHub                       each machine
┌─────────────────────┐   git   ┌──────────────────────────┐  apply   ┌──────────────────────────┐
│ blaziikun/.dotfiles │ ⇄ ⇄ ⇄ ⇄ │ ~/.local/share/chezmoi   │ ───────▶ │ the real files           │
│ (the backup)        │         │ "the source": this repo  │ ◀─────── │ ~/.config/nvim, ~/.zshrc │
└─────────────────────┘         └──────────────────────────┘  re-add  └──────────────────────────┘
```

| What chezmoi calls it | What it is | Where |
| --- | --- | --- |
| **source** | this repo, on the machine | `~/.local/share/chezmoi` unless init was given `--source` (mine lives with my other projects). `chezmoi source-path` prints it, `chezmoi cd` takes you there |
| **destination** | the home folder | `~` |
| **target** | what a file *should* be once templates and per-OS rules are worked out | worked out each time, never stored |
| **config** | this machine's own settings + its answers to the setup questions | `~/.config/chezmoi/chezmoi.toml` |
| **state** | what chezmoi last wrote and which scripts already ran | `~/.config/chezmoi/chezmoistate.boltdb` |

- **Copies, not symlinks.** Programs read real files and never know chezmoi exists. ← the cost: remembering `re-add` after an edit
- **Nothing happens on its own.** No background syncing, no watching. Every change is a command you run.
- **One repo, three systems.** `.chezmoiignore` skips what an OS doesn't use, templates fill in per-machine bits ({4}).

---

## Setting up {1}

### The very first time: putting the repo on GitHub {1.1}

Done once, from the Mac. Before starting:

- [ ] `brew install chezmoi gh` done, and `gh auth status` says logged in to the right account
- [ ] the GitHub repo exists and is empty
- [ ] `~/.config/sayel/private-words` exists (from Bitwarden), one word per line, old usernames and machine names included
- [ ] the repo folder is where it will live: `~/.local/share/chezmoi`, or a folder of your own (then step 4 adds `--source <that folder>`)

**1. The secret first**, so the very first push is already checked. This reads the file, so the words never get typed into a command:

```bash
gh secret set PRIVATE_WORDS --repo blaziikun/.dotfiles < ~/.config/sayel/private-words
```

**2. Make it a git repo, THEN run the guard.** The guard reads the list of files from git, so before `git init` it has nothing to check (it now says so and stops, instead of saying "clean"):

```bash
cd <the repo folder>
git init -b main
./tools/guard.sh
```

The last line should print `guard: clean (… private words checked).` Commits use my global git name and email; nothing here sets them.

**3. Commit and push:**

```bash
git add -A
git status
git commit -m "my dotfiles"
git remote add origin https://github.com/blaziikun/.dotfiles.git
git push -u origin main
gh run watch
```

`gh run watch` follows the guard on GitHub; it should end with a green tick.

**4. Let chezmoi take over the real files:**

```bash
chezmoi init
chezmoi diff
chezmoi apply
```

`chezmoi init` with no repo name uses `~/.local/share/chezmoi`; for a folder of your own, `chezmoi init --source <that folder>`, and the config remembers it. Either way it asks the two setup questions ({4.2}). Read the whole diff before `apply`.

### A brand new machine {1.2}

**Mac or Arch:**

```bash
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply blaziikun/.dotfiles
```

**Windows** (PowerShell):

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
iex "&{$(irm 'https://get.chezmoi.io/ps1')} -- init --apply blaziikun/.dotfiles"
```

What that does, in order:

1. Downloads chezmoi into `./bin` (in whatever folder you ran it from).
2. Clones `blaziikun/.dotfiles` into `~/.local/share/chezmoi`, or the folder given with `--source <folder>` before `blaziikun/.dotfiles`.
3. Asks the **git name** (the one my commits use) and **email** (the noreply one) and keeps them in this machine's config.
4. Copies every config into place, skipping what this OS doesn't use.
5. Runs this OS's install script (`packages/`), and on Windows the one-time setup script ({5.1}).

> TYPE THE REPO AS `blaziikun/.dotfiles`, WITH THE DOT. Plain `blaziikun` makes chezmoi guess `blaziikun/dotfiles`, which doesn't exist.

> Windows without the `Set-ExecutionPolicy` line: Windows blocks every `.ps1` file by default, so chezmoi's scripts fail and PowerShell skips the profile (no starship). `CurrentUser` means only your account, no admin needed.

> Mac: Homebrew first ({0}–{3} in `docs/mac.md`), or the install script stops with "Homebrew isn't installed".

After it finishes:

- [ ] `rm -rf ./bin` once the package manager's own chezmoi is in (`which chezmoi` shouldn't point at `./bin`)
- [ ] open `nvim`, let the plugins install, then `:Lazy restore`
- [ ] Windows: open a **new** terminal, so `XDG_CONFIG_HOME`, `STARSHIP_CONFIG` and the profile apply

### A machine that already has configs {1.3}

My Windows PC and Arch install were set up by hand before this repo existed, so the package lists are guesses until checked. Same as {1.2}, but look before anything gets overwritten or installed:

**1. chezmoi from the package manager:**

| Mac | Arch | Windows |
| --- | --- | --- |
| `brew install chezmoi` | `sudo pacman -S chezmoi` | `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`, `winget install twpayne.chezmoi`, new terminal |

**2. Download the repo and answer the questions.** Changes nothing in `~`:

```bash
chezmoi init blaziikun/.dotfiles
```

**3. Scan the machine.** Lists what's installed next to what the repo's list says, which configs exist, and a few other things. Changes nothing, and swaps the username and machine name for `{USER}` and `{HOST}`:

| Mac | Arch | Windows |
| --- | --- | --- |
| `"$(chezmoi source-path)/tools/scan-mac.sh"` | `"$(chezmoi source-path)/tools/scan-arch.sh"` | `powershell -ExecutionPolicy Bypass -File "$(chezmoi source-path)\tools\scan-windows.ps1"` |
| → `~/Desktop/dotfiles-scan-mac.txt` | → `~/dotfiles-scan-arch.txt` | → `dotfiles-scan-windows.txt` on the Desktop |

Fix the package list from it (add what's really used, drop what isn't), push that, `chezmoi update` on this machine.

**4. Then apply:**

```bash
chezmoi diff
chezmoi apply
```

If a file differs and you want to keep **yours**, `chezmoi add <file>` first (your version goes into the repo), then `apply`.

> ARCH: DON'T `apply` BEFORE STEP 3. The install script runs `pacman -S --needed --noconfirm` on the whole list without asking, and `texlive` alone is several GB.

---

## Day to day {2}

### I edited a config {2.1}

Edit the real file (`~/.config/nvim/...`, `~/.zshrc`) like always. Then:

```bash
chezmoi re-add
chezmoi push
```

`re-add` copies every changed file back into the repo. `chezmoi push` makes its own commit message; for your own:

```bash
chezmoi cd
git add -A && git commit -m "nvim: lamplight tweaks" && git push
exit
```

> `re-add` **skips templates** (files ending `.tmpl`). Here that's `~/.gitconfig`: edit it with `chezmoi edit ~/.gitconfig` (opens the template in `$EDITOR`, nvim here), then `chezmoi apply`. Editing `~/.gitconfig` itself gets overwritten on the next apply. Machine-only git settings go in `~/.gitconfig.local`, which chezmoi never touches.

### I started using a new config {2.2}

```bash
chezmoi add ~/.config/<app>/config
chezmoi add ~/.config/<app>
chezmoi push
```

The first adds one file, the second a whole folder.

- **One OS only?** Add its landing path to `.chezmoiignore` too ({3.3}).
- **Needs per-machine values** (name, email, paths)? Add it as a template: `chezmoi add --template <file>`.

### I want to stop tracking something {2.3}

| Command | Repo | Real file |
| --- | --- | --- |
| `chezmoi forget <file>` | removed | **kept** ← almost always this one |
| `chezmoi destroy <file>` | removed | **deleted too** |

> NEVER `destroy` UNLESS YOU MEAN IT: it deletes the real file on this machine.

### Getting changes on another machine {2.4}

```bash
chezmoi update
```

That's `git pull` + `apply` in one go.

### Checking where things stand {2.5}

| Command | Shows |
| --- | --- |
| `chezmoi status` | what's different, like `git status` (`M` modified, `A` will be added, `R` script will run) |
| `chezmoi diff` | the exact lines apply would change |
| `chezmoi managed` | every file chezmoi looks after |
| `chezmoi unmanaged` | files in `~` it doesn't (good for spotting a config I forgot) |
| `chezmoi verify` | nothing if everything matches, fails if not |
| `chezmoi doctor` | problems with the setup (git, editor, config) |
| `chezmoi cat ~/.gitconfig` | what a file *would* be after templates, without writing it |

`chezmoi status` shows two letters, e.g. `MM .zshrc`: the first is "changed since chezmoi last wrote it", the second "apply would change it".

### When apply finds a file you changed {2.6}

```
.zshrc has changed since chezmoi last wrote it (diff/overwrite/all-overwrite/skip/Skip-conflicts/quit)?
```

| Answer | Does |
| --- | --- |
| `diff` | shows the difference, then asks again |
| `overwrite` | the repo's version wins, your edit is gone |
| `skip` | leaves your file alone this time |
| `quit` | stops |

Usually `skip`, then `chezmoi re-add` so the edit goes into the repo.

---

## How my repo is laid out {3}

### Names do the work {3.1}

chezmoi reads instructions from the start and end of each name:

| In the repo | Becomes | Used here |
| --- | --- | --- |
| `dot_config/` | `~/.config/` (`dot_` → `.`) | almost everything |
| `dot_zshrc` | `~/.zshrc` | Mac, Arch |
| `dot_gitconfig.tmpl` | `~/.gitconfig`, filled in from a template | everywhere |
| `run_onchange_….sh.tmpl` | a script, run again whenever its content changes | package installs |
| `run_once_….ps1.tmpl` | a script, run once per machine | Windows setup |
| `private_…` | only readable by you (`600`) | not yet (for `~/.ssh` stuff) |
| `executable_…` | can be run (`+x`) | not yet (for `~/.local/bin` scripts) |
| `symlink_…` | a symlink instead of a file | not used |
| `exact_…` (folder) | deletes anything in that folder that isn't in the repo | not used |
| `empty_…` | keeps a file even when it's empty | not used |

Prefixes stack in a fixed order, e.g. `private_dot_ssh/` → `~/.ssh` with `700`. `chezmoi chattr` renames for you (`chezmoi chattr +private ~/.ssh/config`).

### Special files {3.2}

| File | Job | Here |
| --- | --- | --- |
| `.chezmoiignore` | what never lands in `~`, per OS | ✓ ({3.3}) |
| `.chezmoi.toml.tmpl` | makes each machine's config, asks the setup questions | ✓ ({4.2}) |
| `.chezmoiremove` | files to *delete* from `~` on apply | not used |
| `.chezmoiexternal.toml` | pulls things from the internet on apply (a font, a repo) | not used |
| `.chezmoiscripts/` | a folder for scripts that don't belong next to configs | not used (mine sit at the top) |

Anything else starting with `.` (`.git`, `.github`, `.gitignore`, `.gitattributes`) chezmoi ignores by itself.

### What goes where per OS {3.3}

`.chezmoiignore` uses **where the file lands**, not its name in the repo (`.config/kitty`, not `dot_config/kitty`):

| Lands on | Mac | Windows | Arch |
| --- | --- | --- | --- |
| `.config/nvim`, `.config/starship`, `.gitconfig` | ✓ | ✓ | ✓ |
| `.config/ghostty`, `.config/aerospace`, `.config/zed` | ✓ | | |
| `.config/wezterm`, `.config/powershell` | | ✓ | |
| `.config/kitty` | | | ✓ |
| `.zshrc` | ✓ | | ✓ |
| `README.md`, `LICENSE`, `docs/`, `packages/`, `tools/` | never, repo only | | |

To add one: put the path in the right `{{ if … }}` block of `.chezmoiignore`. `chezmoi ignored` lists what this machine skips.

> Zed is Mac only for now because that's the only place I know it's installed. If the scan finds it on Arch it moves up a row; Windows keeps its settings in `AppData\Roaming\Zed`, so it would need its own line.

---

## Templates {4}

### What a template is {4.1}

A file ending `.tmpl` is filled in on each machine before it's written. My `.gitconfig`:

```
[user]
    name  = {{ .name }}           ← the answer to the setup question
    email = {{ .email }}
{{- if eq .chezmoi.os "windows" }}
[core]
    autocrlf = input              ← only on Windows
{{- end }}
{{- if lookPath "git-lfs" }}
[filter "lfs"] …                  ← only if git-lfs is installed
{{- end }}
```

What you can use inside one:

| Value | Example |
| --- | --- |
| `.chezmoi.os` | `darwin` (Mac), `windows`, `linux` (Arch) |
| `.chezmoi.hostname` | the machine's name |
| `.chezmoi.arch` | `arm64`, `amd64` |
| `.chezmoi.homeDir` | the home folder (so no username is ever typed into a file) |
| `.name`, `.email` | the answers from setup |
| `lookPath "x"` | true if program `x` is installed |

`{{-` and `-}}` trim the blank line next to them, so the output has no gaps.

Testing without writing anything:

```bash
chezmoi data
chezmoi cat ~/.gitconfig
chezmoi execute-template '{{ .chezmoi.os }}'
```

Every value above for this machine / the filled-in result / one expression.

### The setup questions {4.2}

`.chezmoi.toml.tmpl` asks two things once per machine (`promptStringOnce`) and keeps the answers in `~/.config/chezmoi/chezmoi.toml`, never in the repo:

- **Git name:** the one my commits use (`git config --global user.name` prints it)
- **Git email:** `…+blaziikun@users.noreply.github.com` (`gh api user --jq '"\(.id)+\(.login)@users.noreply.github.com"'` prints it)

To change an answer: `chezmoi edit-config`, edit the `[data]` lines, save, `chezmoi apply`.

Change `.chezmoi.toml.tmpl` itself (a new question) and each machine needs `chezmoi init` again. It only asks what's new.

---

## Scripts {5}

### Mine {5.1}

| Script | Runs | Does |
| --- | --- | --- |
| `run_onchange_install-mac.sh.tmpl` | first apply, then whenever `packages/Brewfile` changes | `brew bundle` |
| `run_onchange_install-arch.sh.tmpl` | same, for `packages/pacman.txt` | `pacman -S --needed` |
| `run_onchange_install-windows.ps1.tmpl` | same, for `packages/winget.txt` | `winget install` each ID |
| `run_once_windows-env.ps1.tmpl` | once per Windows machine | sets `XDG_CONFIG_HOME` + `STARSHIP_CONFIG`, adds one line to PowerShell's profile that loads `~/.config/powershell/profile.ps1` |

Each starts with `{{ if eq .chezmoi.os "…" }}`, so on the other systems it comes out empty and chezmoi skips it.

**How "whenever the list changes" works:** each script holds its list's fingerprint (`{{ include "packages/Brewfile" | sha256sum }}`). Edit the list → the fingerprint changes → the script's content changes → chezmoi runs it again. ← that's all `run_onchange_` means

On Windows chezmoi runs `.ps1` files with PowerShell 7 (`pwsh`) if it's there, otherwise the old Windows PowerShell. Either way the execution policy has to let local scripts run ({1.2}).

### Making a script run again {5.2}

```bash
chezmoi state delete-bucket --bucket=entryState
chezmoi state delete-bucket --bucket=scriptState
```

The first makes `run_onchange_` scripts run on the next apply, the second `run_once_` ones.

> `entryState` is also how chezmoi spots "changed since I last wrote it" ({2.6}), so the next apply may ask about files again. Harmless: `skip` anything you've edited.

---

## Secrets {6}

**None in this repo, ever.** It's public. The guard (`tools/guard.sh`, run on every push) looks for my private words, and gitleaks looks for keys.

| Secret | Lives in |
| --- | --- |
| SSH keys, `~/.ssh/config` | Bitwarden, copied back by hand ({7} of `docs/mac.md`) |
| `~/.config/sayel/private-words` | Bitwarden, and the `PRIVATE_WORDS` secret on GitHub |
| recovery codes, tokens | Bitwarden |

If a config with a secret *in* it ever needs managing, chezmoi has two ways built in (neither set up):

- **From Bitwarden at apply time:** in a template, `{{ (bitwarden "item" "name").login.password }}` (needs the `bw` CLI, logged in).
- **Encrypted in the repo:** `chezmoi add --encrypt <file>` with an `age` key. The repo only holds the encrypted copy; the key stays in Bitwarden.

---

## Settings {7}

`chezmoi edit-config` opens this machine's config. The two worth knowing:

```toml
[git]
    autoCommit = true
    autoPush   = true
```

`autoCommit` makes every `re-add`, `add` or `edit` a commit; `autoPush` pushes it too (needs `autoCommit`). With both on, `re-add` is the only command. I leave them **off** so I see what I'm committing. ← turn them on per machine if it gets annoying

> `edit-config` changes this machine only. For every machine: edit `.chezmoi.toml.tmpl` in the repo, push, then `chezmoi init` on each.

---

## Troubleshooting {8}

| Problem | Fix |
| --- | --- |
| `chezmoi: command not found` after the one-liner | it's in `./bin`: run `./bin/chezmoi`, or install it with the package manager |
| Windows: "running scripts is disabled on this system" | `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`, then `chezmoi apply` (a script that failed runs again) |
| Windows: no starship prompt | new terminal first. Still nothing → `profile.ps1` in `Documents\PowerShell` should have the line loading `~\.config\powershell\profile.ps1` |
| Windows nvim ignores the config | new terminal; `echo $env:XDG_CONFIG_HOME` should print `C:\Users\…\.config` |
| `guard: not a git repo yet` | `git init -b main` first ({1.1}) |
| My edit to `~/.gitconfig` vanished | it's a template: `chezmoi edit ~/.gitconfig` ({2.1}) |
| `re-add` did nothing | the file is a template, or it hasn't actually changed (`chezmoi status`) |
| Install script didn't run after editing the Brewfile | was it edited in the **repo** (`chezmoi cd`)? `~` has no Brewfile |
| Install script failed | a script that **errors** runs again on the next `apply`. The Mac one deliberately doesn't error when only some Brewfile items fail, so: fix the cause, then `brew bundle --file="$(chezmoi source-path)/packages/Brewfile"` |
| A file is on an OS it shouldn't be | `.chezmoiignore` uses landing paths ({3.3}); `chezmoi ignored` to check |
| Pushing asks for a password | `gh auth login`, then `gh auth setup-git` |
| Anything else | `chezmoi doctor` |
| Start completely over on a machine | `chezmoi purge` (deletes chezmoi's config, state and source; the real files stay), then {1.2} |

---

## Quick reference {9}

| I want to… | Command |
| --- | --- |
| set up a new machine | `sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply blaziikun/.dotfiles` |
| set up one that already has configs | `chezmoi init blaziikun/.dotfiles`, scan, `chezmoi diff`, `chezmoi apply` ({1.3}) |
| save edits into the repo | `chezmoi re-add` |
| edit a template (`.gitconfig`) | `chezmoi edit ~/.gitconfig`, then `chezmoi apply` |
| start tracking a file | `chezmoi add <file>` |
| stop tracking (keep the file) | `chezmoi forget <file>` |
| send to GitHub | `chezmoi push` |
| get changes from GitHub | `chezmoi update` |
| see what's different | `chezmoi status` / `chezmoi diff` |
| work in the repo | `chezmoi cd` (then `exit`) |
| run git on the repo from anywhere | `chezmoi git -- log --oneline` |
| see template values | `chezmoi data` |
| check for problems | `chezmoi doctor` |
