# Example playbook: running Claude Chat + Cowork + Code together

A practical setup for using all three surfaces on the same product, so work
produced in one is usable context in the next instead of three separate
conversations you re-explain each time.

## The mental model

```
  IDEATE & SPEC          COORDINATE & PRODUCE        BUILD & VERIFY
  ────────────────       ──────────────────────      ───────────────
   Claude Chat      →         Claude Cowork      →     Claude Code
  (Project + KB)          (local files, research,     (repo, subagents,
                            docs, spreadsheets,         hooks, skills)
                            scheduled tasks)
       ▲                                                     │
       └────────────────── REPORT & SHIP ───────────────────┘
              (release notes → stakeholder update)
```

A more detailed, visual version of this same loop — the file handoffs drawn
explicitly, plus what's optional versus the default path — is in
`docs/workflow-diagram.html`. Open it directly in a browser (it's a
self-contained file, no server needed).

Each surface is good at a different kind of work, and they don't share memory
with each other automatically — you have to deliberately hand context across.
The three handoffs are:

1. **Chat → Cowork/Code**: a finished spec, saved as a file.
2. **Cowork → Code**: research, tickets, or design decisions the codebase
   needs to reflect.
3. **Code → Chat/Cowork**: what actually shipped, so it can be communicated.

This project template builds the plumbing for all three handoffs.
Everything below assumes you've installed it — see `README.md` if not.

---

## Why each tool, and when

