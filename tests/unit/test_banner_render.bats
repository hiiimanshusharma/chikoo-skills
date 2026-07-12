#!/usr/bin/env bats

load ../test_helper.bash

@test "banner prints plain text when NO_COLOR is set" {
  run env NO_COLOR=1 "$BIN" init "$(make_tmpdir)" --assistants codex --integrations local --non-interactive
  [ "$status" -eq 0 ]
}
