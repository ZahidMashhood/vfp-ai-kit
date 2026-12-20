# 3. A working session, start to commit

The tools make AI work *possible*. These habits make it *safe*. Each one is
here because skipping it cost real time.

## Before you start

- [ ] **Commit everything. `git status` must be clean.** Then the AI's work is
      one diff you can read, keep in part, or throw away with one click.
- [ ] **One task per session.** "Fix the total on the invoice print", not
      "work on invoices". A session of an hour or a day beats one of three
      weeks: long sessions drift, and the AI's view of early details fades.
- [ ] Risky or exploratory? **Make a branch**: `git switch -c ai/<task>`.

## Opening

Say the task in one line. You do not need to explain the project — that is
what `CLAUDE.md` and `docs\ai\` are for.

> Fix: the invoice print shows the discount twice. Find the cause first, don't change anything yet.
> Review `Programs\Pricing.prg` and rate it. No changes.

Say **"don't change anything yet"** when you want analysis first.

## While the AI works — push back on these

| you see | you say |
|---|---|
| "It should work now." | "Did you run it?" — compiling is not running; reading is not testing. |
| A confident claim about how VFP or SQL behaves | "Have you measured that on this machine?" |
| A third attempt at the same problem | "Stop. Run a control first." — try the *unchanged* code the same way. If it fails too, the test is broken, not the code. |
| "Verified" | "What would have failed?" — a check that cannot fail proves nothing. |
| It wants to change a shared library (`Libs\`, base classes) | "Stop — that is shared. Tell me why first." |
| It wants to write outside the project, push, or touch a live database | It should have asked. If it didn't, say so. |
| It proposes more than you asked | Narrow it: "only this form for now." Scope is yours. |

**Correct it when it is wrong.** "The parameter survived, not the variable" —
one line from you can save an hour of the AI chasing the wrong idea. It is the
most valuable thing you do in a session.

## Reviewing

- [ ] **Read the diff** in your git GUI. Not "does it run" — read the lines.
      If the AI cannot explain a change simply, it is probably wrong.
- [ ] Keep what you want, discard the rest. Partial is fine.
- [ ] **Test it yourself** in VFP. For screens users see, ask the AI for a
      short test checklist.
- [ ] **One commit per logical change**, the message saying what changed,
      why (the problem as the user saw it), and how it was checked. Ask the
      AI to draft it — it has the diff.
- [ ] Check what is staged: files you did not mean to change slip in
      (`foxuser.dbf`, a project file after a build, a rebuilt `.vcx`).

## After editing in the Form Designer yourself

The `.sc2` twin is only useful while it matches the `.scx`. Close the form,
export it with FoxBin2Prg, and stage **`.scx` + `.sct` + `.sc2` together**
(likewise `.vcx`/`.vct`/`.vc2`, `.frx`/`.frt`/`.fr2`). FoxBin2Prg skips files
whose content did not change, so exporting too often costs nothing.

## Ending

- [ ] "**Update `open-items.md`**" — what is done, what is open, the next step.
- [ ] "**Should anything go into `docs\ai\`?**" — a trap, a finding, a dead
      end. Dead ends matter: they stop the next session walking the same road.
- [ ] Anything in scratch worth keeping → `Tools\` or `docs\ai\`.
- [ ] Commit and **push**.

## Every week or so

- [ ] Read `CLAUDE.md` again. Is anything now wrong? It is *your* instruction
      sheet — edit it freely.
- [ ] Strike finished items from `open-items.md`.
- [ ] Copy your personal `CLAUDE.md` into the repo's backup file.

## What good looks like

A session starts from a clean commit, does one thing, ends with a reviewed
diff, a commit, and a note in `docs\ai\`. The next session starts informed
because this one wrote things down.
