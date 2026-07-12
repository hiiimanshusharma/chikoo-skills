#!/usr/bin/env bash
set -euo pipefail

if [ "${1:-}" = "" ]; then
  echo "usage: scripts/package-homebrew.sh vX.Y.Z"
  exit 1
fi

TAG="$1"
VERSION="${TAG#v}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEMPLATE="$ROOT/packaging/homebrew/chikoo-skills.rb.tmpl"
OUT="$ROOT/packaging/homebrew/chikoo-skills.rb"

URL="https://github.com/chikoo-skills/chikoo-skills/releases/download/${TAG}/chikoo-skills_${VERSION}_darwin_arm64.tar.gz"
SHA="REPLACE_WITH_REAL_SHA256"

sed \
  -e "s|__VERSION__|${VERSION}|g" \
  -e "s|__URL__|${URL}|g" \
  -e "s|__SHA256__|${SHA}|g" \
  "$TEMPLATE" > "$OUT"

echo "Wrote $OUT (replace SHA with release checksum or run update-homebrew-formula.sh)."
