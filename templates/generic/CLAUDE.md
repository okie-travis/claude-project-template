# CLAUDE.md — generic starting point

> This is the language-agnostic version: fill in every `<fill in>` yourself.
> If your stack already has a filled-in variant in `templates/` (e.g.
> `templates/typescript/CLAUDE.md` or `templates/python/CLAUDE.md`), use
> that one instead and skip this file — the two aren't meant to both go in
> the same repo. Whichever you use, copy it to `CLAUDE.md` at your repo
> root; that's the only filename and location Claude Code actually loads
> automatically.

This file is loaded into every Claude Code session in this repo. Keep it short
and factual — put procedures in `.claude/skills/` instead (see below).

## Project overview

<!-- 2-4 sentences: what this product/service does and who it's for. -->

## Source of truth for specs

The canonical spec, PRD, and architecture decisions live in the **[ProductName] —
Product & Planning** project on Claude Chat, and get exported into `docs/specs/`
in this repo when a feature is ready to build. If `docs/specs/` is stale, ask
before assuming behavior — check with the person or the Chat project first.

@docs/specs/CURRENT.md

## Tech stack

<!-- Languages, frameworks, package manager, infra. Be specific about versions
that matter (e.g. "Node 20", "Postgres 16", "React 19"). -->

## Commands

| Task          | Command             |
| ------------- | -------------------- |
| Install deps  | `<fill in>`          |
| Run dev server| `<fill in>`          |
| Run tests     | `<fill in>`          |
| Run one test  | `<fill in>`          |
| Lint          | `<fill in>`          |
| Typecheck     | `<fill in>`          |
| Build         | `<fill in>`          |

## Code style

<!-- Only things a linter/formatter can't enforce: naming conventions,
folder structure rules, patterns to prefer/avoid, error-handling style. -->

## Workflow rules

- Before implementing a feature that doesn't have a spec in `docs/specs/`, stop
  and ask whether one should be written in Claude Chat first.
- Run `/spec-kickoff docs/specs/<file>.md` at the start of a new feature to turn
  a spec into an implementation plan and task list.
- Use the `code-reviewer` subagent before opening a pull request.
- Use the `test-writer` subagent when adding new logic that isn't covered by
  tests.
- Use the `security-reviewer` subagent for anything touching auth, payments,
  PII, or file/network access from user input.
- Run `/release-notes` after merging a feature to draft the changelog entry
  that Cowork or Chat will turn into a stakeholder update.
- Prefer subagents for anything that would flood this conversation with logs,
  search results, or file dumps you won't need again.

## Testing

<!-- How tests are organized, what "done" looks like, coverage expectations. -->

## Related resources

- `.claude/agents/` — custom subagents (code-reviewer, debugger, test-writer,
  security-reviewer)
- `.claude/skills/` — spec-kickoff, release-notes
- `.claude/settings.json` — hooks (format on save, protect sensitive files)
- `docs/chat-project-instructions.md` — paste-in instructions for the Claude
  Chat project
- `docs/cowork-project-setup.md` — how the Cowork project for this repo is
  configured
