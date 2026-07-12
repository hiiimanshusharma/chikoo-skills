#!/usr/bin/env bash
set -euo pipefail

if ! command -v gh >/dev/null 2>&1; then
  echo "GitHub CLI (gh) is required."
  exit 1
fi
if ! command -v jq >/dev/null 2>&1; then
  echo "jq is required."
  exit 1
fi

REPO="${REPO:-}"
BRANCH="${1:-main}"

if [ -z "$REPO" ]; then
  REMOTE_URL="$(git remote get-url origin)"
  REPO="$(printf '%s' "$REMOTE_URL" | sed -E 's#^https://github.com/([^/]+/[^/.]+)(\.git)?$#\1#')"
fi

if [ -z "$REPO" ]; then
  echo "Could not resolve repository slug. Set REPO=owner/name."
  exit 1
fi

echo "Applying branch protection to $REPO:$BRANCH"

PAYLOAD="$(jq -n '{
  required_status_checks: {
    strict: true,
    contexts: []
  },
  enforce_admins: true,
  required_pull_request_reviews: {
    dismiss_stale_reviews: true,
    require_code_owner_reviews: false,
    required_approving_review_count: 1
  },
  restrictions: null,
  required_linear_history: true,
  allow_force_pushes: false,
  allow_deletions: false,
  block_creations: false,
  required_conversation_resolution: true,
  lock_branch: false,
  allow_fork_syncing: true
}')"

gh api \
  --method PUT \
  -H "Accept: application/vnd.github+json" \
  "/repos/$REPO/branches/$BRANCH/protection" \
  --input - >/dev/null <<EOF
$PAYLOAD
EOF

echo "Branch protection applied successfully."
