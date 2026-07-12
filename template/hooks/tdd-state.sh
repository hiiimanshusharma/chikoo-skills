#!/bin/bash
# Shared TDD state. Sourced (is_tdd_active) or run directly (activate/deactivate).
# TDD is opt-in: /work-on-issue writes .tdd-session.json to the worktree root and all
# hooks check for it. No marker -> no enforcement.

_top() { git rev-parse --show-toplevel 2>/dev/null; }
_jsonq() { local t; t=$(_top) || return 1; python "$t/scripts/jsonq.py" "$@"; }
is_tdd_active() { local t; t=$(_top) || return 1; [[ -f "$t/.tdd-session.json" ]]; }
get_tdd_issue() { local t; t=$(_top) || return 1; _jsonq file-get "$t/.tdd-session.json" issue 2>/dev/null; }

activate_tdd() {
  local issue="$1"; [[ -z "$issue" ]] && { echo "usage: activate_tdd <n>" >&2; return 1; }
  local t; t=$(_top) || return 1
  _jsonq write-obj "$t/.tdd-session.json" \
    "issue=$issue" \
    "branch=$(git branch --show-current 2>/dev/null)" \
    "activated_at=$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
    || { echo "ERROR: failed to write $t/.tdd-session.json" >&2; return 1; }
  echo "TDD enforcement activated for issue #$issue"
}
deactivate_tdd() {
  local t; t=$(_top) || return 1
  [[ -f "$t/.tdd-session.json" ]] && { rm "$t/.tdd-session.json"; echo "TDD deactivated"; } || echo "TDD was not active"
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
  case "${1:-}" in
    activate) activate_tdd "$2" ;;
    deactivate) deactivate_tdd ;;
    active) is_tdd_active ;;
    issue) get_tdd_issue ;;
    *) echo "usage: $0 {activate <n>|deactivate|active|issue}" >&2; exit 1 ;;
  esac
fi
