#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

# shellcheck source=/dev/null
source "$ROOT_DIR/src/core/constants.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/src/core/args.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/src/core/config.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/src/core/template_mapper.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/src/core/conflict_resolver.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/src/core/sync_engine.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/src/core/init_target.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/src/core/init_apply.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/src/ui/banner.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/src/ui/prompts.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/src/commands/version.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/src/commands/init.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/src/commands/sync.sh"
# shellcheck source=/dev/null
source "$ROOT_DIR/src/commands/integrations.sh"

show_help() {
  cat <<EOF
$APP_NAME $APP_VERSION

Usage:
  $APP_NAME init [TARGET] [--assistants LIST] [--integrations LIST] [--non-interactive]
  $APP_NAME sync [TARGET] [--non-interactive] [--conflict-policy POLICY]
  $APP_NAME integrations auth <github|jira>
  $APP_NAME --version
  $APP_NAME --help
EOF
}

dispatch() {
  local cmd="${1:-}"
  print_banner
  case "$cmd" in
    ""|--help|-h|help)
      show_help
      ;;
    --version|-v|version)
      cmd_version
      ;;
    init)
      shift
      cmd_init "$@"
      ;;
    sync)
      shift
      cmd_sync "$@"
      ;;
    integrations)
      shift
      cmd_integrations "$@"
      ;;
    *)
      echo "Unknown command: $cmd" >&2
      show_help
      return 1
      ;;
  esac
}
