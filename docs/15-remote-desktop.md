# 15. Running a VFP app over Remote Desktop and RD Web

Many VFP applications now run on a Windows Server with Remote Desktop
Services (RDS): the users work on the server, through the Remote Desktop app
or a web browser. The app has no way to tell where the user's printer and
disk are, unless you tell it. This chapter is what works in a production RDS
deployment of a VFP 9 application (printing, file downloads and uploads, a
weighbridge on a COM port), what Microsoft documents, and the traps measured
on the way.

Status words: **production** = in daily use on a live RDS server;
**measured** = a probe on a test machine; **Microsoft** = the documentation
cited below; **not checked** = open.

## The two ways in

| | the Remote Desktop app, from an `.rdp` file (RemoteApp) | the RD Web HTML5 client (a browser) |
|---|---|---|
| **Printers** | the user's own printers are in the print list (production) | **one** printer, `Remote Desktop Virtual Printer`: a print to it becomes a PDF that the browser downloads (production; Microsoft: "PDF printing only") |
| **Files to the user** | a folder on a redirected drive: `\\tsclient\C\…` (production) | `\\tsclient\Remote Desktop Virtual Drive\Downloads\`: a file copied there is downloaded by the browser (production) |
| **Files from the user** | the same redirected drive (the code in production; uploads not reported on their own) | `\\tsclient\Remote Desktop Virtual Drive\Uploads\`: the files the user uploaded in the web client's panel (Microsoft: "Limited to uploading and downloading files through a web browser") |
| **COM ports** (scales, weighbridges) | yes, when the `.rdp` file has `redirectcomports:i:1` — a weighbridge read through `MSCOMM32.OCX` on the server works this way (production) | no (Microsoft: serial ❌) |
| **Clipboard** | yes | text only (Microsoft) |
| **Client computer name** | the user's PC | blank (measured on a production server) |

Microsoft's table, from [Compare Remote Desktop client features](https://learn.microsoft.com/en-us/previous-versions/remote-desktop-client/compare-remote-desktop-clients)
(page dated 2026-05-08, same for Remote Desktop Services and Azure Virtual
Desktop):

| | Windows (MSTSC / MSI) | Windows (Store app) | Web browser |
|---|---|---|---|
| Printers | ✅ | ❌ | ✅ PDF printing only |
| Local drive / storage | ✅ | ❌ | ✅ upload and download through the browser |
| Serial (COM) ports | ✅ | ❌ | ❌ |
| USB | ✅ | ❌ | ❌ |
| Scanners | ✅ (USB, low-level only; TWAIN not supported) | ❌ | ❌ |
| Smart cards | ✅ | ❌ | ❌ |
| Clipboard both ways | ✅ | ✅ | ✅ text only |

Read it before you promise a user a feature: **a user on the Windows Store
Remote Desktop app has no printers, no drives and no COM ports**, whatever
your `.rdp` file says. The server must allow each redirection too
(Microsoft: "needs to be enabled by an administrator").

## Know which way the user came in

Everything below depends on it, so find out once at start-up and keep it in
one object. [tools/rdpinfo.prg](../tools/rdpinfo.prg) is a complete version
(pure VFP + Win32):

```foxpro
loInfo = RdpInfo()
* loInfo.cWay       "Console", "RDP" or "RDP Web"
* loInfo.cDownload  a folder: a file copied there reaches the user
* loInfo.cUpload    the folder the user's files come in through
* loInfo.cClient    the client PC's name (blank for the web client)
```

How it decides:

1. **A remote session?** `GETENV("SESSIONNAME")` is `Console` or
   `RDP-Tcp#<n>` — but it can be missing (an elevated process, or one started
   as a COM server), so fall back to `GetSystemMetrics(SM_REMOTESESSION)`
   (`0x1000`), which is not zero in a remote session.
2. **The web client?** Any one of: the folder
   `\\tsclient\Remote Desktop Virtual Drive\` exists; the printer
   `Remote Desktop Virtual Printer` is in `APRINTERS()`; the client name from
   `WTSQuerySessionInformation(…, WTSClientName = 10, …)` is blank. The first
   two need the user to have allowed drive or printer redirection when
   connecting; the third does not — which is why there are three.
   **Ask about the client name only after step 1:** on the console it is
   blank too (measured).
3. **Otherwise the Remote Desktop app:** the first of `\\tsclient\C` …
   `\\tsclient\H` that exists is the user's own drive; make your
   `DownloadFiles\` and `UploadFiles\` folders there.

Do not keep the client name for the whole session: a user can reconnect from
another PC while the app stays open. Ask when you need it.

## Sending a file to the user

One routine for every file the app makes for the user — reports saved as
PDF, Excel exports, attachments opened:

```foxpro
procedure SendToUser(tcFile)
   * tcFile was written on the server (in TEMP). Copy it to the user, then delete it.
   local lcDest
   if empty(goRdp.cDownload)              && console: leave it where it is
      return tcFile
   endif
   if !directory(goRdp.cDownload)
      md (goRdp.cDownload)                && Remote Desktop app: DownloadFiles\ on the user's drive
   endif
   lcDest = goRdp.cDownload + justfname(tcFile)
   copy file (tcFile) to (lcDest)
   erase (tcFile)
   return lcDest
