#!/bin/bash
# PreToolUse Bash: block `gh pr create` from a stale branch or from main. Cannot be --no-verify'd.
INPUT=$(cat)
TOP=$(git rev-parse --show-toplevel 2>/dev/null)
CMD=$(echo "$INPUT" | python "$TOP/scripts/jsonq.py" get tool_input.command 2>/dev/null)
[[ "$CMD" != *"gh pr create"* ]] && exit 0
BASE="main"; echo "$CMD" | grep -qoP '(?<=--base\s)\S+' && BASE=$(echo "$CMD" | grep -oP '(?<=--base\s)\S+')
git fetch origin "$BASE" --quiet 2>/dev/null || true
BEHIND=$(git rev-list --count HEAD.."origin/$BASE" 2>/dev/null || echo "?")
if [[ "$BEHIND" != "0" && "$BEHIND" != "?" ]]; then
  cat >&2 << EOF

===================================================================
  PR BLOCKED: branch is $BEHIND commit(s) behind $BASE
===================================================================
  git fetch origin $BASE && git rebase origin/$BASE && git push --force-with-lease
===================================================================
EOF
  exit 2
fi
BR=$(git rev-parse --abbrev-ref HEAD 2>/dev/null)
if [[ "$BR" == "main" || "$BR" == "master" ]]; then
  echo "PR BLOCKED: create a feature branch first (git checkout -b <name>)." >&2; exit 2
fi
exit 0
