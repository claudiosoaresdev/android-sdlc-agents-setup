---
description: SDLC phase 2 only — runs the brainstorming dialogue and produces the spec (requirements, CT-n, UX, architecture) for a request, without creating a branch.
argument-hint: <request description>
---

Request: $ARGUMENTS

1. Load the `claudiosoaresdev-android-sdlc-orchestrator` skill, then `superpowers:brainstorming`, and run the dialogue yourself in the user's language.
2. In parallel, consult `requirements-analyst`, plus `architect` (technical decision) and `ux-ui` mode 1 (UI) when relevant. Use their drafts and open questions to drive the dialogue.
3. If there is UI, offer the Visual Companion and show the `ux-ui` mockups in it.
4. Present the spec: summary, alternatives and recommendation, `RF-n`/`RNF-n`, acceptance criteria, `CT-n`, UX, architecture, assumptions.
5. Iterate until the user approves or stops.

## Do not

- Do not create a branch, save or commit the spec, or invoke `superpowers:writing-plans` (the skill's terminal step is replaced by `/plan` or `/feature`).
- `architect` and `ux-ui` must not save files: show their content and say it will be saved once a branch exists.
