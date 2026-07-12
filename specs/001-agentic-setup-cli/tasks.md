# Tasks: chikoo-skills CLI

**Input**: Design documents from `/specs/001-agentic-setup-cli/`  
**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Create baseline project layout and toolchain for a Bash CLI package.

- [X] T001 Create CLI project directories and placeholder files in `bin/`, `src/core/`, `src/ui/`, `src/commands/`, `scripts/`, and `tests/`
- [X] T002 Create executable entrypoint wrapper in `bin/chikoo-skills`
- [X] T003 [P] Add shell lint configuration in `.shellcheckrc`
- [X] T004 [P] Add Bats test bootstrap in `tests/test_helper.bash`
- [X] T005 [P] Add dev bootstrap script for local dependencies (`gum`, `jq`, `bats`) in `scripts/dev-setup.sh`

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Implement shared internals required by all user stories.

**⚠️ CRITICAL**: No user story work should start before this phase is done.

- [X] T006 Implement global constants, target enums, and shared helpers in `src/core/constants.sh`
- [X] T007 Implement config schema validation and read/write helpers for `.chikoo-skills.json` in `src/core/config.sh`
- [X] T008 [P] Implement template-to-target mapping engine in `src/core/template_mapper.sh`
- [X] T009 [P] Implement deterministic file operation engine and operation summary struct in `src/core/sync_engine.sh`
- [X] T010 Implement command-line argument parser for shared flags (`--non-interactive`, `--assistants`, `--integrations`, `--conflict-policy`) in `src/core/args.sh`
- [X] T011 [P] Implement interactive arrow-key prompt adapters using `gum` in `src/ui/prompts.sh`
- [X] T012 [P] Implement banner renderer with magenta + plain-text fallback in `src/ui/banner.sh`
- [X] T013 Implement conflict resolver (merge/overwrite/skip + non-interactive fail behavior) in `src/core/conflict_resolver.sh`
- [X] T014 Implement shared command dispatcher and error handling in `src/core/dispatcher.sh`
- [X] T015 Create foundational contract tests for config schema loading and validation in `tests/contract/test_config_schema.bats`

**Checkpoint**: Foundation ready for independent story implementation.

---

## Phase 3: User Story 1 - Initialize Agentic Workspace (Priority: P1) 🎯 MVP

**Goal**: Support `init .` and `init <directory>` setup with deterministic file results.

**Independent Test**: Running `chikoo-skills init .` and `chikoo-skills init demo-dir` creates/updates mapped assets and writes `.chikoo-skills.json`.

- [X] T016 [P] [US1] Add integration tests for `init .` and `init <directory>` in `tests/integration/test_init_paths.bats`
- [X] T017 [P] [US1] Add file outcome summary assertions (created/updated/skipped/failed counters) in `tests/contract/test_operation_summary.bats`
- [X] T018 [US1] Implement init command orchestration in `src/commands/init.sh`
- [X] T019 [US1] Implement target directory create/validate behavior in `src/core/init_target.sh`
- [X] T020 [US1] Wire template copy/apply flow into init command in `src/core/init_apply.sh`
- [X] T021 [US1] Persist initial config for initialized repositories in `.chikoo-skills.json` via `src/core/config.sh`

**Checkpoint**: US1 is functional and testable as MVP.

---

## Phase 4: User Story 2 - Configure Agent and Tool Targets (Priority: P1)

**Goal**: Capture assistant/integration selections interactively (arrow menus) and via non-interactive flags.

**Independent Test**: User can select one or more assistants/integrations with arrow keys, or pass equivalent CLI flags in non-interactive mode.

- [X] T022 [P] [US2] Add integration tests for interactive target selection flows in `tests/integration/test_init_interactive_targets.bats`
- [X] T023 [P] [US2] Add integration tests for non-interactive flags (`--assistants`, `--integrations`) in `tests/integration/test_init_non_interactive_targets.bats`
- [X] T024 [US2] Implement assistant/integration multi-select prompts in `src/ui/prompts.sh`
- [X] T025 [US2] Implement non-interactive flag parsing and validation for target selection in `src/core/args.sh`
- [X] T026 [US2] Persist selected targets and interactive defaults in `.chikoo-skills.json` via `src/core/config.sh`
- [X] T027 [US2] Enforce no letter-based answers for standard choices in `src/ui/prompts.sh`

**Checkpoint**: US2 is independently complete and config-driven.

---

## Phase 5: User Story 3 - Keep Setup in Sync (Priority: P2)

**Goal**: Implement `sync` that re-applies only mapped assets for configured targets and handles conflicts correctly.

**Independent Test**: Running `sync` updates only applicable files; uninitialized repo fails with actionable message; conflicts prompt in interactive mode and fail in non-interactive mode unless policy flag is provided.

