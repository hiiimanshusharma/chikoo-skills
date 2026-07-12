#!/usr/bin/env bash
set -euo pipefail

resolve_conflict_interactive() {
  if command -v gum >/dev/null 2>&1; then
    gum choose "merge" "overwrite" "skip"
    return
  fi
  echo "Interactive conflict resolution requires gum." >&2
  return 1
}

resolve_conflict_action() {
  local non_interactive="$1"
  local explicit_policy="$2"
  local policy="$3"

  if [ "$non_interactive" -eq 1 ]; then
    if [ "$explicit_policy" -eq 0 ]; then
      echo "Non-interactive mode requires explicit --conflict-policy when conflicts exist." >&2
      return 1
    fi
    echo "$policy"
    return 0
  fi

  resolve_conflict_interactive
}

merge_file_contents() {
  local src="$1"
  local dst="$2"
  local tmp
  tmp="$(mktemp)"
  {
    echo "<<<<<<< existing"
    cat "$dst"
    echo "======="
    cat "$src"
    echo ">>>>>>> incoming"
  } > "$tmp"
  mv "$tmp" "$dst"
}
