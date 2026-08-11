# Claude project template

Config for running Claude Chat, Claude Cowork, and Claude Code as one
pipeline instead of three disconnected tools. See `EXAMPLE-PLAYBOOK.md`
(shared alongside this template) for the full walkthrough — this README is
just setup.

## What's in here

```
templates/
  generic/CLAUDE.md                # Language-agnostic template — fill in yourself
  typescript/CLAUDE.md             # Pre-filled variant for TypeScript projects
  python/CLAUDE.md                 # Pre-filled variant for Python projects
.mcp.json.example                  # Example MCP server config (GitHub)
.gitignore                         # Excludes .mcp.json — see step 4 below
.github/
  pull_request_template.md         # Summary / Changes / Test plan skeleton for PRs
.claude/
  settings.json                    # Wires up the two hooks below
  hooks/
    protect-files.sh               # Blocks edits to .env, lockfiles, .git/, keys
    format-file.sh                 # Runs a formatter after Claude edits a file
  agents/
    code-reviewer.md               # Reviews diffs before a PR
    debugger.md                    # Root-cause debugging
    test-writer.md                 # Writes tests matching your conventions
    security-reviewer.md           # Read-only security pass on sensitive changes
  skills/
    spec-kickoff/SKILL.md          # Turns a Chat/Cowork spec into a plan + task list
    release-notes/SKILL.md         # Drafts a changelog entry from git history
docs/
  chat-project-instructions.md     # Paste-in text for a Claude Chat project
  cowork-project-setup.md          # Setup guide for a Cowork project
  github-access-setup.md           # Full path to working GitHub access for Claude Code
  commit-and-pr-guidelines.md      # Commit message format (Conventional Commits) and PR conventions
  minimum-requirements.md          # The bare-minimum connectors/plugins actually needed
  workflow-diagram.html            # Visual diagram of the Chat -> Cowork -> Code loop — open in a browser
  knowledge-base/                  # Fill-in-and-upload docs for the Chat project
  specs/                           # Where feature specs (and CURRENT.md) live
```

## Install it in a repo

Pick **one** `CLAUDE.md` — the generic template, or a pre-filled variant if
your stack has one — and copy it in as `CLAUDE.md`. Don't copy both.

```bash
# macOS / Linux — from your repo root. Swap "generic" for "typescript",
# "python", or another variant if one matches your stack.
cp /path/to/template/templates/generic/CLAUDE.md ./CLAUDE.md
cp -r /path/to/template/.claude /path/to/template/.github /path/to/template/.mcp.json.example /path/to/template/.gitignore /path/to/template/docs .
chmod +x .claude/hooks/*.sh
```

```powershell
# Windows (PowerShell) — from your repo root. Swap "generic" for
# "typescript", "python", or another variant if one matches your stack.
Copy-Item C:\path\to\template\templates\generic\CLAUDE.md .\CLAUDE.md
Copy-Item -Recurse C:\path\to\template\.claude .
Copy-Item -Recurse C:\path\to\template\.github .
Copy-Item C:\path\to\template\.mcp.json.example, C:\path\to\template\.gitignore .
Copy-Item -Recurse C:\path\to\template\docs .
```

For GitHub access (renaming `.mcp.json.example`, creating a token, and — if
you're on Windows — a real gotcha with environment variables and app
restarts that's worth reading before you hit it blind), see
**`docs/github-access-setup.md`**. Don't wing this part; every dead end in
that doc is one we actually hit.

The two hook scripts (`protect-files.sh`, `format-file.sh`) are bash scripts.
Claude Code on Windows runs them through Git Bash if it's installed, which is
also one of Claude Code's own prerequisites on Windows — no extra `chmod`
step needed there, since Windows doesn't use the executable bit. If you'd
rather have native PowerShell (`.ps1`) versions of the hooks instead of
relying on Git Bash, ask and I'll write those.

Then:

1. Fill in whatever placeholders remain in `CLAUDE.md` (tech stack, commands,
   code style) — the generic template needs all of them; a pre-filled
   variant like `templates/typescript/CLAUDE.md` or
   `templates/python/CLAUDE.md` needs only the project overview and a
   couple of stack specifics.
2. Delete or adjust anything in `format-file.sh` / `protect-files.sh` that
   doesn't match your stack — these are starting points, not universal
   defaults. `format-file.sh` already handles JS/TS, Python (Ruff, falling
   back to Black), Go, and Rust.
3. Commit `.claude/`, `.github/`, `CLAUDE.md`, and `.gitignore` to version
   control so your team gets the same setup. The `.gitignore` in this
   template already excludes `.mcp.json` — if you're merging into a repo
   that has its own `.gitignore`, confirm `.mcp.json` is in it before your
   first commit, not after.
4. `jq` is recommended for the hook scripts — install it with `brew install
   jq` (macOS), `apt-get install jq` (Debian/Ubuntu), or `winget install
   jqlang.jq` (Windows). Both hooks fall back to a plain-text extraction if
   `jq` isn't found, so they still work without it, but `jq` parses the
   hook's JSON input correctly in edge cases (e.g. a path containing a
   literal quote character) that the fallback doesn't handle.
5. Create `docs/releases/` (empty is fine — `/release-notes` writes into it).
   `docs/specs/` already exists with an example spec — see
   `EXAMPLE-PLAYBOOK.md` for how it's used.
6. Follow `docs/chat-project-instructions.md` to set up the Claude Chat
   project, `docs/cowork-project-setup.md` for the Cowork project, and
   `docs/github-access-setup.md` for Claude Code's GitHub access.
   `docs/minimum-requirements.md` lists exactly what's required vs. optional
   across all three, if you want the short version first.
7. `docs/commit-and-pr-guidelines.md` covers commit message format
   (Conventional Commits — `feat:`, `fix:`, `docs:`, etc.) and PR best
   practices; each `CLAUDE.md` variant already points to it.

## Quick check that it's working

- Open the repo in Claude Code (or VS Code with the Claude Code extension)
  and run `/agents` — you should see the four custom subagents listed.
- Type `/spec-kickoff` — it should prompt for a spec file.
- Edit a `.env` file and ask Claude to add a line to it — it should refuse,
  citing the hook.
- Run `/release-notes` in a repo with a few commits — it should write a draft
  to `docs/releases/`.
- Run `claude mcp list` from the repo directory — a `github` entry should
  show as Connected. If it's missing entirely, you're probably not in the
  repo directory; if it's there but not connected, see
  `docs/github-access-setup.md`.
