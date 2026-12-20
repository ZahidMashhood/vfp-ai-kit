# 12. Reports (.frx)

Reports are where an AI is weakest without help: a layout is a table of
positions, and whether it *looks* right only shows on a page. Give it two
things — the text twin to edit, and a way to see the page.

## Files

- `.frx` + `.frt` is the report; **always together**. A deployment tool that
  copied a new `.frt` beside an old `.frx` produced corrupt reports — copy,
  back up and restore them as one.
- `.fr2` is the FoxBin2Prg text twin. Commit it with the pair.
- `tools\formbuild.ps1 -Mode Check|Build -Files Reports\invoice` works on
  reports too: `.fr2` → `.frx`/`.frt`, round trip checked (nothing to compile).

## Seeing a report: `tools\reportshot.ps1`

```powershell
.\tools\reportshot.ps1 -Report Reports\invoice.frx -Prep .scratch\invoice_data.prg -Pages 2
```

It renders the report in a hidden VFP — no preview window, no printer —
through a `ReportListener` (`ListenerType = 3`), and writes:

- `page1.png`, `page2.png` … — the pages at 150 dpi;
- `texts.txt` — **every text the report drew**: page, FRX record, position,
  size, text. A probe can check it: "the total is on the last page", "every
  page has the page number", "no text outside the page".

`-Prep` is a small `.prg` that opens or prepares the data the report reads.

**Look at the PNG, not only the texts.** When this tool was tested on a quick
report, `texts.txt` listed the date as `12/20/26` — but on the page it was
`12/20/…`: the field was too narrow and VFP cut it. Every text check passed.

## Things measured on real layouts

**Rendering**

- **`SetProcessDPIAware()` (user32) first.** On a display scaled above 100 %,
  `OutputPage(n, file, 104)` saved only the top-left quarter of the page:
  398 x 562 px instead of 1588 x 2246 for A4. `reportshot.ps1 -NoDpiAware`
  reproduces it, as a control.
- **Render's text arrives as Unicode** — `STRCONV(text, 6)` gives it back.
- **A numeric field too narrow for its value prints `****`.** A text field
  too narrow for a word with no space in it (a date) **draws nothing or an
  ellipsis**. The `Render` log still lists the text. Look at the page.
- **A report that starts a page per group can run to thousands of pages** —
  a headless render of one passed a 15-minute watchdog. Render a small
  selection.
- **Report expressions cannot see `LOCAL` variables** of the program that
  runs `REPORT FORM`. Values the layout needs are PRIVATE (declared or just
  assigned), or fields of the cursor.

**The `.fr2` layout format** (for an AI editing or writing a layout)

- Edit a `.fr2` record by record (the `<Reportes>` blocks) with exact
  replacements (`sc2edit.ps1`), then `formbuild.ps1 -Mode Build`.
- **An object's `vpos` is absolute on the page design, not within its band.**
  Each band is preceded by a band bar 2083.333 units high, so band *i*
  (counted from 0) starts at the sum of the heights of the bands above it
  plus *i* bars. Keep objects at least a unit inside their band's edges.
- **A label is aligned by its picture** (`"@J"` right, `"@I"` centre); the
  `offset` that aligns a field is ignored on a label.
- Group band options: "reprint header on each page" is `NOREPEAT`, "new
  page" is `PAGEBREAK`, "page number back to 1" is `RESETPAGE`. A report
  variable reset at group 1 has `resettotal` 6.
- A whole new layout can be written as a `.fr2` from an existing report's
  records as templates; it built, round-tripped and rendered as designed.

**Running reports in an application**

- **`REPORT FORM` looks in the current folder before `SET PATH`.** A stray
  old copy of a layout in a user's start folder wins over the real one.
- **Temporary copies of a layout go to `SYS(2023)`** (the user's temp
  folder), never to the current folder. On a Remote Desktop server the
  current folder can be shared by every user: leftover `_*.frx` files piled
  up there until this was fixed. Printing and PDFs over Remote Desktop and
  RD Web: docs/15.
- **Quote report paths**: a user name in the temp path may hold a space.
- **A report class that opens its own connection** does not follow a
  connection the probe re-pointed — check which database a report really
  read before comparing its figures.
- If your layouts live outside the EXE (read from a folder at run time), a
  changed report reaches users only when its `.frx` + `.frt` are copied
  there — **a build does not carry it**. Put that in your release checklist.
