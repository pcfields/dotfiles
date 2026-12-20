#!/usr/bin/env bash
# PreInvocation hook for Antigravity. Records HEAD at the start of a user turn
# (invocationNum == 0), so the Stop hook's `code-health safeguard --since-turn`
# also checks work committed during the turn. Never blocks or injects steps.
set -euo pipefail

# shellcheck source=code-health-command.sh
source "$(dirname "${BASH_SOURCE[0]}")/code-health-command.sh"

finish() {
  printf '{}\n'
  exit 0
}

input="$(cat)"
inv="$(jq -r '.invocationNum // -1' <<<"$input" 2>/dev/null)" || finish
[[ "$inv" == "0" ]] || finish

cwd="$(jq -r '.cwd // empty' <<<"$input" 2>/dev/null)" || finish
session="$(jq -r '.conversationId // "default"' <<<"$input" 2>/dev/null)" || session=default
cd "${cwd:-.}" 2>/dev/null || finish
git rev-parse --show-toplevel >/dev/null 2>&1 || finish

code_health_command || finish
"${cmd[@]}" mark-turn --session "$session" >/dev/null 2>&1 || true
finish
