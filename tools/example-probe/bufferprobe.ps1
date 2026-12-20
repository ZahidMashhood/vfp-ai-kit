# bufferprobe.ps1 - runs bufferprobe.prg in a hidden VFP and reports. An example of the probe pattern
# (docs/04-headless-vfp.md): delete the old result first, run with a watchdog, read the result file, exit code.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\example-probe\bufferprobe.ps1
#
# Writes only its result file, in <project>\.scratch (the git top folder it sits in; %TEMP% outside git).
# Exit code 0 = every check PASS and the run reached DONE.
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$top  = if (Get-Command git -ErrorAction SilentlyContinue) { & git -C $here rev-parse --show-toplevel 2>$null }
$dir  = if ($top) { Join-Path ($top -replace '/', '\') '.scratch' } else { $env:TEMP }
New-Item -ItemType Directory -Force $dir | Out-Null
$out  = Join-Path $dir 'bufferprobe.txt'
if (Test-Path $out) { Remove-Item $out -Force }     # an old result must never read as a fresh one
& (Join-Path $here '..\run-vfp.ps1') -Cmd "do `"$here\bufferprobe.prg`" with `"$out`"" -TimeoutSec 60
if (-not (Test-Path $out)) { 'FAIL no result file - the probe did not run'; exit 1 }
$lines = Get-Content $out
$lines
if (($lines -match '^(FAIL|ERROR)').Count -or -not ($lines -contains 'DONE')) { 'PROBE FAILED'; exit 1 }
'PROBE PASSED'; exit 0
