#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "usage: scripts/update-homebrew-formula.sh --tag vX.Y.Z --tap-repo org/homebrew-tap --token <token>"
  exit 1
}

TAG=""
TAP_REPO=""
TOKEN=""

while [ $# -gt 0 ]; do
  case "$1" in
    --tag) TAG="${2:-}"; shift 2 ;;
    --tap-repo) TAP_REPO="${2:-}"; shift 2 ;;
    --token) TOKEN="${2:-}"; shift 2 ;;
    *) usage ;;
  esac
done

[ -z "$TAG" ] && usage
[ -z "$TAP_REPO" ] && usage
[ -z "$TOKEN" ] && usage

VERSION="${TAG#v}"
APP_NAME="chikoo-skills"
REPO_SLUG="${GITHUB_REPOSITORY:-}"

if [ -z "$REPO_SLUG" ]; then
  echo "GITHUB_REPOSITORY is not set."
  exit 1
fi

WORK_DIR="$(mktemp -d)"
cleanup() { rm -rf "$WORK_DIR"; }
trap cleanup EXIT

git clone "https://x-access-token:${TOKEN}@github.com/${TAP_REPO}.git" "$WORK_DIR/tap"

TARBALL_URL="https://github.com/${REPO_SLUG}/releases/download/${TAG}/${APP_NAME}_${VERSION}_darwin_arm64.tar.gz"
SHA="$(curl -fsSL "https://github.com/${REPO_SLUG}/releases/download/${TAG}/checksums.txt" | awk '/darwin_arm64.tar.gz/ {print $1}')"

if [ -z "$SHA" ]; then
  echo "Could not resolve SHA from checksums.txt for darwin_arm64 artifact."
  exit 1
fi

mkdir -p "$WORK_DIR/tap/Formula"
sed \
  -e "s|__VERSION__|${VERSION}|g" \
  -e "s|__URL__|${TARBALL_URL}|g" \
  -e "s|__SHA256__|${SHA}|g" \
  "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/packaging/homebrew/chikoo-skills.rb.tmpl" \
  > "$WORK_DIR/tap/Formula/chikoo-skills.rb"

cd "$WORK_DIR/tap"
git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
git add Formula/chikoo-skills.rb
git commit -m "chore: update chikoo-skills formula to ${TAG}" || {
  echo "No Homebrew formula changes to commit."
  exit 0
}
git push origin HEAD
