#!/usr/bin/env bash
set -euo pipefail

json_array_from_csv() {
  local csv="$1"
  local out=""
  local first=1
  local item
  IFS=',' read -r -a items <<< "$csv"
  for item in "${items[@]}"; do
    if [ "$first" -eq 1 ]; then
      out="\"$item\""
      first=0
    else
      out="$out,\"$item\""
    fi
  done
  echo "$out"
}

write_project_config() {
  local config_path="$1"
  local target_path="$2"
  local assistants="$3"
  local integrations="$4"
  local now
  now="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  cat > "$config_path" <<EOF
{
  "schema_version": "1",
  "cli_name": "chikoo-skills",
  "initialized_at": "$now",
  "updated_at": "$now",
  "target_path": "$target_path",
  "assistant_targets": [$(json_array_from_csv "$assistants")],
  "integration_targets": [$(json_array_from_csv "$integrations")],
  "interactive_default": true,
  "banner": {
    "text": "chiku",
    "color": "magenta",
    "fallback_plain": true
  }
}
EOF
}

config_exists() {
  local target="$1"
  [ -f "$target/.chikoo-skills.json" ]
}

config_get_csv_array() {
  local config_path="$1"
  local key="$2"
  if command -v jq >/dev/null 2>&1; then
    jq -r ".${key}[]?" "$config_path" | paste -sd',' -
  else
    echo ""
  fi
}

config_touch_updated_at() {
  local config_path="$1"
  local now
  now="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  if command -v jq >/dev/null 2>&1; then
    local tmp
    tmp="$(mktemp)"
    jq --arg now "$now" '.updated_at = $now' "$config_path" > "$tmp"
    mv "$tmp" "$config_path"
  fi
}
