#!/usr/bin/env bats

load ../test_helper.bash

@test "init works with current directory target" {
  tmp="$(make_tmpdir)"
  run "$BIN" init "$tmp" --assistants codex --integrations local --non-interactive
  [ "$status" -eq 0 ]
  [ -f "$tmp/.chikoo-skills.json" ]
}

@test "init creates named target directory if missing" {
  tmp_parent="$(make_tmpdir)"
  target="$tmp_parent/project-a"
  run "$BIN" init "$target" --assistants codex --integrations local --non-interactive
  [ "$status" -eq 0 ]
  [ -d "$target" ]
  [ -f "$target/.chikoo-skills.json" ]
}
