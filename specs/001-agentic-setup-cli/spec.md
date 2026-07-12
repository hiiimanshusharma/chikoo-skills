# Feature Specification: chikoo-skills CLI

**Feature Branch**: `001-agentic-setup-cli`  
**Created**: 2026-07-12  
**Status**: Draft  
**Input**: User description: "I want to build CLI in bash which can be downloaded in linux, powershell, homebrew and command line. The Purpose of this cli is setup agentic setup which is stored in template directory in any agentic assistant be it claude code, codex, copilot, cursor and antigravity (one or more). it would have init command for initializing it in codebase '.' for that particular directory and '<directory name>' for creating and set it up in that directory. --version command, sync command also we would have setup a setting or configuration file to store which system it is and what are agentic tools it is being installed for such that syncing and commands executing are correct. also i want my skills and agents to be working with github, jira and locally so it should be a question what users wants during initialization"

## Clarifications

### Session 2026-07-12

- Q: What should happen when `init` or `sync` hits file conflicts with existing project files? → A: Interactive prompt per conflict; fail in non-interactive mode unless policy flag is set.
- Q: Where should project configuration be stored? → A: In repository root as `.chikoo-skills.json`.
- Q: What should initialization mode default be? → A: Interactive by default, with non-interactive flags for all prompts.
- Q: How should banner rendering behave when terminal color is unsupported? → A: Show plain-text `chiku` banner without color.
- Q: When should GitHub/Jira authentication happen? → A: Capture integration selection during `init`; defer authentication until integration commands are first used.
- Q: How should interactive prompt input work for user selections? → A: Use arrow-key driven menus (Codex/Claude Code style), not letter-based free typing for standard choices.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Initialize Agentic Workspace (Priority: P1)

As a developer, I can run a single `init` command in the current repository or against a target directory so the chosen agentic setup files are installed correctly.

**Why this priority**: Initialization is the core value of the CLI; without it, no setup workflow exists.

**Independent Test**: Can be fully tested by running `init .` and `init <directory>` and verifying expected template assets and config are created in the selected directory.

**Acceptance Scenarios**:

1. **Given** a repository directory, **When** the user runs `init .`, **Then** the CLI installs selected setup assets into that same directory.
2. **Given** a parent location and a new target folder name, **When** the user runs `init <directory>`, **Then** the CLI creates the folder (if missing) and installs selected setup assets into it.
3. **Given** an existing initialized directory, **When** the user reruns `init`, **Then** the CLI preserves user-managed files and reports what was skipped or updated.

---

### User Story 2 - Configure Agent and Tool Targets (Priority: P1)

As a developer, I can choose one or more assistant targets (for example Claude Code, Codex, Copilot, Cursor, Antigravity) and integration targets (GitHub, Jira, local) during initialization, so generated assets and later commands match my environment.

**Why this priority**: Correct target selection determines whether the installed setup is usable in real workflows.

**Independent Test**: Can be fully tested by choosing different target combinations and verifying configuration and generated files reflect those selections.

**Acceptance Scenarios**:

1. **Given** initialization is running, **When** the CLI prompts for assistant targets, **Then** the user can select one or more targets.
2. **Given** initialization is running, **When** the CLI prompts for integration targets, **Then** the user can select GitHub, Jira, local, or a valid combination.
3. **Given** user selections are completed, **When** initialization finishes, **Then** a configuration file stores the selected assistants and integrations for future commands.
4. **Given** the CLI is in interactive mode, **When** selection prompts are shown, **Then** users navigate choices using arrow keys and confirm selection without needing letter-coded answers.

---

### User Story 3 - Keep Setup in Sync (Priority: P2)

As a developer, I can run `sync` so my existing project setup is updated according to the stored configuration and selected template content.

**Why this priority**: Sync keeps initialized projects consistent over time and reduces manual drift.

**Independent Test**: Can be tested by modifying template source, running `sync`, and confirming only applicable files for configured targets are updated.

**Acceptance Scenarios**:

1. **Given** a project already initialized with configuration, **When** the user runs `sync`, **Then** the CLI updates only files relevant to configured assistant and integration targets.
2. **Given** a project without initialization config, **When** the user runs `sync`, **Then** the CLI exits with a clear action message to run initialization first.
3. **Given** `sync` or `init` encounters a file conflict in interactive mode, **When** the conflict prompt is shown, **Then** the user can choose merge/overwrite/skip for that conflict.
4. **Given** `sync` or `init` runs in non-interactive mode and a conflict occurs, **When** no explicit conflict policy flag is provided, **Then** the command fails with a clear message.

---

### User Story 4 - Check CLI Version (Priority: P3)

As a developer, I can run `--version` to verify which CLI release is installed.

**Why this priority**: Version visibility supports troubleshooting and supportability but is not core setup functionality.

**Independent Test**: Can be tested independently by running `--version` in any environment and checking that a valid semantic version string is returned.

**Acceptance Scenarios**:

