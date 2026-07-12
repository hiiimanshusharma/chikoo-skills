# Quickstart: chikoo-skills CLI

## Prerequisites
- Bash 4.4+
- `gum` available in PATH (interactive menus)
- `jq` available in PATH

## 1. Check Version

```bash
chikoo-skills --version
```

Expected: semantic version output including `chikoo-skills`.

## 2. Initialize in Current Repository

```bash
chikoo-skills init .
```

Expected:
- Banner `chiku` in magenta (or plain text fallback in no-color terminals)
- Arrow-key prompts for assistant and integration selection
- `.chikoo-skills.json` created at repo root

## 3. Initialize in a Named Directory

```bash
chikoo-skills init my-target-repo
```

Expected:
- Directory created if missing
- Setup assets copied according to selected targets

## 4. Non-Interactive Initialization (CI-friendly)

```bash
chikoo-skills init . \
  --assistants codex,cursor \
  --integrations github,local \
  --non-interactive \
  --conflict-policy fail
```

Expected:
- No prompts
- Fails if required flags are missing
- Deterministic summary output

## 5. Sync Existing Setup

```bash
chikoo-skills sync .
```

Expected:
- Reads `.chikoo-skills.json`
- Updates only mapped assets for configured targets
- Outputs file-level result summary

## 6. Conflict Handling Verification

Interactive mode:
- Trigger a file conflict and confirm prompt offers `merge`, `overwrite`, `skip`.

Non-interactive mode:
- Trigger a file conflict without `--conflict-policy`; command must fail with actionable message.
