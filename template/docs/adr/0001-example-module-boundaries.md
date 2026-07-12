# ADR-0001: Layered module import boundaries  (EXAMPLE — edit or replace)

- **Status**: Accepted
- **Date**: YYYY-MM-DD

## Context
We want to prevent classes of bugs structurally (e.g. the web layer reaching into the DB
and causing N+1s or leaked sessions) rather than catching them in review.

## Decision
Forbid these import edges (mirror them in `hooks/import-boundary.sh`):
- web/api layer  ->  persistence layer        : forbidden (use a repository/service)
- core/domain    ->  web layer                : forbidden
- e2e tests      ->  app internals            : forbidden (public interface only)

## Alternatives considered
- **Convention + code review** — drifts; the whole point is to not rely on memory.

## Consequences
A little ceremony (a repository layer) for durable architectural safety.

## Enforcement
`hooks/import-boundary.sh`, run in `/pre-submit-pr` and CI. A violating edge fails the check
and links back to this ADR.
