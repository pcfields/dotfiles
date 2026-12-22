# PowerShell aliases and functions to be version controlled
# Add new aliases/functions below. These are PUBLIC and versioned.

# Aliases (single-command mappings only; anything with arguments uses a function below)
Set-Alias vim nvim
Set-Alias ed nvim
Set-Alias lg lazygit
Set-Alias gt git
# Set-Alias cat bat
Set-Alias c Clear-Host
Set-Alias pwdc Show-And-Copy-Current-Directory-Path
Set-Alias rmnode RemoveNodeModules

# Set EDITOR / VISUAL
$env:EDITOR = "nvim"
$env:VISUAL = "nvim"

# Remove built-in aliases that otherwise take priority over functions below
Remove-Item Alias:ls, Alias:rm, Alias:cp, Alias:mv -Force -ErrorAction SilentlyContinue

# File listing (eza)
function ls  { eza --icons=auto @args }
function la  { eza -a --icons=auto @args }
function lt  { eza --tree --level=2 @args }
function l   { eza -l --icons=auto @args }
function ll  { eza -la --icons=auto @args }
function lx  { eza -la --sort=size @args }
function lm  { eza -la --sort=modified @args }

# Git shortcuts
function gss { git status @args }
function ggs { git status @args }
function gct { git commit @args }
function ggc { git commit -am @args }
function gph { git push @args }
function gpl { git pull @args }
function gdf { git diff @args }
function glg { git log --oneline @args }

function Show-And-Copy-Current-Directory-Path {
    $currentDirectory = Get-Location
    Set-Clipboard -Value $currentDirectory
    Write-Host "Current directory '$currentDirectory' copied to clipboard!" -ForegroundColor Cyan
}

function RemoveNodeModules {
    param (
        [string]$Path = ".\node_modules"
    )
    if (Test-Path $Path) {
        Remove-Item -Recurse -Force $Path
        Write-Host "Removed: $Path"
    } else {
        Write-Host "Path does not exist: $Path"
    }
}

# Optional: Safer versions of file commands
function rm { Remove-Item -Confirm @args }
function cp { Copy-Item -Confirm @args }
function mv { Move-Item -Confirm @args }
