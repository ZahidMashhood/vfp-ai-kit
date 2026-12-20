# 9. Lessons learned

What went wrong when an AI worked on a large VFP application for months, and
what fixed it. These are about **working with AI**, not about VFP itself —
the VFP traps are in [07-vfp-traps.md](07-vfp-traps.md).

## What the AI gets wrong

**1. It reasons where it should measure.** The AI explained confidently why a
build hung — four times, four different reasons. Then it ran the developer's
*unchanged* file, which hung the same way: the test harness was broken, not
the code. **Fix:** a control before any conclusion; "measure, don't assume" in
`CLAUDE.md`; probes as the normal way to answer "how does VFP behave?".

**2. It says "verified" about a check that could not fail.** A layout check
passed while blind to a real font defect, until a negative control (the fix
switched off) was run against it. Another probe built its expected value with
the same wrong mask as the code, and passed. **Fix:** every probe has a
control that must fail; ask "what would have failed?".

**3. It trusts values over pictures.** Every value check passed on a grid
whose first column painted blank in every row; a screenshot showed it at
once. **Fix:** for anything users see, take a screenshot (docs/04).

**4. It changes more than it was asked.** Tidying, reformatting, "while I was
there". Each extra line is a line you must review. **Fix:** "tight diffs, not
rewrites" in `CLAUDE.md`; scope is yours to set.

**5. Its edit tools damage VFP files.** Trailing blanks stripped, LF written,
code page refused — a 23-line change became a 57-line diff. **Fix:**
`sc2edit.ps1`, `keepblanks.ps1`, `crlf.ps1`, and `git diff --stat` with and
without `--ignore-space-at-eol` after every edit.

**6. It forgets between sessions.** Each session starts empty. Knowledge kept
in the AI's private memory was lost with a Windows reinstall. **Fix:** the
project's own `docs\ai\`, written *as findings are made*; `open-items.md` read
at the start and updated at the end.

**7. It answers by echo.** Asked "what do you suggest?" after the developer
described their own approach, it agreed and wrote it down as a rule. **Fix:**
ask for a verdict with reasons, from standard practice — and expect it to
disagree when it should.

**8. It links behaviour to coincidences.** "Group code equals category code,
so use one for the other" works until the day it doesn't. **Fix:** no hidden
rules — every link between two things is stated where it is used.

**9. It decides what is yours to decide.** Naming, trade-offs, what to ship,
how a business rule should count. **Fix:** in `CLAUDE.md`: "ask when a
decision is genuinely mine; don't ask about things you can check yourself".
And one decision at a time — a batch of ten questions gets ten rushed answers.

**10. It explains in its own words.** "Option A uses the R7 path" means
nothing to someone who did not write R7. **Fix:** plain words first — what
the thing does for the user — then the choice; the exact spot (file, line,
variable) when explaining a bug.

**11. It finds a design that already exists, and designs a new one.** Before
saying how a figure should be counted, run every screen and report that shows
it today. Twice a rule flip-flopped for lack of that.

## What worked

- **A clean commit before every session**, and the diff reviewed in a git GUI.
  Everything else rests on this.
- **The AI running VFP itself** through COM, with a watchdog. The single
  biggest change in quality.
- **Probes kept as files**, so a bug fixed once has a test forever.
- **`CLAUDE.md` short, `docs\ai\` deep**: the instruction sheet says *when* to
  read *which* document; the documents hold the detail.
- **Correcting the AI in one line** when it is on a wrong path. It is the
  highest-value thing the developer does in a session.
- **Short sessions.** When a session gets long, write down what matters and
  start fresh.
- **Turning a procedure into a script the second time it is useful.**
