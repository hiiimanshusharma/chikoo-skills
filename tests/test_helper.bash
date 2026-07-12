#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BIN="$ROOT_DIR/bin/chikoo-skills"

run_cli() {
  "$BIN" "$@"
}

make_tmpdir() {
  mktemp -d
}
