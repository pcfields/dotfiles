#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$ROOT_DIR/lib/common.sh"

NIX_CONFIG_DIR="$HOME/.config/nix"
FLAKE_DIR="$NIX_CONFIG_DIR"

require_command curl

if ! command -v nix >/dev/null 2>&1; then
  log "Installing Nix (single-user mode -- no daemon)"
  log "Single-user mode is sufficient for desktop use with Home Manager"
  sh <(curl --proto '=https' --tlsv1.2 -fsSL https://nixos.org/nix/install) --no-daemon
  warn "Nix installed. Restart your shell, then re-run ./install.sh nix"
  exit 1
fi

require_file "$FLAKE_DIR/flake.nix"
require_file "$NIX_CONFIG_DIR/nix.conf"

log "Running Home Manager switch"
if command -v home-manager >/dev/null 2>&1; then
  home-manager switch --flake "$FLAKE_DIR"
else
  # Build the activation package directly from flake.lock so fresh installs stay pinned.
  tmp_gen="$(mktemp -d)"
  trap 'rm -rf "$tmp_gen"' EXIT
  nix build "$FLAKE_DIR#homeConfigurations.${USER}.activationPackage" -o "$tmp_gen/result"
  "$tmp_gen/result/activate"
fi

log "Nix install complete"
