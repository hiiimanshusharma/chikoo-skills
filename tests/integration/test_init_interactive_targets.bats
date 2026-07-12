#!/usr/bin/env bats

load ../test_helper.bash

@test "interactive init without gum fails with actionable message" {
  tmp="$(make_tmpdir)"
  run env PATH="/usr/bin:/bin" "$BIN" init "$tmp"
  [ "$status" -ne 0 ]
  [[ "$output" == *"requires gum"* ]]
}
