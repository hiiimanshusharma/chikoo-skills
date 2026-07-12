# CLI Interface Contract: chikoo-skills

## Command Surface

## `chikoo-skills init [TARGET]`
- Purpose: Initialize agentic setup into current directory (`.`) or specified target directory.
- Interactive behavior:
  - Default mode is interactive.
  - Standard selections (assistant/integration/conflict actions) must use arrow-key navigable menus.
- Non-interactive behavior:
  - Enabled using flags for all required prompts.
  - Must fail when required prompt values are missing.

### Required selection domains
- Assistant targets: `claude-code`, `codex`, `copilot`, `cursor`, `antigravity`
- Integration targets: `github`, `jira`, `local`

### Conflict options (interactive)
- `merge`
- `overwrite`
- `skip`

### Conflict policy (non-interactive)
- Allowed flag values: `fail` (default), `merge`, `overwrite`, `skip`

## `chikoo-skills sync [TARGET]`
- Purpose: Re-apply/update setup from template according to `.chikoo-skills.json`.
- Preconditions:
  - `.chikoo-skills.json` exists in target repository root.
- Output:
  - Deterministic file-level outcome summary.

## `chikoo-skills --version`
- Purpose: Print CLI semantic version and exit 0.
- Identity:
  - Output must include `chikoo-skills`.

## Shared Output Contract
- Every mutating command (`init`, `sync`) must output a result summary with:
  - created count
  - updated count
  - merged count
  - skipped count
  - failed count

## Banner Contract
- Display banner text `chiku`:
  - Magenta when color is supported.
  - Plain text when color is unsupported/disabled.
