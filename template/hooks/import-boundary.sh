#!/bin/bash
# Structural enforcement of your layer boundaries (ADR-0001 / INVARIANT 1).
# Fails (exit 1) on a forbidden import edge.
#
# ============================ EDIT THESE RULES ============================
# One rule per line, three fields separated by "::"
#   <dir the rule applies to> :: <space-separated forbidden module prefixes> :: <description>
# A prefix like "src.db" matches `import src.db` / `from src.db[.x] import ...`.
# A prefix ending in "." like "src." matches ANY import under that package.
# (Examples assume absolute imports; adjust prefixes/INCLUDE_GLOB for your language.)
RULES=(
  "src/api::src.db app.db::api/web layer imports the persistence layer directly (use a repository/service)"
  "src/domain::src.api src.web app.api app.web::core/domain imports the web layer"
  "tests/e2e::src. app.::e2e tests import app internals (use the public/HTTP interface only)"
)
INCLUDE_GLOB="*.py"   # change for your language, e.g. "*.ts"
# =========================================================================

build_regex() {  # args: forbidden prefixes -> echoes an ERE alternation
  local piece pieces=()
  for p in "$@"; do
    local esc="${p//./\\.}"
    if [[ "$p" == *. ]]; then pieces+=("$esc"); else pieces+=("$esc(\\.|[[:space:]]|\$)"); fi
  done
  local IFS='|'; echo "${pieces[*]}"
}

echo "=== import-boundary check (ADR-0001) ==="
violations=0
for rule in "${RULES[@]}"; do
  DIR="${rule%%::*}"; rest="${rule#*::}"; PREFIXES="${rest%%::*}"; DESC="${rest#*::}"
  [ -d "$DIR" ] || continue
  RE=$(build_regex $PREFIXES)
  hits=$(grep -rnE "^[[:space:]]*(from|import)[[:space:]]+($RE)" "$DIR" --include="$INCLUDE_GLOB" 2>/dev/null || true)
  if [ -n "$hits" ]; then
    echo "FORBIDDEN: $DESC"; echo "$hits" | sed 's/^/   /'; violations=1
  fi
done
if [ "$violations" -ne 0 ]; then
  echo ""; echo "Import-boundary violation. See docs/adr/0001-example-module-boundaries.md"; exit 1
fi
echo "=== import boundaries clean ==="
exit 0
