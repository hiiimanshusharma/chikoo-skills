---
name: update-docs
description: After an API change, fix stale references across docs, README, CONTEXT.md, ADRs, and other docstrings. Invoke after /implement when signatures changed.
context: fork
agent: docs-updater
---

# /update-docs

Hand the docs-updater the changed APIs (old -> new). It greps for references outside the changed
files (md + source docstrings), applies minimal edits, skips historical mentions, and verifies
edited files still parse. It does NOT touch tests or the changed files themselves.
