#!/bin/bash
# Test runner.  STACK: default is pytest + pytest-bdd. Replace for your language.
# Fails on test failure OR if any BDD scenario is still pending (unbound .feature step).
set -e
command -v uv >/dev/null || { echo "Error: uv not installed (or swap this for your toolchain)"; exit 1; }
echo "=== tests (unit + integration + bdd) ==="
PYTHONPATH=. timeout 300 uv run pytest tests/ -q --tb=short
if [ -d tests/features ]; then
  echo "=== checking for pending/undefined BDD scenarios ==="
  if PYTHONPATH=. uv run pytest tests/features/ --collect-only -q 2>&1 | grep -qiE "pending|not implemented|StepDefinitionNotFound"; then
    echo "ERROR: pending BDD scenarios (steps not bound). Bind them in /write-tests."; exit 1
  fi
fi
echo "=== tests completed ==="
