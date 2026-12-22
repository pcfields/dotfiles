# PATH - add user bin directories without writing universal fish_user_paths
fish_add_path --path "$HOME/.local/bin" "$HOME/.opencode/bin" "$HOME/go/bin"

set -gx SHELL (status fish-path)
set -gx EDITOR nvim
set -gx VISUAL nvim
if command -q bat
    set -gx MANPAGER "sh -c 'col -bx | bat -l man -p'"
end

if command -q mise
    if status is-interactive
        mise activate fish | source
    else
        mise activate fish --shims | source
    end
end

if status is-interactive
    set -g fish_greeting

    if test -f ~/.config/opencode/opencode.fish
        source ~/.config/opencode/opencode.fish
    end

    if command -q zoxide
        zoxide init fish | source
    end

    if command -q fzf
        fzf --fish | source
    end

    if command -q oh-my-posh
        oh-my-posh init fish --config ~/.config/ohmyposh/base.json | source
    end

    alias vim='nvim'
    alias ed='nvim'

    alias gt='git'
    alias gss='git status'
    alias gct='git commit'
    alias gph='git push'
    alias gpl='git pull'
    alias gdf='git diff'
    alias glg='git log --oneline'

    alias lg='lazygit'

    alias ll='eza -la --icons=auto'
    alias ls='eza --icons=auto'
    alias la='eza -a --icons=auto'
    alias lt='eza --tree --level=2'
    alias l='eza -l --icons=auto'
    alias lx='eza -la --sort=size'
    alias lm='eza -la --sort=modified'

    alias cat='bat'
    alias c='clear'
    alias rm='rm -i'
    alias cp='cp -i'
    alias mv='mv -i'

    function dotfiles-sync --description "Restow dotfiles without changing directory"
        "$HOME/dotfiles/install.sh" stow --force
    end

    function update-packages --description "Update and upgrade APT packages"
        sudo apt update && sudo apt upgrade
    end
end
