---
description: Runs the project's tests — unit tests, instrumented tests when a device is up, and Maestro end-to-end flows. Reports results; fixes nothing.
argument-hint: [unit|device|e2e|all] [flow-file]
---

Request: $ARGUMENTS

Run the tests. Default scope is `all`. This command does not edit code.

1. **Unit**: `./gradlew testDebugUnitTest --console=plain`. Report the failing test names and the first assertion message for each.
2. **Device**: only if `adb devices` shows a device. `./gradlew connectedDebugAndroidTest --console=plain`. If no device is up, report it as skipped.
3. **E2E**: find the Maestro flows under `maestro/` or `.maestro/`. Run `maestro test <file>` for each one, or for the file given in the request. If the `maestro` MCP is connected, you may use it to inspect the screen when a flow fails.
4. Summarize as a table: `suite | total | passed | failed | skipped`, then the failures with file and line.

If a test fails, do not change production code. Report the failure and suggest `/feature` or `developer` for the fix, through the orchestrator.
