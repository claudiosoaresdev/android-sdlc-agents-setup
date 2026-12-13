---
description: Verifies scenarios, tests and build of the current feature and, with explicit confirmation, does the local --no-ff merge into develop.
---

1. Load the `claudiosoaresdev-android-sdlc-orchestrator` skill. The current branch must be `feature/*`. If not, stop.
2. `git status --short` must be empty. If not, stop and show it.
3. Run and show the result of the project's full verification (tests, types, lint, format check, build — whichever exist).
4. Open the spec at `docs/specs/<name>.md` and the plan at `docs/plans/<name>.md`, load `superpowers:verification-before-completion` and build the table `CT-n | test | status`. All must be met.
5. Check that `CHANGELOG.md` has an entry for the feature under `[Unreleased]`.
6. If any item fails, stop and list what is missing.
7. If everything is ok, show the summary (`git log develop..HEAD --oneline`) and ask whether you may merge `feature/<name>` into `develop` with `--no-ff`.
8. Only on an explicit "yes":

```bash
git checkout develop
git merge --no-ff feature/<name>
```

9. Run the build (if the project has one) again on `develop` and report the merge hash.

## Do not

- Do not delete the feature branch, push, or touch `main`.
- On conflict, do not resolve it yourself: run `git merge --abort`, go back to the feature and show the conflicting files.
