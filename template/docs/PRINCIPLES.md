# Design Principles

> Template. Replace the bracketed parts with your project's real choices. Decisions
> are recorded as ADRs in `docs/adr/`; don't contradict an ADR without superseding it.

## Optimize for
- **Boundaries enforced by tooling, not review.** Architectural rules live in
  hooks/CI (see INVARIANTS.md + `hooks/import-boundary.sh`), not in prompts.
- **Behaviour verified against the PRD.** Every user story gets an executable BDD
  scenario (`tests/features/`); the test a human reads is the test CI runs.
- **Type safety across boundaries.** Typed models on every wire / layer edge.
- **[project-specific principle]** — e.g. determinism, latency budget, simplicity.

## Trade off
- **[what you give up]** for **[what you gain]** — e.g. flexibility for one canonical way.
- **[stability vs cutting-edge]**, **[performance vs isolation]**, etc.
