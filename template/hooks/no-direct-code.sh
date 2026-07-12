#!/bin/bash
# PreToolUse Edit|Write: block direct edits to source files when TDD is active.
# EDIT SRC_DIRS to match your project's source roots.
SRC_DIRS=(src app lib)
# Non-code extensions allowed through even under a source dir (docs/config):
ALLOW_EXT_RE='\.(md|txt|json|ya?ml|toml|cfg|ini|lock|env)$'

source "$(dirname "$0")/tdd-state.sh"
is_tdd_active || exit 0

INPUT=$(cat)
TOP=$(git rev-parse --show-toplevel 2>/dev/null)
FILE=$(echo "$INPUT" | python "$TOP/scripts/jsonq.py" get tool_input.file_path 2>/dev/null)
[[ -z "$FILE" ]] && exit 0
[[ "$FILE" == *test* || "$FILE" == */tests/* ]] && exit 0   # tests allowed (tester writes these)
echo "$FILE" | grep -qiE "$ALLOW_EXT_RE" && exit 0          # docs/config allowed

under_src=0
for d in "${SRC_DIRS[@]}"; do
  [[ "$FILE" == *"/$d/"* || "$FILE" == "$d/"* ]] && under_src=1
done
[[ "$under_src" -eq 0 ]] && exit 0                          # outside source dirs -> allowed

cat >&2 << EOF

===================================================================
  TDD MODE: direct source edit blocked  (issue #$(get_tdd_issue))
===================================================================
  Use the workflow:  /write-tests  ->  /implement
  Bypass: say "skip TDD" in your message.
  (Configure source roots in hooks/no-direct-code.sh)
===================================================================
EOF
exit 2
