#!/bin/bash
# SessionStart: show mode banner.
echo ""
git rev-parse --is-inside-work-tree &>/dev/null || exit 0
TOP=$(git rev-parse --show-toplevel)
source "$(dirname "$0")/tdd-state.sh"
BR=$(git branch --show-current 2>/dev/null)
if is_tdd_active; then
  echo "==================================================================="
  echo "  TDD MODE ACTIVE  (issue #$(get_tdd_issue))"
  echo "==================================================================="
  echo "  Branch: $BR   |   Direct edits to source files are blocked."
  echo "  Flow: /write-tests -> /implement -> /update-docs -> /simplify -> /pre-submit-pr"
  echo "  Say \"skip TDD\" to bypass."
  echo "==================================================================="
elif [[ "$TOP" == *".worktrees"* ]]; then
  echo "  WORKTREE: $(basename "$TOP")  ($BR) — direct edits allowed."
  echo "  Run /work-on-issue #<N> to enable TDD enforcement."
else
  echo "  MAIN REPO (explore mode) — direct edits allowed."
  echo "  Ideation: /grill-with-docs  /to-prd  /to-bdd  /to-issues  /triage"
  echo "  Focused work: /work-on-issue #<N>"
fi
echo ""
