---
name: hold-my-beer
description: >-
  Refresh .pi/completion-context.md, the brief for the inline completion model.
  Invoke when starting a task, switching tasks or subtasks, after reading a
  Linear issue, after a branch change, and whenever completion-relevant
  decisions were made this session. Also invoke when I ask for better
  completions.
---

# Hold my beer

Hand context from this agent session over to the small inline-completion
model, which sees only this file plus a few lines around the cursor.

Rewrite `.pi/completion-context.md` in full, based on the current session
state. Keep it under ~50 lines. It must be forward-looking, not a changelog:
write what I am likely to type next, not what we already finished.

## Source material

- Read AGENTS.md and any nested instruction files first, plus the files
  involved in the current task.
- Distill, do not copy: include only the conventions and decisions that
  are relevant to what I am likely to type next. When in doubt, leave it out.
- If a convention is already enforced by a linter/formatter, skip it.

## Include, in this order

1. **Current task** — one or two sentences.
2. **Right now** — the specific sub-problem, the next likely edit, and any
   half-finished function or interface I am in the middle of.
3. **Key names and decisions** — exact function/interface/file names,
   naming conventions chosen, and decisions made this session that the
   completion model cannot infer from the code alone.
4. **Conventions** — only ones not already obvious from AGENTS.md or the
   codebase, and only those relevant to the current task.

## Rules

- Be concrete and terse. Fragments over prose.
- No secrets, tokens, or personal data.
- Do not invent state; if something is undecided, say "undecided".
- Overwrite the file completely each time; never append.
- End with a line `Updated: <ISO timestamp>` so stale briefs can be detected.
- Do not commit the file; it is personal session state, not project docs.
- Remind me at the end: run this skill again when switching tasks.

## Self-invocation

Invoke this skill on your own initiative when you notice a context switch:
new task, new branch, new subtask, or after using a skill that changes what
we are working on (e.g. reading a Linear issue). When in doubt, refresh;
the file is cheap to rewrite.
