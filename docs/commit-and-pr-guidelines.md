# Commit and pull request conventions

## Commit messages: Conventional Commits

Format the subject line as:

```
<type>(<optional scope>): <concise summary>
```

- Summary in imperative mood ("add", not "added" or "adds"), lowercase after
  the colon, no trailing period, ~50 characters if possible.
- One logical change per commit — don't bundle an unrelated formatting pass
  or dependency bump into a feature commit.

| Type | Use for |
| --- | --- |
| `feat` | A new feature or user-visible capability |
| `fix` | A bug fix |
| `docs` | Documentation only (README, comments, CLAUDE.md, this file) |
| `style` | Formatting, whitespace, semicolons — no logic change |
| `refactor` | Code change that neither fixes a bug nor adds a feature |
| `perf` | A change that improves performance |
| `test` | Adding or correcting tests only |
| `build` | Build system or dependency changes (package manager, bundler) |
| `ci` | CI/CD configuration (GitHub Actions, etc.) |
| `chore` | Everything else that doesn't touch `src` or tests (repo maintenance) |
| `revert` | Reverts a previous commit |

Scope is optional and names the affected area in parentheses —
`fix(auth): handle expired refresh token`. Skip it when the change is
repo-wide or the type alone is clear enough.

If a body is needed, leave a blank line after the subject, then explain
**why**, not what — the diff already shows what changed:

```
fix(csv-export): stop truncating rows over 10k

The streaming writer was flushing on a fixed buffer size instead of
row count, which silently dropped trailing rows on large exports.
```

Breaking changes get a `!` after the type/scope (`feat!:` or
`feat(api)!:`) and/or a `BREAKING CHANGE:` footer describing the impact.
Reference related issues in a footer when applicable: `Refs #123`,
`Closes #123`.

## Pull requests

- **Keep them small and focused.** One concern per PR — a feature, a fix, a
  refactor. Small PRs get reviewed faster and more carefully than large ones.
- **Title mirrors the primary commit**: same `type: summary` shape as above,
  so PR titles and commit history read consistently in the GitHub UI and in
  `/release-notes` output.
- **Description shape** — Summary (why this change exists), Changes (what
  changed, as a short bullet list), Test plan (how it was verified, as a
  checklist). If the repo has a `.github/pull_request_template.md` or
  `.github/PULL_REQUEST_TEMPLATE/`, use that instead — repo convention wins.
- **Link context**: the spec in `docs/specs/` if one exists, or the tracking
  issue. A reviewer shouldn't have to ask "why are we doing this."
- **Self-review the diff before requesting review** — `git diff
  origin/main...HEAD` catches leftover debug code, accidental file
  inclusions, and secrets before a human sees them. This repo's `CLAUDE.md`
  workflow rules already call for the `code-reviewer` subagent (and
  `security-reviewer` for sensitive areas) before opening a PR — treat that
  as part of this step, not a separate one.
- **Draft PRs** for work-in-progress or early feedback; convert to "Ready for
  review" once CI is green and the description is filled in.
- **Rebase on the target branch** before requesting review or merging, and
  resolve conflicts locally rather than in the GitHub web UI — it's easier to
  verify the result still builds and passes tests.
- **CI must be green** before merge. Don't merge with a known-failing or
  skipped check.
- **Never merge your own PR without at least one approving review**, unless
  you're the sole maintainer of the repo — if that's the case, self-merging
  after CI passes is fine.
- **Squash-merge by default** for a clean, linear `main` history where each
  merged PR is one commit with the PR title as the commit subject. Use a
  merge commit instead only if the repo already does, or if preserving
  individual commits in the PR has real value (e.g. a large migration you'll
  want to `git bisect` through later).
- After merge, run `/release-notes` (per this repo's workflow rules) to draft
  the changelog entry.

## Protected branches

Never commit or push directly to `main`, `master`, `dev`, `staging`, or
similarly named release/environment branches — this applies regardless of
which branch happens to be checked out when work starts. All changes go
through a feature branch and a PR.
