#!/usr/bin/env bats

load ../test_helper.bash

@test "non-interactive init accepts assistants and integrations flags" {
  tmp="$(make_tmpdir)"
  run "$BIN" init "$tmp" --assistants codex,cursor --integrations github,local --non-interactive
  [ "$status" -eq 0 ]
  grep -q '"codex"' "$tmp/.chikoo-skills.json"
  grep -q '"cursor"' "$tmp/.chikoo-skills.json"
  grep -q '"github"' "$tmp/.chikoo-skills.json"
}
