# 1. Set up the machine

Install these **in this order**. Each step says why the AI needs it. At the
end, `tools\check-env.ps1` checks the lot.

## 0. Put your work on a data drive, not C:

Keep the project on `D:\` (or any drive that is not Windows' own). If Windows
has to be reinstalled, C: is wiped; D: usually survives. Also push to a remote
git server (GitHub, GitLab, Azure DevOps, your own) after every commit — then
even a dead disk costs nothing. See [02-project-layout.md](02-project-layout.md).

## 1. Visual FoxPro 9 SP2 + Hotfix 3

- Version `09.00.0000.7423` — SP2 with Microsoft's last hotfix (VFPX repo
  **VFP9SP2Hotfix3**). Older builds have bugs the traps list does not cover.
- **Register the COM server once**, in a command prompt run as administrator:

  ```
  "C:\Program Files (x86)\Microsoft Visual FoxPro 9\vfp9.exe" /regserver
  ```

  **Why:** this is how the AI runs VFP. PowerShell creates
  `VisualFoxPro.Application` and sends it commands: compile a program, open a
  form hidden, run a check, take a screenshot. Without it the AI can only
  *read* your code — and reading is where it goes wrong.

## 2. git

- **Git for Windows**, or SourceTree (it carries its own git — put that folder
  on the PATH so scripts find `git`).
- In every VFP repo, a `.gitattributes` with `* -text` (template in
  `templates/`). VFP's text files are code page 1252 with CRLF line ends;
  git must store them **byte for byte**, or a one-line change turns into a
  whole-file diff.

  **Why:** git is the AI's safety net. You start every session from a clean
  commit, the AI changes files, you read the diff, keep what is right and
  throw away the rest with one click.

## 3. Thor (VFPX) and FoxBin2Prg (Fernando D. Bozzo)

- **Thor** — the IDE tool manager (VFPX/Thor). Install it, then from Thor's
  menu install **FoxBin2Prg** (fdbozzo/foxbin2prg).
- Convert your project to text once:
  `DO <path>\foxbin2prg.prg WITH "<your project>.pjx", "*"` writes a text twin
  beside each binary file (`.scx` → `.sc2`, `.vcx` → `.vc2`, `.frx` → `.fr2`,
  `.mnx` → `.mn2`, `.pjx` → `.pj2`). Commit the twins.
- Tell the kit's tools where it is:
  `setx VFPKIT_FOXBIN2PRG "<full path of foxbin2prg.prg>"`

  **Why:** an AI cannot use the Form Designer. It reads and edits the `.sc2`
  text, and FoxBin2Prg builds the `.scx` back from it. The twins also make
  your forms reviewable in a diff for the first time.

## 4. PowerShell (already in Windows)

- Windows PowerShell 5.1 is built in. Nothing to install.
- If Windows refuses scripts ("running scripts is disabled"), run them as
  `powershell -NoProfile -ExecutionPolicy Bypass -File <script>` — that
  changes no setting.

  **Why:** PowerShell is the glue: it starts VFP through COM, runs `sqlcmd`,
  reads the results, and stops a VFP that hangs.

## 5. SQL Server tools (if your application uses SQL Server)

- **ODBC Driver 17 or 18 for SQL Server** — VFP is 32-bit, so the 32-bit
  driver must be there (the installer puts both).
- **sqlcmd** — comes with the "Microsoft Command Line Utilities for SQL
  Server", and with SQL Server itself.
- A **local SQL Server** (Developer or Express edition) holding a copy of a
  database to test on. Never let the AI practise on a live database.

  **Why:** the AI can then *ask the data* instead of guessing:
  `sqlcmd -S . -E -C -Q "select ..."`. Reading the data has found defects
  that code review missed.

## 6. The AI agent

- **Claude Code** — its extension in VS Code, Google Antigravity or Cursor
  (from the editor's Extensions view; Antigravity and Cursor install from
  Open VSX), and optionally the `claude` command for a terminal. A paid
  plan is needed. Step by step: docs/00, Steps 6–7.
- Any agent that can run PowerShell and edit files will work with this kit;
  the names `CLAUDE.md` and `.claude/skills/` are Claude Code's.

## 7. Optional but useful

- **VS Code** (or a fork) with a Visual FoxPro language extension — for
  reading `.prg` / `.sc2` with colours while the AI works.
- **GoFish** (VFPX, through Thor) — code search inside forms and class
  libraries, for you.
- A **git GUI** (SourceTree, GitHub Desktop, VS Code's own) — reviewing the
  AI's diff hunk by hunk is much easier there.

## Check it

```
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\check-env.ps1 -StartVfp
```

It prints `OK`, `WARN` or `MISSING` for each item, with what to do, and with
`-StartVfp` it starts one hidden VFP through COM and closes it again. Exit
code 0 means nothing is missing.
