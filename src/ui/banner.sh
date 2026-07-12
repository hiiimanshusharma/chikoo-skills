#!/usr/bin/env bash
set -euo pipefail

print_banner() {
  if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
    printf '\033[35m%s\033[0m\n' "chiku"
  else
    echo "chiku"
  fi
}
