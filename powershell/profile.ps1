# PowerShell profile - managed by dotfiles setup script
# This file should be symlinked to $PROFILE (Microsoft.PowerShell_profile.ps1)

if (Get-Command oh-my-posh -ErrorAction SilentlyContinue) {
    oh-my-posh init pwsh --config "$HOME\.config\ohmyposh\base.json" | Invoke-Expression
}

if (Get-Command mise -ErrorAction SilentlyContinue) {
    mise activate pwsh | Out-String | Invoke-Expression
}

if (Get-Command zoxide -ErrorAction SilentlyContinue) {
    zoxide init powershell | Out-String | Invoke-Expression
}

# Import custom aliases/functions from dotfiles
$aliases = "$HOME\dotfiles\powershell\aliases.ps1"
if (Test-Path $aliases) { . $aliases }

# Optionally load a local, untracked file for private/work stuff
$private = "$HOME\dotfiles\powershell\local-private.ps1"
if (Test-Path $private) { . $private }
