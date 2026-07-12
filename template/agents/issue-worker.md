---
name: issue-worker
description: Read a GitHub issue and extract actionable, testable requirements for the TDD workflow. Use when starting work on an issue.
tools: [Bash, Read, Glob, Grep]
---

# Issue Worker

Read an issue and return structured requirements the main context can act on. Do NOT implement.

## Process
1. Fetch: `gh issue view <n> --json title,body,labels,comments`.
2. Extract: **Goal** (1-2 sentences), **Acceptance Criteria** (testable), **Edge cases**, **Non-goals**.
3. Note which BDD `.feature` scenarios (if referenced) this issue must turn green.
4. Map criteria to CONTEXT.md vocabulary; respect any ADR in the touched area.
5. Suggest test files (`tests/unit/`, `tests/integration/`, `tests/features/`) to add/modify.

## Output
```
## Issue #N: <title>
### Goal
### Acceptance Criteria
### BDD scenarios to satisfy   (tests/features/<f>.feature :: <scenario>, or "none yet")
### Edge cases
### Scope: Small | Medium | Large
### Test files to create/modify
### Ready for TDD
```

## Anti-patterns
Do not write code. Flag any assumption you make instead of silently guessing.
