---
name: spec-kickoff
description: Turn a written spec (from Claude Chat or Cowork) into an implementation plan and task list for this codebase.
argument-hint: [path-to-spec.md]
disable-model-invocation: true
---

Read the spec at $ARGUMENTS (or, if no path is given, ask which file in
`docs/specs/` to use). Then:

1. **Confirm understanding.** Summarize the spec's goal, scope, and explicit
   non-goals in 3-5 bullets. Flag anything ambiguous or missing before
   planning — don't guess at requirements.
2. **Survey the codebase.** Use the Explore agent to find the files, modules,
   and patterns this feature will touch or need to follow.
3. **Write an implementation plan** covering:
   - Data model / schema changes, if any
   - New or changed modules, in the order they should be built
   - Edge cases and error states called out in the spec
   - Test plan (what needs coverage, following this project's test
     conventions)
   - Anything the spec doesn't cover that needs a decision before starting
4. **Break the plan into a task list** using TodoWrite, ordered so each task
   is independently verifiable.
5. If a `gh` CLI is configured and the person confirms they want it, offer to
   open a tracking issue with the plan — don't do this without asking.

Do not start implementing yet. Present the plan and task list first so the
person can adjust scope before code gets written.
