---
name: prototype
description: Build a throwaway prototype to settle a design question you can't resolve on paper — a runnable script for logic/state, or UI variants. The decision it surfaces feeds the PRD/ADR.
---

# /prototype

Throwaway code to flesh out a design. NOT production; not committed to the source tree.

## When
A module's contract, a state machine, a schema, or a UI flow is uncertain enough that prose
won't settle it.

## Process
1. Build the smallest runnable thing that answers the question (a script under `.scratch/`, or
   a couple of UI variants).
2. Extract the decision: a state machine, reducer, schema, or type shape.
3. Hand that to `/to-prd` (Implementation Decisions) or `/grill-with-docs` (-> ADR). Discard the prototype.

## Output
The decision (a snippet/diagram), not a demo to maintain.
