---
name: vfp-traps
description: Visual FoxPro 9 behaviour that fails silently - name expressions vs macros, SET FILTER, buffered cursors and SELECT, array parameters read as functions, CheckBox values, grid binding, ON ERROR scope, dates, SQLEXEC and AERROR, transactions. Use it before writing, changing or reviewing any VFP code (.prg, .sc2, .vc2 methods), and whenever you are about to say how VFP behaves.
---

# VFP traps

Before you change VFP code or claim how VFP behaves:

1. Read `docs/ai/vfp-traps.md` in this project (the kit's `docs/07-vfp-traps.md`
   is its starting point). For SQL Server calls also `docs/06-sql-server.md`
   or the project's equivalent.
2. If the behaviour you rely on is not in the list, **measure it** before you
   build on it: a short probe `.prg` run headless with `Tools\Kit\run-vfp.ps1`
   (see the `vfp-headless` skill), with a control that must come out the other
   way.
3. When you find a new trap, add it to `docs/ai/vfp-traps.md` with how it was
   measured (VFP version, driver, the smallest code that shows it, the date).

Never state VFP behaviour from memory as fact. Say "I have not measured this"
or measure it.
