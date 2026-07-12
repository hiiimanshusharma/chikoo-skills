---
name: pre-submit-pr
description: Validate before opening a PR — branch freshness, lint, tests, import boundaries, alignment review, ADR check, docs freshness. Use before gh pr create.
allowed-tools: [Read, Grep, Glob, Bash]
---

# /pre-submit-pr

## Steps
1. **Branch freshness (blocking)**: `git fetch origin main`; if behind, `git merge origin/main`.
2. **Automated checks (blocking)**:
   - `bash hooks/lint.sh`
   - `bash hooks/test.sh`            (tests incl. BDD; no pending scenarios left)
   - `bash hooks/check-debug.sh`
   - `bash hooks/import-boundary.sh` (INVARIANT 1 / ADR-0001)
3. **Alignment review**: read INVARIANTS.md + PRINCIPLES.md + touched ADRs; produce Tier-1
   fixes and Tier-2 flags.
4. **ADR check**: run `/adr-check`; if a touched decision is architecturally significant and
   undocumented, recommend adding the ADR before the PR.
5. **Docs freshness**: if structure/APIs changed, recommend `/update-docs`.

## Output
A table of check results, Tier-1 fixes, Tier-2 flags, ADR status, and a verdict
(READY FOR PR / ISSUES TO ADDRESS) plus a 2-3 sentence PR summary.

## Blocking
Stale branch, lint/test failures, import-boundary violations, leaked secrets, an invariant
violation, or pending BDD scenarios.
