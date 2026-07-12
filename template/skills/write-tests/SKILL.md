---
name: write-tests
description: Write failing tests from a requirement, including pytest-bdd step definitions for referenced BDD scenarios. Invoke per todo, before /implement.
context: fork
agent: tester
---

# /write-tests

Write failing tests that encode the current todo's acceptance criteria.

- If the issue references `.feature` scenarios, bind their **pytest-bdd step definitions** in
  `tests/features/steps/` so those scenarios go pending -> failing. Add unit/integration tests
  for non-behavioural edges.
- Read existing tests for conventions. One behaviour per test. Test through public interfaces.
- Verify tests FAIL before returning (default: `PYTHONPATH=. uv run pytest tests/ -q`).

Next: `/implement`.
