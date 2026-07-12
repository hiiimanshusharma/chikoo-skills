---
name: work-on-issue
description: Start TDD work on a GitHub issue — extract requirements, create a worktree, activate TDD enforcement, begin the cycle.
---

# /work-on-issue

Runs in the MAIN context. Execute these steps now; don't just describe them.

1. **Parse** the issue number from `$ARGUMENTS` (strip `#`).
2. **Run** the `issue-worker` agent/task to extract goal, acceptance criteria, edge
   cases, and the BDD scenarios this issue must turn green. Wait for it.
3. **Create a worktree**: `scripts/worktree-create.sh issue-<N>-<short-desc>`
4. **Activate TDD**:
   `cd .worktrees/issue-<N>-<short-desc> && bash hooks/tdd-state.sh activate <N>`
   (writes `.tdd-session.json`; hooks now block direct edits to source files).
5. **Create todos**: one per acceptance criterion.
6. **Begin**: invoke `/write-tests` for the first todo. Do not stop and wait.

## When NOT to use
Quick exploration (stay in main repo), issue doesn't exist, already in its worktree.
