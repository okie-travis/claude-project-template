# Cowork project: "[Product] — Execution"

Cowork is the desktop app's agentic workspace: same engine as Claude Code, no
terminal, and it works directly on local files. Use it for the work around
the code — not the code itself.

## Set it up

1. Open Claude Desktop → find the message box → select **Cowork**.
2. Create a new Cowork project (folder icon / "Organize your tasks with
   projects"). Point it at a folder — either the repo itself, or a sibling
   `handoff/` folder if you'd rather keep Cowork's outputs out of the repo.
3. Add **Context**: link the "[Product] — Product & Planning" Chat project so
   Cowork sees the same specs and instructions.
4. Add **Instructions** (paste this in, adjust as needed):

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

5. Optional: set up a **scheduled task**, e.g. "every Monday at 9am, read
   `docs/releases/*.md` for anything new since last week and draft a status
   update for the team channel."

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
