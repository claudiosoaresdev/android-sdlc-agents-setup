---
description: Builds the debug app, installs it on the emulator or device, opens it and shows the screen. Does not change code.
argument-hint: [serial] [--activity=.MainActivity]
---

Request: $ARGUMENTS

Run the Android app for a visual check. This command does not start an SDLC phase and does not edit files.

1. Check the environment: `android info` and `adb devices`. If no device is connected, say so and stop. Suggest `android emulator list` and `android emulator start <avd>`.
2. Build: `.claude/scripts/verify.sh --skip-lint` (it runs the unit tests and `assembleDebug`). If it fails, report the first error and stop; do not fix code here.
3. Run: `.claude/scripts/device-smoke.sh $ARGUMENTS`. It installs the APK, opens the app, and saves `build/smoke/layout.json` and `build/smoke/screen.png`.
4. Read `build/smoke/screen.png` before anything else, then summarize what is on screen and any element that looks wrong.

Report the device serial, the activity opened, the screenshot path, and whether the layout dump succeeded.
