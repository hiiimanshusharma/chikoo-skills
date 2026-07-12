#!/usr/bin/env bash
set -euo pipefail

summary_init() {
  CREATED=0
  UPDATED=0
  MERGED=0
  SKIPPED=0
  FAILED=0
}

summary_print() {
  echo "created=$CREATED updated=$UPDATED merged=$MERGED skipped=$SKIPPED failed=$FAILED"
}

apply_file_with_policy() {
  local src="$1"
  local dst="$2"
  local non_interactive="$3"
  local explicit_policy="$4"
  local conflict_policy="$5"

  mkdir -p "$(dirname "$dst")"

  if [ ! -f "$dst" ]; then
    cp "$src" "$dst"
    CREATED=$((CREATED + 1))
    return 0
  fi

  if cmp -s "$src" "$dst"; then
    SKIPPED=$((SKIPPED + 1))
    return 0
  fi

  local action
  if ! action="$(resolve_conflict_action "$non_interactive" "$explicit_policy" "$conflict_policy")"; then
    FAILED=$((FAILED + 1))
    return 1
  fi

  case "$action" in
    overwrite)
      cp "$src" "$dst"
      UPDATED=$((UPDATED + 1))
      ;;
    merge)
      merge_file_contents "$src" "$dst"
      MERGED=$((MERGED + 1))
      ;;
    skip)
      SKIPPED=$((SKIPPED + 1))
      ;;
    fail)
      FAILED=$((FAILED + 1))
      return 1
      ;;
    *)
      FAILED=$((FAILED + 1))
      echo "Unknown conflict action: $action" >&2
      return 1
      ;;
  esac
}

apply_template_tree() {
  local root="$1"
  local target="$2"
  local non_interactive="$3"
  local explicit_policy="$4"
  local conflict_policy="$5"
  local assistants_csv="${6:-}"
  local integrations_csv="${7:-}"
  local src dst

  local err=0
  while IFS= read -r src; do
    dst="$(map_template_destination "$src" "$root" "$target")"
    if ! apply_file_with_policy "$src" "$dst" "$non_interactive" "$explicit_policy" "$conflict_policy"; then
      err=1
    fi
  done < <(list_template_files_for_targets "$root" "$assistants_csv" "$integrations_csv")
  return "$err"
}
