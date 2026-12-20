# VFP AI Kit

**Use an AI coding agent on a real Visual FoxPro 9 application, safely.**

> **First version, December 2026.** Everything here was measured on one large
> application and one developer's machines; it has not yet been followed by a
> newcomer on a clean PC. **Tell us where you got stuck** — open an issue with
> the step, what you saw, and your Windows and VFP versions. Every report
> makes the kit better for the next person.

This kit is for VFP developers who maintain a working business application and
want an AI agent (Claude Code, or a similar tool) to help them: read the code,
fix bugs, edit forms, write SQL, and check its own work.

It is a **framework**, not an application: how to set up the machine, where to
keep things, how to let the AI run VFP and SQL Server for itself, and the VFP
traps it must know. It was written from more than three months of daily work
with Claude Code on a large VFP 9 + SQL Server application (200+ forms). Every
trap in it was measured, not guessed.

## Why VFP needs this

AI models know VFP less well than C# or Python. On their own they:

- guess how VFP behaves, and are often wrong in ways that fail **silently**;
- cannot open the Form Designer, so they cannot see or safely change a form;
- say "done" after reading code, without running it.

The answer is not a better prompt. It is **giving the AI a way to run VFP,
compile, query and take screenshots** — and a written list of what goes wrong.
That is what this kit holds.

## Start here — in this order

**New here? Follow [docs/00-quick-start.md](docs/00-quick-start.md)** — one
afternoon, step by step, from an empty PC (VFP, git, FoxBin2Prg, VS Code or
Antigravity with Claude Code) to your first AI task, with a check after every
step. The table below is the full reading list.

| step | read | what you get |
|---|---|---|
| 1 | [docs/01-install.md](docs/01-install.md) | the machine: VFP, git, FoxBin2Prg, PowerShell, sqlcmd, the AI agent — and a script that checks them all |
| 2 | [docs/02-project-layout.md](docs/02-project-layout.md) | where `CLAUDE.md`, `docs/ai/`, skills, tools and scratch work live; what survives a dead Windows |
| 3 | [docs/03-working-with-ai.md](docs/03-working-with-ai.md) | a session from start to commit: the habits that make it safe |
| 4 | [docs/04-headless-vfp.md](docs/04-headless-vfp.md) | how the AI runs VFP itself (COM), without hanging, and checks its work |
| 5 | [docs/05-forms-as-text.md](docs/05-forms-as-text.md) | `.scx` / `.sc2`: how an AI edits a form and proves the form still builds |
| 6 | **your data** — [docs/06-sql-server.md](docs/06-sql-server.md) if it is in SQL Server, [docs/10-dbf-data.md](docs/10-dbf-data.md) if it is in `.dbf` tables | let the AI ask the data instead of guessing — on a copy |
| 7 | [docs/11-credentials.md](docs/11-credentials.md) | passwords: Windows login, an encrypted credential file, nothing in git |
| 8 | [docs/07-vfp-traps.md](docs/07-vfp-traps.md) | VFP behaviour that fails silently — give this to your AI |
| 9 | [docs/12-reports.md](docs/12-reports.md) | `.frx` reports: edit the `.fr2`, see the page as PNG, what was measured |
| 10 | [docs/13-antivirus.md](docs/13-antivirus.md) | when the virus scanner stops PowerShell, and how to tell |
| 11 | [docs/14-community-libraries.md](docs/14-community-libraries.md) | proven open-source VFP libraries by need — use one before the AI writes its own |
| 12 | [docs/15-remote-desktop.md](docs/15-remote-desktop.md) | if your users work over Remote Desktop or RD Web: printers, downloads, uploads, COM ports, TEMP |
| 13 | [docs/08-dos-and-donts.md](docs/08-dos-and-donts.md) | the short list |
| 14 | [docs/09-lessons-learned.md](docs/09-lessons-learned.md) | what the AI got wrong, and what fixed it |

Then copy [templates/](templates/) into your project, and the
[tools/](tools/) and [skills/](skills/) you want.

## What is in the box

```
docs/        the guide (above)
templates/   CLAUDE.md for a project and for you, docs/ai/ starter files,
             .gitignore, .gitattributes
skills/      Claude Code skills that point the AI at the right document
tools/       PowerShell scripts: check the machine, run VFP headless with a
             watchdog, edit .sc2 files exactly, rebuild and round-trip forms
             and reports, query DBF data, render a report to PNG, fix line
             endings, find what a hung VFP is waiting on
TODO.md      the plan for this kit
```

## Requirements

Windows, Visual FoxPro 9 SP2, PowerShell 5.1 (built into Windows). Your data
can be in `.dbf` tables or in SQL Server — both are covered. The AI agent of your choice — the examples
use Claude Code because that is what the kit was built with.

## Contributing

Found a VFP trap the AI fell into? Add it to `docs/07-vfp-traps.md` with **how
you measured it** (VFP version, driver, the smallest code that shows it). A
trap without a measurement is a rumour.

## Licence

MIT — see [LICENSE](LICENSE).
