#!/usr/bin/env bash
# Stop hook for Antigravity. When a turn ends normally, runs `code-health
# safeguard --since-turn` and, if a changed file gained or worsened a code
# smell, returns {"decision":"continue","reason":...} so the agent fixes it.
#
# Fails open: a missing or broken tool warns on stderr and lets the agent stop.
# CODE_HEALTH_CMD overrides the command to run.
set -euo pipefail

# shellcheck source=code-health-command.sh
source "$(dirname "${BASH_SOURCE[0]}")/code-health-command.sh"

allow_stop() {
  printf '{"decision":"stop"}\n'
  exit 0
}

# field <name> <json> <default>: sets `value` to the event's field, or the default.
field() {
  value="$(jq -r --arg d "$3" ".$1 // \$d" <<<"$2" 2>/dev/null)" || value="$3"
}

skip() {
  echo "code-health-on-stop: skipped, $1" >&2
  allow_stop
}

# The agent already continued once because a Stop hook asked it to. Close the
# episode and let it stop so a finding that has to stay cannot loop.
close_episode() {
  "${cmd[@]}" episode end --kind safeguard-fix --session "$session" >/dev/null 2>&1 || true
  "${cmd[@]}" episode flush --session "$session" >/dev/null 2>&1 || true
  allow_stop
}

run_safeguard() {
  local status=0 output
  output="$("${cmd[@]}" safeguard --since-turn --session "$session" --episode 2>&1)" || status=$?
  case "$status" in
    0) allow_stop ;;
    2)
      jq -cn --arg reason "$output" '{decision: "continue", reason: $reason}'
      exit 0
      ;;
    *) skip "code-health failed (exit $status): $(tail -n 3 <<<"$output")" ;;
  esac
}

main() {
  local input
  input="$(cat)"

  field terminationReason "$input" NO_TOOL_CALL
  [[ "$value" == "NO_TOOL_CALL" ]] || allow_stop

  field cwd "$input" "" && cd "${value:-.}" 2>/dev/null || allow_stop
  git rev-parse --show-toplevel >/dev/null 2>&1 || allow_stop
  field conversationId "$input" default && session="$value"

  code_health_command || skip "code-health is not installed"

  field continuationActive "$input" false
  if [[ "$value" == "true" ]]; then
    close_episode
  fi

  run_safeguard
}

main