| Surface | Runs where | Best for | Not for |
|---|---|---|---|
| **Claude Chat** | claude.ai / app, in a Project | Ideation, requirements, PRDs, architecture decisions, anything that benefits from a standing knowledge base and no file access | Editing real files, running code |
| **Claude Cowork** | Claude Desktop (macOS/Windows) for Cowork *projects*; general Cowork sessions may also follow you to web/mobile, same agentic engine as Claude Code, no terminal | Multi-step work on real local files that isn't code: research docs, spreadsheets, slide decks, reorganizing `docs/`, scheduled recurring reports | Writing or editing application code |
| **Claude Code** | Terminal, VS Code extension, Desktop | The actual implementation: reading/writing code, running tests, git, subagents, hooks, MCP-backed tools | Long-form writing, non-code deliverables (it *can*, but Cowork is built for this and won't burn your coding context) |

This is a real distinction, not a licensing one: Cowork can technically touch
files and Chat can't touch anything, but Cowork's system prompt tells it to
hand off code work, and your Code project's `CLAUDE.md` should do the reverse
— stay focused on the codebase and treat specs as input, not something it
writes from scratch.

---

## One-time setup

Do these three, once, in this order:

1. **Claude Chat** — set up the planning project. Full steps, custom
   instructions, and available plugins: `docs/chat-project-instructions.md`.
2. **Claude Cowork** — set up the execution project, linked to the Chat
   project. Full steps, custom instructions, and available plugins:
   `docs/cowork-project-setup.md`.
3. **Claude Code** — install the template in your repo. Full steps: `README.md`.

If you use VS Code: install the Claude Code extension, open the repo, and it
reads the same `.claude/` directory as the CLI — subagents, skills, and hooks
all just work. The extension adds a prompt box in the sidebar and a "Switch to
terminal mode" option if you want the full CLI experience; both read the same
project configuration.

---

## The day-to-day loop

### Step 1 — Spec it in Chat

Open the "[Product] — Product & Planning" project. Describe the feature,
push back on scope with Claude until the spec is tight, and ask it to write
the final version to a spec (Problem / Goals / Non-goals / User stories /
Requirements / Open questions).

Save that spec as `docs/specs/<feature-name>.md` in the repo. If you don't
want to leave Chat to do this, tell Cowork to do it in step 2 instead — paste
the spec text and ask Cowork to save it to that path.

### Step 2 — Kick it off in Cowork (optional but useful)

If the feature needs research, a tracking sheet, or design assets before
anyone writes code, do that in Cowork now, in the same project you set up
above. Examples:

- "Research how [competitors] solve this, summarize as a page in
  `docs/specs/<feature-name>-research.md`."
- "Build a spreadsheet tracking the sub-tasks in this spec with owner and
  target date columns."

Skip this step for small features — go straight to Code.

### Step 3 — Build it in Claude Code

```
claude
> /spec-kickoff docs/specs/<feature-name>.md
```

This runs the `spec-kickoff` skill from the project template: Claude reads the
spec, surveys the codebase with the Explore subagent, and proposes an
implementation plan and task list *before* writing any code. Review the plan,
adjust scope if needed, then let it proceed.

While it builds:

- **`code-reviewer`** subagent reviews the diff before you open a PR — ask
  for it explicitly, or rely on its "use proactively" description to kick in
  automatically after a chunk of changes.
- **`test-writer`** subagent writes tests matching your existing conventions
  for anything new.
- **`security-reviewer`** subagent runs read-only checks on anything touching
  auth, payments, or user input — invoke it explicitly before merging those
  changes.
- **`debugger`** subagent takes over when something breaks, so the noisy
  trial-and-error stays out of your main conversation.
- The **`protect-files`** hook stops Claude from touching `.env`, lockfiles,
  `.git/`, or key files, regardless of how the request is phrased.
- The **`format-file`** hook runs your formatter after every edit, so style
  nits never reach review.

For anything spanning multiple independent parts (e.g. "update the API,
the client, and the docs"), ask Claude to use subagents in parallel rather
than doing it serially in the main conversation — this keeps each piece's
exploration noise out of your context window. For genuinely large,
long-running, or multi-day efforts, look at **agent teams** (`/docs/en/agent-teams`)
or **worktrees** (`/docs/en/worktrees`) so parallel work doesn't collide on
the same files.

### Step 4 — Ship and report back

```
> /release-notes
```

This drafts a plain-language changelog entry in `docs/releases/` from your
git history. Paste that into the Chat or Cowork project — either ask Chat to
turn it into a stakeholder update in the product's voice, or hand it to
Cowork's `product-management:stakeholder-update` skill to produce an
exec-brief, engineering-detail, and customer-facing version in one pass.

That closes the loop: the thing that shipped gets communicated in the same
place the spec started.

---

## Cross-cutting things worth knowing

**Skills don't automatically travel between surfaces.** A skill in
`.claude/skills/` is visible to Claude Code (and to Claude Code cloud
sessions, if committed to the repo) but *not* to Cowork or claude.ai chat —
those load whatever's enabled under **Customize** on your claude.ai account,
synced at session start. If you want the same skill available everywhere,
keep its frontmatter to the fields the open **Agent Skills** standard
supports (`name`, `description`, `license`, `compatibility`, `metadata`,
`allowed-tools`) and upload it in Customize as well as committing it to the
repo. Claude Code-only features — dynamic `` !`command` `` injection,
`context: fork`, hooks in a skill's frontmatter — silently don't apply once a
skill is uploaded that way.

**Memory works differently everywhere.** Claude Chat has account-level memory
(off by default in some settings) plus each Project's own knowledge base.
Cowork projects have their own memory, scoped to that project — what one
Cowork project learns doesn't leak into another. Claude Code has no
cross-session "memory" of its own beyond `CLAUDE.md`, auto memory (if
enabled), and whatever you give a subagent via its `memory` field. None of
these read each other. The spec file in `docs/specs/` is the one thing all
three can actually see, which is why it's the backbone of this setup.

**There's no live channel between surfaces — everything is files on disk.**
"Handoff" in this doc is shorthand, not a real connection: a spec gets
*saved as a file*, and a human (or an explicit prompt) tells the next
surface to go read it. Claude Code does have a real feature for one session
to message another directly (`SendMessage`/`ListAgents`, `/list-agents`) —
but that's Code-to-Code only, between two running Claude Code sessions, and
isn't something Chat or Cowork can use to reach into a Claude Code session.
If something seems like it should "just sync" between surfaces and doesn't,
this is almost always why.

**MCP connectors are configured separately for each surface**, and
availability isn't guaranteed to match across them: `.mcp.json` for Code,
Customize → Connectors for Chat/Cowork. Don't assume a connector that works
in one is available in another — some accounts have no GitHub connector at
all in Customize, and plugin-bundled connectors in particular may not be
listed anywhere you can authorize them. See `docs/github-access-setup.md`
for the full path that actually works for Code, including which paths to
skip.

**Before committing `.mcp.json` (or any MCP config with credentials),
confirm it's in `.gitignore`.** This template's `.gitignore` already covers
it, but if you're merging into an existing repo with its own `.gitignore`,
check it explicitly — a config file with no guardrail against a future
hardcoded token is a risk worth closing before it matters, not after.

**Permissions matter more in Cowork than you'd expect.** Cowork can read your
files, browse the web, and run code with real effects. Review what a task
will touch before setting it loose, especially for anything that writes
outside the project folder or interacts with accounts. The same caution
applies to `bypassPermissions` mode in Claude Code — useful for
fully-scripted CI runs, risky for interactive sessions.

**Plan mode is worth defaulting to for anything nontrivial.** In Claude Code,
plan mode makes Claude research and propose before writing a single line —
functionally similar to what `spec-kickoff` does explicitly, but available
for any request, not just ones with a saved spec file.

---

## Extending this template

- Add more subagents for roles specific to your stack (e.g. a
  `db-migration-reviewer` that only allows read-only `Bash` and validates
  migrations with a `PreToolUse` hook — see the "Database query validator"
  example in Claude Code's subagent docs for the pattern).
- Add a project skill per package in a monorepo (`packages/api/.claude/skills/`)
  if different parts of the codebase need different conventions — Claude Code
  loads these automatically once you're working in that subdirectory.
- If your claude.ai account's Customize plugin catalog includes
  `engineering:code-review`, `engineering:documentation`,
  `engineering:architecture`, `engineering:debug`,
  `engineering:testing-strategy`, and `engineering:tech-debt` — these are
  Chat/Cowork-side plugins, not part of Claude Code's own plugin system, so
  check availability separately for each surface as noted above — they
  cover a lot of the same ground as the custom subagents here, with a
  broader scope than one repo. Reach for those for cross-project or non-code
  engineering work, and keep the repo-specific subagents in this template
  for anything that needs to know *this* codebase's conventions.