1. **Given** the CLI is installed, **When** the user runs `--version`, **Then** the CLI prints a single version string and exits successfully.

---

### User Story 5 - Branded CLI Banner (Priority: P3)

As a developer, I see a branded `chiku` banner in magenta so the CLI has a recognizable visual identity.

**Why this priority**: Branding improves recognition and user experience but does not block setup workflows.

**Independent Test**: Can be tested by running the CLI help/start flow and verifying a `chiku` banner is present and rendered in magenta.

**Acceptance Scenarios**:

1. **Given** the CLI starts in interactive mode, **When** banner display is enabled, **Then** the CLI shows a `chiku` banner in magenta.
2. **Given** the CLI output is viewed in a terminal with color support, **When** the banner is rendered, **Then** magenta is used consistently for the `chiku` brand element.

### Edge Cases

- What happens when `init <directory>` points to a path that exists but is not writable?
- How does the system handle partial setup when a user cancels after selecting targets but before file installation finishes?
- What happens when configuration references an assistant or integration target that is no longer supported in a newer CLI release?
- How does the system handle rerun conflicts when local files diverged from template-provided defaults?
- What happens when terminal color output is disabled or unsupported while rendering the banner?

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST provide an `init` command that supports initialization in the current directory (`.`) and in a specified target directory.
- **FR-002**: System MUST support selecting one or more assistant targets during initialization from a managed list that includes Claude Code, Codex, Copilot, Cursor, and Antigravity.
- **FR-003**: System MUST support selecting integration targets during initialization, including GitHub, Jira, and local-only workflows, and persist those selections.
- **FR-004**: System MUST persist initialization selections in a project-level configuration file that can be read by subsequent commands.
- **FR-005**: System MUST provide a `sync` command that uses stored configuration to apply only relevant template assets for selected targets.
- **FR-006**: System MUST provide a `--version` command that outputs the installed CLI version.
- **FR-007**: System MUST detect uninitialized projects before sync and return a clear, actionable error message.
- **FR-008**: System MUST report file-level outcomes for initialization and sync operations, including created, updated, skipped, and failed items.
- **FR-009**: System MUST allow re-running initialization to add or remove selected assistant and integration targets without requiring manual config edits.
- **FR-010**: System MUST ensure command behavior remains deterministic for the same configuration and template input.
- **FR-011**: System MUST display a branded `chiku` banner in magenta in CLI startup/help contexts where banner display is enabled and color output is supported.
- **FR-012**: System MUST identify itself as `chikoo-skills` in CLI help/version identity output.
- **FR-013**: System MUST provide interactive per-file conflict handling for `init` and `sync`, including a merge option.
- **FR-014**: System MUST fail in non-interactive mode on file conflicts unless an explicit conflict policy flag is supplied.
- **FR-015**: System MUST store project configuration in the repository root as `.chikoo-skills.json`.
- **FR-016**: System MUST run `init` in interactive mode by default.
- **FR-017**: System MUST provide non-interactive flags covering all initialization prompts so automation can run without prompts.
- **FR-018**: System MUST render the banner as plain-text `chiku` when terminal color output is unavailable or disabled.
- **FR-019**: System MUST defer GitHub/Jira authentication until integration-specific commands are first executed.
- **FR-020**: System MUST provide arrow-key navigable interactive selection menus for standard prompt choices in `init` and other interactive flows.
- **FR-021**: System MUST avoid requiring letter-based or free-text answers for standard interactive choices, except when custom free-form input is explicitly needed.

### Key Entities *(include if feature involves data)*

- **Project Configuration**: Stored at repository root as `.chikoo-skills.json`; contains selected assistant targets, integration targets, initialization metadata, and settings used by sync.
- **Assistant Target**: Represents an assistant environment profile (for example Codex or Cursor) with associated template mapping rules.
- **Integration Target**: Represents external or local workflow targets (GitHub, Jira, local) that influence generated assets and behavior.
- **Template Asset Mapping**: Defines which template files or directories apply for each assistant and integration target combination.
- **Operation Result**: Captures per-file and overall status for init/sync execution outcomes.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: At least 95% of first-time users can complete initialization for a selected directory in under 5 minutes without manual file copying.
- **SC-002**: At least 95% of sync runs on already initialized projects complete without requiring manual configuration edits.
- **SC-003**: For identical inputs and unchanged templates, 100% of repeated sync runs produce identical file outcomes.
- **SC-004**: At least 90% of users can correctly initialize one assistant target and one integration target on their first attempt.
- **SC-005**: 100% of version checks return a valid semantic version format and complete in under 2 seconds.

## Assumptions

- Users run the CLI from an environment where they have directory read/write permissions for the selected target path.
- The template directory remains the source of truth for setup assets and is available at runtime.
- Initialization prompts are allowed in interactive mode, and equivalent non-interactive inputs can be supplied for automation.
- External integrations (GitHub and Jira) are selected during initialization, but account authentication details may be completed separately.
- The first release scope focuses on Linux and PowerShell-compatible environments plus Homebrew-based installation pathways.
