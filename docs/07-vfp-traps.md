# 7. VFP traps — what fails silently

Copy this file into your project as `docs\ai\vfp-traps.md` and add your own.
Most of these give **wrong behaviour with no error**, which is why an AI (or a
person) cannot find them by reading. Each was measured on VFP 9 SP2
(7423), not remembered. SQL Server traps are in [06-sql-server.md](06-sql-server.md).

**The rule above all:** when the AI says how VFP behaves, ask whether it
measured it. Five lines in a probe settle what an hour of reasoning cannot.

## Names, macros and brackets

- **`SET FILTER TO` does not take a name expression.** `SET FILTER TO (lcF)`
  evaluates the parentheses as an expression — error "must be a logical
  expression". Use a macro with a trailing dot: `SET FILTER TO &lcF.`
  Everywhere else (`SELECT`, `USE IN`, `ZAP`, `SET ORDER TO`, `COPY FILE`,
  `DO`) prefer the name expression `(lcVar)` to a macro.
- **A stored filter is evaluated later, in work-area scope.** `this.x` or
  `thisform.x` inside it fails when the filter runs outside the method
  (error 1929). Build the filter string with literal values in it.
- **A name expression takes no method or function call.**
  `SET ORDER TO (thisform.GetTag())` raises 31 "Invalid subscript reference";
  the same in `SELECT ( )`, `USE IN ( )`, `REPLACE … IN`, `DO ( )`. Put the
  result in a variable first.
- **`[ ]` and `( )` are the same.** `taList[i]` on a parameter the compiler
  does not know is an array compiles as a *call* to a function `TALIST()`.
  It runs fine — only a project build reports "Unknown TALIST". Add
  `EXTERNAL ARRAY taList`.
- **An array parameter named like a built-in function** — `taG[n]` — is read
  as `TAG()`: error 1652. Choose names that are no function's name.
- **A procedure named like a built-in is never called.** `=Log('x')` calls
  VFP's `LOG()`, not your `PROCEDURE Log`. Rename it.
- **Single letters `A`–`J` are work-area names.** `CREATE CURSOR c` then
  `INSERT INTO c` fails; `SQLEXEC(h, sql, 'c')` gives no cursor. Use two or
  more letters.
- **No member access on a function or method result:**
  `getpem(o, "x").Value` is a syntax error; `o.GetGrid().RecordSource` is
  1737. Assign the object to a variable first.

## Strings and numbers

- **A doubled quote is not an escape.** `'it''s'` is two strings and a
  syntax error at run time. Switch delimiters: `"it's"` or `[it's]`.
- **`EMPTY()` is true for a string of spaces.** Use `LEN(x) = 0` when spaces
  matter.
- **`STR(n, 10)` pads on the left.** `'   2000560'` no longer starts with
  `2000`.
- **Division by zero gives asterisks, not an error**, in an expression or a
  SELECT column; stored with `REPLACE` it is error 39 "Numeric overflow".
  Guard: `IIF(d = 0, 0, n / d)`.
- **`TRANSFORM(text, '9-99-999')` lays the dashes over the characters.** To
  insert them, use `'@R 9-99-999'`.
- **`ALINES()` and empty fields:** flags 2+4 keep a trailing empty element;
  flags 0 with a delimiter drop it. Use the count `ALINES` returns.
