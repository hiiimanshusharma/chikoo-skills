#!/bin/bash
# Remove a worktree after merge. Usage: worktree-cleanup.sh <path>
set -e
[ -z "$1" ] && { echo "usage: $0 .worktrees/<name>"; exit 1; }
WT="$1"
[ -f "$WT/.git" ] || { echo "ERROR: not a worktree: $WT"; exit 1; }
BR=$(cd "$WT" && git branch --show-current)
git worktree remove "$WT" --force
echo "Removed $WT (branch $BR)."
read -p "Delete branch '$BR'? (y/N) " -n 1 -r; echo ""
[[ $REPLY =~ ^[Yy]$ ]] && { git branch -D "$BR"; echo "Branch deleted."; } || echo "Branch kept."
