# keepblanks.ps1 - give back the trailing blanks an edit stripped from lines it did not change.
#
#   .\tools\keepblanks.ps1 -Files Programs\Pricing.prg[,Forms\customer.sc2 ...] [-Ref HEAD] [-DryRun]
#
# Many AI edit tools strip trailing blanks from every line they touch, and VFP files carry many (`endif `,
# FoxBin2Prg's `name = `), so a 3-line change shows as a 60-line diff. This puts the -Ref text back on every line
# that `git diff --ignore-space-at-eol` calls unchanged; the lines that really changed are left as they are.
# Afterwards `git diff --stat` and `git diff --stat --ignore-space-at-eol` agree.
# Writes the files in place (bytes kept 1:1, each file's own line ending, CRLF or LF); -DryRun only counts.
# A line that does not match -Ref apart from its trailing blanks stops that file with an error; it is not written.
# Paths are relative to the git top folder of the current directory (or full paths inside it). Needs git on the PATH.
param(
   [Parameter(Mandatory)][string[]]$Files,
   [string]$Ref = 'HEAD',
   [switch]$DryRun
)
$ErrorActionPreference = 'Stop'
$git  = (Get-Command git -ErrorAction Stop).Source
$root = ((& $git rev-parse --show-toplevel) -replace '/', '\').TrimEnd('\')
if (-not $root) { throw 'not inside a git repository' }
$enc  = [Text.Encoding]::GetEncoding(28591)    # Latin-1: every byte to one character and back, whatever the code page

foreach ($file in @($Files | ForEach-Object { $_ -split ',' } | Where-Object { $_ })) {
   $rel  = $file.Trim()
   if ([IO.Path]::IsPathRooted($rel)) { $rel = (Resolve-Path $rel).Path.Substring($root.Length).TrimStart('\') }
   $path = Join-Path $root $rel
   $text = [IO.File]::ReadAllText($path, $enc)
   $nl   = if ($text.Contains("`r`n")) { "`r`n" } else { "`n" }
   $work = $text -split [regex]::Escape($nl)
   $tmp  = [IO.Path]::GetTempFileName()
   cmd /c "`"$git`" -C `"$root`" show ${Ref}:$($rel -replace '\\', '/') > `"$tmp`""
   if ($LASTEXITCODE) { Remove-Item $tmp; throw "git show ${Ref}:$rel failed" }
   $head = [IO.File]::ReadAllText($tmp, $enc) -split [regex]::Escape($nl)
   Remove-Item $tmp
   # the lines that really changed, from the whitespace-blind diff's hunk headers
   $chgNew = New-Object 'System.Collections.Generic.HashSet[int]'
   $chgOld = New-Object 'System.Collections.Generic.HashSet[int]'
   foreach ($h in (& $git -C $root diff --no-color --no-ext-diff -U0 --ignore-space-at-eol $Ref -- $rel | Select-String '^@@ -(\d+)(?:,(\d+))? \+(\d+)(?:,(\d+))? @@')) {
      $g = $h.Matches[0].Groups
      $a = [int]$g[1].Value; $b = if ($g[2].Success) { [int]$g[2].Value } else { 1 }
      $c = [int]$g[3].Value; $d = if ($g[4].Success) { [int]$g[4].Value } else { 1 }
      for ($k = 0; $k -lt $b; $k++) { [void]$chgOld.Add($a + $k) }
      for ($k = 0; $k -lt $d; $k++) { [void]$chgNew.Add($c + $k) }
   }
   # every other line, in order, is the same as -Ref apart from its trailing blanks: take -Ref's
   $i = 1; $j = 1; $fixed = 0
   $out = New-Object System.Collections.Generic.List[string]
   while ($i -le $work.Count) {
      if ($chgNew.Contains($i)) { $out.Add($work[$i - 1]); $i++; continue }
      while ($chgOld.Contains($j)) { $j++ }
      if ($j -gt $head.Count) { throw "$rel : ran past $Ref at line $i - not written" }
      if ($work[$i - 1].TrimEnd() -ne $head[$j - 1].TrimEnd()) { throw "$rel : line $i does not match $Ref line $j - not written" }
      if ($work[$i - 1] -cne $head[$j - 1]) { $fixed++ }
      $out.Add($head[$j - 1]); $i++; $j++
   }
   if ($fixed -and -not $DryRun) { [IO.File]::WriteAllText($path, ($out -join $nl), $enc) }
   "{0} : {1} line(s) {2}" -f $rel, $fixed, $(if ($DryRun) { 'would get their blanks back (dry run)' } else { 'given their blanks back' })
}
