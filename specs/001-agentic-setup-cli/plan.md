# Implementation Plan: chikoo-skills CLI

**Branch**: `001-agentic-setup-cli` | **Date**: 2026-07-12 | **Spec**: [spec.md](./spec.md)
**Input**: Feature specification from `/specs/001-agentic-setup-cli/spec.md`

## Summary

Build a Bash-first CLI named `chikoo-skills` that initializes and syncs agentic template assets for selected assistant targets (Claude Code, Codex, Copilot, Cursor, Antigravity) and integration targets (GitHub, Jira, local). Interactive mode is default and uses arrow-key navigation for standard selections; non-interactive mode is supported through flags. Configuration is project-local in `.chikoo-skills.json`. Conflict handling is interactive (merge/overwrite/skip), with strict failure in non-interactive mode unless conflict-policy flags are provided.

## Technical Context

**Language/Version**: Bash 4.4+ (core CLI), POSIX shell compatibility for install wrappers where feasible  
**Primary Dependencies**: `gum` (arrow-key interactive menus), `jq` (JSON validation/manipulation), standard Unix tools (`cp`, `find`, `diff`, `mktemp`)  
**Storage**: Project-local JSON file (`.chikoo-skills.json`) and copied template files in target repo  
**Testing**: Bats for unit/behavior tests; shellcheck for static checks; golden-file tests for sync/init outcomes  
**Target Platform**: Linux/macOS terminals; PowerShell users supported via installer/wrapper to invoke CLI behavior consistently  
**Project Type**: CLI tool  
**Performance Goals**: `--version` <2s; `init`/`sync` complete <5 min on typical template size; deterministic repeat sync behavior  
**Constraints**: Interactive mode must use arrow-key menus; no letter-coded prompts for standard choices; non-interactive automation parity required  
**Scale/Scope**: Single-repo bootstrap and sync for one target codebase at a time; template fan-out by assistant/integration selection

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

The current constitution file is still a placeholder template and defines no enforceable gates.  
Gate status for this feature:
- Gate 1 (Constitution rules present and actionable): PASS (no mandatory rules defined yet)
- Gate 2 (No unresolved clarifications): PASS (clarification session complete)
- Gate 3 (Spec-to-plan traceability): PASS (requirements mapped in plan/data model/contracts)

Post-design re-check: PASS (no constitution-defined violations introduced).

## Project Structure

### Documentation (this feature)

```text
specs/001-agentic-setup-cli/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/
│   ├── cli-interface.md
│   └── config-schema.json
└── tasks.md
```

### Source Code (repository root)

```text
bin/
└── chikoo-skills

src/
├── core/
│   ├── config.sh
│   ├── template_mapper.sh
│   ├── sync_engine.sh
│   └── conflict_resolver.sh
├── ui/
│   ├── banner.sh
│   └── prompts.sh
└── commands/
    ├── init.sh
    ├── sync.sh
    └── version.sh

scripts/
├── install.sh
└── package-homebrew.sh

tests/
├── unit/
├── integration/
└── contract/
```

**Structure Decision**: Single CLI project structure with clear separation between command handlers, domain/core logic, and terminal UI. This keeps sync logic testable independently from interactive prompt rendering.

## Phase 0: Research Decisions

See [research.md](./research.md). All initial unknowns are resolved:
- Interactive arrow-key UX library
- Cross-platform distribution approach
- Conflict-resolution behavior contract
- Config schema and migration strategy

## Phase 1: Design Outputs

- Data model: [data-model.md](./data-model.md)
- Contracts: [contracts/cli-interface.md](./contracts/cli-interface.md), [contracts/config-schema.json](./contracts/config-schema.json)
- Usage and verification guide: [quickstart.md](./quickstart.md)

## Phase 2 Preview (for `/speckit-tasks`)

1. Scaffold CLI entrypoint and command router.
2. Implement config load/validate/save with schema checks.
3. Implement interactive prompt engine with `gum` and non-interactive flag parsing.
4. Implement template selection/mapping and copy/sync diff logic.
5. Implement conflict resolver with merge/overwrite/skip and non-interactive policies.
6. Implement banner/version identity and no-color fallback.
7. Add tests: contract, integration (init/sync), and deterministic sync golden tests.

## Complexity Tracking

No constitution-level violations requiring exception tracking.
