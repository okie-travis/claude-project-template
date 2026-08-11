# Bare-minimum connectors and plugins

**The short answer: zero.** No claude.ai Connector and no plugin is
strictly required to make this template's Chat → Cowork → Code loop work.
Everything actually mandatory is a paid-plan requirement, a system
dependency, or a project-level config file using your own credential — none
of it is a "connector" or "plugin" in the Customize/Connectors sense. This
doc exists because that distinction got lost more than once tonight.

## What's actually required, per surface

### Claude Chat
- A Claude Project (claude.ai → Projects → New project). No connector, no
  plugin — the knowledge base and custom instructions in
  `docs/chat-project-instructions.md` are enough on their own.

### Claude Cowork
- A paid Claude plan: Pro, Max, Team, or Enterprise. Not available on Free.
- Latest Claude Desktop app — macOS, or Windows **x64 only** (arm64 isn't
  supported).
- No connector or plugin needed for anything this template asks Cowork to
  do. Reading/writing local files is native to Cowork, not a connector.

### Claude Code
- Node.js and the Claude Code CLI (or its VS Code extension) — Claude Code's
  own baseline requirement, not specific to this template.
- `jq` — recommended, not strictly required: `.claude/hooks/protect-files.sh`
  and `format-file.sh` both fall back to a plain-text extraction if `jq`
  isn't installed, but `jq` handles edge cases (e.g. a path containing a
  literal quote) the fallback doesn't.
- Git Bash, if you're on Windows — the two hook scripts are bash, and
  Claude Code runs them through Git Bash, which is also one of Claude
  Code's own Windows prerequisites.
- A fine-grained GitHub PAT wired into `.mcp.json`. This is the **one
  genuine connection this template needs**, and it's deliberately not a
  claude.ai Connector, a GitHub App installation, or a plugin — it's a
  project-level MCP server config using a credential you generate yourself.
  Full steps: `docs/github-access-setup.md`.

## What's optional — nice-to-have, not required

Everything below is a convenience layer. Skip all of it and the loop
described in `EXAMPLE-PLAYBOOK.md` still works exactly as documented.

**Chat-side:** `product-management:write-spec`,
`product-management:product-brainstorming`.

**Cowork-side:** `product-management:stakeholder-update`,
`product-management:sprint-planning`, `product-management:roadmap-update`,
`engineering:standup`, `design:research-synthesis` /
`product-management:synthesize-research`, `productivity:task-management`.

**Broader engineering plugins (Chat/Cowork side, not Claude Code's own
plugin system):** `engineering:code-review`, `engineering:documentation`,
`engineering:architecture`, `engineering:debug`,
`engineering:testing-strategy`, `engineering:tech-debt`.

Availability of any of these depends on your account's Customize catalog —
check there rather than assuming. None of them are referenced by any file
Claude Code actually reads (`CLAUDE.md`, `.claude/skills/`,
`.claude/agents/`), so their absence changes nothing about whether this
template works.

**Desktop Commander (optional, Cowork-side):** an MCP server for Claude
Desktop, separate from anything in Customize — it gives Cowork real
shell/terminal access, which Cowork otherwise doesn't have (see the surface
comparison in `EXAMPLE-PLAYBOOK.md`: "Claude Cowork ... no terminal"). Not
required for this template's loop — every Cowork task in
`cowork-project-setup.md` works through Cowork's native file access alone,
with no terminal involved. Install it only if you specifically want Cowork
able to run shell commands; once it's installed, "Cowork can't run code"
is no longer strictly true on that machine.

## What to explicitly avoid

Neither of these is a shortcut. Both are dead ends, confirmed the hard way:

- **GitHub's App-install flow**
  (`github.com/apps/claude/installations/new`) — not required, and has a
  documented bug on Claude Team/Enterprise plans where the completion step
  redirects to an organization-settings page most people can't access.
- **A plugin-bundled GitHub connector** (e.g. `engineering:github`) — not
  required, and on many accounts isn't listed anywhere you can actually
  authorize it.

If either of these looks like it might be a requirement, it isn't — go to
`docs/github-access-setup.md` instead.

## One line

Chat: a Project. Cowork: a paid plan and Claude Desktop. Code: Git Bash on
Windows and a PAT in `.mcp.json` (`jq` is recommended, not required). That's
the entire required list.
