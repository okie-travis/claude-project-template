# CLAUDE.md — Python project standard

> This is a filled-in variant of the template's generic `CLAUDE.md`,
> opinionated for a standard Python setup. Copy it to `CLAUDE.md` at your
> repo root and adjust anything that doesn't match your actual
> `pyproject.toml` or existing lint config — these are sensible defaults,
> not the only correct way to write Python. If your repo already uses
> Poetry, Black, a `src/` layout that differs from what's below, or
> `requirements.txt` instead of `pyproject.toml`, keep the repo's convention
> and edit this file to match it, rather than the other way around;
> consistency with existing code beats any rule here.

## Project overview

<!-- 2-4 sentences: what this service/app does and who it's for. -->

## Source of truth for specs

@docs/specs/CURRENT.md

## Tech stack

- Python 3.12, type hints throughout
- Dependency management: `uv`, with `pyproject.toml` (PEP 621) as the single
  source of truth — swap this line for Poetry or pip + `requirements.txt` if
  the repo uses one of those, and keep it accurate; a mismatch here means
  Claude runs the wrong install/run commands
- Framework: <fill in — e.g. FastAPI / Django / Flask / none>
- Lint + format: Ruff (`ruff check`, `ruff format`)
- Type checking: mypy
- Test: pytest
- Runtime validation: Pydantic, for anything crossing a trust boundary (API
  bodies, env vars, third-party responses, CLI args)

## Commands

| Task | Command |
| --- | --- |
| Install deps | `uv sync` |
| Add a dependency | `uv add <package>` |
| Run the app | `uv run <entry point>` |
| Run all tests | `uv run pytest` |
| Run one test file | `uv run pytest <path>` |
| Run tests by name | `uv run pytest -k "<expression>"` |
| Lint | `uv run ruff check .` |
| Lint (autofix) | `uv run ruff check --fix .` |
| Format | `uv run ruff format .` |
| Typecheck | `uv run mypy .` |

If these don't match `pyproject.toml`'s actual scripts/entry points, fix this
table first — an agent that can't run your actual commands will guess, and
guessing wastes a turn. `uv run` uses the project's virtual environment
automatically, so there's no separate activate/deactivate step to remember
or forget.

## Code style

- Type hints on every function signature, including return types. Use
  built-in generics (`list[str]`, `dict[str, int]`) rather than `List`/`Dict`
  from `typing` — no need for the `typing` versions on 3.9+.
- Prefer `Protocol` or a narrow parameter type over `Any`. Where a value's
  shape is genuinely unknown until runtime, validate it with Pydantic rather
  than casting or assuming.
- Naming: `snake_case` for functions, variables, and filenames; `PascalCase`
  for classes; `UPPER_SNAKE_CASE` for module-level constants.
- Absolute imports from the package root (`from myapp.models import Foo`)
  over deep relative imports (`from ...models import Foo`).
- `pathlib.Path` over `os.path` for filesystem paths.
- f-strings for interpolation, not `%`-formatting or `.format()`.
- No mutable default arguments (`def f(items=[])`) — use `None` and
  initialize inside the function.
- No bare `except:` — catch specific exceptions, and if you must catch
  broadly, log and re-raise rather than swallowing the error silently.
- `logging` for anything beyond a quick local debug print — don't leave
  `print()` calls in application code.
- Dataclasses or Pydantic models for structured data instead of raw dicts
  passed between functions, once a dict's shape matters in more than one
  place.
- Docstrings (Google style) on public functions and classes — what it does,
  args, returns, raises. Skip them on obvious one-liners.

## Testing

- pytest. New logic needs a test; a bug fix needs a regression test that
  fails before the fix and passes after — write it in that order.
- Use fixtures over manual setup/teardown; use `tmp_path` for filesystem
  tests instead of writing to real paths.
- `pytest.mark.parametrize` for testing the same logic across multiple
  inputs, rather than copy-pasting near-identical test functions.
- Mock at the boundary (network calls, the filesystem, the clock, third-party
  SDKs) — not internal functions. A test that mocks its way past the code
  it's supposed to be testing isn't testing anything.
- Tests live in `tests/`, mirroring the package structure
  (`myapp/models/user.py` → `tests/models/test_user.py`), unless the repo
  already colocates tests differently.

## Workflow rules

- Run `uv run mypy .` and `uv run ruff check .` before treating any task as
  done — don't rely on editor diagnostics alone, since Claude doesn't see
  those.
- Don't silence a type error with `# type: ignore` or widen a type to `Any`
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
  test output, dependency-resolution logs, or file dumps you won't need
  again.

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
