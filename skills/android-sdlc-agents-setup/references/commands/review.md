---
description: Final review of the current branch's changes against develop, with code-reviewer (mode final) and the conditional security, performance and AI reviewers in parallel.
---

1. Load the `claudiosoaresdev-android-sdlc-orchestrator` skill. Check the current branch (`git branch --show-current`). If it is `develop` or `main`, stop and say so.
2. Collect `git log develop..HEAD --oneline`, `git diff develop...HEAD --stat`, `BASE_SHA` (`git merge-base develop HEAD`) and `HEAD_SHA`. If there is no diff, say so and stop.
3. Find the matching spec in `docs/specs/` and plan in `docs/plans/` (by branch name), if any.
4. Load `superpowers:requesting-code-review` and dispatch **in parallel** our `code-reviewer` (mode `final`), plus `security-reviewer` when the diff touches manifest, Intents, permissions, storage, network, auth or payments, `performance-reviewer` when it touches heavy UI, threads, startup or dependencies, and `ai-engineer` when it touches AI. Each gets: branch, SHAs, commit list, changed files, spec/plan paths and `CT-n`.
5. Consolidate the findings by severity, without duplicates, with `file:line`.
6. Give the combined verdict to the user and ask whether `developer` should fix the findings (assess them with `superpowers:receiving-code-review` first).

## Do not

- Do not change files or fix findings unless the user asks.
- Do not commit, push or merge.
