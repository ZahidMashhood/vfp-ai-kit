# 4. Let the AI run VFP itself

This is the most important chapter. An AI that can only *read* VFP code
guesses; an AI that can *run* it measures. Most bugs this kit's author found
with AI were found by running code, not by reading it.

## How: VFP as a COM server

VFP 9 registers itself as `VisualFoxPro.Application`. From PowerShell:

```powershell
$vfp = New-Object -ComObject VisualFoxPro.Application
$vfp.DoCmd("cd D:\Work\MyApp")          # DoCmd runs ONE command
$vfp.Eval("version(4)")                 # Eval returns a value
$vfp.DoCmd("quit")                      # always ends with an RPC error - expected
```

`DoCmd` takes one command, no loops. So for anything real:

1. the AI writes a `.prg` to `.scratch\`,
2. runs it with `DoCmd("do <path>")`,
3. the `.prg` writes its results to a file with `STRTOFILE()`,
4. PowerShell reads the file.

`tools\run-vfp.ps1 -Cmd "do <path>" -TimeoutSec 120` does steps 2 and the
clean-up, with a watchdog (below).

## The four rules of a headless run

### 1. Every run has a watchdog

A hidden VFP that shows a dialog waits for a click that never comes, and the
whole session hangs. `run-vfp.ps1` starts a timer; when it fires, it stops
**only the VFP it started**. It notes the `vfp9` processes that existed before,
so your own VFP — open with your work in it — is never touched.

"`The remote procedure call failed`" after the timeout means the watchdog
fired: the run hung on something.

### 2. Every probe has an `ON ERROR` that writes to its result file

An unhandled error shows VFP's Program Error dialog: a hang. So the first
lines of every probe are:

```foxpro
public gcOut
gcOut = m.tcOut
on error =strtofile("ERROR " + transform(error()) + " " + message() + " @" + ;
   program() + ":" + transform(lineno()) + chr(13) + chr(10), gcOut, 1)
```

Two traps inside this rule:

- **The `ON ERROR` expression runs in the scope of the routine that failed**,
  not the probe's. A `LOCAL` of the probe is invisible there, the handler
  itself errors — and *that* raises the dialog. Use a `PUBLIC` (as above) or
  a `#DEFINE` for the path. `LPARAMETERS` count as locals too.
- **Delete the result file before the run.** A run that dies early leaves the
  previous result in place, and it reads as a fresh one.

### 3. Avoid every dialog

What waits for a click in a headless run:

| cause | what to do |
|---|---|
| `MESSAGEBOX`, `WAIT WINDOW` without `TIMEOUT`, a modal form | test the logic in a routine of its own; stand in for your app's message routine (put a stub `.prg` first in `SET PROCEDURE`) |
| `COPY FILE` / `SAVE AS` onto an existing file | `SET SAFETY OFF` |
| `REPLACE` / `BROWSE` with no table open | VFP opens a file dialog — select the alias first |
| `COMPILE` of a file with errors | the `.ERR` is written first; still a usable result |
| a missing variable after `?` in `SQLEXEC` text | VFP asks for its value: see docs/06 |
| `CLEAR ALL` | tears down the COM session itself: the run never returns |

When a run hangs anyway, **`tools\vfpwindows.ps1`** lists the windows of every
`vfp9` process, hidden or not: the dialog's caption names it, and a hidden
child window names the program that was running. Run it while the watchdog
is still waiting.

### 4. One run at a time

Two headless VFPs at once have given COM errors (`80080005`) and runs that
wrote nothing. Chain probes in one script instead of starting them in
parallel.

## The probe: a check you can run again

A **probe** is a pair — `<name>probe.prg` (the VFP side) and
`<name>probe.ps1` (runs it, reads the result, sets the exit code). It:

- prints one `PASS` / `FAIL` line per check, and `DONE` at the end;
- runs **read-only, or on a throw-away copy** of the data — never on live data;
- has a **control**: a check that must come out the *other* way (the old code,
  the setting switched off). If the control passes too, the probe is blind.

