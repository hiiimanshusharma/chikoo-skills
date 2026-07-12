---
name: to-prd
description: Turn the current conversation/context into a per-feature PRD and publish it as a GitHub issue. One PRD per feature/epic, not per project and not per issue.
---

# /to-prd

Synthesize what's already known into a PRD for ONE feature. Don't interview; use context + CONTEXT.md.

## Process
1. Explore the repo + read `CONTEXT.md` and relevant ADRs. Use domain vocabulary throughout.
2. Identify the test seams (prefer existing, highest seam). Confirm with the user.
3. Write the PRD (template below), publish via `gh issue create`, apply label `ready-for-agent`.

## Template
```
## Problem Statement        (from the user's perspective)
## Solution                 (from the user's perspective)
## User Stories             (LONG, numbered: As a <actor>, I want <x>, so that <y>)
## Implementation Decisions (modules/interfaces, schema changes, API contracts, architectural
                             decisions. NO file paths/code, EXCEPT a decision-encoding snippet
                             from a prototype — schema/type/state-machine.)
## Testing Decisions        (what a good test is; which modules; prior art)
## Out of Scope
## Further Notes
```
One feature = one PRD. A project's requirements fan out into several of these over time.
