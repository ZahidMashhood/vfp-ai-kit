# reportshot.ps1 - look at a report without a preview window: renders it in a hidden VFP, saves pages as PNG and
# lists every text it draws, with page and position (docs/12-reports.md).
#
#   .\tools\reportshot.ps1 -Report Reports\invoice.frx -Prep D:\Work\MyApp\.scratch\invoice_data.prg
#   .\tools\reportshot.ps1 -Report Reports\customers.frx -Dir D:\Work\MyApp\.scratch\data -Pages 3
#
# -Report  the .frx (its .frt beside it)
# -Prep    a .prg run first that opens / prepares the data the report reads (USE, SELECT ... INTO CURSOR, your
#          dev start-up ...). It must not show anything. Optional.
# -Dir     folder to CD to before -Prep and the report (e.g. the data folder). Optional.
# -Pages   how many pages to save as PNG (default 3)
# -Out     output folder (default <project>\.scratch\reportshot: the git top folder the tool sits in; %TEMP% outside
#          git). Only the files this tool writes are removed from it first - nothing else in the folder is touched.
# -NoDpiAware  leave out SetProcessDPIAware: only to see the quarter-page fault on a scaled display (a control)
# Output: page<n>.png, texts.txt (tab-separated: page, FRX record, left, top, width, height in 1/960 in, text),
# log.txt (PAGES / DONE / ERROR). Read only: it writes nothing but -Out, unless your -Prep does.
param([Parameter(Mandatory)][string]$Report, [string]$Prep = '', [string]$Dir = '', [int]$Pages = 3,
      [string]$Out = '', [switch]$NoDpiAware, [int]$TimeoutSec = 300)
# $PSScriptRoot is empty in a param() default under "powershell -File", so the default is set here
if (-not $Out) {
   $top = if (Get-Command git -ErrorAction SilentlyContinue) { & git -C $PSScriptRoot rev-parse --show-toplevel 2>$null }
   $Out = if ($top) { Join-Path ($top -replace '/', '\') '.scratch\reportshot' } else { Join-Path $env:TEMP 'reportshot' }
}
$Report = (Resolve-Path $Report).Path
if ($Prep) { $Prep = (Resolve-Path $Prep).Path }
New-Item -ItemType Directory -Force $Out | Out-Null
# an old result must never read as a fresh one - but remove only what this tool writes
Get-ChildItem $Out -File | Where-Object { $_.Name -match '^(page\d+\.png|texts\.txt|log\.txt|run\.prg|run\.fxp)$' } | Remove-Item -Force
$prg = Join-Path $PSScriptRoot 'reportshot.prg'
$cd  = if ($Dir) { "cd `"$((Resolve-Path $Dir).Path)`"" } else { "cd `"$(Split-Path $Report)`"" }
$dpi = if ($NoDpiAware) { '.F.' } else { '.T.' }
$run = Join-Path $Out 'run.prg'
[IO.File]::WriteAllText($run, "$cd`r`ndo `"$prg`" with `"$Report`", `"$Out`", $Pages, `"$Prep`", $dpi`r`n", [Text.Encoding]::GetEncoding(1252))
& (Join-Path $PSScriptRoot 'run-vfp.ps1') -Cmd "do `"$run`"" -TimeoutSec $TimeoutSec | Out-Null
$log = Join-Path $Out 'log.txt'
if (-not (Test-Path $log)) { 'ERROR no log - the run did not finish (the watchdog stopped it, or VFP failed to start)'; exit 1 }
Get-Content $log
Get-ChildItem $Out -Filter page*.png | ForEach-Object {
   Add-Type -AssemblyName System.Drawing
   $img = [Drawing.Image]::FromFile($_.FullName); "{0}  {1} x {2} px" -f $_.Name, $img.Width, $img.Height; $img.Dispose()
}
"texts: $(Join-Path $Out 'texts.txt')"
if ((Get-Content $log) -match '^ERROR' -or -not ((Get-Content $log) -contains 'DONE')) { exit 1 } else { exit 0 }
