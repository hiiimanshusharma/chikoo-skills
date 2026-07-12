---
name: to-task
description: Create a single actionable GitHub issue from the current conversation, bug report, or request.
---

# /to-task

Create one self-contained GitHub issue for the work discussed in the conversation. The task should be independently executable and clearly describe the expected behavior.

## Process

1. Gather context from the current conversation (or fetch a referenced issue if one is provided).
2. Determine whether any clarification is required before implementation.
3. Classify the task:
   - **AFK** — an agent can complete it without further human input.
   - **HITL** — requires a product/design/architecture decision before implementation.
4. Present the draft issue for approval.
5. After approval, publish it with `gh issue create`.
6. Apply the `ready-for-agent` label unless instructed otherwise.

## Issue Template

```markdown
## Summary

A concise description of the work.

## Context

Relevant background from the conversation, bug report, or discussion.

## What to build

Describe the expected end-to-end behavior. Focus on outcomes rather than implementation details.

## Acceptance Criteria

- [ ] ...
- [ ] ...
- [ ] ...

## Notes

Optional implementation notes, constraints, or links.

## Type

AFK / HITL
```

### Guidelines

- One issue only.
- Do not split into subtasks unless explicitly asked.
- Do not assume this belongs to a PRD, feature, epic, or roadmap.
- If the conversation describes a bug, write the issue as a bug-fix task.
- If the conversation describes an enhancement, write it as a feature task.
- If information is missing, ask only the minimum questions necessary.
- Keep the issue independently actionable so any engineer or coding agent can pick it up.