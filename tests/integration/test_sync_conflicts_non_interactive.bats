#!/usr/bin/env bats

load ../test_helper.bash

@test "sync non-interactive fails on conflict without explicit policy" {
  tmp="$(make_tmpdir)"
  run "$BIN" init "$tmp" --assistants codex --integrations local --non-interactive
  [ "$status" -eq 0 ]

  echo "user-change" > "$tmp/agents/alignment-reviewer.md"
  run "$BIN" sync "$tmp" --non-interactive
  [ "$status" -ne 0 ]
  [[ "$output" == *"requires explicit --conflict-policy"* ]]
}
