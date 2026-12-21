# 14. Community libraries — check here before writing new code

Asked for JSON, CSV, e-mail, barcodes, charts or regular expressions, an AI
will usually write its own VFP code from scratch, and meet the traps of
docs/07 on the way. For most of these needs the VFP community already has a
proven, open-source library. **Look here first; write new code only when
nothing fits.**

This is a short, chosen list — not every VFP project on GitHub. The full
community catalogue is **VFPX**: <https://vfpx.github.io/> and
<https://github.com/VFPX>.

**Checked 2026-12-20** through the GitHub API: each repo exists, is not
archived, and is the original — two exceptions on purpose: VFPX/GoFish and
VFPX/DynamicForms are forks of Matt Slay's repositories, but the VFPX copies
are the kept-up ones (312 and 4 commits ahead of their sources); purpose
confirmed from its README for the less-known ones. "Last change" is the
repo's last push that day; the whole page re-checked the same day with
`tools\check-libraries.ps1`, nothing to look at. Run `tools\check-libraries.ps1` to see today's
state.

## Before you take a library

- **Take it from the original repository** linked here — not from a
  mirror, a bundle of many projects, or a copy on a file-sharing site.
- **Never ship a compiled file (DLL, FLL, EXE) whose source you have not
  seen** and whose origin you cannot name.
- **Read the licence.** "MIT" and "Unlicense" let you use it freely; **GPL**
  asks you to share your own source if you distribute it. "—" below means
  GitHub found no licence file: read the repository (many VFPX projects state
  their terms in the README) before you ship it.
- **Note what it needs**: .NET (through wwDotnetBridge), a third-party DLL,
  or nothing but VFP. A DLL is one more file to deploy — and one more thing an
  antivirus may question (docs/13).
- **Put it in your project's `Libs\`**, commit it, and record the version and
  source in `docs/ai/`. Then probe the part you use before you rely on it.

## Data: JSON, XML, CSV, Excel