endproc
```

- **Do not open the file on the server** in an RDP session: Excel or the PDF
  reader would start on the server, not on the user's PC. Turn off any
  "open after saving" option when `cWay` is not `Console`.
- **Name files so they do not collide:** the browser keeps every download;
  add the time (`TTOC(DATETIME(), 1)`).
- **FoxyPreviewer** can do this for every report (production): when in an RDP
  session, set `lAutoSave = .T.`, `cOutputPath` to the user's TEMP and
  `cAfterSavePRG` to your copy routine. For a user who is not a Windows
  administrator, lock the output path and hide the buttons that would open
  a viewer on the server: `cLockedProps = "cOutputPath,lOpenViewer,lShowShareBtn,lShowCaptureBtn"`,
  `lOpenViewer = .F.`, `lShowShareBtn = .F.`, `lShowCaptureBtn = .F.` — and
  set them back for the next user, since one app session can serve users with
  different rights. (FoxyPreviewer 3.x is commercial: docs/14.)
- **Printing on the web client needs nothing from you:** the PDF virtual
  printer does it. Do not hide the print button.

## Getting a file from the user

Point the file dialog at the upload folder (`SET DEFAULT TO` it, then
`GETFILE()` / `GETPICT()`), and copy the chosen file to TEMP before you use
it, so the rest of the code never reads across the network.

**Trap (measured, VFP 9 SP2):** `STRTOFILE(cText, cFolder)` — a folder path
ending in `\` instead of a file name — **returns 0 and raises no error**. A
copy written that way silently never happens. Always give the full name:

```foxpro
lcLocal = addbs(lcTemp) + justfname(lcChosen)
if strtofile(filetostr(lcChosen), lcLocal) = 0      && 0 = nothing written: check it
   * handle the failure
endif
```

## COM ports: scales and weighbridges

- The device is on the user's PC; the app on the server. The Remote Desktop
  app maps the PC's COM ports into the session when the `.rdp` file has
  `redirectcomports:i:1` (production). The server's own deployment setting
  can say `:0` and the file still wins for the users who start from it — so
  hand those users the `.rdp` file, not the web link.
- Whether the port keeps its number (`COM3` on the PC as `COM3` in the
  session) was not checked: look in the session's Device Manager, and test
  from the user's own PC.
- The web client has no COM ports (Microsoft). A weighbridge user must use
  the Remote Desktop app.
- Register the OCX (`MSCOMM32.OCX`, 32-bit) on the **server**, not the PC.
- Test the port with a small standalone program first (open, read lines,
  show them): it separates "the port does not arrive" from "the app parses
  the scale wrong".

## TEMP, the current folder and other users

On an RDS server many users share one Windows and one program folder.

- **The current folder is shared by everyone.** A file the app writes with no
  folder (`tmp_file`, `SYS(2015) + ".frx"`) lands in the start folder, next to
  every other user's. Write temporary files to `ADDBS(SYS(2023))` — the
  user's TEMP — and nowhere else (production: dozens of leftover report copies
  found in start folders before this was fixed).
- **TEMP can be per session.** With the RDS setting "temporary folder per
  session", Windows adds the session number below the user's TEMP, and deletes
  it at log-off. Anything you cache there (a view DBC, a local copy of
  tables) is rebuilt at every log-in — design for that, and for one user
  having **two sessions at once** (two browser tabs): a file opened
  `EXCLUSIVE` in a per-user folder collides with itself.
- **TEMP may be small.** A RAM disk for TEMP is fast but shared by every user;
  when it fills, VFP fails on writes. Clean up what you create.
- **A user name can hold a space,** so TEMP paths can too: quote every path
  in a macro (`REPORT FORM "&lcRpt"`, or better a name expression
  `REPORT FORM (lcRpt)`).
- **Do not ask for the user's desktop or documents folder** for output: they
  are on the server, where the user cannot see them.

## Logging who and where

In the log, record the Windows user, `cWay` and the client name with each
log-in. "It fails for one user" is often "it fails on the web client" or "it
fails from one PC", and a log that says which saves a remote session to find
out.

## Checklist for a new RDS deployment

Each line: one user, one try, and look at the result on the **user's** PC.

- [ ] Remote Desktop app: print a report to the user's own printer.
- [ ] Web client: print the same report; a PDF downloads in the browser.
- [ ] Both: export to Excel / save a PDF; the file arrives on the user's PC.
- [ ] Both: attach a file from the user's PC; it opens in the app.
- [ ] Remote Desktop app: the COM device reads (if you have one).
- [ ] Two sessions of the same user at once: both log in, both print.
- [ ] A user name with a space: a report runs.
- [ ] After a day of use: nothing new in the program's start folder.
- [ ] The log shows `RDP` / `RDP Web` and the client name correctly.
