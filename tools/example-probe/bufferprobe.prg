* bufferprobe.prg - an example probe: measures, on this machine, that SELECT over a buffered cursor misses
* unsaved rows unless it says WITH (BUFFERING = .T.) (docs/07-vfp-traps.md, "Buffered cursors").
* Needs no database. Run it with bufferprobe.ps1, which reads the result file and sets the exit code.
*
* The shape every probe should have:
*   1. results go to a file given as a parameter, one PASS / FAIL line per check
*   2. ON ERROR writes to that same file - a dialog would hang a headless run
*   3. a CONTROL: a check that must come out the other way, so we know the probe can see a difference
lparameters tcOut
if vartype(m.tcOut) != "C" or empty(m.tcOut)
   return
endif
public gcProbeOut
gcProbeOut = m.tcOut
erase (gcProbeOut)
on error =strtofile("ERROR " + transform(error()) + " " + message() + " @" + program() + ":" + transform(lineno()) + chr(13) + chr(10), gcProbeOut, 1)

set multilocks on
set safety off
create cursor curProbe (k i, n i)
insert into curProbe values (1, 10)
insert into curProbe values (2, 20)
=cursorsetprop("Buffering", 5, "curProbe")     && table buffering, as an edit form uses

* change row 1, add row 3 - none of it saved
go top in curProbe
replace n with 11 in curProbe
insert into curProbe values (3, 30)

local laPlain[1], laBuf[1], lnPlainRows, lnBufRows
select count(*), sum(n) from curProbe into array laPlain
select count(*), sum(n) from curProbe with (buffering = .t.) into array laBuf

* control: without the clause the SELECT sees the committed rows only (2 rows, 10 + 20)
=Check("control: plain SELECT sees committed rows only", laPlain[1] = 2 and laPlain[2] = 30, ;
       "rows " + transform(laPlain[1]) + ", sum " + transform(laPlain[2]))
* the fix: with the clause it sees what the user sees (3 rows, 11 + 20 + 30)
=Check("WITH (BUFFERING = .T.) sees unsaved rows", laBuf[1] = 3 and laBuf[2] = 61, ;
       "rows " + transform(laBuf[1]) + ", sum " + transform(laBuf[2]))

=tablerevert(.t., "curProbe")
use in curProbe
=strtofile("DONE" + chr(13) + chr(10), gcProbeOut, 1)
on error
return

procedure Check(tcName, tlOk, tcSeen)
   =strtofile(iif(m.tlOk, "PASS ", "FAIL ") + m.tcName + " (" + m.tcSeen + ")" + chr(13) + chr(10), gcProbeOut, 1)
endproc
