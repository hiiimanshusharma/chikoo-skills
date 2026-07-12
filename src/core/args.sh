#!/usr/bin/env bash
set -euo pipefail

contains_item() {
  local needle="$1"
  shift
  local item
  for item in "$@"; do
    [ "$item" = "$needle" ] && return 0
  done
  return 1
}

validate_csv_list() {
  local values_csv="$1"
  shift
  local allowed=("$@")
  local item
  IFS=',' read -r -a items <<< "$values_csv"
  for item in "${items[@]}"; do
    if ! contains_item "$item" "${allowed[@]}"; then
      echo "Unsupported value: $item" >&2
      return 1
    fi
  done
}

parse_init_args() {
  INIT_TARGET="."
  INIT_ASSISTANTS=""
  INIT_INTEGRATIONS=""
  INIT_NON_INTERACTIVE=0

  while [ $# -gt 0 ]; do
    case "$1" in
      --assistants) INIT_ASSISTANTS="${2:-}"; shift 2 ;;
      --integrations) INIT_INTEGRATIONS="${2:-}"; shift 2 ;;
      --non-interactive) INIT_NON_INTERACTIVE=1; shift ;;
      --help) show_help; exit 0 ;;
      --*) echo "Unknown flag for init: $1" >&2; return 1 ;;
      *) INIT_TARGET="$1"; shift ;;
    esac
  done
}

parse_sync_args() {
  SYNC_TARGET="."
  SYNC_NON_INTERACTIVE=0
  SYNC_CONFLICT_POLICY="fail"
  SYNC_CONFLICT_POLICY_EXPLICIT=0

  while [ $# -gt 0 ]; do
    case "$1" in
      --conflict-policy)
        SYNC_CONFLICT_POLICY="${2:-}"
        SYNC_CONFLICT_POLICY_EXPLICIT=1
        shift 2
        ;;
      --non-interactive) SYNC_NON_INTERACTIVE=1; shift ;;
      --help) show_help; exit 0 ;;
      --*) echo "Unknown flag for sync: $1" >&2; return 1 ;;
      *) SYNC_TARGET="$1"; shift ;;
    esac
  done
}