A working example that needs no database:
[tools/example-probe/](../tools/example-probe/) measures that a `SELECT`
misses unsaved rows of a buffered cursor. Run it:

```
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\example-probe\bufferprobe.ps1
```

Keep the probes you write in `Tools\<Subject>\` and commit them. A probe
written for one bug becomes the regression test for it.

## Starting your application headless

Most applications have a start-up program that sets paths, opens a
connection and reads settings. Give the AI a **development bootstrap** that
does the same **without any dialog**: no login form, no splash, no "which
database?" question. Then a probe can do:

```foxpro
cd D:\Work\MyApp
do Programs\devstart        && paths, SET PROCEDURE, connection - no UI
do form Forms\customer name oF noshow
* ... drive oF, check values, write PASS / FAIL ...
```

Things that bit here:

- **Forms that save their own settings** (filters, window size) load them on
  open and write them on close. A headless run logs in as you and changes
  *your* saved settings. Point the settings folder somewhere else for probes.
- **Shared temporary folders.** If your app builds files in `%TEMP%` (a
  database container, caches), a headless VFP and your own VFP can collide.
  Give the probe its own `TEMP`. Note: VFP's `GETENV()` reads the C
  runtime's copy of the environment — `_putenv` from `msvcr71.dll` reaches it,
  `SetEnvironmentVariable` from kernel32 does not (measured).
- **A grid in a `NOSHOW` form never repaints**, so a bound control keeps an old
  value. Check the field, not the control.
- **Click like a mouse does:** `SetFocus` first, then `Click()` — `Valid` and
  `LostFocus` of the control you leave run only then.

## Seeing a form: screenshots

Some faults show only on screen (a blank column, a control off the form, a
wrong colour) — every value check passes them. To take a picture:

- `Graphics.CopyFromScreen` from an agent's shell often gives a **black**
  image: the shell does not see the desktop.
- **`PrintWindow(hwnd, hdc, 2)`** (`PW_RENDERFULLCONTENT`) on `_vfp.HWnd`
  works: make the COM VFP visible, open the form (not `NOSHOW`),
  `DOEVENTS FORCE`, capture, crop to the form.
- `PrintWindow` makes the window repaint itself, which can *hide* a paint
  fault; `BitBlt` from `GetWindowDC` gives the pixels as they are.
- **Report pages to PNG:** `ReportListener.OutputPage(n, file, 104)` on a
  display scaled above 100 % saved only the top-left quarter. Calling
  `SetProcessDPIAware()` (user32) at the start of the run fixed it.

## PowerShell traps met while writing the tools

- **A script saved without a byte-order mark is read in the ANSI code page**
  by Windows PowerShell 5.1. A literal `—` (or any non-ASCII character) in
  the script then never matches the same character read from a UTF-8 file.
  Write such characters by code: `[char]0x2014`.
- **`$PSScriptRoot` is empty in a `param()` default** when the script is
  started with `powershell -File`. Default to `''` and fill it in the body.
- **Piping `powershell -File …` into `Select-Object -First n`** stops the
  child early, and its exit code reads -1 although the script succeeded. Read
  the exit code of a full run.
- **Variable names ignore case**: `$t` and `$T` are one variable.

## Building the project headless

`BUILD PROJECT` finds unresolved names that a plain `COMPILE` does not (an
array parameter read as a function call, for one — docs/07). To check a build
without touching the real project, copy `MyApp.pjx` / `.pjt` to
`_probe.pjx` / `.pjt` **in the same folder** (member paths are relative),
build that, read `_probe.err`, delete the copies.

- **`BUILD EXE` after `BUILD PROJECT` needs `RECOMPILE`.** Without it, the EXE
  step finds nothing to compile, **deletes the `.err`**, and builds an EXE with
  the broken code in it — no error, no file.
- But `RECOMPILE` also rewrites every class library and form in the project:
  expect them as changed in git. Put back what you did not mean to change.
- Test the built EXE as a process (`Start-Process ... -PassThru`), and check it
  is **newer than every source change** before trusting a run.
