#!/usr/bin/env bash
set -euo pipefail

APP_NAME="chikoo-skills"
APP_VERSION="${CHIKOO_SKILLS_VERSION:-0.1.0-dev}"
APP_CONFIG_FILE=".chikoo-skills.json"

SUPPORTED_ASSISTANTS=("claude-code" "codex" "copilot" "cursor" "antigravity")
SUPPORTED_INTEGRATIONS=("github" "jira" "local")
SUPPORTED_CONFLICT_POLICIES=("fail" "merge" "overwrite" "skip")
