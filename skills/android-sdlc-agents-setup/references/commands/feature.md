---
description: Creates feature/<name> from develop and runs the Android SDLC (phases 2 to 10) with the team — orchestrator, analysts, designers, developers, reviewers, AI engineer, tests and docs — stopping before the merge into develop.
argument-hint: <feature description>
---

Request: $ARGUMENTS

Load the `claudiosoaresdev-android-sdlc-orchestrator` skill and act as the orchestrator it describes. Before starting, tell the user in 1–2 sentences the plan, the branch name and the phases. Before each phase, announce which one starts.

1. **Branch.** Derive a short kebab-case `<name>` from the request. Check the working tree is clean (`git status --short`); if dirty, stop and ask. If `develop` does not exist, stop and offer to create it from `main`. Run `git checkout develop`, `git pull` only if a remote exists (`git remote` not empty), and `git checkout -b feature/<name>`.
2. **Brainstorm.** Load `superpowers:brainstorming` and run its dialogue yourself. In parallel, consult `requirements-analyst`, plus `architect` (technical decision), `ux-ui` mode 1 when there is UI, and `ai-engineer` when the request involves AI. If there is UI, offer the Visual Companion and use the `ux-ui` mockups in it. Save the spec to `docs/specs/<name>.md` with RF-n, CT-n, UX, architecture and, if AI, evaluation criteria. Commit `docs(specs): ...` and **stop until the user approves it**.
3. **Plan.** Delegate to `planner` → `docs/plans/<name>.md`. Check the `CT-n → task` matrix. Commit `docs(plans): ...`.
4. **Implementation.** Load `superpowers:subagent-driven-development`. For each task, **sequentially**: `developer` → `code-reviewer` mode `spec` → `code-reviewer` mode `quality`; loop fixes through `developer` until both pass. Tasks that touch AI also go through `ai-engineer` for prompts and data flow.
5. **Tests.** Delegate to `test-writer` the `CT-n` coverage audit and gaps, including Maestro flows for the critical paths.
6. **UI validation.** If the feature has UI, delegate to `ux-ui` mode 2, which runs `.claude/scripts/device-smoke.sh` and checks the screens against the spec. Otherwise, say "no UI, phase skipped".
7. **Final review.** Load `superpowers:requesting-code-review`. In parallel: `code-reviewer` mode `final`; `security-reviewer` when the diff touches manifest, Intents, permissions, storage, network, auth or payments; `performance-reviewer` when it touches heavy UI, threads, startup or dependencies; `ai-engineer` when it touches AI. Assess findings with `superpowers:receiving-code-review`; critical and important ones go back to `developer`.
8. **Verification.** Load `superpowers:verification-before-completion`. Run `.claude/scripts/verify.sh` in full (tests, lint, build, format check). Build the table `CT-n | teste | status`. Only move on when everything is green.
9. **Documentation.** Delegate to `docs-writer` (README, docs and CHANGELOG on the feature branch).
10. **Merge.** Show the summary and ask whether you may run `git merge --no-ff feature/<name>` into `develop`. Only on an explicit "yes" run `/merge-develop`.

## Final delivery

What was done, changed files, verification result, device screenshots from phase 6, state of the merge into develop and pending items.

## Do not

- Do not use `superpowers:using-git-worktrees`, `superpowers:executing-plans` or `superpowers:finishing-a-development-branch`.
- Do not run implementers in parallel.
- Do not merge into `develop` without confirmation, and do nothing on `main`.
- Do not push, delete the branch, or use `--force`, `reset --hard` or `--no-verify`.
- Do not publish a build; that is `/release`.
- Do not skip the spec approval or the verification.
