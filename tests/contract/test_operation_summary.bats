#!/usr/bin/env bats

load ../test_helper.bash

@test "init prints deterministic operation summary keys" {
  tmp="$(make_tmpdir)"
  run "$BIN" init "$tmp" --assistants codex --integrations local --non-interactive
  [ "$status" -eq 0 ]
  [[ "$output" == *"created="* ]]
  [[ "$output" == *"updated="* ]]
  [[ "$output" == *"merged="* ]]
  [[ "$output" == *"skipped="* ]]
  [[ "$output" == *"failed="* ]]
}
