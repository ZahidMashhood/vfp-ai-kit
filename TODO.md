# The plan for this kit

The goal: give the VFP community a jump start on using AI for VFP work — a
proven framework that saves people the months it took to find out what works.
Framework only: no client, no business application.

## Asked for — status

- [x] A guide that explains itself: what it is, who it is for, where to start (`README.md`)
- [x] What to install, in what order, and why: VFP 9 SP2 + COM server, git, Thor + FoxBin2Prg,
      PowerShell, sqlcmd + ODBC, the agent — and a script that checks it all (`docs/01`, `tools/check-env.ps1`)
- [x] PowerShell driving VFP as a COM object (`docs/04`, `tools/run-vfp.ps1`)
- [x] sqlcmd to talk to SQL Server directly (`docs/06`)
- [x] For people without SQL Server: DBF data, copies, locks, a query tool (`docs/10`, `tools/dbfquery.ps1`)
- [x] Keeping credentials: Windows login, the encrypted `.xml` credential file, `SQLCMDPASSWORD`,
      git-ignored settings (`docs/11`)
- [x] The tools developed in the sessions, made general and tested (`tools/`)
- [x] VFP lessons learned — the traps (`docs/07`), forms (`docs/05`), reports (`docs/12`)
- [x] Lessons about working with AI (`docs/09`)
- [x] Dos and don'ts (`docs/08`)
- [x] Where `CLAUDE.md`, `.md` docs, skills, tools and scratch work live; always save your work so a
      lost Windows costs nothing (`docs/02`, `templates/`)
- [x] Antivirus that stops PowerShell (`docs/13`)
- [x] Skills stored in the project (`skills/`)
- [x] Existing VFP projects on GitHub: a chosen list by need, checked against GitHub 2026-12-20, a skill
      that sends the AI there before it writes new code, and a script that re-checks the list
      (`docs/14`, `skills/vfp-libraries`, `tools/check-libraries.ps1`)
- [x] Running a VFP app over Remote Desktop and RD Web: printers, downloads, uploads, COM ports,
      TEMP; Microsoft's client table; detection code (`docs/15`, `tools/rdpinfo.prg`) — added 2026-12-20.
      Still to do: run `rdpinfo.prg` in a Remote Desktop app session and in the web client, and
      record the two results
- [x] A step-by-step quick start from an empty PC to the first AI task, with a check after every
      step: prerequisites, VS Code / Antigravity / Cursor with the Claude Code extension, the
      project under git, templates, first prompts (`docs/00`) — added 2026-12-20. Still to do: a
      newcomer follows it on a clean PC and we fix every place they got stuck

## Before publishing

- [ ] Read every page yourself; correct what is wrong or unclear
- [x] The name in `LICENSE`: Zahid Mashhood, TechXah LLP (2026-12-20); commit author Zahid Mashhood
- [ ] Decide: the name of the kit, your GitHub account or an organisation
- [ ] Check nothing in it names your clients, your servers or your application (a search is in the
      hand-over notes)
- [x] The "first version, tell us where you got stuck" line at the top of the README (2026-12-20)
- [x] `tools/check-libraries.ps1` on the whole page (2026-12-20): 64 links, nothing to look at
- [ ] Have one other VFP developer follow `docs/00` on a clean machine and report where they got stuck
      (or publish with the README line and let the first readers do it)
- [x] Commit, push to a new public repository: github.com/ZahidMashhood/vfp-ai-kit, public since
      2026-12-20 (MIT, Issues on; checked without a login)
- [ ] Topics on GitHub (About ⚙): visual-foxpro, foxpro, vfp, claude-code, ai-coding

## Next versions

- [ ] `formshot` in general form: screenshot of any form with steps (needs a stand-in for each
      application's message routine)
- [ ] `fr2gen` in general form: write a report layout from a list of objects
- [ ] A probe template for "open a form NOSHOW, drive it, check values" on a demo application
- [ ] A tiny demo application (one table, one form, one report) to practise every tool on
- [ ] Encrypting the application's own connection password (DPAPI / foxCryptoNG) — a tested example
- [ ] Translations of the README (Spanish, Portuguese, Chinese, Russian — the big VFP communities)
- [ ] Offer it to VFPX, and announce it on the VFP forums
- [ ] Ask readers for their traps — each with how it was measured
- [ ] Run `tools/check-libraries.ps1` on the whole page before each release (needs `GITHUB_TOKEN`, or
      under 60 requests in the hour); re-read FoxyPreviewer's terms and latest version by hand (added
      2026-12-20 as a commercial tool: 3.x paid, app only; 2.99 free with source, deprecated)
- [ ] Ask the authors of the listed libraries whether the descriptions are right
