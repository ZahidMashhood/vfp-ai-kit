# Exact text replacements in a code page 1252, CRLF text file (.sc2 / .vc2 / .prg) that change nothing else.
# Claude's Edit tool refuses cp1252 files and strips trailing blanks; Git Bash sed -i drops every CR
# (docs/05-forms-as-text.md).
#
#   .\tools\sc2edit.ps1 -File Forms\customer.sc2 -PairsFile <pairs.ps1>
#
# The pairs file is PowerShell that sets  $Pairs = @( @(<old text>, <new text>), ... )  - here-strings @' ... '@
# suit multi-line code - with ~T~ standing for a tab. The pairs apply in order; each old text must occur exactly
# once in the text as the pairs before it left it, or nothing is written. Line ends in the pairs become CRLF.
param([Parameter(Mandatory)] [string]$File, [Parameter(Mandatory)] [string]$PairsFile)
$File = (Resolve-Path $File).Path   # .NET resolves a relative path against the process folder, not PowerShell's
$enc = [Text.Encoding]::GetEncoding(1252)
. $PairsFile
if ($Pairs.Count -eq 2 -and $Pairs[0] -is [string]) { $Pairs = @(, $Pairs) }   # ONE pair: @( @(a, b) ) flattens to @(a, b)
$t = [IO.File]::ReadAllText($File, $enc)
$n = 0
foreach ($p in $Pairs) {
   $n++
   if ($p.Count -ne 2 -or $p[0] -isnot [string] -or $p[1] -isnot [string]) { throw "pair $n is not @(<old text>, <new text>) - nothing written" }
   $old = ($p[0] -replace "`r`n", "`n" -replace "`n", "`r`n").Replace('~T~', "`t")
   $new = ($p[1] -replace "`r`n", "`n" -replace "`n", "`r`n").Replace('~T~', "`t")
   $hits = ([regex]::Matches($t, [regex]::Escape($old))).Count
   if ($hits -ne 1) { throw "pair $n : old text found $hits times - nothing written" }
   $t = $t.Replace($old, $new)
}
[IO.File]::WriteAllText($File, $t, $enc)
"applied $n replacements to $File"
