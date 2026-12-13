---
description: SDLC phases 2 and 3 — brainstorm to an approved spec, then a plan at docs/plans/<name>.md, without implementing.
argument-hint: <request description>
---

Request: $ARGUMENTS

1. Load the `claudiosoaresdev-android-sdlc-orchestrator` skill. Run phase 2 as in `/brainstorm` and stop until the user approves the spec.
2. If on a `feature/*` branch, save the spec to `docs/specs/<name>.md`. Otherwise ask whether to create `feature/<name>` from `develop` first; without a branch, keep spec and plan uncommitted and say so.
3. Delegate to `planner` the plan at `docs/plans/<name>.md`, passing the spec path.
4. Verify the plan: every `CT-n` mapped, tasks with real files and commands, clear dependency order.
5. Show the user the path, the task list and the `CT-n → task` matrix.
6. On a `feature/*` branch, ask whether spec and plan may be committed (`docs(specs): ...`, `docs(plans): ...`).

## Do not

- Do not implement any task or delegate to `developer`.
- Do not push or merge.
