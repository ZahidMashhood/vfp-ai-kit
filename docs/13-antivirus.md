# 13. Antivirus and PowerShell

The AI's tools are PowerShell scripts that start VFP, write files and copy
programs: exactly what antivirus software watches for. On a company PC with an
endpoint product (Symantec, Trend Micro, Sophos, CrowdStrike…) beside
Windows Defender, expect some friction. This chapter is what was **measured**
on such machines, and how to tell antivirus trouble from a bug.

## How it shows

Antivirus rarely says anything. The signs are:

| you see | likely cause |
|---|---|
| a script stops, **0 % CPU**, forever, in the middle of writing files | the antivirus holds the PowerShell process |
| "being used by another process" / "locked" on a file nobody uses | the antivirus is scanning it — usually just after it was written or copied |
| a script that worked yesterday is refused, or a file disappears after download | blocked or quarantined — look in the antivirus log |
| "running scripts is disabled on this system" | not antivirus: Windows execution policy (below) |

**First check: is it the code or the scanner?** Run the same step another
way — `cmd.exe` instead of PowerShell, one file instead of fifty. If that
works, it is the scanner, not your code. That is the control from
docs/03, applied to the machine.

## What was measured

**Symantec Endpoint Protection held PowerShell on repeated quick writes.**
At about the 5th quick file write in one process, the process sat idle
(0 CPU, main thread in a kernel wait) inside a plain
`[IO.File]::WriteAllBytes` and **never returned** — in a hidden process, a
background job or the shell alike. `cmd.exe` making the same copies was not
held. A folder exception for the work folder, even with scan type "All", did
**not** help: it watches what `powershell.exe` does, not the folder. Not
every loop is held: a script copying 623 files with `Copy-Item` and a zip ran
through the same day. What worked: **run such a probe one part per fresh
`powershell` process**, let `cmd` do the output redirection, and give each
part a time limit, so a held part is reported instead of hanging the session.

**Trend Micro Apex One re-scanned files on open.** An exclusive *read-write*
open of a 13 MB EXE started a new scan, so a "is it locked?" check every 2 s
found the file locked for 16 s (a fresh copy: 40 s) — with nobody using it.
Even a plain read (an MD5 check, VFP's `AGETFILEVERSION`) started a scan.
What worked: test a lock with a **read-only** exclusive open, and ask up to
5 times, 2 s apart, before calling a file "in use".

**PowerShell file cmdlets lost data under the scanner.** `Add-Content` lost
25 of 300 log lines ("Stream was not readable"); `[IO.File]::AppendAllText`
lost 0 of 300. `Compress-Archive` opens each file with no sharing and failed
"being used by another process" on a folder just copied; adding the files to
the zip one at a time (`[IO.Compression.ZipFileExtensions]::CreateEntryFromFile`)
worked.

**The antivirus starts processes too.** A script that stopped "every process
started since I began" caught the antivirus agent's own window process.
Its stop was refused — but it was not the script's to stop. **Find your own
processes by name and by the list taken before you started** (that is what
`run-vfp.ps1` does for `vfp9`), never "everything new".

## Execution policy is not antivirus

"Running scripts is disabled on this system" is Windows' execution policy.
Without changing any setting, run a script as:

```
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\check-env.ps1
```

or once per window: `Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass`.
An agent's own shell often bypasses the policy, so its tests pass while the
same script fails in *your* window — test the command you will tell a user to
type.

## What to ask your IT department for

If the scanner gets in the way often, ask for an exception — and be specific:

- the **project folder** and the **scratch folder** (for file scans), and
- the **processes**: `powershell.exe` started by your agent, `vfp9.exe`,
  `sqlcmd.exe`, `git.exe` — process exceptions are what helped where folder
  exceptions did not.

Do **not** turn the antivirus off, and do not ask the AI to find a way
around it. If a company policy blocks a tool, that is a decision for the
people who own the policy.

## Not measured

- **Script scanning (AMSI):** scripts that call Windows APIs through
  `Add-Type` with `DllImport` (e.g. `vfpwindows.ps1`) are the kind some
  products flag. It was not flagged on the machines the kit was tested on.
- **Unsigned DLLs and FLLs** shipped with an application — not measured.
- **Servers** (Remote Desktop, file servers) usually have stricter settings
  than a developer's PC; test a tool there before relying on it.

If you meet one of these, add what you measured to this chapter.
