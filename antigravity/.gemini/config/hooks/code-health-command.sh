# shellcheck shell=bash disable=SC2034  # cmd is read by the sourcing hook
# Sourced by the Antigravity code-health hooks. Sets `cmd` to the code-health
# command: CODE_HEALTH_CMD if set, else code-health on PATH (or ~/.local/bin).
code_health_command() {
  if [[ -n "${CODE_HEALTH_CMD:-}" ]]; then
    read -ra cmd <<<"$CODE_HEALTH_CMD"
  elif command -v code-health >/dev/null; then
    cmd=(code-health)
  elif [[ -x "$HOME/.local/bin/code-health" ]]; then
    cmd=("$HOME/.local/bin/code-health")
  else
    return 1
  fi
}