- **`CHR()` of a negative number** (a function key's code in `KeyPress`) is
  error 11. Check the range.
- **`WAIT WINDOW` text over 255 characters** is error 1903.

## Dates and times

- **Datetime minus datetime is in seconds**; date minus date is in days.
- **`DATETIME() - CTOT(<garbage>)` is 0**, no error — garbage reads as "now".
- **`TTOC(t, 2)` follows `SET HOURS`** (12- or 24-hour). For a time stamp,
  cut it from `TTOC(t, 1)`.

## Parameters, variables, scope

- **A field of the current work area beats a variable or parameter of the
  same name** wherever the name is *read* unqualified. Assignment still goes
  to the variable. A shared routine called from forms: use `m.name`, or
  `SELECT 0` first.
- **A parameter not passed arrives as `.F.`.**
- **`CLEAR ALL` releases parameters, but `PCOUNT()` survives it.**
- **`LOCAL x` after `LPARAMETERS x` does not reset the parameter.**
- **A `DEFINE CLASS` property initialiser runs once per class**, not per
  object: `cTmp = SYS(2015)` gives every instance the same value. Use `Init`.
- **`CATCH TO x` writes to whatever `x` is in scope** — without `LOCAL x` it
  overwrites a PUBLIC `x`, or creates a PRIVATE one every called routine sees.
  Declare it `LOCAL`.
- **Report expressions cannot see `LOCAL` variables.** Leave the variable
  PRIVATE (undeclared) if the `.frx` needs it.
- **`SET PATH TO D:\x ADDITIVE` unquoted** takes `ADDITIVE` as part of the
  path. Write `SET PATH TO (lcDir) ADDITIVE`.
- **A nested `#INCLUDE` is found through `SET PATH`**, not the folder of the
  file including it.

## Errors

- **Which handler gets an error:** `TRY…CATCH` beats `ON ERROR`, and an
  object's `Error` method beats an enclosing `CATCH`.
- **`TRY … ENDTRY` with no `CATCH` does not swallow errors.**
- **`RETURN` inside `TRY…ENDTRY` is error 2060.** Set a flag, return after.
- **After a `CATCH`, `AERROR()` holds only 1099.** Keep the real error with
  `CATCH TO loEx`.
- **An `ON ERROR` handler that returns resumes on the next line** — the
  failing line's assignment never happened.
- **An ActiveX control whose class is not registered drops the whole class
  that contains it**, with VFP's own message box (not through `ON ERROR`).
  The form opens without that member; its first use is 1925.

## Cursors and records

- **`SELECT` over a buffered cursor misses unsaved rows** — use
  `WITH (BUFFERING = .T.)`. `SCAN` and `REPLACE` see the buffer.
  (`tools\example-probe` measures it.)
- **`RECNO()` at EOF is `RECCOUNT()+1`**; `GO` back to it is error 5. Test
  `EOF()` before `GO nRec`.
- **`DELETE ALL` leaves the pointer at EOF**; `SKIP` there is error 4.
- **`COUNT` / `SUM` leave the pointer at EOF.** `GO TOP` before using "the
  current row".
- **A remote view's record numbers change between opens.** Remember rows by
  key, not `RECNO()`.
- **`LOCATE` has no `IN <alias>` clause.** Select the alias first.
- **`TAGNO()`'s second argument is a CDX file, not an alias.**
- **`REPLACE` sets `_TALLY`.** Read `_TALLY` right after the `SELECT` it
  belongs to.
- **`INSERT INTO x VALUES (…)` evaluates the values with `x` current**, so
  unqualified field names of the table you are scanning are not found.
- **`REPLACE … IN alias` fails (52) when one of its expressions opens and
  closes a cursor.** Compute such values into variables first.
- **`SCATTER MEMVAR BLANK` + `GATHER MEMVAR`** overwrites a cursor's
  `DEFAULT` columns with blanks.
- **Inside a SELECT, `MAX(a, b)` is the SQL aggregate** (one argument). Use
  `IIF`.
- **`SET NULLDISPLAY` is global**, not per data session. Save and restore it.

## Controls

- **A `ReadOnly` TextBox paints from `DisabledBackColor` /
  `DisabledForeColor`.** Setting `BackColor` "works" and shows nothing.
- **A CheckBox starts as numeric 0**, not `.F.`; `NOT this.Value` and
  `IF chk.Value AND …` fail until it is clicked. Declare `Value = .F.`.
- **A value-list ComboBox bound to a number stores the item's index**, not
  its text.
- **A ComboBox whose `BoundColumn` is past its last column has an empty
  `Value`**, while the list looks fine.
- **A typed TextBox pads its `Value` with spaces** up to its width — a
  password sent padded fails. `RTRIM()` it.
- **A control added at run time is invisible** until `Visible = .T.`.
- **`AddObject` names come back upper case** in `CurrentControl`.
- **`AddProperty` on an existing property silently overwrites it.** Check
  `PEMSTATUS(o, name, 5)` first.
- **`PEMSTATUS(o, p, 5)` is .T. for a PROTECTED property** that you still
  cannot read from outside.
- **`GETFONT()` returns `"name,size,style"`**, not just the name.

## Grids

- **Assigning `RecordSource` re-binds every column** in the table's field
  order. Set it right after `ColumnCount`, **before** the `ControlSource`s.
- **Binding a column to another alias while the current work area is empty
  destroys every column** of the grid (52, then 1925).
- **Setting `.Value` on a bound control writes the current row at once.**
  "Initialising" a control inside a grid column overwrites that row.
- **`thisform.SetAll("Value", .F., "CheckBox")` reaches the check boxes
  inside grids** — and through them writes the current row.
- **A grid's font reaches only the columns that exist when it is set.**
  Re-apply after `ColumnCount`. Changing a column's font resets its `Width`:
  fonts first, widths after.
- **`SetAll(..., "Header")` after a per-column loop overwrites it.**
- **Setting `ColumnOrder` swaps** with the column at that position.
- **`Grid.SplitBar` is design-time only**: setting it at run time is error
  1743, and one bad line aborts the whole `WITH` block.
- **A ReadOnly column still drops its combo down** — disable the control too.
- **A column built at run time needs `Alignment` set**: with "Automatic" a
  text column whose first row was empty painted blank in every row.
- **A `BINDEVENT` delegate runs in addition to the object's own method code.**

## Forms and objects

- **`Form.Load` runs before the controls exist.** `TYPE("thisform.Grid1")`
  says "O" there, but reading a member fails.
- **In a `BINDEVENT` handler, use `AEVENTS(la, 0)`** to find the source, not
  `ActiveControl`.
- **An object keeps working in the data session it was created in.**
- **VFP does short-circuit `AND` / `OR`**: `VARTYPE(o) = "O" AND o.x = 1` is
  safe.
- **In a `.prg`, the first `FUNCTION` / `PROCEDURE` ends the main program.**
  Main code first, helpers at the bottom.

## Files

- **`COPY FILE` names the wrong cause**: error 1 "does not exist" for a server
  that cannot be reached or a folder that cannot be listed; 1102 "cannot
  create" the target when the *source* may not be read. Ask Windows
  (`GetFileAttributes`, `CopyFile`, then `GetLastError`).
- **`FOPEN(f, 12)` is unbuffered read/write, not "shared"** — it fails while
  another process has the file. Retry briefly.
- **`AGETFILEVERSION()` on a missing file returns 0** and leaves the array as
  it was.
- **`STRTOFILE(cText, cFolder)` with a folder instead of a file name returns
  0 and raises no error** — the write silently never happens (measured
  VFP 9 SP2, a folder path ending in `\`). Give the full name, and check for 0.

## The meta-trap

**A probe that builds its expected value the same wrong way as the code
passes.** Compare with the raw value, and always run a control that must
fail. Several probes here "passed" until a screenshot or a control showed
otherwise.
