#!/bin/bash
# Create a git worktree for a feature branch. Usage: worktree-create.sh <name>
set -e
[ -z "$1" ] && { echo "usage: $0 <branch-name>  (e.g. issue-12-add-auth)"; exit 1; }
NAME="$1"; BRANCH="feature/$NAME"
ROOT=$(git rev-parse --show-toplevel)
WT="$ROOT/.worktrees/$NAME"
mkdir -p "$ROOT/.worktrees"
[ -d "$WT" ] && { echo "ERROR: worktree exists: $WT"; exit 1; }
if git show-ref --verify --quiet "refs/heads/$BRANCH"; then
  git worktree add "$WT" "$BRANCH"
else
  git worktree add -b "$BRANCH" "$WT"
fi
echo "Worktree: $WT   Branch: $BRANCH"
echo "cd .worktrees/$NAME"
