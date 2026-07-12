#!/usr/bin/env bash
set -euo pipefail

list_template_files() {
  local root="$1"
  find "$root/template" -type f | sort
}

path_contains_selected_target() {
  local path="$1"
  local segment="$2"
  local csv="$3"
  local item
  IFS=',' read -r -a items <<< "$csv"
  for item in "${items[@]}"; do
    if [[ "$path" == *"/$segment/$item/"* ]]; then
      return 0
    fi
  done
  return 1
}

list_template_files_for_targets() {
  local root="$1"
  local assistants_csv="$2"
  local integrations_csv="$3"
  local file
  while IFS= read -r file; do
    if [[ "$file" == *"/assistants/"* ]]; then
      path_contains_selected_target "$file" "assistants" "$assistants_csv" && echo "$file"
      continue
    fi
    if [[ "$file" == *"/integrations/"* ]]; then
      path_contains_selected_target "$file" "integrations" "$integrations_csv" && echo "$file"
      continue
    fi
    echo "$file"
  done < <(list_template_files "$root")
}

map_template_destination() {
  local source_file="$1"
  local root="$2"
  local target="$3"
  local rel="${source_file#$root/template/}"
  echo "$target/$rel"
}
