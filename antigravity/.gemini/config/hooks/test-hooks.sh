#!/usr/bin/env bash
# Regression fixtures for the Antigravity code-health hooks. Run: bash test-hooks.sh
set -euo pipefail
# The Stop hook appends to the shared history there; tests must not.
unset CODE_HEALTH_HISTORY_DIR

HOOK_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
failures=0

pass() { printf 'ok    %s\n' "$1"; }
fail() { printf 'FAIL  %s\n' "$1"; failures=$((failures + 1)); }

# check_contains <actual> <substring> <field> <label>
check_contains() {
  [[ -z "$2" || "$1" == *"$2"* ]] && return 0
  fail "$4 ($3 lacks \"$2\")"
  return 1
}

# expect_stop <want-decision> <raw-json-input> <label> [<reason substring>] [<stderr substring>]
expect_stop() {
  local want="$1" input="$2" label="$3" reason_sub="${4:-}" err_sub="${5:-}"
  local err_file stdout stderr decision reason status=0
  err_file="$(mktemp)"
  stdout="$(printf '%s' "$input" | bash "$HOOK_DIR/code-health-on-stop.sh" 2>"$err_file")" || status=$?
  stderr="$(cat "$err_file")"
  rm -f "$err_file"

  if [[ "$status" != "0" ]]; then
    fail "$label (want exit 0, got $status; stderr: $stderr)"
    return
  fi

  decision="$(jq -r '.decision // empty' <<<"$stdout" 2>/dev/null || true)"
  reason="$(jq -r '.reason // empty' <<<"$stdout" 2>/dev/null || true)"
  if [[ "$decision" != "$want" ]]; then
    fail "$label (want decision=$want, got '$decision'; stdout: $stdout)"
    return
  fi

  check_contains "$reason" "$reason_sub" reason "$label" || return 0
  check_contains "$stderr" "$err_sub" stderr "$label" || return 0
  pass "$label"
}

# expect_turn_start <raw-json-input> <label>
expect_turn_start() {
  local input="$1" label="$2" stdout status=0
  stdout="$(printf '%s' "$input" | bash "$HOOK_DIR/code-health-turn-start.sh")" || status=$?
  if [[ "$status" != "0" || "$stdout" != "{}" ]]; then
    fail "$label (want exit 0 and '{}', got exit $status and '$stdout')"
  else
    pass "$label"
  fi
}

health="$(mktemp -d)"
health_state="$(mktemp -d)"
trap 'rm -rf "$health" "$health_state"' EXIT
export CODE_HEALTH_STATE_DIR="$health_state"

health_git() { git -C "$health" -c user.name=t -c user.email=t@example.com -c commit.gpgsign=false "$@"; }
clean_app() { printf 'export function f(a) {\n  return a;\n}\n' >"$health/app.ts"; }
deep_app() { printf 'export function f(a) {\n  if (a) { if (a.b) { if (a.c) { if (a.d) { return 1; } } } }\n  return 0;\n}\n' >"$health/app.ts"; }

stop_event() {
  local session="$1" active="$2" reason="${3:-NO_TOOL_CALL}"
  jq -cn --arg d "$health" --arg s "$session" --argjson a "$active" --arg r "$reason" \
    '{hookEventName:"Stop",cwd:$d,conversationId:$s,continuationActive:$a,terminationReason:$r}'
}
pre_event() {
  local session="$1" inv="$2"
  jq -cn --arg d "$health" --arg s "$session" --argjson i "$inv" \
    '{hookEventName:"PreInvocation",cwd:$d,conversationId:$s,invocationNum:$i}'
}

health_git init -q
clean_app
health_git add -A && health_git commit -q -m init

# Basic safeguard behavior
expect_stop stop "$(stop_event s0 false)" "clean tree lets agent stop"
printf 'export function f(a) {\n  return a + 1;\n}\n' >"$health/app.ts"
expect_stop stop "$(stop_event s0 false)" "change with no new findings lets agent stop"
deep_app
expect_stop continue "$(stop_event s0 false)" "new finding asks agent to continue" "x new"
expect_stop stop "$(stop_event s0 true)" "second stop is let through"
expect_stop stop "$(stop_event s0 false USER_CANCELED)" "canceled turn is let through"
expect_stop stop "$(jq -cn --arg d "$health/missing" '{cwd:$d}')" "unknown directory fails open"
expect_stop stop "$(jq -cn --arg d "$(dirname "$health")" '{cwd:$d}')" "not a git repo is skipped"

export CODE_HEALTH_CMD="$health/no-such-command"
expect_stop stop "$(stop_event s0 false)" "missing tool fails open" "" "code-health-on-stop: skipped"
export CODE_HEALTH_CMD=false
expect_stop stop "$(stop_event s0 false)" "tool error fails open" "" "code-health-on-stop: skipped"
unset CODE_HEALTH_CMD

# Turn base + invocationNum gating:
# invocationNum 0 marks HEAD; invocationNum 1 after a mid-turn commit must NOT overwrite it.
health_git checkout -q -- app.ts
expect_turn_start "$(pre_event s1 0)" "turn start (invocationNum 0) marks HEAD"
deep_app
health_git add -A && health_git commit -q -m regression
expect_turn_start "$(pre_event s1 1)" "mid-turn invocationNum 1 does not overwrite base"
expect_stop continue "$(stop_event s1 false)" "regression committed during turn is caught" "x new"
expect_turn_start "$(pre_event s1 0)" "next turn (invocationNum 0) updates base to new commit"
expect_stop stop "$(stop_event s1 false)" "committed finding is existing in next turn"
expect_turn_start "$(jq -cn --arg d "$health/missing" '{cwd:$d,invocationNum:0}')" "turn start fails open"

# Validate hooks.json is valid JSON
if jq empty "$HOOK_DIR/../hooks.json" >/dev/null 2>&1; then
  pass "hooks.json is valid JSON"
else
  fail "hooks.json is invalid JSON"
fi

echo
if ((failures)); then
  echo "$failures failure(s)"
  exit 1
fi
echo "all passed"
