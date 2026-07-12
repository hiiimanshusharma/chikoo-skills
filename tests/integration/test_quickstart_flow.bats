#!/usr/bin/env bats

load ../test_helper.bash

@test "quickstart flow: version, init, sync" {
  tmp="$(make_tmpdir)"

  run "$BIN" --version
  [ "$status" -eq 0 ]

  run "$BIN" init "$tmp" --assistants codex --integrations local --non-interactive
  [ "$status" -eq 0 ]

  run "$BIN" sync "$tmp" --non-interactive --conflict-policy fail
  [ "$status" -eq 0 ]
}
