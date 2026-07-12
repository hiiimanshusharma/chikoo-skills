---
name: adr-check
description: Decide whether a change/decision deserves an ADR. Lightweight — a logging prompt, not a review gate. Use when planning a significant change or unsure if a decision should be recorded.
allowed-tools: [Read, Grep, Glob, Bash]
---

# /adr-check

This project records decisions as ADRs, not RFCs. There is no proposal-and-review gate — the
"pressure-test" happens in `/grill-with-docs`, and this skill just answers: **does this decision
deserve a written record?**

## Criteria — write an ADR if the decision is:
- **Project-wide** (every feature inherits it), AND
- **Hard to reverse** (data model, public API contract, a cross-cutting boundary), OR
- **A new architectural pattern** not already in PATTERNS.md / the ADRs.

Per-feature implementation choices (this feature's table, this endpoint) do NOT need an ADR —
they live in the feature's PRD "Implementation Decisions".

## Process
1. `git diff --name-only` (or use provided context). Note anything touching the source layers,
   a public API contract, or the import-boundary rules.
2. Compare against existing `docs/adr/*` for conflicts/supersession.
3. Verdict: NOT NEEDED | RECOMMENDED | NEEDED, with one-line reasoning.
4. If NEEDED, draft a stub from `docs/adr/0000-template.md` (next number) — fill the
   **Enforcement** line.

## Output
```
### Files changed
### Architecturally-significant?  (yes/no + why)
### Verdict: NOT NEEDED | RECOMMENDED | NEEDED
### If needed: suggested ADR-NNNN title + related ADRs
```
