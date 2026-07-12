#!/usr/bin/env bats

load ../test_helper.bash

@test "init creates .chikoo-skills.json with required keys" {
  tmp="$(make_tmpdir)"
  run "$BIN" init "$tmp" --assistants codex --integrations local --non-interactive
  [ "$status" -eq 0 ]
  [ -f "$tmp/.chikoo-skills.json" ]
  grep -q '"cli_name": "chikoo-skills"' "$tmp/.chikoo-skills.json"
  grep -q '"assistant_targets"' "$tmp/.chikoo-skills.json"
  grep -q '"integration_targets"' "$tmp/.chikoo-skills.json"
}
