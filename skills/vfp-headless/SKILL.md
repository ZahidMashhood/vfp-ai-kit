---
name: vfp-headless
description: Running Visual FoxPro headlessly through COM (VisualFoxPro.Application) from PowerShell to compile, run probes, open forms NOSHOW, take screenshots and build the project - with a watchdog, ON ERROR to a file, and no dialogs. Use it whenever you need to check VFP code by running it rather than reading it, when a headless run hangs, or when writing a probe.
---

# Running VFP headless

Read the kit's `docs/04-headless-vfp.md` (or the project's `docs/ai/tooling.md`).
The rules:

1. **Every run through `Tools\Kit\run-vfp.ps1 -Cmd "do <prg>" -TimeoutSec n`**
   — it has a watchdog and stops only the VFP it started. Never stop other
   `vfp9` processes: one is the developer's.
2. **Write a `.prg` in `.scratch\`**, results to a file with `STRTOFILE()`,
   one `PASS` / `FAIL` line per check and `DONE` at the end. Delete the result
   file before the run.
3. **`ON ERROR` first**, writing to the result file through a PUBLIC variable
   or `#DEFINE` — never a LOCAL or LPARAMETER (the handler runs in the failing
   routine's scope).
4. **No dialogs:** `SET SAFETY OFF`; stub the app's message routine; never
   `CLEAR ALL`. If it hangs anyway: `Tools\Kit\vfpwindows.ps1` names the dialog.
5. **A control** in every probe: a check that must come out the other way.
6. **One headless VFP at a time.**
7. Read-only, or a throw-away copy of the data. Never a live database.

A probe that proved useful is kept in `Tools\<Subject>\` and committed.
