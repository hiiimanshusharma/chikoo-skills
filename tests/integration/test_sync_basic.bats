#!/usr/bin/env bats

load ../test_helper.bash

@test "sync fails when project is not initialized" {
  tmp="$(make_tmpdir)"
  run "$BIN" sync "$tmp" --non-interactive --conflict-policy fail
  [ "$status" -ne 0 ]
  [[ "$output" == *"Project is not initialized"* ]]
}

@test "sync succeeds when initialized" {
  tmp="$(make_tmpdir)"
  run "$BIN" init "$tmp" --assistants codex --integrations local --non-interactive
  [ "$status" -eq 0 ]

  run "$BIN" sync "$tmp" --non-interactive --conflict-policy fail
  [ "$status" -eq 0 ]
  [[ "$output" == *"Sync complete"* ]]
}
