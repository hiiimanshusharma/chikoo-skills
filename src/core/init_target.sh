#!/usr/bin/env bash
set -euo pipefail

ensure_init_target() {
  local target="$1"
  mkdir -p "$target"
  if [ ! -w "$target" ]; then
    echo "Target is not writable: $target" >&2
    return 1
  fi
}
