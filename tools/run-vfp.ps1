# run-vfp.ps1 - run ONE VFP command in a hidden VFP (COM), with a watchdog; stops only the VFP it started.
#
#   .\tools\run-vfp.ps1 -Cmd "do D:\Work\MyApp\.scratch\myprobe.prg" -TimeoutSec 120
#
# For anything more than one command, write a .prg, run it with "do <path>", have it write its results to a
# file (STRTOFILE) and read that file afterwards. Give the .prg an ON ERROR that writes to that file too:
# an unhandled error raises a dialog nobody sees, and the run hangs until the watchdog stops it.
# "DoCmd error: The remote procedure call failed" after the timeout = the watchdog stopped a hung VFP.
# Your own VFP sessions are never touched: the script notes which vfp9 processes existed before it started.
# Run one at a time - two at once have given COM errors (80080005) and runs with no output.
param([Parameter(Mandatory)][string]$Cmd, [int]$TimeoutSec = 120)
$before = @(Get-Process vfp9 -ErrorAction SilentlyContinue | ForEach-Object Id)
$vfp = New-Object -ComObject VisualFoxPro.Application
$vfp.Visible = $false
$new = @(Get-Process vfp9 | Where-Object { $before -notcontains $_.Id } | ForEach-Object Id)
$job = Start-Job -ArgumentList (,$new), $TimeoutSec { param($ids, $t) Start-Sleep $t; $ids | ForEach-Object { Stop-Process -Id $_ -Force -ErrorAction SilentlyContinue } }
try { $vfp.DoCmd($Cmd); "DoCmd returned" } catch { "DoCmd error: $($_.Exception.Message)" }
try { $vfp.DoCmd("quit") } catch { }   # quit always ends with an RPC error - expected
Stop-Job $job -ErrorAction SilentlyContinue; Remove-Job $job -Force -ErrorAction SilentlyContinue
Start-Sleep 1
$new | ForEach-Object { Stop-Process -Id $_ -Force -ErrorAction SilentlyContinue }
