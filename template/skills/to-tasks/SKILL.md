---
name: to-tasks
description: Break a PRD/plan/feature into independently-grabbable GitHub issues using tracer-bullet vertical slices, each referencing the BDD scenarios it must turn green.
---

# /to-tasks

Break a PRD into vertical-slice issues. Each slice cuts end-to-end through every layer, not one
horizontal layer.

## Process
1. Gather context (fetch the PRD issue if a reference is passed). Read `CONTEXT.md` + ADRs.
2. Draft tracer-bullet slices. Mark each **AFK** (agent can finish unattended) or **HITL**
   (needs a human decision/design review — these map to ADR-worthy or risky calls).
3. Present as a numbered list (Title / Type / Blocked by / user stories covered / BDD scenarios
   covered). Iterate with the user on granularity + dependencies.
4. Publish each approved slice via `gh issue create` in dependency order (blockers first, so
   "Blocked by" can reference real numbers). Apply `ready-for-agent` unless told otherwise.

## Issue template
```
## Parent            (the PRD issue, if any)
## What to build     (end-to-end behaviour; NO file paths/code except a decision-encoding snippet)
## BDD scenarios     (tests/features/<f>.feature :: <scenario> — which ones this turns green)
## Acceptance criteria
- [ ] ...
## Blocked by        (issue refs, or "None - can start immediately")
```
The first slice of a feature should be the thinnest end-to-end walking skeleton.
