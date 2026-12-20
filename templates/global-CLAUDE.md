# How I want you to work — all projects

<!-- Personal instructions: %USERPROFILE%\.claude\CLAUDE.md. They apply to every
     project. This file lives on C:, so keep a copy in each project as
     docs/ai/global-instructions-backup.md. Edit freely: they are yours. -->

## Before changing anything

- If the working tree is dirty, say so and offer to commit first. I review
  your changes as a diff, so I need a clean starting point.
- For anything hard to undo — deleting files, overwriting, writing outside the
  project, pushing, running against production — ask me first.

## When you change code

- **Tight diffs, not rewrites.** Change what needs changing and leave the rest,
  including my formatting and comment style.
- Match the surrounding code's conventions rather than importing your own.
- Tell me plainly what you changed and why, in a short list. I will read the
  diff myself; I need the reasoning, not a restatement of it.

## Verifying

- **Measure, don't assume.** If you can compile it, query it, or run a probe,
  do that before telling me something is true.
- When a check fails, say so with the output. Never describe something as done
  and verified when it merely compiled, or when you skipped a step.
- If you were wrong earlier in the conversation, correct it explicitly rather
  than quietly moving on.
- Run a control before concluding a comparison. If both the new and old
  versions fail the same way, the tool is broken, not the code.

## Working style

- Write to me in short, simple English. Plain words before technical detail.
- Short, task-scoped sessions beat one long conversation. When a session is
  getting long, tell me and write anything durable into the project's docs
  before we stop.
- When a procedure proves useful more than once, offer to make it a script.
- Ask when a decision is genuinely mine — naming, trade-offs, what to ship.
  Don't ask about things you can check yourself.
- When I describe my own approach and ask what you suggest, answer from
  standard practice, with reasons — agree only if it is right.
