# System Invariants

Hard rules. A change that violates one must STOP and flag for human review.
Rules marked (enforced) are mechanically checked by a hook or CI. Each invariant
links to the ADR that justifies it.

## Architectural

1. **Layered import boundaries (enforced — `hooks/import-boundary.sh`).**
   - SPA (Next.js) only calls the Service API over HTTP; it does not import Python
     packages or talk to Postgres / OpenSearch directly.
   - Service API may import domain + data layers; it must NOT import AI-services or
     ingestion internals (call them via their own HTTP / queue interfaces).
   - Domain layer must NOT import data / web / AI layers.
   - AI services may import the LLM gateway and the data layer (read-only paths),
     never the Service API.
   - Only AI services may import `agent_factory_*` packages.
   - E2E tests must NOT import app internals.
   See [docs/adr/0001-monorepo-layered-architecture.md](../../docs/adr/0001-monorepo-layered-architecture.md).

2. **Persistence behind a data-access layer.** All reads/writes go through repository
   objects in the data layer. No raw SQL or ORM sessions scattered through feature code.

3. **Typed boundaries.** Every request/response and cross-layer edge uses typed
   serializable models (Pydantic in Python, Zod-validated TypeScript on the SPA).
   No bare dicts across a boundary.

## Tenancy

4. **Tenant isolation via RLS (enforced — migrations + CI).** Every tenant-scoped table
   has a `tenant_id` column and a Postgres RLS policy
   `tenant_id = current_setting('app.tenant_id')`. The app role sets `app.tenant_id` on
   connection check-out. The OpenSearch vector store uses a separate index per tenant.
   No cross-tenant query path exists. See
   [docs/adr/0004-tenant-isolation-via-rls.md](../../docs/adr/0004-tenant-isolation-via-rls.md).

5. **Tenant configuration in the database, not code (reviewer-enforced).** KPI catalog,
   thresholds, suggested questions, sources, allowed-topics, eyebrow/CTA text, and
   ranking weights live in `tenant_configuration`. Adding a tenant is INSERT-only.
   See [docs/adr/0006-tenant-configuration-in-db.md](../../docs/adr/0006-tenant-configuration-in-db.md).

## Domain

6. **Claim round-trip on rendered numerics (enforced — pipeline write path).** Any
   numeric value rendered to a user in a published insight resolves to a Claim, which
   links back to a mart row by `(source_table, source_row_key)`. The pipeline rejects
   any insight whose narrative contains an un-keyed numeric literal. Seed data is held
   to the same rule: the fixture back-derivation reproduces every UI-visible numeric.
   See [docs/adr/0005-citation-via-claim-placeholders.md](../../docs/adr/0005-citation-via-claim-placeholders.md).

7. **Compliance Gate is mandatory for Customer-type actions.** No Customer-type Action
   reaches status `approved` without two distinct approver identities — one with role
   `brand_approver`, one with `mlr_approver`. Same actor on both stages is a server-side
   rejection. Reject reasons are non-empty and stored. Edits capture field-level diffs.

8. **Source systems are read-only in v1 (enforced — `hooks/import-boundary.sh` + IAM).**
   Source-system adapters (IQVIA, Veeva, iConnect, ATC, Spherix, Brandwatch, Policy
   Reporter, Forecasting platform) live under `services/ingestion/adapters/sources/`
   and expose only read methods. The hook rejects any module under that path that
   exports a name matching `^(post|put|patch|delete|write|create|update)_`. Deployment
   provisions read-only credentials at the vendor / IAM level. See
   [docs/adr/0008-source-systems-read-only.md](../../docs/adr/0008-source-systems-read-only.md).

## AI

9. **All LLM traffic through the LLM gateway.** No feature code imports a model SDK
   (`openai`, `anthropic`, `boto3.bedrock`, etc.). The gateway owns rate limiting per
   tenant, prompt versioning, audit, guardrails, retry, and provider fallback.

10. **LaunchIQ never invents a number or a citation.** A numeric claim in a response
    that does not round-trip to retrieved source data must be dropped before the
    response leaves the gateway.

## Security

11. **No secrets in code, logs, or errors (enforced — `hooks/check-debug.sh` + CI).**
    API keys / tokens / credentials come from AWS Secrets Manager only.

12. **Audit append-only at storage (enforced — migration template + CI).** Application
    roles have INSERT-only on every `audit.*` table. UPDATE / DELETE / TRUNCATE are
    REVOKEd in the migration that creates the table. See
    [docs/adr/0007-audit-append-only-postgres.md](../../docs/adr/0007-audit-append-only-postgres.md).

13. **No patient-level data.** The ingestion validation step rejects any dataset
    claiming patient-level granularity. HCP-level data is treated as commercially
    sensitive but is not PHI.

## Violation response

Stop → flag with the format below → wait for human approval.
```
**ALIGNMENT FLAG**: <what>
- **Invariant at risk**: <which one>
- **The concern**: <why this change might violate it>
- **Relevant ADR**: docs/adr/NNNN-*.md
```
