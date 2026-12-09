# tools/scan-windows.ps1
# ─────────────────────────────────────────────────────────────────
#  What's really on this PC, next to what the repo says it should be.
#  Changes nothing. Writes dotfiles-scan-windows.txt to the Desktop with my
#  username and PC name swapped for {USER} and {HOST}. Read it before sending it.
#
#  Run (works whatever the execution policy is):
#    powershell -ExecutionPolicy Bypass -File "$(chezmoi source-path)\tools\scan-windows.ps1"
# ─────────────────────────────────────────────────────────────────

$repo = Split-Path -Parent $PSScriptRoot
$list = Join-Path $repo "packages\winget.txt"
$out = Join-Path ([Environment]::GetFolderPath("Desktop")) "dotfiles-scan-windows.txt"
$lines = New-Object System.Collections.Generic.List[string]

function Add-Line($text) { $lines.Add([string]$text) }
function Add-Section($name) { Add-Line ""; Add-Line "## $name" }
function Test-Tool($name) { [bool](Get-Command $name -ErrorAction SilentlyContinue) }

Add-Line "# dotfiles scan: Windows, $(Get-Date -Format yyyy-MM-dd)"

Add-Section "system"
$os = Get-CimInstance Win32_OperatingSystem
Add-Line "$($os.Caption), build $($os.BuildNumber), $env:PROCESSOR_ARCHITECTURE"
Add-Line "this PowerShell: $($PSVersionTable.PSVersion)"
Add-Line "pwsh (PowerShell 7) installed: $(Test-Tool pwsh)"

Add-Section "execution policy (Restricted stops chezmoi's scripts and every profile)"
Get-ExecutionPolicy -List | ForEach-Object { Add-Line "$($_.Scope): $($_.ExecutionPolicy)" }

Add-Section "my environment variables (user)"
foreach ($name in "XDG_CONFIG_HOME", "STARSHIP_CONFIG", "EDITOR", "WEZTERM_CONFIG_FILE") {
    $value = [Environment]::GetEnvironmentVariable($name, "User")
    if (-not $value) { $value = "not set" }
    Add-Line "${name}: $value"
}

Add-Section "versions"
foreach ($tool in "winget", "git", "nvim", "starship", "chezmoi", "node", "python", "lazygit", "rg", "tree-sitter", "wezterm", "zoxide", "fzf") {
    if (Test-Tool $tool) {
        $version = (& $tool --version 2>&1 | Select-Object -First 1)
        Add-Line "${tool}: $version"
    } else {
        Add-Line "${tool}: not installed"
    }
}

Add-Section "C compilers (nvim-treesitter needs one to build parsers)"
foreach ($tool in "cl", "gcc", "clang", "zig", "make") {
    $command = Get-Command $tool -ErrorAction SilentlyContinue
    if ($command) { Add-Line "${tool}: $($command.Source)" } else { Add-Line "${tool}: not found" }
}
$vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
if (Test-Path $vswhere) {
    Add-Line "Visual Studio C++ tools: $(& $vswhere -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property displayName)"
} else {
    Add-Line "Visual Studio installer: not found"
}

Add-Section "winget: everything installed (winget export)"
$export = Join-Path $env:TEMP "dotfiles-scan-winget.json"
$installed = @()
if (Test-Tool winget) {
    winget export -o $export --accept-source-agreements --disable-interactivity *> $null
    if (Test-Path $export) {
        $installed = (Get-Content -Raw $export | ConvertFrom-Json).Sources.Packages.PackageIdentifier | Sort-Object -Unique
        Remove-Item $export
    }
}
$installed | ForEach-Object { Add-Line $_ }

Add-Section "winget: in the repo's winget.txt but missing here"
$wanted = Get-Content $list | ForEach-Object { ($_ -replace '#.*', '').Trim() } | Where-Object { $_ }
$missing = $wanted | Where-Object { $installed -notcontains $_ }
if ($missing) { $missing | ForEach-Object { Add-Line $_ } } else { Add-Line "none" }

Add-Section "other package managers"
foreach ($tool in "scoop", "choco") {
    if (Test-Tool $tool) {
        Add-Line "${tool}:"
        if ($tool -eq "scoop") { scoop list 6>&1 | Out-String -Stream | ForEach-Object { Add-Line "  $_" } }
        else { choco list 2>&1 | ForEach-Object { Add-Line "  $_" } }
    } else {
        Add-Line "${tool}: not installed"
    }
}

Add-Section "~\.config"
if (Test-Path "$HOME\.config") { Get-ChildItem -Force -Name "$HOME\.config" | ForEach-Object { Add-Line $_ } } else { Add-Line "doesn't exist" }

Add-Section "dotfiles in ~"
Get-ChildItem -Force -Name $HOME | Where-Object { $_ -like ".*" } | ForEach-Object { Add-Line $_ }

Add-Section "where nvim's config could be"
foreach ($path in "$env:LOCALAPPDATA\nvim", "$HOME\.config\nvim") {
    Add-Line "${path}: $(Test-Path $path)"
}

Add-Section "WezTerm configs (the first one that exists wins)"
$candidates = @()
$wezterm = Get-Command wezterm -ErrorAction SilentlyContinue
if ($wezterm) { $candidates += Join-Path (Split-Path $wezterm.Source) "wezterm.lua" }
if ($env:XDG_CONFIG_HOME) { $candidates += "$env:XDG_CONFIG_HOME\wezterm\wezterm.lua" }
$candidates += "$HOME\.config\wezterm\wezterm.lua", "$HOME\.wezterm.lua"
foreach ($path in $candidates) { Add-Line "${path}: $(Test-Path $path)" }

Add-Section "PowerShell profiles"
$documents = [Environment]::GetFolderPath("MyDocuments")
Add-Line "Documents folder: $documents"
foreach ($folder in "PowerShell", "WindowsPowerShell") {
    foreach ($file in "profile.ps1", "Microsoft.PowerShell_profile.ps1") {
        $path = Join-Path $documents "$folder\$file"
        if (Test-Path $path) {
            Add-Line "--- $path"
            Get-Content $path | ForEach-Object { Add-Line "  $_" }
        }
    }
}

Add-Section "Zed"
Add-Line "settings in AppData\Roaming\Zed: $(Test-Path "$env:APPDATA\Zed\settings.json")"
Add-Line "settings in ~\.config\zed: $(Test-Path "$HOME\.config\zed\settings.json")"
if (Test-Path "$env:LOCALAPPDATA\Zed\extensions\installed") {
    Get-ChildItem -Name "$env:LOCALAPPDATA\Zed\extensions\installed" | ForEach-Object { Add-Line "extension: $_" }
}

Add-Section "fonts I'd care about"
$fonts = foreach ($key in "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts", "HKCU:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts") {
    if (Test-Path $key) { (Get-Item $key).Property }
}
$found = $fonts | Where-Object { $_ -match "plex|jetbrains|nerd" } | Sort-Object -Unique
if ($found) { $found | ForEach-Object { Add-Line $_ } } else { Add-Line "none found" }

# Names that point at me or this PC, swapped out before anything is written.
$text = $lines -join "`r`n"
foreach ($pair in @(@($HOME, "~"), @($env:USERPROFILE, "~"), @($env:COMPUTERNAME, "{HOST}"), @($env:USERNAME, "{USER}"))) {
    if ($pair[0]) { $text = $text -ireplace [regex]::Escape($pair[0]), $pair[1] }
}
Set-Content -Path $out -Value $text -Encoding UTF8
Write-Host "Wrote $out ($($lines.Count) lines). Read it, then send it."
