#!/bin/bash
# Informational scan for debug code; BLOCKING for likely secrets.  SRC_DIR: edit for your tree.
SRC_DIR="src"
[ -d "$SRC_DIR" ] || SRC_DIR="."
echo "=== debug/secret scan ($SRC_DIR) ==="
GREP() { grep -rnE "$1" "$SRC_DIR" --include="*.*" 2>/dev/null | grep -vE '/(tests|node_modules|\.venv)/'; }
issues=0
echo "-- breakpoints / debuggers --"
d=$(GREP "breakpoint\(\)|pdb\.|ipdb\.|debugger;|console\.debug" || true); [ -n "$d" ] && { echo "$d"; issues=1; } || echo "none"
echo "-- TODO/FIXME --"
t=$(GREP "TODO|FIXME|XXX|HACK" || true); [ -n "$t" ] && echo "$t" || echo "none"
echo "-- likely hardcoded secrets (BLOCKING) --"
s=$(grep -rnE "(AKIA[0-9A-Z]{16}|sk-[A-Za-z0-9]{20,}|(api[_-]?key|secret|password|token)\s*[:=]\s*[\"'][^\"']{8,})" "$SRC_DIR" 2>/dev/null \
    | grep -viE "environ|getenv|process\.env|settings\.|config\.|Field\(|: *str|example|placeholder|<your" | grep -vE '/(tests|node_modules|\.venv)/' || true)
if [ -n "$s" ]; then echo "$s"; echo "SECRET-LIKE LITERAL FOUND — move to env/secrets manager (INVARIANT 4)."; exit 2; fi
echo "none"
[ $issues -eq 1 ] && echo "(debug code found — review before committing)" || echo "(clean)"
exit 0
