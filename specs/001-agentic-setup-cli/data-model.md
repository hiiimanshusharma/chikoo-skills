# Data Model: chikoo-skills CLI

## Entity: ProjectConfig
- Description: Repository-local persisted configuration stored in `.chikoo-skills.json`.
- Fields:
  - `schema_version` (string, required): Config schema version identifier.
  - `cli_name` (string, required): Must be `chikoo-skills`.
  - `initialized_at` (string, required): ISO-8601 timestamp for first initialization.
  - `updated_at` (string, required): ISO-8601 timestamp for latest update/sync.
  - `target_path` (string, required): Absolute or repo-relative target directory used for setup.
  - `assistant_targets` (array<string>, required): One or more of `claude-code`, `codex`, `copilot`, `cursor`, `antigravity`.
  - `integration_targets` (array<string>, required): One or more of `github`, `jira`, `local`.
  - `interactive_default` (boolean, required): Defaults true.
  - `conflict_policy_non_interactive` (string, optional): Allowed values `fail`, `overwrite`, `skip`, `merge`.
  - `banner` (object, required):
    - `text` (string): `chiku`
    - `color` (string): `magenta`
    - `fallback_plain` (boolean): true

## Entity: TemplateMapping
- Description: In-memory mapping of templates to target selections used by `init`/`sync`.
- Fields:
  - `source_path` (string, required)
  - `destination_path` (string, required)
  - `applies_to_assistants` (array<string>, required)
  - `applies_to_integrations` (array<string>, required)
  - `merge_strategy` (string, required): `replace`, `merge`, or `skip`

## Entity: SyncOperation
- Description: Aggregate result for a single `init` or `sync` run.
- Fields:
  - `operation_id` (string, required)
  - `command` (string, required): `init` or `sync`
  - `started_at` (string, required)
  - `finished_at` (string, required)
  - `status` (string, required): `success`, `partial`, or `failed`
  - `summary` (object, required):
    - `created` (integer)
    - `updated` (integer)
    - `merged` (integer)
    - `skipped` (integer)
    - `failed` (integer)
  - `file_results` (array<FileResult>, required)

## Entity: FileResult
- Description: Per-file outcome for init/sync.
- Fields:
  - `path` (string, required)
  - `action` (string, required): `create`, `update`, `merge`, `skip`, `error`
  - `reason` (string, optional)
  - `conflict` (boolean, required)

## Validation Rules
- `assistant_targets` must contain at least one supported value.
- `integration_targets` must contain at least one supported value.
- Unsupported targets must fail validation with actionable output.
- Config file must be present for `sync`; absence is a hard error.
- In non-interactive mode, conflict without explicit policy is a hard error.

## State Transitions
- NotInitialized -> Initialized (`init`)
- Initialized -> Synced (`sync` with full success)
- Initialized -> PartialSync (`sync` with skips/merge conflicts resolved partially)
- Any -> Failed (`init`/`sync` validation or file operation failure)
