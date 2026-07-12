#!/bin/bash
INPUT=$(cat)
TOP=$(git rev-parse --show-toplevel 2>/dev/null)
CMD=$(echo "$INPUT" | python "$TOP/scripts/jsonq.py" get tool_input.command 2>/dev/null)
[[ "$CMD" != *"git commit"* ]] && exit 0
source "$(dirname "$0")/tdd-state.sh"; is_tdd_active || exit 0
echo "REMINDER: consider /pre-submit-pr (lint, tests, import-boundary, alignment) before committing." >&2
exit 0
