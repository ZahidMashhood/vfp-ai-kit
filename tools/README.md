# tools

Copy this folder into your project as `Tools\Kit\`. All are PowerShell 5.1
scripts; the top of each says what it does, how to run it, and whether it
writes anything. If Windows refuses scripts, run them as
`powershell -NoProfile -ExecutionPolicy Bypass -File <script> <args>`.

| script | what it does | writes |
|---|---|---|
| `check-env.ps1` | is the machine ready: VFP COM server, git, FoxBin2Prg, sqlcmd, 32-bit ODBC driver, the agent | nothing |
| `run-vfp.ps1` | runs one VFP command in a hidden VFP with a watchdog; stops only the VFP it started | nothing itself |
| `vfpwindows.ps1` | what a hung VFP is waiting on: every window of every `vfp9`, hidden or not | nothing |
| `formbuild.ps1` | `-Mode Check`: does a `.sc2` match its `.scx`? `-Mode Build`: `.sc2` → `.scx`, compile, round trip; also reports (`.fr2`) and `.prg` compile | Build: the form in place |
| `sc2edit.ps1` | exact text replacements in a cp1252 CRLF file; each old text must occur once, or nothing is written | the file |
| `keepblanks.ps1` | gives back the trailing blanks an edit tool stripped from unchanged lines | the file |
| `crlf.ps1` | LF → CRLF for a VFP text file a tool wrote with LF | the file |
| `dbfquery.ps1` | one VFP `SELECT` on DBF data (a copy!), printed as CSV; refuses anything else; tables opened shared | nothing |
| `reportshot.ps1` + `.prg` | renders a report in a hidden VFP: pages as PNG, every text drawn with its position | its output folder |
| `check-libraries.ps1` | asks GitHub about every repository `docs/14-community-libraries.md` links to: gone, moved, archived, a fork, newer than the page, licence changed | nothing |
| `rdpinfo.prg` | VFP code, for your app: console, Remote Desktop app or RD Web client, and the folders a file goes to and comes from the user (docs/15) | nothing (a result file when given one) |
| `git-stage-block.ps1` | stages one block of a file that also holds other uncommitted changes | the git index |
| `example-probe\` | a complete probe (`.prg` + `.ps1`) that needs no database | one result file in `.scratch\` |

**Where the output goes:** `formbuild`, `dbfquery`, `reportshot` and the
example probe write into the project's **`.scratch\`** folder (the git top
folder the tools sit in) — on the project's drive, so it survives a reboot,
and git-ignored (`templates/gitignore`). Outside a git repository they fall
back to `%TEMP%`. Nothing else in `.scratch\` is touched.

`formbuild.ps1` needs FoxBin2Prg: pass `-FoxBin2Prg <path>` or set
`VFPKIT_FOXBIN2PRG` once (`check-env.ps1` prints the command).

## Tested

On VFP 9 SP2 (7423), Windows 11, PowerShell 5.1, git 2.51, FoxBin2Prg 1.21:

- `check-env.ps1`: all items found; a wrong FoxBin2Prg path → MISSING, exit 1.
- `run-vfp.ps1`: a command that waits forever was stopped by the watchdog
  after the timeout; no VFP left running.
- `example-probe`: PASS on both checks, control included.
- `formbuild.ps1` + `sc2edit.ps1` on a demo form in a throw-away repo: Check
  OK; an edit (caption, a new Click method) built, compiled, round trip
  identical, and the built form ran (caption changed, Click released it);
  a control edit with an `IF` and no `ENDIF` → FAIL with the `.err` naming the
  line. Two first attempts failed the round trip, rightly (see docs/05).
- `keepblanks.ps1`: a stripped edit of 5 lines came back to the 1 real change.
- `dbfquery.ps1` on a test table: quotes in data and query, deleted rows
  hidden, wrong column → ERROR 1806, a DELETE refused; with the table held
  shared by another VFP it read normally, held exclusive → ERROR 1705 in 3 s.
- `reportshot.ps1` on a quick report: an A4 page 1588 x 2246 px and every
  text listed; the control `-NoDpiAware` gave the known quarter page
  (398 x 562) on a display scaled to 150 %. The PNG showed a date cut to
  `12/20/…` that the text list gave whole — look at the page.

- `check-libraries.ps1`: the page's atlopes and FoxBarcode rows → ok; a
  control page → NOT FOUND for a made-up repo, NEWER and LICENCE for a wrong
  date and licence, FORK (with its source) for a fork, QUIET for a repo with
  no push since 2018. The first control run caught a fault in the script
  itself (an em dash read in the wrong code page, docs/04).
  The whole page, 2026-12-20 (in parts, for the 60-an-hour limit): 64 links,
  nothing to look at; QUIET for 10 finished tools. Forks: a fork is now
  compared with its source — commits of its own → a note (VFPX/GoFish 312
  ahead, VFPX/DynamicForms 4), none → FORK. The first fork rule (pushed
  later than the source) passed the control wrongly; the control itself was
  wrong too: vfp9/FoxUnit has 3 commits of its own (a Chinese README). New
  controls RickStrahl/Log4VFP and fdbozzo/VFPRuntimeInstallers → FORK,
  nothing of its own. One row alone now counts as "1 checked" (it printed
  " checked": in PowerShell 5.1 a single result is not an array).

- `rdpinfo.prg` on a console session only: `Console`, no folders; its parts
  alone: session name `Console`, client name blank (so blank means the web
  client only inside a remote session), a made-up printer not found, a real
  one found. **Not run inside a Remote Desktop session from the kit** — the
  same tests run in a production app (docs/15).

Not tested in the kit yet: `git-stage-block.ps1` and `crlf.ps1` (used for
months in the project they come from, unchanged here apart from the comments
at the top).
