---
name: vfp-forms
description: Editing Visual FoxPro forms, class libraries and reports through their FoxBin2Prg text twins (.sc2, .vc2, .fr2) - the check before editing, exact edits with sc2edit, declaring new methods (*m:) and properties (*p:), the round-trip build with formbuild, encoding / CRLF / trailing-blank damage, private data sessions. Use it for any change to a .scx/.sct, .vcx/.vct, .frx/.frt or their text twins.
---

# Editing VFP forms as text

Read `docs/ai/forms.md` in this project (the kit's `docs/05-forms-as-text.md`
is its starting point). The procedure, every time:

1. `Tools\Kit\formbuild.ps1 -Mode Check -Files <form>` — the `.sc2` must match
   the `.scx`. If not, stop: ask the developer to export it.
2. Edit with `Tools\Kit\sc2edit.ps1` (exact replacements, code page 1252,
   CRLF, trailing blanks kept). A new method of the form needs `*m:`; a new
   property `*p:` and a `PropValue` value; inherited members are not declared.
   Comments go inside method bodies, never on the `PROCEDURE` line.
3. `Tools\Kit\formbuild.ps1 -Mode Build -Files <form>` — compile clean and
   round trip identical, or the edit is not done.
4. Run the form headless (the `vfp-headless` skill); take a screenshot if the
   change is visible.
5. `git diff --stat` with and without `--ignore-space-at-eol` must agree; if
   not, `Tools\Kit\keepblanks.ps1`.

A `.scx` is always committed with its `.sct` and `.sc2`. If VFP has the file
open (write fails, "busy"), ask the developer to close it — never stop their VFP.
