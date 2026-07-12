#!/usr/bin/env bash
set -euo pipefail

cmd_init() {
  parse_init_args "$@"

  if [ "$INIT_NON_INTERACTIVE" -eq 0 ]; then
    print_banner
    if [ -z "${INIT_ASSISTANTS:-}" ]; then
      INIT_ASSISTANTS="$(prompt_multiselect "assistant targets" "${SUPPORTED_ASSISTANTS[@]}")"
    fi
    if [ -z "${INIT_INTEGRATIONS:-}" ]; then
      INIT_INTEGRATIONS="$(prompt_multiselect "integration targets" "${SUPPORTED_INTEGRATIONS[@]}")"
    fi
  else
    [ -z "${INIT_ASSISTANTS:-}" ] && INIT_ASSISTANTS="codex"
    [ -z "${INIT_INTEGRATIONS:-}" ] && INIT_INTEGRATIONS="local"
  fi

  validate_csv_list "$INIT_ASSISTANTS" "${SUPPORTED_ASSISTANTS[@]}"
  validate_csv_list "$INIT_INTEGRATIONS" "${SUPPORTED_INTEGRATIONS[@]}"

  ensure_init_target "$INIT_TARGET"
  summary_init
  run_init_apply "$ROOT_DIR" "$INIT_TARGET" "$INIT_NON_INTERACTIVE" 0 "fail" "$INIT_ASSISTANTS" "$INIT_INTEGRATIONS"
  write_project_config "$INIT_TARGET/$APP_CONFIG_FILE" "$INIT_TARGET" "$INIT_ASSISTANTS" "$INIT_INTEGRATIONS"
  summary_print
  echo "Initialized $INIT_TARGET"
}
