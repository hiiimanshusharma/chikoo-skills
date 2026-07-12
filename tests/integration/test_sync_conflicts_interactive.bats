#!/usr/bin/env bats

load ../test_helper.bash

@test "sync interactive conflict requires gum when present flow is interactive" {
  tmp="$(make_tmpdir)"
  run "$BIN" init "$tmp" --assistants codex --integrations local --non-interactive
  [ "$status" -eq 0 ]

  echo "user-change" > "$tmp/agents/alignment-reviewer.md"
  run env PATH="/usr/bin:/bin" "$BIN" sync "$tmp"
  [ "$status" -ne 0 ]
  [[ "$output" == *"Interactive conflict resolution requires gum"* ]]
}
