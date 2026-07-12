#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

if command -v shellcheck >/dev/null 2>&1; then
  shellcheck bin/chikoo-skills $(find src scripts -type f -name "*.sh" | sort)
else
  echo "shellcheck not installed; skipping lint."
fi

if command -v bats >/dev/null 2>&1; then
  bats tests
else
  echo "bats not installed; skipping tests."
fi
