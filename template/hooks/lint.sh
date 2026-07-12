#!/bin/bash
# Format + lint check.  STACK: default is Python (ruff). Replace the commands for your language.
set -e
SRC="src tests"   # edit to match your source + test dirs
command -v uv >/dev/null || { echo "Error: uv not installed (or swap this for your toolchain)"; exit 1; }
echo "=== format check ==="
uv run ruff format $SRC >/dev/null 2>&1 || true
CHANGED=$(git diff --name-only 2>/dev/null || true)
if [ -n "$CHANGED" ]; then
  echo "ERROR: needs formatting:"; echo "$CHANGED"
  git checkout -- $CHANGED 2>/dev/null || true
  echo "Run: uv run ruff format $SRC"; exit 1
fi
echo "=== lint rules ==="
uv run ruff check $SRC
echo "=== lint passed ==="
