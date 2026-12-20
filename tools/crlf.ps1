# LF -> CRLF in code page 1252 text files, as the repo stores its VFP sources (.prg, .sc2, .vc2) - after the
# Write tool (it writes LF) or anything else that dropped the CRs. .gitattributes says "* -text", so git does
# not convert: a file left LF shows as wholly changed. -NoFinalNewline drops the last CRLF, for a file whose
# committed version has none ("\ No newline at end of file" in git diff). 2026-11-11.
#
#   .\tools\crlf.ps1 -Files Programs\Acc\Vouchers\DelVch.PRG -NoFinalNewline
param([Parameter(Mandatory)] [string[]]$Files, [switch]$NoFinalNewline)
$enc = [Text.Encoding]::GetEncoding(1252)
foreach ($f in $Files) {
   $f = (Resolve-Path $f).Path   # .NET resolves a relative path against the process folder, not PowerShell's
   $t = [IO.File]::ReadAllText($f, $enc) -replace "`r`n", "`n" -replace "`n", "`r`n"
   if ($NoFinalNewline) { $t = $t.TrimEnd("`r", "`n") }
   [IO.File]::WriteAllText($f, $t, $enc)
   "crlf: $f"
}
