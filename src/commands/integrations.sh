#!/usr/bin/env bash
set -euo pipefail

cmd_integrations() {
  local sub="${1:-}"
  case "$sub" in
    auth)
      local target="${2:-}"
      case "$target" in
        github|jira)
          echo "Starting deferred authentication for $target..."
          echo "Authentication flow is not yet implemented."
          ;;
        *)
          echo "Usage: chikoo-skills integrations auth <github|jira>" >&2
          return 1
          ;;
      esac
      ;;
    *)
      echo "Usage: chikoo-skills integrations auth <github|jira>" >&2
      return 1
      ;;
  esac
}
