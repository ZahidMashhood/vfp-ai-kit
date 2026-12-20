# 5. Forms as text: how an AI edits a form

An AI cannot drive the Form Designer. It can edit the form's **text twin**,
and FoxBin2Prg turns that text back into the binary form. Done carefully this
is safe; done carelessly it produces a form that compiles and quietly lacks a
method.

## Which file is the truth

| file | role |
|---|---|
| `.scx` + `.sct` | **the form.** What VFP runs and the Designer edits. |
| `.sc2` | its **text twin**, written by FoxBin2Prg. Committed, diffable, reviewable. |

The same goes for class libraries (`.vcx`/`.vct` ↔ `.vc2`), reports
(`.frx`/`.frt` ↔ `.fr2`), menus (`.mnx`/`.mnt` ↔ `.mn2`) and the project
(`.pjx`/`.pjt` ↔ `.pj2`).

⚠️ **A `.scx` always travels with its `.sct`** (`.vcx`/`.vct`, `.frx`/`.frt`).
Copy or commit one without the other and the form is corrupt.

⚠️ **The twin is only useful while it matches the binary.** A stale `.sc2`
misleads both of you. You edit in the Designer → export → commit all three.

## The safe edit — four steps

```
1. formbuild.ps1 -Mode Check -Files Forms\customer
      is the .sc2 the same as the .scx? If not: export first, never edit a stale twin.
2. sc2edit.ps1 -File Forms\customer.sc2 -PairsFile pairs.ps1
      exact text replacements; each old text must occur exactly once, or nothing is written.
3. formbuild.ps1 -Mode Build -Files Forms\customer
      .sc2 -> .scx/.sct, COMPILE FORM (no .ERR allowed), export again,
      and the export must equal the edited .sc2 - the "round trip".
4. run it: open the form headless, check the values (docs/04); a screenshot if it is visual.
```

The **round trip** is the key check. If FoxBin2Prg's export of the new form is
not the text the AI wrote, something the AI wrote was not kept. When this kit
was tested on a demo form the round trip caught two such things at once:

- **A comment on the `PROCEDURE` line is lost.** VFP does not store that line;
  `PROCEDURE cmdOk.Click && closes the form` came back without the comment.
  Put comments inside the body.
- **Blank lines follow FoxBin2Prg's layout** — before a method it writes a line
  holding one tab. The round trip only passes when the text is laid out the
  way the tool writes it, so copy the layout of a neighbouring method.

## What makes a method or property exist

In a `.sc2`, a **new method or property of the form itself** exists in the
built form **only if it is declared**:

- methods → a `*m: <lowercase name>` line in `*<DefinedPropArrayMethod>`
- properties → a `*p: <lowercase name>` line **and** a value in `*<PropValue>`

Copy only a `PROCEDURE` body and the build succeeds, `COMPILE` is clean — and
at run time `thisform.MyMethod()` is "not found". This bit three times.

Checklist after any `.sc2` edit:

- every `*m:` has a `PROCEDURE` block, none empty;
- every `*p:` has a `PropValue` entry;
- every object has an `OBJECTDATA` line **and** an `ADD OBJECT` block;
- a `_memberdata` entry for each new member (it gives the Designer the proper
  case) — a form on the plain `form` base class also needs `*p: _memberdata`;
- **members inherited from your base class are not declared again** — only
  overridden;
- no duplicated declarations.

Event code of a **contained object** (`PROCEDURE cmdOk.Click`) needs no
declaration — the event exists already.

## Traps in the text format

- **A private data session** needs `DataSession = 2` in the form's
  `PropValue` **and** `ClassIcon="2"` on the data environment's `CLASSDATA`
  line. With only the first the form *reports* session 2 and runs in
  session 1 (measured).
- **Properties defined by a custom class are written without quotes** in an
  `ADD OBJECT ... WITH` block — `gridexpression = Thisform.Grid1`, not
  `= "Thisform.Grid1"`. With quotes the class gets the string, not the
  expression, and fails silently. Native properties take quotes as usual.
- **Controls added at run time with `AddObject` start invisible** — the demo
  form saved by `SaveAs` carried `Visible = .F.` on both controls. Set
  `Visible = .T.`.
- **An empty method body** is not kept by the binary, so the round trip of a
  `.sc2` holding one fails. For the form's own method, delete it. For an
  *inherited* one, an empty override blocks the parent's code — decide
  which you meant.
- FoxBin2Prg leaves `.bak` copies when it builds: git-ignore `*.bak`.

## Byte traps — encoding, line ends, trailing blanks

VFP text twins are **code page 1252, CRLF**, and full of **trailing blanks**
(`endif `, `Caption = `). Many tools break one of those silently:

| tool | what it does to a `.sc2` | what to use |
|---|---|---|
| an AI's file-edit tool | may refuse cp1252, and strips trailing blanks from every line it touches — a 23-line change became 57 changed lines | `tools\sc2edit.ps1`; after any other edit, `tools\keepblanks.ps1` |
| an AI's file-write tool | writes LF | `tools\crlf.ps1` |
| Git Bash `sed -i`, `awk` | drop the CR of every line — a whole-file diff | PowerShell `[IO.File]::ReadAllText/WriteAllText` with code page 1252 |
| git with `core.autocrlf` | converts line ends | `.gitattributes`: `* -text` |

Always look at `git diff --stat` after an edit, with and without
`--ignore-space-at-eol`. If the numbers differ, blanks or line ends moved.

## Syntax-checking a form's code without building it

Extract every `PROCEDURE … ENDPROC` from the `.sc2`, rename dotted names
(`cmdOk.Click` → `cmdOk_Click`), wrap them in a throw-away
`DEFINE CLASS zz AS Form`, and `COMPILE` that file.

`COMPILE` writes a `.ERR` **only on failure**, so "no `.ERR`" means clean —
but only if a **fresh `.FXP`** appeared too. If the file was locked, nothing
compiled and the missing `.ERR` means nothing.

## VFP locks what it has open

VFP takes an exclusive lock on every file open in its editors. The AI's write
then fails with "Device or resource busy" or "Access denied". It should **ask
you to close the file** — never stop your VFP.
`Get-Process vfp9 | Select-Object MainWindowTitle` shows what is open.
