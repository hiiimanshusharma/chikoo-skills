# Research: chikoo-skills CLI

## Decision 1: Interactive Prompt Engine
- Decision: Use `gum` for arrow-key interactive menus in default interactive mode.
- Rationale: It provides predictable arrow-navigation UX in terminals and supports multi-select patterns required by assistant/integration selection.
- Alternatives considered:
  - Custom Bash key handling via `read -rsn1`: higher complexity, brittle terminal behavior.
  - `fzf`: strong UX but less purpose-built for guided prompt flows.

## Decision 2: Distribution Across Linux, Homebrew, and PowerShell Users
- Decision: Ship a Bash-first CLI entrypoint with installer scripts and packaging metadata for Homebrew; support PowerShell users through a wrapper/launcher that invokes the same core command logic.
- Rationale: Keeps one source of truth for behavior while allowing platform-appropriate installation paths.
- Alternatives considered:
  - Separate Bash and PowerShell implementations: doubles maintenance and risks behavior drift.
  - Pure POSIX-only with no wrappers: weaker user experience and distribution ergonomics.

## Decision 3: Configuration Storage and Schema
- Decision: Store config in repo root as `.chikoo-skills.json`, validated against a versioned schema.
- Rationale: Matches clarified requirement, keeps behavior deterministic per repository, and simplifies sync.
- Alternatives considered:
  - Global config in user home: poor reproducibility across repos/CI.
  - Mixed global + local precedence: added complexity and ambiguity.

## Decision 4: Conflict Handling Model
- Decision: In interactive mode, prompt per conflict with options: merge/overwrite/skip; in non-interactive mode, fail unless explicit conflict policy flag is provided.
- Rationale: Preserves user control while protecting automation safety and deterministic behavior.
- Alternatives considered:
  - Always overwrite: destructive default.
  - Always skip: can leave setup stale silently.

## Decision 5: Integration Authentication Timing
- Decision: Capture GitHub/Jira selection during `init` but defer authentication until integration-specific commands are executed.
- Rationale: Keeps initialization lightweight and avoids unnecessary auth prompts for users who only need local workflow.
- Alternatives considered:
  - Authenticate during `init`: higher initial friction.
  - Never authenticate in CLI: weaker integrated workflow.

## Decision 6: Banner Rendering
- Decision: Render `chiku` banner in magenta when color is supported; fallback to plain-text `chiku` when color is unavailable/disabled.
- Rationale: Preserves branding while maintaining robust terminal compatibility.
- Alternatives considered:
  - Hide banner on no-color terminals: loses identity signal.
  - Fail without color: unacceptable UX.
