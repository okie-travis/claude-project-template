---
name: release-notes
description: Draft a user-facing release note / changelog entry from recent commits, ready to hand to Cowork or Chat for a stakeholder update.
disable-model-invocation: true
---

## Recent history

<!-- `git describe ... || git log -20` looks like a tag-or-fallback, but it
isn't one: with no tags yet, `$(git describe ...)` just substitutes to an
empty string, making the range `..HEAD` — which git accepts as a valid
(empty-on-the-left) range instead of erroring, so the `||` fallback never
fires and both lines below would silently return nothing on any untagged
repo, which is every fresh project this template targets. Falling back to
the repo's root commit instead of a fixed `HEAD~20` also avoids the same
range erroring outright on any repo with fewer than 20 commits. -->

- Commits since the last tag: !`tag=$(git describe --tags --abbrev=0 2>/dev/null); range="${tag:-$(git rev-list --max-parents=0 HEAD | tail -1)}..HEAD"; git log "$range" --oneline`
- Changed files: !`tag=$(git describe --tags --abbrev=0 2>/dev/null); range="${tag:-$(git rev-list --max-parents=0 HEAD | tail -1)}..HEAD"; git diff "$range" --name-only`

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
