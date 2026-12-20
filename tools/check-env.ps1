# check-env.ps1 - is this machine ready for AI work on a VFP project?
# Checks each tool docs/01-install.md asks for and prints OK / MISSING / WARN with what to do.
# Read only: it changes nothing. With -StartVfp it also starts one hidden VFP through COM and closes it again.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\check-env.ps1
#   .\tools\check-env.ps1 -FoxBin2Prg "D:\Tools\Thor\Thor\Tools\Components\FoxBin2PRG\foxbin2prg.prg" -StartVfp
#
# -FoxBin2Prg  full path of foxbin2prg.prg (or set the environment variable VFPKIT_FOXBIN2PRG).
#              Without it the script looks in the usual Thor folders on every fixed drive.
# Exit code: 0 = nothing missing, 1 = something missing.
param([string]$FoxBin2Prg = $env:VFPKIT_FOXBIN2PRG, [switch]$StartVfp)

$missing = 0
function Say([string]$state, [string]$what, [string]$detail) {
   $color = @{ OK = 'Green'; MISSING = 'Red'; WARN = 'Yellow'; INFO = 'Gray' }[$state]
   Write-Host ("{0,-8}{1,-26}{2}" -f $state, $what, $detail) -ForegroundColor $color
   if ($state -eq 'MISSING') { $script:missing++ }
}
function FindExe([string]$name) { (Get-Command $name -ErrorAction SilentlyContinue | Select-Object -First 1).Source }

# 1. PowerShell
Say INFO 'PowerShell' "$($PSVersionTable.PSVersion) ($($PSVersionTable.PSEdition))"
$pol = Get-ExecutionPolicy
if ($pol -in 'Restricted', 'AllSigned') {
   Say WARN 'Execution policy' "$pol - run scripts with: powershell -NoProfile -ExecutionPolicy Bypass -File <script>"
} else { Say OK 'Execution policy' $pol }

# 2. Visual FoxPro and its COM server
$clsid = (Get-ItemProperty 'Registry::HKEY_CLASSES_ROOT\VisualFoxPro.Application\CLSID' -ErrorAction SilentlyContinue).'(default)'
if (-not $clsid) {
   Say MISSING 'VFP COM server' 'VisualFoxPro.Application not registered - run "vfp9.exe /regserver" once, as administrator'
} else {
   $srv = $null
   foreach ($k in "Registry::HKEY_CLASSES_ROOT\CLSID\$clsid\LocalServer32", "Registry::HKEY_CLASSES_ROOT\WOW6432Node\CLSID\$clsid\LocalServer32") {
      $v = (Get-ItemProperty $k -ErrorAction SilentlyContinue).'(default)'
      if ($v) { $srv = ($v -replace '"', '' -replace '\s+/automation.*$', '' -replace '\s+-automation.*$', '').Trim(); break }
   }
   if ($srv -and (Test-Path $srv)) {
      $ver = (Get-Item $srv).VersionInfo.FileVersion
      if ($ver -match '^9\.0+\.0+\.(\d+)') {
         $build = [int]$Matches[1]
         if ($build -ge 7423) { Say OK 'VFP COM server' "$srv ($ver)" }
         else { Say WARN 'VFP COM server' "$srv ($ver) - older than SP2 + Hotfix 3 (7423); see VFPX VFP9SP2Hotfix3" }
      } else { Say WARN 'VFP COM server' "$srv (version $ver - not VFP 9?)" }
   } else { Say WARN 'VFP COM server' "registered ($clsid) but its EXE was not found: $srv" }
}

# 3. git
$git = FindExe git
if ($git) {
   Say OK 'git' ("$(& $git --version) - $git")
   $acrlf = (& $git config --global --get core.autocrlf)
   if ($acrlf -and $acrlf -ne 'false') { Say WARN 'git core.autocrlf' "$acrlf - VFP text twins must keep their bytes; use .gitattributes '* -text' in the repo (docs/02)" }
} else { Say MISSING 'git' 'not on PATH - install Git for Windows (or SourceTree, and put its git on PATH)' }

# 4. FoxBin2Prg
if (-not $FoxBin2Prg) {
   $roots = Get-PSDrive -PSProvider FileSystem | Where-Object { $_.Root -and (Test-Path $_.Root) } | ForEach-Object Root
   foreach ($r in $roots) {
      foreach ($rel in 'Thor\Thor\Tools\Components\FoxBin2PRG\foxbin2prg.prg', 'Thor\Tools\Components\FoxBin2PRG\foxbin2prg.prg', 'VFP\VfpTool\Thor\Thor\Thor\Tools\Components\FoxBin2PRG\foxbin2prg.prg', 'FoxBin2Prg\foxbin2prg.prg') {
         if (Test-Path (Join-Path $r $rel)) { $FoxBin2Prg = Join-Path $r $rel; break }
      }
      if ($FoxBin2Prg) { break }
   }
}
if ($FoxBin2Prg -and (Test-Path $FoxBin2Prg)) {
   Say OK 'FoxBin2Prg' $FoxBin2Prg
   if (-not $env:VFPKIT_FOXBIN2PRG) { Say INFO '' "tell the tools where it is: setx VFPKIT_FOXBIN2PRG `"$FoxBin2Prg`"" }
} else { Say MISSING 'FoxBin2Prg' 'not found - install it through Thor (VFPX/Thor) or from github.com/fdbozzo/foxbin2prg, then pass -FoxBin2Prg <path> or set VFPKIT_FOXBIN2PRG' }

# 5. SQL Server tools (only if your application uses SQL Server)
$sqlcmd = FindExe sqlcmd
if ($sqlcmd) { Say OK 'sqlcmd' $sqlcmd } else { Say WARN 'sqlcmd' 'not on PATH - needed only if your application uses SQL Server' }
$odbc = @(Get-OdbcDriver -Platform 32-bit -ErrorAction SilentlyContinue | Where-Object Name -match 'SQL Server' | ForEach-Object Name)
if ($odbc.Count) { Say OK 'ODBC (32-bit)' ($odbc -join '; ') }
else { Say WARN 'ODBC (32-bit)' 'no 32-bit SQL Server ODBC driver - VFP is 32-bit and needs one (ODBC Driver 17 or 18)' }

# 6. The AI agent
$claude = FindExe claude
if ($claude) { Say OK 'Claude Code' $claude } else { Say INFO 'Claude Code' 'not on PATH (fine if you use the IDE extension or another agent)' }

# 7. Optional: start VFP through COM once
if ($StartVfp -and $clsid) {
   $before = @(Get-Process vfp9 -ErrorAction SilentlyContinue | ForEach-Object Id)
   try {
      $vfp = New-Object -ComObject VisualFoxPro.Application
      $v = $vfp.Eval('version(4)')
      Say OK 'VFP through COM' "started, version(4) = $v"
      try { $vfp.DoCmd('quit') } catch { }   # quit always ends the call with an RPC error - expected
   } catch { Say MISSING 'VFP through COM' $_.Exception.Message }
   Start-Sleep 1
   Get-Process vfp9 -ErrorAction SilentlyContinue | Where-Object { $before -notcontains $_.Id } | ForEach-Object { Stop-Process -Id $_.Id -Force }
}

''
if ($missing) { "$missing missing - see docs/01-install.md"; exit 1 } else { 'Nothing missing.'; exit 0 }
