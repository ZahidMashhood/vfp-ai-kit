# 2. Where things live

The AI starts every session knowing nothing. What it knows about *your*
project is what is written in files it reads at the start. So the rule is
simple: **everything the project needs lives in the project folder, in git,
pushed** — not in the AI's private memory, not on C:, not in a chat.

## The layout

```
D:\Work\MyApp\                    <- on a data drive, a git repo, pushed
│
├── CLAUDE.md                     <- the AI reads this first, every session
├── .gitattributes                <- "* -text": keep VFP files byte for byte
├── .gitignore                    <- passwords, build output, scratch
│
├── docs\ai\                      <- what the AI must know about THIS project
│   ├── README.md                 <-   index: which file to read when
│   ├── open-items.md             <-   pending decisions, known bugs, next steps
│   ├── architecture.md           <-   start-up, global state, connections, base classes
│   ├── vfp-traps.md              <-   the traps (start from this kit's docs/07)
│   ├── forms.md                  <-   how forms are edited here (docs/05)
│   ├── tooling.md                <-   how to run the app, query the DB, build
│   └── global-instructions-backup.md  <- a copy of your personal CLAUDE.md
│
├── .claude\skills\<name>\SKILL.md  <- short routers: "for X, read docs/ai/Y"
│
├── Tools\                        <- scripts you and the AI reuse, one folder per subject
│   ├── README.md                 <-   the index and the rule
│   ├── Kit\                      <-   this kit's tools (run-vfp.ps1, formbuild.ps1 ...)
│   └── <Subject>\                <-   a probe: <name>probe.ps1 + <name>probe.prg
│
├── .scratch\                     <- the AI's throw-away work (git-ignored)
│
└── Forms\ Programs\ Libs\ Reports\ ...   your application, with .sc2/.vc2/.fr2 twins
```

## What each part is for

### `CLAUDE.md` — the instruction sheet

Read automatically at the start of each session. Keep it short (one or two
screens): what the product is, the folder map, the ground rules, the
tools and how to call them, and a table "read this document before working
on that area". Template: [templates/CLAUDE.md](../templates/CLAUDE.md).

There is a second one, **personal**, in your user profile
(`%USERPROFILE%\.claude\CLAUDE.md`): how *you* like to work, for every
project. Template: [templates/global-CLAUDE.md](../templates/global-CLAUDE.md).
It lives on C:, so **keep a copy in the repo** (`docs/ai/global-instructions-backup.md`).

### `docs\ai\` — the project's memory

Everything learned the hard way goes here, **when it is learned**, not "later":
a trap, how a subsystem really works, why a design was chosen, what is still
open. Each file has one subject, and `CLAUDE.md` says when to read it. This
folder is what makes the tenth session better than the first.

`open-items.md` is special: the AI reads it at the start of every session and
updates it at the end. It replaces "where were we?".

### `.claude\skills\` — routers

A skill is a short `SKILL.md` whose description tells the agent *when* to load
it. Keep the knowledge in `docs\ai\` and let the skill point there — one
copy of the truth. Examples in this kit's [skills/](../skills/).

### `Tools\` — what was useful twice

When a check or a procedure has helped twice, make it a script with a header
(what it does, how to run it, whether it writes anything) and keep it in
`Tools\<Subject>\`. A **probe** is a repeatable check: it runs the real code
on a throw-away copy or read-only and prints PASS / FAIL per check.

### `.scratch\` — throw-away work

Probe output, exported copies, temporary programs. Git-ignored, but **on the
data drive inside the project**, not in `%TEMP%`: a reboot or a disk clean-up
empties TEMP, and some machines keep it on a RAM disk.

The rule for scratch: if you would be sorry to lose it, it is not scratch.
Move it — a script to `Tools\`, a finding to `docs\ai\`, a client file to
your own data folder outside the repo — and commit.

## What must never go in the repo

- **Passwords and connection strings** — e.g. a connection table with user
  and password columns: git-ignore it, keep a copy in a password manager.
- **Client data** — names, figures, exported lists, screenshots of real
  records. Keep them in a folder of their own outside the repo.
- **Build output** that the build makes again (unless you deliberately ship
  it from git).

## Survive a dead Windows

Check this list once, before you need it:

| item | where | after a Windows reinstall |
|---|---|---|
| source, `CLAUDE.md`, `docs\ai\`, `Tools\`, skills | project folder on D: + remote git | survives; else clone |
| the AI's scratch | `.scratch\` on D: | survives with D: (it is not in git) |
| personal `CLAUDE.md` | `%USERPROFILE%\.claude\` on C: | **lost** — copy it back from `docs\ai\global-instructions-backup.md` |
| the AI's private memory | `%USERPROFILE%\.claude\projects\...` on C: | **lost** — so it must hold nothing the project needs |
| connection settings with passwords | git-ignored file | from your password manager / USB copy |
| VFP, git, sqlcmd, ODBC, Thor, the agent | Program Files / C: | reinstall (docs/01), then `check-env.ps1` |
| SQL Server databases | SQL data folder | from **your own backups** — git does not hold them |

**Push after every commit.** A commit that exists only on one disk is not a
backup.
