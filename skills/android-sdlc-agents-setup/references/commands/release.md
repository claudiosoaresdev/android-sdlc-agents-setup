---
description: Prepares an Android release (signed AAB, verification, policy checks, changelog, pipeline or fastlane staging) and publishes only after the user confirms. Uses the release-engineer agent.
argument-hint: <track: internal|alpha|beta|production> [version note]
---

Request: $ARGUMENTS

Load the `claudiosoaresdev-android-sdlc-orchestrator` skill and act as the orchestrator for a release. Phase 9 of the SDLC, outside the feature flow.

1. **Preflight.** `git status --short` must be empty and the current branch must be `develop` or `main` (ask which one if unclear). Read the target track from the request; if missing, ask.
2. **Prepare.** Delegate to `release-engineer`: preflight, `.claude/scripts/verify.sh --variant=release`, `play-policy-insights` checks, `r8-analyzer` if build rules changed, `./gradlew bundleRelease`, and the staged command or pipeline trigger. It does not publish.
3. **Changelog.** Delegate to `docs-writer` for the release entry in `CHANGELOG.md` if it is missing. Commit `docs(changelog): ...` only after the user says yes.
4. **Summary.** Show the user: version and `versionCode`, track, changelog entry, verification table, AAB path and size, and the exact command or pipeline trigger that would publish.
5. **Confirm.** Ask: "Posso publicar agora?" Wait for an explicit yes in this conversation. Do nothing on a maybe.
6. **Publish.** Only on yes: run the staged command, or trigger the Bitrise workflow through its MCP, and report the output in full. Upload to production is never the default; if the track is `production`, ask a second time.

Never push, tag or merge without the user's yes. If anything fails, stop and report it.
