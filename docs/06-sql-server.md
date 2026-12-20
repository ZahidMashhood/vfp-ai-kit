# 6. SQL Server: let the AI ask the data

If your application keeps its data in SQL Server, the AI should **query the
data** instead of reasoning about what a routine "probably" stored. Reading
the data has found defects that code review missed.

## sqlcmd

```powershell
sqlcmd -S . -E -C -W -s "|" -d MyAppTest -Q "select top 10 * from customer"
```

| flag | why |
|---|---|
| `-E` | Windows login (`-U` + `SQLCMDPASSWORD` environment variable for a SQL login — never the password on the command line) |
| `-C` | trust the server certificate — newer drivers refuse the connection without it |
| `-W -s "|"` | trimmed, readable columns |
| `-b` | **exit code on error.** Without it sqlcmd exits 0 even when the script failed |
| `-I` | `QUOTED_IDENTIFIER ON` — needed to write to a table with a filtered index or an indexed view (Msg 1934 otherwise) |

- `-W` and `-y` cannot be used together; nor `-h` and `-y 0`.
- **One `-i` file per sqlcmd call** when the files are independent: several
  `-i` in one call share one session, so a `SET NOEXEC ON` in the first
  silently skips every later file.
- A batch fails as a unit — one wrong column name and nothing in it runs.
  Let the AI read `sys.columns` before it guesses column names.

## Rules for the AI and the database

- **A local copy to test on.** Restore a backup into a test database on your
  machine. Probes write only there, or inside a transaction they roll back.
- **Live / production databases: `SELECT` only, and only with your
  permission, each time** — name the database and what is read. Put this in
  your `CLAUDE.md` (templates/).
- **Test a routine that commits on a throw-away copy**, not inside a
  transaction you mean to roll back. VFP and the ODBC driver can end the
  outer transaction for you (below).
- **Scripts that open their own transaction start with `SET XACT_ABORT ON`**
  — and probe scripts with `:on error exit`. Otherwise:

## Traps measured (VFP 9 SP2, ODBC Driver 17)

**Transactions**

- **A T-SQL batch carries on after a failed statement — including its
  `COMMIT`.** `begin tran; delete …; <failing statement>; commit` committed
  the delete. With `SET XACT_ABORT ON` first, it rolled back.
- **`SQLSETPROP(h, "Transactions", 1)` commits** whatever is pending on the
  connection, and so does **`SQLDISCONNECT`**. Roll back explicitly first.
- **`SQLCommit()` followed directly by `SQLSetProp(h, "Transactions", 1)`
  ended all 5 nested levels** of a T-SQL transaction (`@@TRANCOUNT` 0); with a
  statement between them, one level. So an outer `BEGIN TRAN` does not protect
  a test from a routine that commits.
- **Handles made with `SQLCONNECT(h)` share the session of `h`** (same
  `@@SPID`) — a transaction on one is a transaction on all. Work that must be
  isolated needs its own `SQLSTRINGCONNECT(...)`. And `SQLCONNECT(h)` only
  works if `h` was opened shareable: `SQLSTRINGCONNECT(cs, .T.)`.
- **After `SQLRollback`, the connection still reports one open transaction**
  but holds no locks. Measure locks (`sys.dm_tran_locks`), not the count.
- **A `SET` inside an `SQLEXEC` batch stays for the rest of the session.**

**Errors**

- **A failed `SQLEXEC` raises no error.** It returns -1 and leaves the reason
  in `AERROR()`; `ON ERROR` never fires. Check every return value.
- **`AERROR()` is cleared by the next SQL call that succeeds** —
  `SQLROLLBACK`, `SQLSETPROP`, even `SQLGETPROP`. Read it straight after the
  failure, *then* roll back.
- **`RAISERROR`'s number 50000 belongs to every `RAISERROR`**, a trigger's
  too. Never recognise your own condition by it.

**Parameters and types**

- **Every `?` in `SQLEXEC` text is a parameter** — also inside a comment
  (`-- did it post?`) or a string literal. VFP evaluates the name after it in
  the *caller's* scope; if it cannot, it **asks for the value**: a headless
  run hangs. Use `CHAR(63)` for a literal question mark.
- **An empty date passed as `?param` arrives as `1900-01-01`**, not NULL.
  Send `?(EVL(dDate, .NULL.))`.
- SQL Server cannot convert `TTOC(t, 1)` (`yyyymmddhhmmss`); `TTOC(t, 3)`
  (ISO) works.
- **`varchar(max)` arrives as an empty `C` field** (`LEN()` 0). Select it as
  `CAST(col AS text)` to get a memo. A remote view over `varchar(max)`
  fails with 1544.
- **`bigint` arrives as character.** `CAST(... AS int)` in the SELECT.
- **`AVG()` of an integer is an integer** — in VFP SQL and in T-SQL. Cast
  first.
- **A field of the current work area beats a variable of the same name**
  wherever the name is read unqualified — also as `?name` in `SQLEXEC`.
  Use `m.name`, or `SELECT 0` first.

**Buffered cursors and views**

- **`SELECT` over a buffered cursor misses unsaved rows** unless it says
  `WITH (BUFFERING = .T.)` (the kit's example probe measures this).
- **VFP's INSERT sends only the fields that were set**, so the server's
  `DEFAULT` applies to the rest — and a NOT NULL column without a default
  fails with 515 although the cursor shows a value.
- **A row inserted by `TABLEUPDATE` keeps its cursor values** — an identity
  key stays 0. Edit that row again and save: the UPDATE matches nothing and
  `TABLEUPDATE` **still returns .T.** — the edit is lost. `REQUERY()` after a
  save that inserted rows.
- **`TABLEUPDATE(1)` moves the record pointer.** Save the position yourself.
- **Remote views freeze their field list.** A new column on the server is
  invisible until the view is created again.
