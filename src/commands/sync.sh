#!/usr/bin/env bash
set -euo pipefail

cmd_sync() {
  parse_sync_args "$@"

  local config="$SYNC_TARGET/$APP_CONFIG_FILE"
  if ! config_exists "$SYNC_TARGET"; then
    echo "Project is not initialized. Run: $APP_NAME init $SYNC_TARGET" >&2
    exit 1
  fi

  case "$SYNC_CONFLICT_POLICY" in
    fail|merge|overwrite|skip) ;;
    *) echo "Invalid --conflict-policy: $SYNC_CONFLICT_POLICY" >&2; exit 1 ;;
  esac

  local assistants_csv integrations_csv
  assistants_csv="$(config_get_csv_array "$config" "assistant_targets")"
  integrations_csv="$(config_get_csv_array "$config" "integration_targets")"

  summary_init
  if ! apply_template_tree "$ROOT_DIR" "$SYNC_TARGET" "$SYNC_NON_INTERACTIVE" "$SYNC_CONFLICT_POLICY_EXPLICIT" "$SYNC_CONFLICT_POLICY" "$assistants_csv" "$integrations_csv"; then
    summary_print
    return 1
  fi
  config_touch_updated_at "$config"
  summary_print
  echo "Sync complete for $SYNC_TARGET"
}
