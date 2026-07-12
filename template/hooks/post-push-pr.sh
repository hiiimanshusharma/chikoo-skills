#!/bin/bash
# Verify a PR looks healthy after push. Usage: post-push-pr.sh [PR]
set -e
JSONQ="python $(git rev-parse --show-toplevel)/scripts/jsonq.py"
PR="${1:-$(gh pr view --json number -q .number 2>/dev/null)}"
[ -z "$PR" ] && { echo "No PR for current branch. gh pr create first."; exit 1; }
J=$(gh pr view "$PR" --json state,mergeable,baseRefName,title,body 2>/dev/null)
[ -z "$J" ] && { echo "Could not fetch PR #$PR"; exit 1; }
echo "PR #$PR"
MERGEABLE=$(echo "$J" | $JSONQ get mergeable)
echo " state:     $(echo "$J" | $JSONQ get state)"
echo " mergeable: $MERGEABLE"
echo " base:      $(echo "$J" | $JSONQ get baseRefName)"
BODY=$(echo "$J" | $JSONQ get body)
[ "${#BODY}" -lt 30 ] && echo " WARNING: PR description looks thin." || echo " description: ok"
[ "$MERGEABLE" = "CONFLICTING" ] && { echo " BLOCKER: merge conflicts."; exit 1; }
echo "post-push checks done."
