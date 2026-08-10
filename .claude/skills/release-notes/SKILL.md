---
name: release-notes
description: Draft a user-facing release note / changelog entry from recent commits, ready to hand to Cowork or Chat for a stakeholder update.
disable-model-invocation: true
---

## Recent history

- Commits since the last tag: !`git log $(git describe --tags --abbrev=0 2>/dev/null)..HEAD --oneline 2>/dev/null || git log -20 --oneline`
- Changed files: !`git diff $(git describe --tags --abbrev=0 2>/dev/null)..HEAD --name-only 2>/dev/null || git diff HEAD~20..HEAD --name-only`

## Instructions

Using the commit history and changed files above:

1. Group changes into **New**, **Improved**, and **Fixed**.
2. Write each entry from the user's perspective (what changed for them), not
   the implementation detail — e.g. "Exports now include custom fields," not
   "Added `custom_fields` param to `ExportService.run`."
3. Skip purely internal changes (refactors, CI, dependency bumps) unless they
   fix a user-visible bug.
4. Save the result to `docs/releases/<date>-draft.md`.
5. End with a short note suggesting this file be pasted into the Cowork or
   Chat project for that product so it can be turned into a stakeholder email,
   Slack post, or changelog page in the house style.

Keep the tone plain and specific. No marketing language, no exclamation
points, no claiming something is "blazing fast" unless you measured it.
