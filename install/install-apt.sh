#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$ROOT_DIR/lib/common.sh"

PACKAGES_FILE="$(packages_file apt-packages.txt)"
mapfile -t PACKAGES < <(read_package_file "$PACKAGES_FILE")

require_command sudo
require_command curl
require_command gpg
require_command dpkg

ARCH="$(dpkg --print-architecture)"

log "Adding third-party apt repositories"

sudo install -m 0755 -d /etc/apt/keyrings

require_fields() {
  local label="$1" val
  shift
  for val in "$@"; do
    [[ -n "$val" ]] || { error "$label: missing required option"; return 1; }
  done
}

add_apt_repo() {
  local name="" key_url="" keyring="" list_name="" repo_line=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --name) name="${2:-}" ;;
      --key-url) key_url="${2:-}" ;;
      --keyring) keyring="${2:-}" ;;
      --list) list_name="${2:-}" ;;
      --repo) repo_line="${2:-}" ;;
      *) error "add_apt_repo: unknown option $1"; return 1 ;;
    esac
    shift $(( $# >= 2 ? 2 : 1 ))
  done

  require_fields "add_apt_repo" "$name" "$key_url" "$keyring" "$list_name" "$repo_line" || return 1

  local list_file="/etc/apt/sources.list.d/$list_name.list"
  [[ -f "$list_file" ]] && return 0

  log "Adding $name repository"
  curl --proto '=https' --tlsv1.2 -fsSL "$key_url" \
    | gpg --dearmor \
    | sudo tee "$keyring" >/dev/null
  sudo chmod 644 "$keyring"
  echo "deb [arch=${ARCH} signed-by=$keyring] $repo_line" \
    | sudo tee "$list_file" >/dev/null
}

add_apt_repo \
  --name "VS Code" \
  --key-url https://packages.microsoft.com/keys/microsoft.asc \
  --keyring /etc/apt/keyrings/packages.microsoft.gpg \
  --list vscode \
  --repo "https://packages.microsoft.com/repos/code stable main"

add_apt_repo \
  --name "Vivaldi" \
  --key-url https://repo.vivaldi.com/archive/linux_signing_key.pub \
  --keyring /usr/share/keyrings/vivaldi-browser.gpg \
  --list vivaldi \
  --repo "https://repo.vivaldi.com/archive/deb/ stable main"

add_apt_repo \
  --name "Slack" \
  --key-url https://packagecloud.io/slacktechnologies/slack/gpgkey \
  --keyring /usr/share/keyrings/slack-archive-keyring.gpg \
  --list slack \
  --repo "https://packagecloud.io/slacktechnologies/slack/debian/ jessie main"

add_apt_repo \
  --name "mise" \
  --key-url https://mise.jdx.dev/gpg-key.pub \
  --keyring /usr/share/keyrings/mise-archive-keyring.gpg \
  --list mise \
  --repo "https://mise.jdx.dev/deb stable main"

if [[ ! -f /etc/apt/sources.list.d/wezterm.list ]]; then
  log "Adding Wezterm repository"
  curl --proto '=https' --tlsv1.2 -fsSL https://apt.fury.io/wez/gpg.key \
    | sudo gpg --yes --dearmor -o /usr/share/keyrings/wezterm-fury.gpg
  echo "deb [signed-by=/usr/share/keyrings/wezterm-fury.gpg] https://apt.fury.io/wez/ * *" \
    | sudo tee /etc/apt/sources.list.d/wezterm.list >/dev/null
  sudo chmod 644 /usr/share/keyrings/wezterm-fury.gpg
fi

if [[ ! -f /etc/apt/sources.list.d/docker.list ]]; then
  log "Adding Docker repository"
  sudo apt remove -y docker.io docker-compose docker-compose-v2 docker-doc podman-docker containerd runc 2>/dev/null || true
  sudo curl --proto '=https' --tlsv1.2 -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
  sudo chmod a+r /etc/apt/keyrings/docker.asc

  DOCKER_CODENAME="$(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")"

  echo "deb [arch=${ARCH} signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu ${DOCKER_CODENAME} stable" \
    | sudo tee /etc/apt/sources.list.d/docker.list >/dev/null
fi

log "Updating apt package lists"
sudo apt update

log "Installing apt packages from $PACKAGES_FILE"
if sudo apt install -y "${PACKAGES[@]}"; then
  log "All packages installed successfully"
else
  error "Some packages failed to install - re-run './install.sh apt' to retry"
  exit 1
fi

if command -v docker >/dev/null 2>&1; then
  if getent group docker | grep -q "$USER" 2>/dev/null; then
    log "User $USER is in docker group"
  else
    log "Adding $USER to docker group"
    sudo groupadd -f docker
    sudo usermod -aG docker "$USER"
    warn "Log out and back in before using docker without sudo"
  fi
fi

log "APT install complete"
