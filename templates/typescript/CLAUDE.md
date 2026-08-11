# CLAUDE.md — TypeScript project standard

> This is a filled-in variant of the template's generic `CLAUDE.md`, opinionated
> for a standard TypeScript setup. Copy it to `CLAUDE.md` at your repo root
> and adjust anything that doesn't match your actual `package.json` scripts
> or existing lint config — these are sensible defaults, not the only
> correct way to write TypeScript. If your repo already has different
> conventions (e.g. default exports, camelCase filenames), keep the repo's
> convention and edit this file to match it, rather than the other way
> around; consistency with existing code beats any style rule below.

## Project overview

<!-- 2-4 sentences: what this service/app does and who it's for. -->

## Source of truth for specs

@docs/specs/CURRENT.md

## Tech stack

- TypeScript, strict mode, target ES2022
- Node.js 20 LTS
- Package manager: pnpm — swap this line for `npm` or `yarn` if the repo
  uses a different one, and keep it accurate; a mismatch here means Claude
  runs the wrong install/run commands
- Framework: <fill in — e.g. Next.js / Express / Fastify / NestJS / none>
- Build: <fill in — e.g. tsc / esbuild / Vite / tsup>
- Lint: ESLint + `typescript-eslint`
- Format: Prettier
- Test: Vitest
- Runtime validation: Zod, for anything crossing a trust boundary (API
  bodies, env vars, third-party responses)

## Commands

| Task | Command |
| --- | --- |
| Install deps | `pnpm install` |
| Dev server | `pnpm dev` |
| Run all tests | `pnpm test` |
| Run one test file | `pnpm test <path>` |
| Run tests by name | `pnpm test -t "<name>"` |
| Lint | `pnpm lint` |
| Lint (autofix) | `pnpm lint --fix` |
| Typecheck | `pnpm typecheck` (`tsc --noEmit`) |
| Format | `pnpm format` |
| Build | `pnpm build` |

If these don't match `package.json`'s `scripts` block, fix this table first
— an agent that can't run your actual commands will guess, and guessing
wastes a turn.

## Code style

- Strict TypeScript: no implicit `any`. Prefer `unknown` for values of
  uncertain shape and narrow before use, rather than casting with `as`.
- `interface` for object shapes that might be extended or implemented;
  `type` for unions, intersections, and mapped/utility types.
- Named exports by default; avoid `export default` — it makes renames and
  auto-imports less reliable across a codebase.
- ES modules only (`import`/`export`). No `require` in application code.
- `async`/`await` over raw `.then()` chains.
- No non-null assertions (`!`). Handle the `null`/`undefined` case
  explicitly, or narrow with a type guard.
- Validate external input at the boundary (API request bodies, env vars,
  responses from third-party APIs) with Zod or equivalent. Don't trust
  `as SomeType` on data you didn't create.
- Naming: kebab-case filenames (`user-profile.ts`), PascalCase for
  classes/types/interfaces/components, camelCase for variables/functions,
  `SCREAMING_SNAKE_CASE` for true module-level constants.
- Colocate tests with source: `foo.ts` → `foo.test.ts` in the same
  directory, not a parallel `__tests__/` tree, unless the repo already uses
  one.
- Prefer configured path aliases (`@/lib/thing`) over long relative imports
  (`../../../lib/thing`) if `tsconfig.json` defines them.

## Testing

- Vitest. New logic needs a test. A bug fix needs a regression test that
  fails before the fix and passes after — write it in that order.
- Mock at the boundary (network calls, the filesystem, the clock), not
  internal functions. A test that mocks its way past the code it's supposed
  to be testing isn't testing anything.
- Prefer a real (in-memory or local) dependency over a mock when one is
  cheap to run — an in-memory Postgres or SQLite instance beats a hand-rolled
  DB mock for most cases.

## Workflow rules

- Run `pnpm typecheck` and `pnpm lint` before treating any task as done —
  don't rely on editor diagnostics alone, since Claude doesn't see those.
- Don't silence a type error with `@ts-ignore`, `@ts-expect-error`, or `any`
  without a comment explaining why a real fix isn't possible right now.
- Before adding a new dependency, check it's actively maintained and
  reasonably sized — prefer the standard library or an existing dependency
  for small utilities.
- Before implementing a feature that doesn't have a spec in `docs/specs/`,
  stop and ask whether one should be written first.
- Run `/spec-kickoff docs/specs/<file>.md` at the start of a new feature.
- Use the `code-reviewer` subagent before opening a pull request, the
  `test-writer` subagent for new logic that isn't covered by tests, and the
  `security-reviewer` subagent for anything touching auth, payments, PII, or
  parsing of user-supplied input.
- Run `/release-notes` after merging a feature.
- Prefer subagents for anything that would flood this conversation with
  build logs, test output, or file dumps you won't need again.

## Commit & PR conventions

- Commit subjects follow Conventional Commits: `<type>: <summary>`,
  imperative mood, no trailing period — `feat:`, `fix:`, `docs:`,
  `refactor:`, `test:`, `chore:`, `build:`, `ci:`, `perf:`, `revert:`. One
  logical change per commit.
- PRs stay small and focused, use a Summary / Changes / Test plan
  description, and pass CI before requesting review.
- Full conventions (scopes, breaking-change footers, PR description shape,
  merge strategy) are in `docs/commit-and-pr-guidelines.md`.

## Related resources

- `.claude/agents/` — code-reviewer, debugger, test-writer, security-reviewer
- `.claude/skills/` — spec-kickoff, release-notes
- `.claude/settings.json` — hooks (format on save, protect sensitive files)
- `docs/knowledge-base/` — product one-pager, style guide, architecture
  overview (uploaded to the Chat project, kept here as the source copy)
- `docs/chat-project-instructions.md`, `docs/cowork-project-setup.md`
- `docs/github-access-setup.md` — how Claude Code's GitHub access is set up
- `docs/commit-and-pr-guidelines.md` — commit message format and PR conventions
- `docs/minimum-requirements.md` — bare-minimum connectors/plugins actually needed
- `docs/workflow-diagram.html` — visual diagram of the Chat → Cowork → Code loop
