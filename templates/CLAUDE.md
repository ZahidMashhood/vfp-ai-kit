# <Your application> — project instructions

<!-- Copy to the root of your project. Keep it to one or two screens; the
     detail lives in docs/ai/. Replace every <...>. Delete what does not apply. -->

Visual FoxPro 9 application<, SQL Server back end>. <One line: what it does, for whom.>

## Read these before working in the area

| document | when |
|---|---|
| `docs/ai/open-items.md` | **start of every session** — pending decisions, known bugs, next steps. Update it at the end. |
| `docs/ai/architecture.md` | finding your way: start-up, global variables, connections, base classes, menus |
| `docs/ai/vfp-traps.md` | any VFP code change — traps that fail silently |
| `docs/ai/forms.md` | touching a form: `.scx` / `.sc2` rules and the declaration checklist |
| `docs/ai/tooling.md` | running the app headless, querying the database, building |

## Ground rules

- **Commit before you change anything.** If `git status` is not clean when you
  start, say so and ask me to commit first.
- **Tight diffs, not rewrites.** Change what needs changing; keep my
  formatting and comment style.
- **Verify, don't assert.** Compile it, query it, probe it — then tell me.
  Run a control before concluding: if the unchanged code fails the same way,
  the test is broken.
- **Tell me plainly** what you changed and why, in a short list.
- **Ask first** before anything hard to undo: deleting, overwriting, writing
  outside the project, pushing, touching a live database.
- **Ask when a decision is mine** — naming, trade-offs, business rules, what
  to ship. Don't ask what you can check yourself.
- **Never modify `<Libs\>`** (shared class libraries) without asking — but do
  propose a change there when it is the right place, with the reason.
- **Nothing durable only in your memory.** Findings go in `docs/ai/`, reusable
  scripts in `Tools/`, project state in `docs/ai/open-items.md`.
- **Scratch work goes in `.scratch\`** (git-ignored, on this drive) — never only
  in `%TEMP%`.
- **Databases:** `<MyAppTest>` on the local server is yours to test on.
  `<live server>`: `SELECT` only, and only with my permission each time — name
  the database and what is read.
  <DBF data instead: work only on the copy in `.scratch\data`; never open
  `\\server\MyAppData` - query the copy with `Tools\Kit\dbfquery.ps1`.>
- **Passwords:** use the credential file `%USERPROFILE%\<myapp>.cred.xml`
  (`Import-Clixml`; `SQLCMDPASSWORD` for sqlcmd). Never ask for, print or
  write a password; never put one on a command line or in a file.
- **Client data never goes in the repo.**

## Tree layout

```
Programs\    <.prg libraries; Programs\devstart.prg = headless start-up, no dialogs>
Forms\       <.scx/.sct + .sc2>
Libs\        <shared class libraries - ask before changing>
Reports\     <.frx/.frt + .fr2>
Tools\       scripts and probes, one folder per subject (Tools\README.md)
docs\ai\     what you need to know about this project
.scratch\    throw-away work (git-ignored)
```

## Form files

- `.scx` + `.sct` is the form; `.sc2` is its FoxBin2Prg text twin. Commit all
  three together. Same for `.vcx`/`.vct`/`.vc2`, `.frx`/`.frt`/`.fr2`.
- Edit a form through its `.sc2`: `Tools\Kit\formbuild.ps1 -Mode Check` first,
  `Tools\Kit\sc2edit.ps1` for the edit, `formbuild.ps1 -Mode Build` after
  (round trip must pass).

## Tools on this machine — don't search for them

| tool | how to call it |
|---|---|
| git | `git` on the PATH. Commit with `-F <file>` for messages with quotes. |
| sqlcmd | `sqlcmd -S . -E -C -b -d <db>` |
| FoxBin2Prg | `<full path>\foxbin2prg.prg` (also in `VFPKIT_FOXBIN2PRG`) |
| headless VFP | `Tools\Kit\run-vfp.ps1 -Cmd "<one VFP command>" -TimeoutSec n` (watchdog; stops only its own VFP) |
| hung VFP | `Tools\Kit\vfpwindows.ps1` — what dialog it waits on |

## Running

- **Dev:** `DO Programs\devstart` — paths, procedures, a connection; no UI.
  Then `DO FORM <name>`.
- **Production start-up:** `<Programs\start.prg>`.
- **A release is a build:** users see a change only after `<MyApp.exe>` is
  rebuilt and placed at `<where>`.

## VFP traps that apply everywhere

<!-- the five that bite most often in YOUR code; the full list is docs/ai/vfp-traps.md -->
- `SET FILTER TO` needs a macro `&lcF.`, not `(lcF)`.
- `SELECT` over a buffered cursor needs `WITH (BUFFERING = .T.)`.
- `taArr[i]` on an undeclared array parameter compiles as a call to `TAARR()` — `EXTERNAL ARRAY`.
- A failed `SQLEXEC` raises no error: check the return value, read `AERROR()` at once.
- VFP locks files open in its editor: if a write fails, ask me to close the file — never stop my VFP.
