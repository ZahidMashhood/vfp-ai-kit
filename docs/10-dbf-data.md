# 10. DBF data: when there is no SQL Server

Many VFP applications keep their data in `.dbf` tables, free or in a
database container (`.dbc`), often in a shared folder on a file server. The
AI can work with them just as well — the rules are about **copies** and
**locks**.

## Rule 1: the AI works on a copy of the data

A live data folder is shared by every user. A probe that opens a table
exclusive locks them all out; a stray `REPLACE` or `PACK` changes real
records; even a read can meet a half-written record.

So copy the data folder into the project's scratch folder, and let the AI
work there:

```powershell
robocopy \\server\MyAppData D:\Work\MyApp\.scratch\data /E /R:1 /W:1
```

Copy the **whole folder**, not single tables: a `.dbf` travels with its
`.cdx` (indexes) and `.fpt` (memo fields), and tables of a database container
with the `.dbc` / `.dct` / `.dcx`. A table copied without its `.cdx` or `.fpt`
is broken — the same rule as `.scx` with `.sct`.

Copy at a quiet time (or from last night's backup) so no table is caught
half-written. Client data stays out of git: `.scratch\` is git-ignored.

## Rule 2: ask the data, don't guess

`tools\dbfquery.ps1` is the `sqlcmd` of DBF data: one VFP `SELECT`, run in a
hidden VFP, printed as CSV.

```powershell
.\tools\dbfquery.ps1 -Data D:\Work\MyApp\.scratch\data -Sql "select custno, name from customer where balance > 1000"
.\tools\dbfquery.ps1 -Data D:\Work\MyApp\.scratch\data\shop.dbc -Sql "select count(*) from orders"
```

It refuses anything that is not a `SELECT`, opens tables **shared**, hides
deleted rows, and prints `ERROR <number> <message>` instead of hanging.

Measured when it was built: a query with a quote in the data and in the
`WHERE`; deleted rows left out; a wrong column → `ERROR 1806`; a
`DELETE` → refused; the table held open **shared** by another VFP (like a
running app) → read normally; held **exclusive** → `ERROR 1705 File access
is denied` within 3 seconds, no hang.

## Traps of DBF work (measured)

- **A fresh VFP opens tables EXCLUSIVE.** A VFP started through COM had
  `SET('EXCLUSIVE') = ON`, `SET('DELETED') = OFF`, `SET('SAFETY') = ON`.
  So a probe that just says `USE customer` takes an exclusive lock, and a
  `COUNT` includes deleted rows. Every probe and tool starts with
  `SET EXCLUSIVE OFF` and `SET DELETED ON` — or states why not.
- **`SET DELETED` changes every count.** Decide it once, explicitly; a
  report and a probe that disagree on it disagree on every total.
- **`PACK`, `ZAP`, `INDEX ON`, `ALTER TABLE` need exclusive use** — and
  `PACK` / `ZAP` cannot be undone. Never on live data; on the copy only,
  with a backup of the copy.
- **The 2 GB limit**: a `.dbf` or `.fpt` cannot grow past 2 GB. Memo files
  bloat (every memo change appends a block); `PACK MEMO` shrinks them —
  exclusive, on a copy, with a backup.
- **A corrupt index gives wrong results, not errors** — `SEEK` misses a
  record that is there. `REINDEX` on the copy and compare counts before
  blaming the code.
- **Code page.** A table carries a code page mark. Data written under another
  code page shows wrong characters. Check `CPDBF()` before "fixing" text.
- **A table opened through a `.dbc` fires its triggers and rules** — a
  probe on a free copy of the table does not. Copy the whole database.

## Text twins of tables and the database container

FoxBin2Prg also converts tables (`.dbf` → `.db2`) and the database
container (`.dbc` → `.dc2`). The `.dc2` is worth committing: views, stored
procedures, rules, triggers and relations become a readable diff.

⚠️ **Whether a `.db2` holds only the table's structure or also its rows
depends on FoxBin2Prg's settings** (`DBF_Conversion_Support` in
`foxbin2prg.cfg`). With the setting used when this kit was tested, the
`.db2` of a test table held its **rows**. Committing that for a real table
puts client data in git. Check your setting, and convert data folders only
on purpose.

## Locks and the running application

- VFP locks a file open in an **editor** (`MODIFY STRUCTURE`, a `BROWSE` in
  the IDE): the AI's write fails. It asks you to close it — it never stops
  your VFP.
- Record locks of users (`RLOCK()`, buffered edits) stay on the live data;
  another reason the AI works on the copy.
