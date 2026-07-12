#!/usr/bin/env bats

load ../test_helper.bash

@test "--version includes chikoo-skills identity" {
  run "$BIN" --version
  [ "$status" -eq 0 ]
  [[ "$output" == *"chikoo-skills"* ]]
}
