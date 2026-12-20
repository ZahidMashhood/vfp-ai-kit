# formbuild.ps1 - check and rebuild VFP forms and reports from their FoxBin2Prg text twins (docs/05-forms-as-text.md).
#
#   .\tools\formbuild.ps1 -Mode Check -Files Forms\customer
#       BEFORE editing: each .scx is exported with FoxBin2Prg to <Root>\.scratch\formbuild-check and compared with its .sc2.
#       "differs" = the text twin is stale; do not edit it - export the form first.
#   .\tools\formbuild.ps1 -Mode Build -Files Forms\customer,Programs\Pricing.prg
#       AFTER editing the .sc2: .sc2 -> .scx/.sct IN PLACE, COMPILE FORM (must leave no .ERR), then the new .scx is
#       exported again and must equal the edited .sc2 (the round trip). A .prg in the list is compiled (no .ERR).
#
# A report works the same way: -Files Reports\invoice  (.fr2 <-> .frx/.frt; nothing to compile).
# -Files     paths relative to -Root, comma-separated or an array; with or without the extension.
# -Root      the project folder; default: the git top folder of the current directory.
# -FoxBin2Prg full path of foxbin2prg.prg; default: the environment variable VFPKIT_FOXBIN2PRG (tools\check-env.ps1).
# Close the files in VFP first - VFP locks what its editors have open. Needs git on the PATH (for the comparison).
# Exit code 0 = everything passed.
param(
   [Parameter(Mandatory)] [string[]]$Files,
   [Parameter(Mandatory)] [ValidateSet('Check','Build')] [string]$Mode,
   [string]$Root,
   [string]$FoxBin2Prg = $env:VFPKIT_FOXBIN2PRG
)
$ErrorActionPreference = 'Stop'
$git = (Get-Command git -ErrorAction Stop).Source
if (-not $Root) { $Root = (& $git rev-parse --show-toplevel 2>$null); if (-not $Root) { $Root = (Get-Location).Path } }
$Root = (Resolve-Path $Root).Path.TrimEnd('\')
if (-not $FoxBin2Prg -or -not (Test-Path $FoxBin2Prg)) { throw "FoxBin2Prg not found - pass -FoxBin2Prg <path> or set VFPKIT_FOXBIN2PRG" }
$f2p  = $FoxBin2Prg
$run  = Join-Path $PSScriptRoot 'run-vfp.ps1'
$work = Join-Path $Root ".scratch\formbuild-$($Mode.ToLower())"   # on the project's drive, git-ignored - not %TEMP%
$enc  = [Text.Encoding]::GetEncoding(1252)
$Files = @($Files | ForEach-Object { $_ -split ',' } | Where-Object { $_ } | ForEach-Object { $_.Trim() -replace '/', '\' })
if (Test-Path $work) { Remove-Item $work -Recurse -Force -Confirm:$false }
New-Item -ItemType Directory -Force $work | Out-Null

$items = foreach ($f in $Files) {
   $p = if ($f -match '\.prg$') { $f }
        elseif ($f -match '\.(fr2|frx)$' -or (Test-Path (Join-Path $Root "$f.fr2"))) { ($f -replace '\.(fr2|frx)$', '') + '.fr2' }
        else { ($f -replace '\.(sc2|scx)$', '') + '.sc2' }
   $full = (Get-Item (Join-Path $Root $p)).FullName
   [pscustomobject]@{ Rel = $full.Substring($Root.Length + 1); Full = $full; IsForm = ($full -match '\.(sc2|fr2)$')
      Flat = ($full.Substring($Root.Length + 1) -replace '[\\/]', '_' -replace '\.(sc2|fr2|prg)$', '').ToLower()
      Base = [IO.Path]::GetFileNameWithoutExtension($full); Ok = $true; Note = '' }
}
function SameText([string]$a, [string]$b) {
   & $git diff --no-index --ignore-space-at-eol --quiet -- $a $b 2>$null
   return ($LASTEXITCODE -eq 0)
}

$vfp = @('set safety off', "cd `"$Root`"")
foreach ($it in $items) {
   New-Item -ItemType Directory -Force "$work\$($it.Flat)" | Out-Null
   $scx = $it.Full -replace '\.sc2$', '.scx' -replace '\.fr2$', '.frx'
   $sct = $scx -replace '\.scx$', '.sct' -replace '\.frx$', '.frt'
   $bx  = [IO.Path]::GetExtension($scx); $tx = [IO.Path]::GetExtension($sct)
   if ($Mode -eq 'Check') {
      if (-not $it.IsForm) { continue }
      Copy-Item $scx "$work\$($it.Flat)\$($it.Base)$bx"
      Copy-Item $sct "$work\$($it.Flat)\$($it.Base)$tx"
      $vfp += "DO `"$f2p`" WITH `"$work\$($it.Flat)\$($it.Base)$bx`""
   }
   elseif ($it.IsForm) {
      $vfp += "DO `"$f2p`" WITH `"$($it.Full)`""
      if ($bx -eq '.scx') {
         $vfp += "erase `"$($it.Full -replace '\.sc2$', '.err')`""
         $vfp += "compile form `"$scx`""
      }
      $vfp += "copy file `"$scx`" to `"$work\$($it.Flat)\$($it.Base)$bx`""
      $vfp += "copy file `"$sct`" to `"$work\$($it.Flat)\$($it.Base)$tx`""
      $vfp += "DO `"$f2p`" WITH `"$work\$($it.Flat)\$($it.Base)$bx`""
   }
   else {
      $vfp += "erase `"$($it.Full -replace '\.prg$', '.err')`""
      $vfp += "compile `"$($it.Full)`""
   }
}
[IO.File]::WriteAllText("$work\run.prg", ($vfp -join "`r`n") + "`r`n", $enc)
& $run -Cmd "do `"$work\run.prg`"" -TimeoutSec 900 | Out-Null

foreach ($it in $items) {
   $err = $it.Full -replace '\.(sc2|fr2|prg)$', '.err'
   if ($Mode -eq 'Build' -and (Test-Path $err)) { $it.Ok = $false; $it.Note = "compile errors: $err"; continue }
   if (-not $it.IsForm) { $it.Note = if ($Mode -eq 'Build') { 'compiled' } else { '(prg - nothing to check)' }; continue }
   $exp = "$work\$($it.Flat)\$($it.Base)$([IO.Path]::GetExtension($it.Full))"
   if (-not (Test-Path $exp)) { $it.Ok = $false; $it.Note = 'export failed'; continue }
   if (-not (SameText $exp $it.Full)) { $it.Ok = $false; $it.Note = "differs: git diff --no-index `"$exp`" `"$($it.Full)`""; continue }
   $it.Note = if ($Mode -eq 'Check') { 'text matches its binary' } elseif ($it.Full -match '\.fr2$') { 'built, round trip identical' } else { 'built, compiled, round trip identical' }
}
foreach ($it in $items) { "{0,-4} {1}  {2}" -f $(if ($it.Ok) { 'ok' } else { 'FAIL' }), $it.Rel, $it.Note }
if (@($items | Where-Object { -not $_.Ok }).Count) { 'FAILED'; exit 1 } else { 'ALL PASSED'; exit 0 }
