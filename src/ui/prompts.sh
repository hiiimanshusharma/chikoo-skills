#!/usr/bin/env bash
set -euo pipefail

prompt_multiselect() {
  local label="$1"
  shift
  local options=("$@")

  if ! command -v gum >/dev/null 2>&1; then
    echo "Interactive mode requires gum for arrow-key menus ($label)." >&2
    return 1
  fi

  gum choose --no-limit "${options[@]}" | paste -sd',' -
}
