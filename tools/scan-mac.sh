#!/usr/bin/env bash
# (SC2010/SC2088: names only, and "~/.config" is a heading, not a path)
# shellcheck disable=SC2010,SC2088
# tools/scan-mac.sh
# ─────────────────────────────────────────────────────────────────
#  What's really on this Mac, next to what the repo says it should be.
#  Changes nothing. Writes ~/Desktop/dotfiles-scan-mac.txt with my username and
#  machine names swapped for {USER} and {HOST}. Read it before sending it anywhere.
#
#  Run:  "$(chezmoi source-path)/tools/scan-mac.sh"
# ─────────────────────────────────────────────────────────────────
set -uo pipefail

repo="$(cd "$(dirname "$0")/.." && pwd)"
brewfile="$repo/packages/Brewfile"
out="$HOME/Desktop/dotfiles-scan-mac.txt"

section() { printf '\n## %s\n' "$1"; }
have() { command -v "$1" >/dev/null 2>&1; }

# A setting I never touched isn't written anywhere, so "not set" = macOS default.
setting() {
    local value
    value="$(defaults read "$1" "$2" 2>/dev/null)" || value="not set (macOS default)"
    printf '%s %s = %s\n' "$1" "$2" "$value"
}

scan() {
    echo "# dotfiles scan: Mac, $(date +%Y-%m-%d)"

    section "system"
    echo "macOS $(sw_vers -productVersion), $(uname -m)"
    echo "login shell: $SHELL"

    section "versions"
    for tool in brew zsh nvim git starship chezmoi gh node python3 lazygit rg tree-sitter aerospace; do
        if have "$tool"; then
            printf '%s: %s\n' "$tool" "$("$tool" --version 2>&1 | head -1)"
        else
            printf '%s: not installed\n' "$tool"
        fi
    done

    section "brew: everything installed (brew bundle dump)"
    brew bundle dump --file=- 2>&1

    section "brew: in the repo's Brewfile but missing here"
    brew bundle check --file="$brewfile" --verbose 2>&1

    section "brew: installed here but not in the repo's Brewfile"
    brew bundle cleanup --file="$brewfile" 2>&1

    section "/Applications (anything not from brew shows up here too)"
    ls -1 /Applications

    section "App Store apps"
    if have mas; then mas list; else echo "mas not installed (brew install mas to list them)"; fi

    section "npm global packages"
    if have npm; then npm ls -g --depth=0 2>&1; else echo "npm not installed"; fi

    section "~/.config"
    ls -1A "$HOME/.config"

    section "dotfiles in ~"
    ls -1A "$HOME" | grep '^\.'

    section "Zed: config folder and installed extensions"
    ls -1A "$HOME/.config/zed" 2>&1
    echo "extensions:"
    ls -1 "$HOME/Library/Application Support/Zed/extensions/installed" 2>&1

    section "AeroSpace config files"
    ls -1 "$HOME/.aerospace.toml" "$HOME/.config/aerospace" 2>&1

    section "fonts I'd care about"
    ls -1 "$HOME/Library/Fonts" /Library/Fonts 2>/dev/null | grep -i -E 'plex|jetbrains|nerd' || echo "none found"

    section "macOS settings (for the defaults script)"
    setting NSGlobalDomain KeyRepeat
    setting NSGlobalDomain InitialKeyRepeat
    setting NSGlobalDomain ApplePressAndHoldEnabled
    setting NSGlobalDomain AppleShowAllExtensions
    setting NSGlobalDomain AppleInterfaceStyle
    setting NSGlobalDomain AppleKeyboardUIMode
    setting NSGlobalDomain com.apple.swipescrolldirection
    setting NSGlobalDomain _HIHideMenuBar
    setting NSGlobalDomain NSAutomaticSpellingCorrectionEnabled
    setting NSGlobalDomain NSAutomaticCapitalizationEnabled
    setting NSGlobalDomain NSAutomaticPeriodSubstitutionEnabled
    setting NSGlobalDomain NSAutomaticDashSubstitutionEnabled
    setting NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled
    setting com.apple.dock autohide
    setting com.apple.dock autohide-delay
    setting com.apple.dock tilesize
    setting com.apple.dock orientation
    setting com.apple.dock show-recents
    setting com.apple.dock mru-spaces
    setting com.apple.dock minimize-to-application
    setting com.apple.dock expose-group-apps
    setting com.apple.spaces spans-displays
    setting com.apple.finder AppleShowAllFiles
    setting com.apple.finder ShowPathbar
    setting com.apple.finder ShowStatusBar
    setting com.apple.finder FXPreferredViewStyle
    setting com.apple.finder _FXShowPosixPathInTitle
    setting com.apple.finder FXDefaultSearchScope
    setting com.apple.finder NewWindowTarget
    setting com.apple.AppleMultitouchTrackpad Clicking
    setting com.apple.AppleMultitouchTrackpad TrackpadThreeFingerDrag
    setting com.apple.screencapture location
    setting com.apple.screencapture type
    setting com.apple.screencapture disable-shadow
    setting com.apple.WindowManager EnableStandardClickToShowDesktop
    setting com.apple.WindowManager GloballyEnabled
    setting com.apple.desktopservices DSDontWriteNetworkStores
}

# Names that point at me or this machine, swapped out before anything is written.
# The computer name is the one most likely to hold a real name ("…'s MacBook").
export SCAN_HOME="$HOME"
export SCAN_USER="$USER"
SCAN_HOST_1="$(scutil --get ComputerName 2>/dev/null)"
SCAN_HOST_2="$(scutil --get LocalHostName 2>/dev/null)"
SCAN_HOST_3="$(hostname -s 2>/dev/null)"
export SCAN_HOST_1 SCAN_HOST_2 SCAN_HOST_3

scan 2>&1 | perl -pe '
    BEGIN {
        @pairs = (["SCAN_HOME", "~"], ["SCAN_HOST_1", "{HOST}"], ["SCAN_HOST_2", "{HOST}"],
                  ["SCAN_HOST_3", "{HOST}"], ["SCAN_USER", "{USER}"]);
    }
    for my $pair (@pairs) {
        my $value = $ENV{$pair->[0]};
        next unless defined $value && length $value;
        s/\Q$value\E/$pair->[1]/gi;
    }
' > "$out"

echo "Wrote $out ($(wc -l < "$out" | tr -d ' ') lines). Read it, then send it."
