#!/usr/bin/env bash
# (SC2010/SC2088: names only, and "~/.config" is a heading, not a path)
# shellcheck disable=SC2010,SC2088
# tools/scan-arch.sh
# ─────────────────────────────────────────────────────────────────
#  What's really on this Arch install, next to what the repo says it should be.
#  Changes nothing and needs no sudo. Writes ~/dotfiles-scan-arch.txt with my
#  username and hostname swapped for {USER} and {HOST}. Read it before sending it.
#
#  Narrower than arch-snapshot.sh on purpose: no shell history, no /etc, no
#  network names. Only what the dotfiles repo needs.
#
#  Run:  "$(chezmoi source-path)/tools/scan-arch.sh"
# ─────────────────────────────────────────────────────────────────
set -uo pipefail

repo="$(cd "$(dirname "$0")/.." && pwd)"
list="$repo/packages/pacman.txt"
out="$HOME/dotfiles-scan-arch.txt"

section() { printf '\n## %s\n' "$1"; }
have() { command -v "$1" >/dev/null 2>&1; }

scan() {
    echo "# dotfiles scan: Arch, $(date +%Y-%m-%d)"

    section "system"
    grep '^PRETTY_NAME=' /etc/os-release
    echo "kernel: $(uname -r)"
    echo "login shell: $(getent passwd "$USER" | cut -d: -f7)"
    echo "desktop: ${XDG_CURRENT_DESKTOP:-unknown}, session: ${XDG_SESSION_TYPE:-unknown}"
    if have hyprctl; then echo "hyprland: $(hyprctl version 2>/dev/null | head -1)"; fi
    if have yay; then echo "AUR helper: yay"; fi
    if have paru; then echo "AUR helper: paru"; fi

    section "versions"
    for tool in zsh bash nvim git starship chezmoi node python lazygit rg tree-sitter kitty zoxide fzf; do
        if have "$tool"; then
            printf '%s: %s\n' "$tool" "$("$tool" --version 2>&1 | head -1)"
        else
            printf '%s: not installed\n' "$tool"
        fi
    done

    section "pacman.txt, line by line"
    sed 's/#.*//' "$list" | while read -r name; do
        [ -z "$name" ] && continue
        if pacman -Qq "$name" >/dev/null 2>&1; then
            echo "installed  $name"
        elif pacman -Sgq "$name" >/dev/null 2>&1; then
            total="$(pacman -Sgq "$name" | wc -l)"
            here="$(pacman -Qgq "$name" 2>/dev/null | wc -l)"
            echo "group      $name ($here of $total installed)"
        else
            echo "MISSING    $name"
        fi
    done

    section "installed on purpose, from the repos (pacman -Qqen)"
    pacman -Qqen

    section "installed on purpose, from the AUR or by hand (pacman -Qqem)"
    pacman -Qqem

    section "flatpak apps"
    if have flatpak; then flatpak list --app --columns=application; else echo "flatpak not installed"; fi

    section "npm global packages"
    if have npm; then npm ls -g --depth=0 2>&1; else echo "npm not installed"; fi

    section "~/.config"
    ls -1A "$HOME/.config"

    section "dotfiles in ~"
    ls -1A "$HOME" | grep '^\.'

    section "shell files: first lines of each (are starship and zoxide started?)"
    for file in .bashrc .bash_profile .zshrc .zprofile .profile; do
        if [ -f "$HOME/$file" ]; then
            echo "--- ~/$file"
            grep -n -E 'starship|zoxide|fzf|EDITOR|PATH|alias' "$HOME/$file" || echo "(none of starship/zoxide/fzf/EDITOR/PATH/alias)"
        fi
    done

    section "fonts I'd care about"
    fc-list : family 2>/dev/null | grep -i -E 'plex|jetbrains|nerd' | sort -u || echo "none found"
}

export SCAN_HOME="$HOME"
export SCAN_USER="$USER"
SCAN_HOST_1="$(cat /etc/hostname 2>/dev/null)"
SCAN_HOST_2="$(uname -n)"
export SCAN_HOST_1 SCAN_HOST_2

scan 2>&1 | perl -pe '
    BEGIN {
        @pairs = (["SCAN_HOME", "~"], ["SCAN_HOST_1", "{HOST}"], ["SCAN_HOST_2", "{HOST}"],
                  ["SCAN_USER", "{USER}"]);
    }
    for my $pair (@pairs) {
        my $value = $ENV{$pair->[0]};
        next unless defined $value && length $value;
        s/\Q$value\E/$pair->[1]/gi;
    }
' > "$out"

echo "Wrote $out ($(wc -l < "$out") lines). Read it, then send it."
