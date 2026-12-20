# dbfquery.ps1 - ask DBF data a question: one VFP SELECT, run in a hidden VFP, the result printed as CSV.
# The sqlcmd of DBF users (docs/10-dbf-data.md). Read only: it refuses anything that does not start with SELECT,
# and it opens tables SHARED (SET EXCLUSIVE OFF), so it does not lock other users out.
# Still, point it at a COPY of the data folder, not the live share: even a shared read takes locks and can
# meet a half-written record.
#
#   .\tools\dbfquery.ps1 -Data D:\Work\MyApp\.scratch\data -Sql "select custno, name from customer where balance > 1000"
#   .\tools\dbfquery.ps1 -Data D:\Work\MyApp\.scratch\data -Sql "select count(*) from invoice" -Csv D:\x.csv
#
# -Data  the folder with the tables (or a .dbc: then OPEN DATABASE is done first, and tables are found through it)
# -Sql   one SELECT statement, without INTO
# -Csv   also keep the CSV there (otherwise only printed)
# Its working files go to <project>\.scratch\dbfquery (the git top folder the tool sits in; %TEMP% outside git).
# Errors are printed (ERROR <number> <message>), and the exit code is 1.
param([Parameter(Mandatory)][string]$Data, [Parameter(Mandatory)][string]$Sql, [string]$Csv, [int]$TimeoutSec = 120)
if ($Sql.Trim() -notmatch '^(?i)select\s') { 'refused: only a SELECT statement'; exit 1 }
if ($Sql -match '(?i)\binto\s+(table|dbf|cursor|array)\b') { 'refused: no INTO - the result is written for you'; exit 1 }
$Data = (Resolve-Path $Data).Path
$top  = if (Get-Command git -ErrorAction SilentlyContinue) { & git -C $PSScriptRoot rev-parse --show-toplevel 2>$null }
$work = if ($top) { Join-Path ($top -replace '/', '\') '.scratch\dbfquery' } else { Join-Path $env:TEMP 'dbfquery' }   # the project's .scratch, not %TEMP%
New-Item -ItemType Directory -Force $work | Out-Null
$out = Join-Path $work 'result.csv'; $log = Join-Path $work 'log.txt'
Remove-Item $out, $log -ErrorAction SilentlyContinue        # an old result must never read as a fresh one
$enc = [Text.Encoding]::GetEncoding(1252)
$open = if ($Data -match '\.dbc$') { "open database `"$Data`" shared`r`nset database to (juststem(`"$Data`"))`r`ncd `"$(Split-Path $Data)`"" } else { "cd `"$Data`"" }
# the SELECT goes into a text file and is run by macro, so quotes in it need no escaping here
[IO.File]::WriteAllText("$work\query.txt", $Sql.Trim(), $enc)
$prg = @"
#define LOGFILE "$log"
on error =strtofile("ERROR " + transform(error()) + " " + message() + chr(13) + chr(10), LOGFILE, 1)
set exclusive off
set safety off
set deleted on
set talk off
$open
private pcSql
pcSql = filetostr("$work\query.txt") + " into cursor qresult nofilter readwrite"
&pcSql
if used("qresult")
   select qresult
   copy to "$out" type csv
   =strtofile("ROWS " + transform(reccount("qresult")) + chr(13) + chr(10), LOGFILE, 1)
endif
close databases all
"@
[IO.File]::WriteAllText("$work\query.prg", ($prg -replace "`r?`n", "`r`n"), $enc)
& (Join-Path $PSScriptRoot 'run-vfp.ps1') -Cmd "do `"$work\query.prg`"" -TimeoutSec $TimeoutSec | Out-Null
$logText = if (Test-Path $log) { Get-Content $log } else { @('ERROR no log - the run did not finish (see run-vfp.ps1)') }
if ($logText -match '^ERROR') { $logText; exit 1 }
if (Test-Path $out) { Get-Content $out; if ($Csv) { Copy-Item $out $Csv -Force } }
$logText
exit 0
