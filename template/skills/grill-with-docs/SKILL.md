---
name: grill-with-docs
description: Pressure-test a plan or a requirements doc against the domain model and existing ADRs; sharpen terminology; write/update CONTEXT.md and ADRs inline. Use before committing to a feature's design.
---

# /grill-with-docs

A grilling session that challenges the plan, sharpens vocabulary, and records decisions.

## Process
1. Read the input (a requirements doc, a draft plan, or the current conversation), plus
   `CONTEXT.md`, `docs/INVARIANTS.md`, and relevant `docs/adr/*`.
2. Interrogate it: ambiguous terms, undefined nouns, hidden assumptions, conflicts with an
   INVARIANT or ADR, decisions made implicitly that should be explicit.
3. Resolve interactively. As decisions land:
   - new/clarified domain terms -> update `CONTEXT.md`
   - architectural decisions -> write an ADR (run `/adr-check` if unsure); use `0000-template.md`.
4. Output the sharpened plan + a list of CONTEXT/ADR changes made.

This is the "pressure-test before deciding" step — the lightweight equivalent of an RFC.
Significant decisions still come back to a human here.
