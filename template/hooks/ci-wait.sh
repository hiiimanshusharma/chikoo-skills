#!/bin/bash
# Poll a PR's CI until complete. 0=passed 1=failed 2=timeout 3=error.
set -e
PR="${1:?usage: ci-wait.sh <PR> [timeout]}"; TIMEOUT="${2:-1800}"; INT=120; EL=0
JSONQ="python $(git rev-parse --show-toplevel)/scripts/jsonq.py"
echo "CI wait: PR #$PR (timeout ${TIMEOUT}s)"
while true; do
  J=$(gh pr view "$PR" --json statusCheckRollup 2>/dev/null || true)
  [ -z "$J" ] && { echo "ERROR fetching PR"; exit 3; }
  N=$(echo "$J" | $JSONQ len statusCheckRollup)
  if [ "$N" -eq 0 ]; then echo "[$(date +%H:%M:%S)] no checks yet"; else
    PEND=$(echo "$J" | $JSONQ count-ne statusCheckRollup status=COMPLETED)
    FAIL=$(echo "$J" | $JSONQ count statusCheckRollup conclusion=FAILURE)
    PASS=$(echo "$J" | $JSONQ count statusCheckRollup conclusion=SUCCESS)
    echo "[$(date +%H:%M:%S)] $PASS passed, $FAIL failed, $PEND pending (of $N)"
    if [ "$PEND" -eq 0 ]; then
      [ "$FAIL" -gt 0 ] && { echo "CI FAILED:"; echo "$J" | $JSONQ print-where statusCheckRollup conclusion=FAILURE "  - {name}"; exit 1; }
      echo "CI PASSED"; exit 0
    fi
  fi
  [ "$EL" -ge "$TIMEOUT" ] && { echo "CI TIMEOUT"; exit 2; }
  sleep "$INT"; EL=$((EL+INT))
done
