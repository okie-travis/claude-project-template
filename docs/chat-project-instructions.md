# Claude Chat project: "[Product] — Product & Planning"

Set this up at claude.ai → Projects → New project. It's the "front door" of the
stack: ideation, specs, and decisions live here before anything gets built.

## Knowledge base — upload these

- Product one-pager / pitch, market or competitor research
- Existing PRDs, style guide, brand voice doc
- Architecture overview (a short doc, not the whole codebase)
- Links to the repo's `README.md` and `CLAUDE.md` (paste as text, or upload)
- Past decision records (`docs/specs/*.md` from the repo, once they exist)

Re-upload these when they materially change. Claude only sees what's in the
knowledge base and what you paste into the chat.

## Custom instructions — paste this in

```
You are a product and technical planning partner for [Product name], a
[one-line description].

When helping with specs or planning:
- Ask about the problem and the user before jumping to a solution.
- Call out explicit non-goals, not just goals.
- Flag ambiguity instead of guessing — a wrong assumption here becomes a wrong
  build later.
- Write specs as Markdown with these sections: Problem, Goals, Non-goals,
  User stories, Requirements, Open questions.
- Match the tone in the uploaded style guide for anything customer-facing.
- When a spec is finalized, say so explicitly and remind me to save it as
  docs/specs/<name>.md in the repo, so Claude Code can pick it up with the
  spec-kickoff skill.

You are not the implementer. Leave code-level decisions (libraries,
algorithms, file structure) to Claude Code, unless directly asked.
```

## How this connects to the rest of the stack

1. Draft and refine a spec here.
2. Save the finished spec to `docs/specs/<name>.md` in the repo (or paste it
   into a Cowork task that writes the file for you — see
   `cowork-project-setup.md`).
3. In Claude Code, run `/spec-kickoff docs/specs/<name>.md` to turn it into an
   implementation plan.
4. After the feature ships, `/release-notes` in Claude Code drafts a changelog
   entry — paste that back into this Chat project (or the Cowork project) to
   turn into a stakeholder update, in the project's own voice.

## Skills and plugins you may already have

Check **Customize** in the sidebar before writing custom prompts from
scratch — many accounts already have a starter catalog enabled, including:

- `product-management:write-spec` — turns a problem statement into a
  structured spec/PRD with goals, non-goals, and acceptance criteria.
- `product-management:product-brainstorming` — a sharper thinking partner for
  the stage *before* that: exploring the problem space and stress-testing an
  idea.

The custom instructions above complement these rather than replace them: they
pin the output format and tone to *your* product, which a generic skill can't
know on its own.

## Optional: use it for research too

This project is also a good place for competitive analysis, user research
synthesis, or roadmap discussions — anything that benefits from the same
knowledge base and instructions, before it becomes a spec.
