# Code Patterns & Conventions

> Template. The layout below is an example layered structure — adjust to your stack
> and keep it consistent with INVARIANTS.md + `hooks/import-boundary.sh`.

## Example repo layout
```
src/
  api/            # delivery layer (HTTP/CLI/etc.) — thin; no persistence, no business logic
  services/       # use-cases / orchestration
  domain/         # core business logic (no framework, no I/O)
  repositories/   # the ONLY place that touches persistence
  db/             # persistence adapter (imported only by repositories)
  models/         # typed domain + wire models
tests/
  unit/           # pure-logic tests
  integration/    # cross-component tests
  features/       # Gherkin .feature files (pytest-bdd) + steps/
  e2e/            # black-box, public-interface only
docs/adr/         # Architecture Decision Records
```

## Conventions (edit for your stack)
- **Types**: typed models on every boundary; constraints expressed in the model.
- **Errors**: return outcomes across layers; raise only for truly exceptional cases;
  map errors to responses in one place.
- **Tests**: BDD `.feature` files in `tests/features/`, steps in `tests/features/steps/`,
  run via `pytest-bdd`. Scenarios mirror PRD user stories 1:1. Test behaviour through
  public interfaces so tests survive an internal refactor.
