# Cowork project: "[Product] — Execution"

Cowork is the desktop app's agentic workspace: same engine as Claude Code, no
terminal, and it works directly on local files. Use it for the work around
the code — not the code itself.

Two different things share the word "Cowork," worth keeping straight:

- **The Chat/Cowork toggle** — a per-conversation mode switch in the message
  box, available anywhere, no setup required. This is what "select Cowork,
  then describe your task" in Anthropic's docs refers to.
- **Cowork projects** (this doc) — a separate, persistent workspace tied to
  a local folder, with its own instructions, scheduled tasks, and memory.
  You create these deliberately, once, the same way you'd set up the Chat
  project.

## Requirements

- Latest version of Claude Desktop (macOS, or Windows x64 — Windows arm64
  isn't supported)
- A paid plan (Pro, Max, Team, or Enterprise)
- **If you're on Team or Enterprise:** Cowork projects don't support project
  sharing yet. Each project is personal and lives on the machine that
  created it — not something you hand to teammates the way you would a
  shared Chat project.

## Set it up

1. In Claude Desktop, switch the message box to **Cowork**.
2. Find **Projects** in the left navigation panel and click **+**. You get
   three options:
   - **Import from a Claude project** — search for your
     "[Product] — Product & Planning" Chat project, select it, name the new
     Cowork project, and choose where to save it on your computer. This
     transfers that project's files and instructions automatically — the
     easiest path if you already set up the Chat project.
   - **Use an existing folder on your computer** — point it straight at the
     repo (or a sibling `handoff/` folder), then add instructions and files
     yourself.
   - **Start from scratch** — a new folder with instructions and files, if
     neither of the above fits.
3. Add **Instructions** (paste this in, adjust as needed):

   ```
   You support the [Product] team with research, documents, and project
   coordination — not code changes. When producing documents, match the
   tone and structure from the linked Chat project's style guide.

   Good tasks for you: competitive research, turning engineering release
   notes into a stakeholder update, building a sprint status deck or
   spreadsheet, drafting QA test plans, reorganizing project docs,
   synthesizing user feedback into themes.

   Not your job: writing or editing application code. If a task requires
   that, say so and suggest it go to Claude Code instead.
   ```

4. Optional: set up a **scheduled task** — type `/schedule` in any Cowork
   task, or click **Scheduled** in the left sidebar. E.g. "every Monday at
   9am, read `docs/releases/*.md` for anything new since last week and draft
   a status update for the team channel."

Separately, **Settings → Cowork → Global instructions** applies to *every*
Cowork session on your account, not just this project — useful for
standing preferences (tone, output format) that shouldn't be repeated in
every project's instructions.

## What's included in a project, and its limits

Each Cowork project has its own instructions, scheduled tasks, context (a
local folder, a linked Chat project, or a pasted URL), and memory scoped to
that project — what one project learns doesn't leak into another. Projects
are desktop-only and stored locally; there's currently no cloud sync for
project data, so it won't appear on web or mobile.

## Skills and plugins in Cowork

Cowork does **not** read `~/.claude/skills` or `.claude/skills/` from Claude
Code automatically — it loads whatever's enabled for your claude.ai account
under **Customize** in the sidebar. If you want a skill to behave the same
way in Claude Code and in Cowork/Chat:

- Keep its frontmatter to the fields the Agent Skills standard supports —
  `name`, `description`, `license`, `compatibility`, `metadata`,
  `allowed-tools` — so it uploads cleanly to claude.ai as well as running in
  Claude Code.
- Upload it via **Customize → Skills** on claude.ai (or the Desktop sidebar)
  in addition to committing it to `.claude/skills/` in the repo.

Claude Code-only features (dynamic `` !`command` `` injection, `context:
fork`, hooks) won't work once a skill is uploaded to claude.ai — those stay
Code-only.

## Example tasks worth handing to Cowork

- "Read `docs/releases/2026-08-07-draft.md` and turn it into a two-paragraph
  update for the #product Slack channel and a slide for Friday's review."
- "Go through the open items in `docs/specs/` and build a spreadsheet
  tracking status, owner, and target date."
- "Research how [competitor] handles [feature] and summarize it as a one-pager
  I can bring into the next planning session."
- "Reorganize `docs/` so specs, releases, and research each have their own
  folder, and update any links that break."

## Skills and plugins you may already have

Check **Customize** for these before building anything from scratch — they
run the same way in Cowork as in Chat:

- `product-management:stakeholder-update` — turn engineering progress into an
  exec-brief, engineering-detail, or customer-facing update.
- `product-management:sprint-planning`, `product-management:roadmap-update` —
  if you run anything resembling sprints or a roadmap.
- `engineering:standup` — turn recent activity into a yesterday/today/blockers
  update.
- `design:research-synthesis` / `product-management:synthesize-research` — if
  user feedback or interview notes need to become themes and recommendations.
- `productivity:task-management` — a shared `TASKS.md` file both Cowork and
  Code can read, if you want lightweight tracking that isn't a full issue
  tracker.

## How this connects to the rest of the stack

Chat produces the spec → Cowork can turn it into supporting material (research,
tracking sheets, stakeholder docs) and keep the repo's `docs/` tidy → Claude
Code implements it → Cowork turns the resulting `/release-notes` draft into
the actual stakeholder-facing update.
