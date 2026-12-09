# ~/.config/powershell/profile.ps1
# My PowerShell on Windows, so it matches zsh on the Mac. PowerShell doesn't look
# here by itself: run_once_windows-env.ps1 adds one line to its own profile that
# loads this file, for PowerShell 7 and the old Windows PowerShell both.

# Prompt: starship, same config as the Mac and Arch (STARSHIP_CONFIG is set for
# my user too, this covers a terminal that was open before that ran)
$env:STARSHIP_CONFIG = "$HOME\.config\starship\starship.toml"
if (Get-Command starship -ErrorAction SilentlyContinue) {
    Invoke-Expression (&starship init powershell)
}

# nvim for anything that opens an editor (`chezmoi edit`, `git commit`)
$env:EDITOR = "nvim"