- [X] T028 [P] [US3] Add integration tests for `sync` on initialized and uninitialized repositories in `tests/integration/test_sync_basic.bats`
- [X] T029 [P] [US3] Add integration tests for interactive conflict choices (merge/overwrite/skip) in `tests/integration/test_sync_conflicts_interactive.bats`
- [X] T030 [P] [US3] Add integration tests for non-interactive conflict-policy behavior in `tests/integration/test_sync_conflicts_non_interactive.bats`
- [X] T031 [US3] Implement sync command orchestration in `src/commands/sync.sh`
- [X] T032 [US3] Implement config-required precheck and error messaging in `src/core/sync_engine.sh`
- [X] T033 [US3] Implement target-aware selective sync based on template mappings in `src/core/template_mapper.sh` and `src/core/sync_engine.sh`
- [X] T034 [US3] Integrate conflict resolver into sync execution pipeline in `src/core/sync_engine.sh`

**Checkpoint**: US3 is independently deployable and deterministic.

---

## Phase 6: User Story 4 - Check CLI Version (Priority: P3)

**Goal**: Return semantic version output that includes `chikoo-skills`.

**Independent Test**: `chikoo-skills --version` returns one semantic version line with CLI identity and exits successfully.

- [X] T035 [P] [US4] Add contract test for `--version` output format in `tests/contract/test_version_output.bats`
- [X] T036 [US4] Implement version command in `src/commands/version.sh`
- [X] T037 [US4] Wire `--version` routing in `src/core/dispatcher.sh`

**Checkpoint**: US4 works independently.

---

## Phase 7: User Story 5 - Branded CLI Banner (Priority: P3)

**Goal**: Show `chiku` banner in magenta when color is supported, plain-text fallback otherwise.

**Independent Test**: Interactive flows render magenta banner in color terminals and plain-text banner in no-color mode.

- [X] T038 [P] [US5] Add banner rendering tests for color and no-color terminals in `tests/unit/test_banner_render.bats`
- [X] T039 [US5] Implement startup/help banner invocation in `src/core/dispatcher.sh` using `src/ui/banner.sh`
- [X] T040 [US5] Ensure plain-text fallback path for unsupported/disabled color output in `src/ui/banner.sh`

**Checkpoint**: US5 branding behavior is complete and testable.

---

## Phase 8: Polish & Cross-Cutting Concerns

**Purpose**: Finish distribution, documentation, and final quality checks.

- [X] T041 [P] Add Homebrew packaging script and formula generation helper in `scripts/package-homebrew.sh`
- [X] T042 [P] Add PowerShell wrapper launcher documentation and script in `scripts/install.ps1`
- [X] T043 Add Linux/macOS installer script in `scripts/install.sh`
- [X] T044 [P] Add quickstart verification test script in `tests/integration/test_quickstart_flow.bats`
- [X] T045 Update user documentation for init/sync/version/banner/config in `README.md`
- [X] T046 Run lint and test suite wiring in `scripts/ci.sh`

---

## Dependencies & Execution Order

### Phase Dependencies

- Setup (Phase 1): no dependencies.
- Foundational (Phase 2): depends on Setup; blocks all user stories.
- User Story phases (Phases 3-7): depend on Foundational completion.
- Polish (Phase 8): depends on completion of selected user stories.

### User Story Dependencies

- **US1 (P1)**: starts immediately after Foundational.
- **US2 (P1)**: starts after Foundational; can run in parallel with US1.
- **US3 (P2)**: depends on US1 + US2 outputs (`init` and config behavior).
- **US4 (P3)**: depends only on dispatcher foundation; can run parallel with US3.
- **US5 (P3)**: depends on banner and dispatcher foundation; can run parallel with US3/US4.

---

## Parallel Execution Examples

### User Story 1

```bash
Task: "T016 [US1] Add integration tests for init paths in tests/integration/test_init_paths.bats"
Task: "T017 [US1] Add operation summary contract tests in tests/contract/test_operation_summary.bats"
```

### User Story 2

```bash
Task: "T022 [US2] Add interactive target selection tests in tests/integration/test_init_interactive_targets.bats"
Task: "T023 [US2] Add non-interactive target tests in tests/integration/test_init_non_interactive_targets.bats"
```

### User Story 3

```bash
Task: "T029 [US3] Add interactive conflict tests in tests/integration/test_sync_conflicts_interactive.bats"
Task: "T030 [US3] Add non-interactive conflict tests in tests/integration/test_sync_conflicts_non_interactive.bats"
```

---

## Implementation Strategy

### MVP First (User Story 1)

1. Finish Phase 1 and Phase 2.
2. Deliver US1 (Phase 3) and validate independent init behavior.
3. Demo and stabilize before adding broader selection/sync behavior.

### Incremental Delivery

1. Add US2 to complete setup UX and config persistence.
2. Add US3 for operational sync flows.
3. Add US4 and US5 for identity/branding refinements.
4. Finish Phase 8 for packaging and CI hardening.

### Parallel Team Strategy

1. One engineer: core config/sync internals (T007-T014).
2. One engineer: interactive UX and banner flows (T011-T012, T024-T027, T038-T040).
3. One engineer: contract/integration tests and packaging pipeline (T015-T017, T028-T030, T041-T046).
