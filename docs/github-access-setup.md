# GitHub access for Claude Code

This is the direct path, skipping the dead ends. If you want the reasoning
behind why each dead end is a dead end, it's in "Why not the other paths"
below — but you don't need to read that to get set up.

## The path: a fine-grained Personal Access Token

Don't start with GitHub's OAuth/App install flow, and don't reach for a
plugin-bundled GitHub connector. Both have real, current failure modes (see
below). A PAT sidesteps all of them and is what `.mcp.json.example` in this
template is already built for.

### 1. Create the token

GitHub → Settings → Developer settings → Personal access tokens →
Fine-grained tokens → Generate new token.

- **Repository access:** Only select repositories → pick the specific repo.
- **Repository permissions:** Contents → Read and write. Pull requests →
  Read and write.
- Generate, and copy it immediately — GitHub won't show it again.

### 2. Set it as an environment variable — and verify it in the *right* place

```powershell
setx GITHUB_TOKEN "your-token"      # Windows
```
```bash
export GITHUB_TOKEN="your-token"    # macOS/Linux — add to your shell profile to persist
```

**The gotcha that costs the most time:** `setx` writes the value persistently,
but any already-running application keeps its *old* environment snapshot
until it's relaunched — and on Windows, some apps need more than a relaunch.
Concretely:

- Verify the variable **in the same place Claude Code actually runs** —
  e.g., open a **new** VS Code window and check its integrated terminal —
  not in some other app's terminal as a proxy. Different applications can
  have genuinely different, stale environment snapshots at the same moment,
  especially if one of them is a sandboxed or Windows Store (MSIX) packaged
  app. A plain new PowerShell window picking it up does not guarantee a
  Store-packaged app will.
- If it's still not showing up after relaunching the app that needs it, the
  escalation order that actually works is: relaunch the app → restart
  Windows Explorer (`Ctrl+Shift+Esc` → Windows Explorer → Restart) → full
  reboot. Each is a real fix for a different caching layer; none of them
  are guaranteed individually, but a full reboot resolves it if the first
  two don't.
- Check it with a command that doesn't print the token itself, so it never
  ends up sitting in a terminal scrollback or a chat transcript:
  ```powershell
  if ($env:GITHUB_TOKEN) { "SET - length: " + $env:GITHUB_TOKEN.Length } else { "NOT SET" }
  ```

### 3. Wire it into the repo, and protect it

```bash
mv .mcp.json.example .mcp.json     # macOS/Linux
```
```powershell
Rename-Item .mcp.json.example .mcp.json    # Windows
```

Before you commit anything, confirm `.gitignore` excludes `.mcp.json` — add
it if there's no `.gitignore` yet:

```
.mcp.json
```

This matters even if `.mcp.json` currently only holds `${GITHUB_TOKEN}` (safe
to commit as-is): the file has no guardrail against someone later hardcoding
a literal token into it instead, so it's worth protecting before that ever
becomes a live risk rather than after.

### 4. Verify — without ever exposing the token

From inside the repo directory:

```bash
claude mcp list
```

Look for a `github` entry showing **Connected**. If nothing shows up at all,
you're likely running the command from the wrong directory — `claude mcp
list` only reads a project's `.mcp.json` from the current working directory.

To sanity-check the token itself, independent of Claude Code entirely:

```powershell
curl -H "Authorization: Bearer $env:GITHUB_TOKEN" https://api.github.com/user
curl -H "Authorization: Bearer $env:GITHUB_TOKEN" https://api.github.com/repos/<owner>/<repo>
```

The first confirms the token is valid at all (should return your GitHub
login). The second's response includes a `permissions` block — look for
`"push": true`. If either fails, the problem is the token, not Claude Code's
configuration, and no amount of restarting apps will fix it — regenerate the
token instead.

## Why not the other paths

These aren't hypothetical warnings — each one is a real, current failure
mode, not just "less recommended":

- **GitHub's own App-install flow** (visiting
  `github.com/apps/claude/installations/new`) has a documented bug on
  Claude Team/Enterprise plans: the completion step redirects to a
  Claude.ai organization-settings page that only org Owners can view, even
  though the GitHub side of the installation succeeds. The sync back to
  Claude's backend never completes for anyone else.
- **A plugin-bundled GitHub connector** (e.g. one named something like
  `engineering:github`) may not appear anywhere you can authorize it.
  `/mcp` inside Claude Code can route you to claude.ai's Connectors
  settings — but if that specific connector was never published to your
  account's connector directory, it simply won't be listed there, and
  `claude mcp auth <name>` hits the same wall. Check with `claude mcp list`
  first: if a connector doesn't appear there at all, don't spend time
  trying to authorize it.

## The mental model, in one paragraph

Claude Chat, Claude Cowork, and Claude Code don't have a live communication
channel between them. Everything that looks like a "handoff" is actually:
a file gets written to disk, and then a human (or an explicit prompt) tells
the next surface to go read it. Claude Code does have a real feature for
one session to message another directly (`SendMessage`/`ListAgents`,
`/list-agents`) — but that's Code-to-Code only, between two running Claude
Code sessions, and isn't a channel Chat or Cowork can use to reach into a
Claude Code session. If you're debugging "why won't X talk to Y," the
files-on-disk model is almost always the answer.
