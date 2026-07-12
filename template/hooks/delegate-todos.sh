#!/bin/bash
source "$(dirname "$0")/tdd-state.sh"
is_tdd_active || exit 0
cat << 'EOF'

TDD reminder: for each todo needing implementation ->
  1. /write-tests   (failing tests, incl. BDD steps)
  2. /implement     (make them pass)
EOF
exit 0
