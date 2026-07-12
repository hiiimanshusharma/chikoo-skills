#!/usr/bin/env bash
set -euo pipefail

run_init_apply() {
  local root="$1"
  local target="$2"
  local non_interactive="$3"
  local explicit_policy="$4"
  local conflict_policy="$5"
  local assistants_csv="$6"
  local integrations_csv="$7"
  apply_template_tree "$root" "$target" "$non_interactive" "$explicit_policy" "$conflict_policy" "$assistants_csv" "$integrations_csv"
}
