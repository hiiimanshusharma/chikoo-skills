---
name: watch-pr
description: After opening a PR, monitor CI to completion and report failures. Use after gh pr create.
allowed-tools: [Bash, Read]
---

# /watch-pr

1. Resolve the PR number (arg or `gh pr view --json number -q .number`).
2. `bash hooks/ci-wait.sh <PR> [timeout]` — block until checks finish.
3. `bash hooks/post-push-pr.sh <PR>` — verify the PR is open, mergeable, fresh, and has
   a real description.
4. Report pass/fail; on failure, summarise the failing checks.
