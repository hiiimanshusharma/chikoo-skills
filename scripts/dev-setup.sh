#!/usr/bin/env bash
set -euo pipefail

echo "Setting up chikoo-skills development tools"

if command -v apt-get >/dev/null 2>&1; then
  sudo apt-get update
  sudo apt-get install -y jq shellcheck bats
fi

if ! command -v gum >/dev/null 2>&1; then
  echo "gum is not installed. Install from https://github.com/charmbracelet/gum"
fi

echo "Done."