| library | what it does | needs | licence | last change |
|---|---|---|---|---|
| [VFPX/nfJson](https://github.com/VFPX/nfJson) | fast JSON read / write: objects, arrays, collections, cursors ↔ JSON | pure VFP | — | 2026-04 |
| [Irwin1985/JSONFox](https://github.com/Irwin1985/JSONFox) | JSON parser and serializer: objects, cursors ↔ JSON, master-detail, XML; one file, or an app on `_Screen.Json`. For big files read its README first: its own test took over 15 minutes for 8 MB in pure VFP, 93 seconds with its optional DLL | pure VFP (optional C# DLL for speed) | MIT | 2026-10 |
| [vespina/json](https://github.com/vespina/json) | another JSON parser and helpers in pure VFP | pure VFP | GPL-3.0 | 2026-12 |
| [VFPX/nfXML](https://github.com/VFPX/nfXML) | parse and write complex XML | pure VFP | — | 2025-04 |
| [atlopes/csv](https://github.com/atlopes/csv) | CSV import / export done properly: quoted fields, multi-line fields, more than 254 columns, headerless files | pure VFP | Unlicense | 2026-12 |
| [ggreen86/XLSX-Workbook-Class](https://github.com/ggreen86/XLSX-Workbook-Class) | read and write real `.xlsx` files with formatting, without Excel installed | pure VFP | — | 2026-08 |
| [VFPX/ExcelXML](https://github.com/VFPX/ExcelXML) | a table or grid to an Excel XML (2003) spreadsheet | pure VFP | — | 2021-04 |
| [VFPX/FastXTab](https://github.com/VFPX/FastXTab) | cross-tab cursors and tables, faster replacement for VFPXTab | pure VFP | — | 2022-03 |

## Databases and connections

| library | what it does | needs | licence | last change |
|---|---|---|---|---|
| [DougHennig/SQLBulkCopy](https://github.com/DougHennig/SQLBulkCopy) | copy a VFP table into SQL Server in bulk — far faster than row by row | .NET (wwDotnetBridge) | — | 2022-12 |
| [vespina/ODBCConnPoolMan](https://github.com/vespina/ODBCConnPoolMan) | a pool of ODBC connections reused across the application | pure VFP | GPL-3.0 | 2024-11 |
| [VFPX/GenDBC](https://github.com/VFPX/GenDBC) | writes a program that recreates a database container | pure VFP | — | 2023-05 |
| [DougHennig/StonefieldDatabaseToolkit](https://github.com/DougHennig/StonefieldDatabaseToolkit) | extended data dictionary for DBC-based applications | pure VFP | — | 2022-12 |

## E-mail, web, .NET

| library | what it does | needs | licence | last change |
|---|---|---|---|---|
| [RickStrahl/wwDotnetBridge](https://github.com/RickStrahl/wwDotnetBridge) | call .NET classes from VFP without COM registration — the base of many libraries here | .NET Framework 4.x | MIT | 2025-10 |
| [DougHennig/SFMail](https://github.com/DougHennig/SFMail) | send e-mail with modern protocols (MailKit) | .NET (wwDotnetBridge) | — | 2026-12 |
| [DougHennig/VFPREST](https://github.com/DougHennig/VFPREST) | classes for calling REST web APIs | see README | — | 2026-09 |
| [Irwin1985/VFPRestClient](https://github.com/Irwin1985/VFPRestClient) | simple HTTP / REST client over WinHttp or MSXML (README in Spanish) | Windows components | — | 2024-04 |
| [cwollenhaupt/fpCefSharp](https://github.com/cwollenhaupt/fpCefSharp) | a modern (Chromium) browser control on a VFP form | .NET + its release files | — | 2026-10 |

## Security and compression

| library | what it does | needs | licence | last change |
|---|---|---|---|---|
| [VFPX/VFPEncryptionFLL](https://github.com/VFPX/VFPEncryptionFLL) | drop-in replacement for the old, unsupported `vfpencryption.fll`; a PRG on the Windows BCrypt API, 32- and 64-bit | Windows | — | 2026-11 |
| [VFPX/VFPCompressionFLL](https://github.com/VFPX/VFPCompressionFLL) | the same for `vfpcompression.fll` | Windows | — | 2026-11 |
| [cwollenhaupt/foxCryptoNG](https://github.com/cwollenhaupt/foxCryptoNG) | simple interface to Windows' Cryptography API: Next Generation (hashing, encryption) | Windows | MIT | 2024-05 |

## Text, dates, regular expressions

| library | what it does | needs | licence | last change |
|---|---|---|---|---|
| [atlopes/VFP_RegExp](https://github.com/atlopes/VFP_RegExp) | regular expressions through PCRE2, replacing the deprecated VBScript.RegExp | PCRE2 DLL | Unlicense | 2026-01 |
| [atlopes/UTCDatetime](https://github.com/atlopes/UTCDatetime) | UTC date-times and time-zone conversion, including historical rules | pure VFP | Unlicense | 2026-04 |
| [DougHennig/FormattingStrings](https://github.com/DougHennig/FormattingStrings) | `String.Format`-style formatting and interpolation | pure VFP | — | 2024-08 |

## Reports, PDF, barcodes, charts

| library | what it does | needs | licence | last change |
|---|---|---|---|---|
| [dmitriychunikhin/pdfium-vfp](https://github.com/dmitriychunikhin/pdfium-vfp) | a PDF viewer control, and report output / preview to PDF | PDFium DLLs (in its release) | Unlicense | 2026-10 |
| [VFPX/ReportingApps](https://github.com/VFPX/ReportingApps) | the source of VFP 9's Report Builder / Output / Preview apps | pure VFP | see repo | 2024-03 |
| [VFPX/FoxBarcode](https://github.com/VFPX/FoxBarcode) | barcode images written in VFP | GDI+ (see README) | — | 2021-02 |
| [VFPX/FoxBarcodeQR](https://github.com/VFPX/FoxBarcodeQR) | QR codes, a companion to FoxBarcode | see README | — | 2025-07 |
| [atlopes/zintbarcode](https://github.com/atlopes/zintbarcode) | 1D and 2D barcodes through the Zint library (many symbologies) | `zint.dll` | Unlicense | 2026-03 |
| [VFPX/FoxCharts](https://github.com/VFPX/FoxCharts) | charts drawn directly in VFP | GDI+ (see README) | — | 2018-03 |
| [VFPX/Gauge](https://github.com/VFPX/Gauge) | gauge controls | pure VFP | — | 2022-12 |

## User interface

| library | what it does | needs | licence | last change |
|---|---|---|---|---|
| [atlopes/DPIAwareManager](https://github.com/atlopes/DPIAwareManager) | sharp forms on high-DPI screens (scaling above 100 %) | pure VFP | Unlicense | 2026-06 |
| [DougHennig/Ribbon](https://github.com/DougHennig/Ribbon) | an Office 365-style ribbon on VFP forms | pure VFP | — | 2025-03 |
| [VFPX/ThemedControls](https://github.com/VFPX/ThemedControls) | modern-looking controls | pure VFP | — | 2017-05 |
| [VFPX/cboMultiSel](https://github.com/VFPX/cboMultiSel) | a combo box that selects several items | pure VFP | — | 2024-02 |
| [VFPX/DynamicForms](https://github.com/VFPX/DynamicForms) | forms generated at run time from markup in code | pure VFP | — | 2023-07 |
| [VFPX/OOPMenu](https://github.com/VFPX/OOPMenu) | object-oriented menus | pure VFP | — | 2024-08 |

## Errors, logging, background work

| library | what it does | needs | licence | last change |
|---|---|---|---|---|
| [DougHennig/ErrorHandler](https://github.com/DougHennig/ErrorHandler) | configurable application error handler: log, message, e-mail | parts use .NET (see README) | — | 2026-08 |
| [VFPX/Log4VFP](https://github.com/VFPX/Log4VFP) | logging through log4net | .NET | — | 2022-12 |
| [VFPX/ParallelFox](https://github.com/VFPX/ParallelFox) | run work in parallel worker processes | pure VFP | — | 2024-01 |

## Testing and code quality

| library | what it does | needs | licence | last change |
|---|---|---|---|---|
| [VFPX/FoxUnit](https://github.com/VFPX/FoxUnit) | unit tests for VFP code | pure VFP | — | 2024-05 |
| [cwollenhaupt/foxmock](https://github.com/cwollenhaupt/foxmock) | mock objects for tests | pure VFP | — | 2024-05 |
| [VFPX/CodeAnalyst](https://github.com/VFPX/CodeAnalyst) | finds code that should or could be refactored | pure VFP | — | 2017-04 |
| [VFPX/CoverageViewer](https://github.com/VFPX/CoverageViewer) | shows which code a coverage log reached, as a web page | pure VFP | — | 2022-01 |

## Developer tools (the IDE)

| library | what it does | needs | licence | last change |
|---|---|---|---|---|
| [VFPX/Thor](https://github.com/VFPX/Thor) | the IDE tool manager; installs and updates most tools below | VFP IDE | — | 2026-11 |
| [fdbozzo/foxbin2prg](https://github.com/fdbozzo/foxbin2prg) | binary ↔ text for forms, classes, reports, menus, projects, tables — **the base of this kit** | VFP | MIT | 2026-12 |
| [lscheffler/bin2text](https://github.com/lscheffler/bin2text) | better IDE integration of FoxBin2Prg | VFP IDE | MIT | 2026-10 |
| [VFPX/GoFish](https://github.com/VFPX/GoFish) | code search and replace across forms, classes and programs | VFP IDE | — | 2026-01 |
| [VFPX/PEMEditor](https://github.com/VFPX/PEMEditor) | better dialogs for properties, events and methods | VFP IDE | — | 2026-06 |
| [VFPX/GoToDefinition](https://github.com/VFPX/GoToDefinition) | jump to where a name is defined | VFP IDE | — | 2025-04 |
| [DougHennig/ProjectExplorer](https://github.com/DougHennig/ProjectExplorer) | a replacement Project Manager with version-control support | VFP IDE | — | 2026-06 |
| [DougHennig/FoxGet](https://github.com/DougHennig/FoxGet) | a package manager for VFP libraries, like NuGet | VFP IDE | — | 2026-12 |
| [bryangerlach/vscode-vfp-tools](https://github.com/bryangerlach/vscode-vfp-tools) | VS Code / VSCodium extension: colours and indenting for `.prg` / `.sc2` / `.vc2`…, binary ↔ text | VS Code | MIT | 2026-11 |

## Build, deploy, install

| library | what it does | needs | licence | last change |
|---|---|---|---|---|
| [VFPX/VFP9SP2Hotfix3](https://github.com/VFPX/VFP9SP2Hotfix3) | Microsoft's last VFP 9 SP2 update (build 7423) | — | — | 2022-02 |
| [VFPX/VFPRuntimeInstallers](https://github.com/VFPX/VFPRuntimeInstallers) | installers for the VFP runtime files | — | — | 2026-06 |
| [VFPX/VFPInstallers](https://github.com/VFPX/VFPInstallers) | installers for service packs, ODBC driver, OLE DB provider, Help Workshop | — | — | 2026-10 |
| [DougHennig/DeployFox](https://github.com/DougHennig/DeployFox) | automates a release: a list of build / sign / copy / upload tasks | VFP | — | 2026-08 |
| [VFPX/VFPXDeployment](https://github.com/VFPX/VFPXDeployment) | automates deployment of VFPX-style projects | VFP | — | 2025-01 |

## Reference

| library | what it does | licence | last change |
|---|---|---|---|
| [VFPX/HelpFile](https://github.com/VFPX/HelpFile) | the VFP 9 SP2 Help file, corrected and extended by the community | — | 2022-06 |
| [DougHennig/HackFox](https://github.com/DougHennig/HackFox) | *Hacker's Guide to Visual FoxPro* — explains much of docs/07 | GPL-2.0 | 2023-05 |
| [VFPX/Win32API](https://github.com/VFPX/Win32API) | how to call hundreds of Win32 API functions from VFP | — | 2024-12 |
| [VFPX/FileSpec](https://github.com/VFPX/FileSpec) | the table layouts of `.dbc`, `.frx`, `.scx`, `.vcx`, `.pjx`… — useful when a tool reads them | — | 2022-06 |

## AI and the future of VFP

| project | what it is | licence | last change |
|---|---|---|---|
| [GSG-Devs/claude-vfp-skills](https://github.com/GSG-Devs/claude-vfp-skills) | another set of Claude Code skills for VFP: conventions, SQL patterns, form editing, debugging — more general than this kit | MIT | 2026-12 |
| [jefflroberts/vfp-documentation-toolkit](https://github.com/jefflroberts/vfp-documentation-toolkit) | for an **inherited** application nobody fully remembers: a written method and tools to document every form, class, report, menu and table (a Claude Code skill writes one doc per file), mirror DBF data to SQLite, prove the business rules by reproducing the app's outputs, capture forms and reports as a regression baseline, and decide whether to port; also a scan for passwords in the source before the first commit. Needs Python 3.6+ (standard library only), FoxBin2Prg, VFP 9 + PowerShell for the capture. Young (2 commits); not tried here. This kit is for *maintaining* a live app; that one is for *understanding* or *porting* one — they fit together | MIT | 2026-10 |
| [FoxDevCommunity/FoxDevStudio](https://github.com/FoxDevCommunity/FoxDevStudio) | a new VFP-style IDE and 64-bit runtime (Rust, Electron) — **early**: no indexes or data binding yet | MIT | 2026-11 |
| [X-Sharp/XSharpPublic](https://github.com/X-Sharp/XSharpPublic) | X#, a .NET language that compiles much VFP code — the main road for moving VFP code to .NET | Apache-2.0 | 2026-12 |

## New, not tried here

Promising, but too young for the tables above: published or rewritten in
October–November 2026, hardly any users yet, and only their READMEs were looked at
for this page. All are by Irwin Rodríguez, MIT, in VFP itself:
[FoxRemote](https://github.com/Irwin1985/FoxRemote) (one API for SQL Server,
MySQL, MariaDB, PostgreSQL, Firebird and SQLite through ODBC),
[FoxQuery](https://github.com/Irwin1985/FoxQuery) (SQL kept in named `.sql`
files), [VFPStretch](https://github.com/Irwin1985/VFPStretch) (controls
resize with the form, and a zoom level),
[FoxStyleSheet](https://github.com/Irwin1985/FoxStyleSheet) (CSS-like form
themes) and [FoxPack](https://github.com/Irwin1985/FoxPack) (installs VFP
libraries from GitHub at a fixed version). Used one? Tell us how it went.

## Commercial tools worth knowing

Not open source — listed because many VFP applications use them, or because
they do for money what this kit does by hand. Check the vendor's own terms
before you plan around one.

| tool | what it does | terms (read 2026-12-20) | latest |
|---|---|---|---|
| [FoxyPreviewer](https://www.foxypreviewer.com/p/downloads.html) | report preview and export (PDF, XLS / XLSX, RTF / DOC, HTML, TXT, images), e-mail from the preview, printing options; started once with `DO FOXYPREVIEWER.APP`, then ordinary `REPORT FORM … PREVIEW` | **3.x is paid**: "Just the App - no source code"; without a licence it has all functions but prints a watermark / "Non licensed version". **2.99 is free with source**, but marked deprecated (last file Feb 2021) | 3.00.390, Dec 2026 ([releases](https://files.foxypreviewer.com/releases/)) |
| [FoxAgent](https://irwinrodriguez.dev/en/products/foxagent/) (Irwin Rodríguez) | an MCP server that connects Claude or another agent to a **running** VFP application; this kit's `run-vfp.ps1` and probes start a hidden VFP instead. Not tried here | **paid**, one-time: 299 € for one machine, 30-day full trial (read 2026-12-21); needs VFP 9 SP2, 64-bit Windows, .NET Framework 4.8 | 2.1.12 |

Notes on FoxyPreviewer from the vendor's own pages (not measured here): keep **one**
`FoxyPreviewer.App` on `SET PATH` — an older copy elsewhere on the path can
win (the same path trap as reports, docs/12); `nRenderMode = 2` is its fix
for previews cut off on screens scaled above 125 %; several 2026 releases
changed its temporary folders for Remote Desktop servers (per-session folders,
clean-up of old ones) — read the changelog if your users work over RDP.

`tools\check-libraries.ps1` checks the GitHub links in the tables only: check
this section and "New, not tried here" by hand.

## Not here

- Projects with no change for many years and nothing unique — VFPX has
  many; they are in its catalogue.
- Mirrors and bundles that copy many projects into one repository. Use the
  originals.

Know a library that belongs here? Add it with what it does, what it needs,
and that you have used it.
