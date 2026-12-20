# 0. Quick start — from an empty PC to your first AI task

One afternoon, step by step. Each step ends with **a check you can see**.
If a check fails, stop and fix it before the next step; the chapter named in
the step explains more.

You need: Windows 10 or 11, Visual FoxPro 9, your application's source code,
and a **paid** Claude plan (Pro, Max, Team, Enterprise) or an Anthropic
Console account — the free claude.ai plan does not include Claude Code.

---

## Part A — the machine (about an hour)

### Step 1. Make a work folder on a data drive

Use `D:\Work\` (any drive that is not Windows' own C:). A Windows
reinstall wipes C:; D: survives.

**Check:** `D:\Work\` exists.

### Step 2. Visual FoxPro 9 SP2 + Hotfix 3, and its COM server

1. Install VFP 9, SP2 and Hotfix 3 (VFPX repository `VFP9SP2Hotfix3`).
   In VFP's Command window, `? VERSION(4)` must print `09.00.0000.7423`.
2. Open **Command Prompt as administrator** and run once:

   ```
   "C:\Program Files (x86)\Microsoft Visual FoxPro 9\vfp9.exe" /regserver
   ```

**Check:** no error message. (Step 9 tests it properly.) More: docs/01 §1.

### Step 3. Git for Windows

1. Download from git-scm.com and install with the default choices.
   It also installs **Git Bash**, which Claude Code uses when it is there.
2. Open a new PowerShell window and tell git who you are:

   ```
   git config --global user.name "Your Name"
   git config --global user.email "you@example.com"
   ```

   This name and e-mail go into every commit — and become public if you ever
   publish the repository.

**Check:** `git --version` prints a version.

### Step 4. Thor and FoxBin2Prg

1. Install **Thor** (VFPX/Thor). In VFP: **Thor > Check for updates**, and
   install **FoxBin2Prg** (Fernando D. Bozzo, fdbozzo/foxbin2prg; Thor
   installs it for you).
2. Tell the kit where `foxbin2prg.prg` is (under Thor's
   `Tools\Components\FoxBin2PRG\`). You need not find it yourself: Step 9's
   check finds it and prints the exact line to paste into PowerShell:

   ```
   setx VFPKIT_FOXBIN2PRG "<the path it found>\foxbin2prg.prg"
   ```

   `setx` reaches only programs started **after** it: open a new PowerShell
   window, and restart VFP.

**Check:** in a new PowerShell window, `$env:VFPKIT_FOXBIN2PRG` prints the
path. More: docs/01 §3, docs/05.

### Step 5. SQL Server tools — only if your data is in SQL Server

Install **ODBC Driver 17 or 18 for SQL Server** and the **SQL Server command
line utilities** (`sqlcmd`). For testing, a local SQL Server Developer or
Express with a **copy** of your database.

**Check:** `sqlcmd -S . -E -C -Q "select @@version"` prints a version.
DBF data instead? Skip this step; read docs/10 at Step 13.

### Step 6. An editor with Claude Code in it

Pick one. All three are built on VS Code and look nearly the same.

| editor | where | the Claude Code extension |
|---|---|---|
| **VS Code** | code.visualstudio.com | Extensions view (`Ctrl+Shift+X`) → search **Claude Code** → publisher **Anthropic** (`anthropic.claude-code`) → Install |
| **Google Antigravity** | Google's Antigravity site | the same search; Antigravity installs from **Open VSX**, where the extension is published (checked 2026-12-20: version 2.1.353) |
| **Cursor** (or another VS Code fork) | its own site | the same search, or Open VSX |

Then, in the same Extensions view, install **PowerShell** (Microsoft) — it
lets you read and run the kit's scripts with colours.

**For `.prg` colours:** VS Code's marketplace has Visual FoxPro language
extensions. Open VSX had **none** when searched on 2026-12-20, so in
Antigravity or Cursor `.prg` files show as plain text unless you install a
`.vsix` file by hand (**Extensions: Install from VSIX…**; not tested here).
The AI does not need the colours — you do.

**Check:** the Claude icon (an orange starburst) appears at the top right of
an open file. Click it, choose **Claude.ai subscription** (or Anthropic
Console) and sign in in the browser. Type `hello` and press Enter: Claude
answers.

The extension carries its own copy of Claude Code; you do **not** need
anything else to chat.

### Step 7. Claude Code in the terminal — optional

Only if you also want the `claude` command in a terminal window. In
PowerShell (no administrator needed):

```
irm https://claude.ai/install.ps1 | iex
```

(Or `winget install Anthropic.ClaudeCode`.) Open a **new** window.

**Check:** `claude --version` prints a version followed by `(Claude Code)`.
Not found? The program is `%USERPROFILE%\.local\bin\claude.exe` — add that
folder to your user PATH. `claude doctor` checks the installation.

### Step 8. Get the kit

Download the kit (the green **Code** button → **Download ZIP**, or
`git clone`) and unzip it to `D:\Work\vfp-ai-kit\`.

### Step 9. Check the whole machine

In PowerShell:

```
cd D:\Work\vfp-ai-kit
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\check-env.ps1 -StartVfp
```

**Check:** the line `VFP through COM   started, version(4) = 09.00.0000.7423`,
and at the end `Nothing missing.` A `MISSING` line says what to install; a
`WARN` says what to change (for example `core.autocrlf` — harmless once the
project has the `.gitattributes` of Step 10); `INFO` lines are for you only.
`-ExecutionPolicy Bypass` changes no Windows setting; it only lets this one
script run. If PowerShell stops or a file is "in use": docs/13 (antivirus).

---

## Part B — your project (about an hour)

### Step 10. Put a copy of your application under git

Work on a **copy** of the source, not the folder users run from:

1. Copy the source to `D:\Work\MyApp\`.
2. Copy the kit's `templates\gitattributes` to `D:\Work\MyApp\.gitattributes`
   and `templates\gitignore` to `.gitignore` (note the dot). Open
   `.gitignore` and add your own password and data files.
3. In PowerShell:

   ```
   cd D:\Work\MyApp
   git init
   git add -A
   git status
   ```

   Read the list. **No passwords, no live data, no `.exe` builds** — and no
   password written inside the code (docs/11, "Passwords written in the
   source"). Fix
   `.gitignore` until it is right, then:

   ```
   git commit -m "Source as it was"
   ```

**Check:** `git status` says "nothing to commit, working tree clean".

### Step 11. Make the text twins of forms, classes and reports

In VFP:

```
DO "<the path from Step 4>\foxbin2prg.prg" WITH "D:\Work\MyApp\MyApp.pjx", "*"
```

It writes a text twin beside every file of the project: `.pj2` for the
project, `.sc2` beside every `.scx`, `.vc2` beside `.vcx`, `.fr2` beside
`.frx` (tried 2026-12-20 on a small test project: `.pj2` and `.sc2` made). Commit them: `git add -A`, `git commit -m "Text twins (FoxBin2Prg)"`.

**Check:** a `.sc2` opens in the editor as readable text. More: docs/05.

### Step 12. Give the AI its instructions and tools

Copy from the kit into your project:

| from the kit | to your project | then |
|---|---|---|
| `templates\CLAUDE.md` | `CLAUDE.md` (project root) | replace every `<...>`; delete what does not apply |
| `templates\docs-ai\*` | `docs\ai\` | |
| `docs\07-vfp-traps.md` | `docs\ai\vfp-traps.md` | add your own traps as you find them |
| `docs\05-forms-as-text.md` | `docs\ai\forms.md` | |
| `tools\*` | `Tools\Kit\` | |
| `skills\*` | `.claude\skills\` (note the dot) | |
| `templates\global-CLAUDE.md` | `%USERPROFILE%\.claude\CLAUDE.md` | your personal rules, all projects; keep a copy in `docs\ai\global-instructions-backup.md` |

`CLAUDE.md` is the most important file in the kit: the AI reads it at the
start of every session. Keep it to one or two screens. Claude Code's own
`/init` command can also draft one — run it **after** copying the template,
and it suggests additions instead of overwriting.

Commit: `git add -A`, `git commit -m "AI instructions, docs and tools"`.

### Step 13. Your data, read-only

- **SQL Server:** read docs/06 and docs/11 (passwords) and fill in the
  database section of `CLAUDE.md` — a **copy** of the database, never live.
- **DBF tables:** read docs/10, copy the data to `D:\Work\MyAppData\`, and
  name that folder in `CLAUDE.md`.

---

## Part C — the first session (half an hour)

### Step 14. Open the project and choose how much the AI may do

Open `D:\Work\MyApp` as the folder in your editor (**File > Open Folder**),
then the Claude panel.

Claude Code has **permission modes**. For your first days choose **Manual**
(it asks before each file change and each command) or **Plan** (it reads and
proposes, changes nothing) — you see everything it does and learn what it
needs. Recent versions start in **auto** mode, where a background check
approves actions instead of you; switch away from it until you trust your
setup. In the terminal `Shift+Tab` cycles the modes; in the panel the mode is
shown with the prompt box. When it asks for the same safe command again and
again, answer "Yes, and don't ask again".

### Step 15. Three first prompts

1. **Does it know your project?**

   > Read CLAUDE.md and docs/ai. Tell me in ten lines what this project is and how you would run it. Don't change anything.

   Correct what it gets wrong **in `CLAUDE.md`**, not only in the chat.

2. **Can it run VFP?**

   > Run Tools\Kit\example-probe\bufferprobe.ps1 and show me the result file.

   **Check:** two `PASS` lines and `PROBE PASSED`. The AI has just started VFP, run a program
   and read the result by itself. That is what the rest of the kit builds on.

3. **A small real task, analysis first:**

   > The <screen> shows <wrong thing>. Find the cause. Don't change anything yet.

   Then: "Fix it", read the diff in your git tool, test it yourself in VFP,
   and commit.

### Step 16. End every session the same way

- [ ] Ask: "Update docs/ai/open-items.md with what we did and what is left."
- [ ] Read the diff; keep what is right; commit with a message that says what
      and why.
- [ ] **Push** to a remote (GitHub, GitLab, Azure DevOps, your server) — then
      a dead PC costs nothing.

From here, docs/03 is the daily routine and docs/07 the traps. Read the rest
of the kit when a task needs it: forms (05), reports (12), Remote Desktop
(15), libraries (14).

## Sources

Claude Code facts (plans, install commands, the extension, permission modes,
`/init`) are from Anthropic's documentation, read 2026-12-20:
code.claude.com/docs/en/setup, /quickstart, /vs-code, /permission-modes,
/memory. Check there when something has changed. The Open VSX facts were
checked on open-vsx.org the same day; Antigravity installing the extension
from Open VSX was seen on one PC (Antigravity IDE 1.1.3).
