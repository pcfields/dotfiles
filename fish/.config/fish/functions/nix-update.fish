function nix-update --description "Update flake inputs, switch Home Manager, show diff (--gc to collect garbage)"
    set -l flake_dir ~/.config/nix
    set -l old_gen (readlink -f ~/.local/state/nix/profiles/home-manager 2>/dev/null)

    echo "==> Updating Nix flakes..."
    nix flake update --flake $flake_dir; or return

    echo "==> Rebuilding Home Manager configuration..."
    home-manager switch --flake $flake_dir; or return

    set -l new_gen (readlink -f ~/.local/state/nix/profiles/home-manager 2>/dev/null)
    if test -n "$old_gen" -a "$old_gen" != "$new_gen"
        echo ""
        echo "Package changes:"
        nix store diff-closures $old_gen $new_gen
    else
        echo ""
        echo "No package changes."
    end

    if contains -- --gc $argv
        echo ""
        echo "==> Collecting garbage older than 7 days..."
        nix-collect-garbage --delete-older-than 7d
    end
end
