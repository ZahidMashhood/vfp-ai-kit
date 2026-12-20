# Stage ONE block of a file that also holds other uncommitted changes (another session's, or the developer's), so a
# commit takes only your part. The index gets HEAD's version of the file with the block - cut from the working file -
# inserted after an anchor text that HEAD has exactly once. The working file is never touched; the other changes stay
# unstaged. Dry run by default: shows the diff it would stage. -Apply writes the index. Useful when two AI
# sessions (or you and one) changed the same docs file and each must commit only its own part.
#
#   .\tools\git-stage-block.ps1 -Path docs\ai\tooling.md `
#        -BlockStart '- `Tools\Pricing\priceprobe.ps1`' -BlockEnd "found by this probe's control.{NL}" `
#        -Anchor '## Probes{NL}'                                                                   # look
#   ... -Apply                                                                                   # stage
#
# {NL} in -BlockStart / -BlockEnd / -Anchor stands for the file's line end (CRLF or LF, taken from the file).
# The block runs from the first -BlockStart in the working file to the end of the first -BlockEnd after it.
# Refused, nothing staged: the block or anchor not found, the anchor not exactly once in HEAD, HEAD already
# holding the block, the file already staged (unless -Force), or a file not in HEAD (a new file: git add it).
# For more than one block in a file, run it again: the second run builds on the index, not HEAD (-FromIndex).
# -Encoding: utf8 (default; a BOM in HEAD is kept) or 1252 (.prg / .sc2 / .vc2 - and their trailing blanks are kept).
#
# -Replace (2026-12-15): for a change that REPLACES lines HEAD has - HEAD's version with exact replacements instead of
# an inserted block. Each -Old (the text as HEAD has it, found there exactly once) becomes the -New in the same place
# in the list; an empty -New deletes. Dry run by default, -Apply stages, -FromIndex builds on the index, as above.
#
#   .\tools\git-stage-block.ps1 -Path docs\ai\open-items.md -Replace `
#        -Old "  Next: the old line.`n" -New "  Next: the new line,`n  and one more.`n"                 # look
#   ... -Apply                                                                                   # stage
#
# Byte for byte: the file is handled as Latin-1 (one byte = one character), so only the replaced bytes change - line
# ends, BOM, code page and trailing blanks stay as HEAD has them. -Encoding says how -Old / -New become bytes. Their
# line breaks (`n or `r`n) become HEAD's line end; {NL} is NOT a token here - a text may contain it as text - only in
# the insert mode's markers. Refused, nothing staged: an -Old not found or found
# more than once, two -Old that overlap, -Old and -New not in pairs, an -Old equal to its -New, or a -New the working
# file does not hold (the index would get text the file does not have).
param(
   [Parameter(Mandatory)][string]$Path,
   [Parameter(Mandatory, ParameterSetName = 'Insert')][string]$BlockStart,
   [Parameter(Mandatory, ParameterSetName = 'Insert')][string]$BlockEnd,
   [Parameter(Mandatory, ParameterSetName = 'Insert')][string]$Anchor,
   [Parameter(Mandatory, ParameterSetName = 'Replace')][switch]$Replace,
   [Parameter(Mandatory, ParameterSetName = 'Replace')][string[]]$Old,
   [Parameter(Mandatory, ParameterSetName = 'Replace')][AllowEmptyString()][string[]]$New,
   [ValidateSet('utf8', '1252')][string]$Encoding = 'utf8',
   [switch]$FromIndex,
   [switch]$Force,
   [switch]$Apply
)
$ErrorActionPreference = 'Stop'
$root = (git rev-parse --show-toplevel).Trim()
$rel  = (git ls-files --full-name -- $Path)
if (-not $rel) { throw "$Path is not tracked - a new file is staged whole with git add" }
$rel  = $rel.Trim()
$full = Join-Path $root $rel
$enc  = if ($Encoding -eq '1252') { [Text.Encoding]::GetEncoding(1252) } else { New-Object Text.UTF8Encoding($false) }

if (-not $FromIndex -and -not $Force -and (git diff --cached --name-only -- $full)) {
   throw "$rel already has staged changes - use -FromIndex to add to them, or -Force to replace them with HEAD + this block"
}
$baseRef = if ($FromIndex) { ":$rel" } else { "HEAD:$rel" }      # ":path" = the index's version
$tmp = Join-Path $env:TEMP ('git-stage-block_' + [IO.Path]::GetFileName($rel))
cmd /c "git -C `"$root`" show `"$baseRef`" > `"$tmp`"" 2>$null
if ($LASTEXITCODE) { throw "git show $baseRef failed - is the file in HEAD?" }
$baseBytes = [IO.File]::ReadAllBytes($tmp)
$bom  = $baseBytes.Length -ge 3 -and $baseBytes[0] -eq 0xEF -and $baseBytes[1] -eq 0xBB -and $baseBytes[2] -eq 0xBF
$base = $enc.GetString($baseBytes, $(if ($bom) { 3 } else { 0 }), $baseBytes.Length - $(if ($bom) { 3 } else { 0 }))
$cur  = [IO.File]::ReadAllText($full, $enc)
$nl   = if ($cur.Contains("`r`n")) { "`r`n" } else { "`n" }           # the working file's line end
$nlB  = if ($base.Contains("`r`n")) { "`r`n" } elseif ($base.Contains("`n")) { "`n" } else { $nl }   # HEAD's (may differ without * -text)

if ($Replace) {
   if ($Old.Count -ne $New.Count) { throw "-Old has $($Old.Count) text(s), -New $($New.Count) - one -New for each -Old (empty to delete)" }
   $l1  = [Text.Encoding]::GetEncoding(28591)                         # Latin-1: bytes 1:1
   $raw = $l1.GetString($baseBytes)
   $wrk = $l1.GetString([IO.File]::ReadAllBytes($full))
   function ConvertTo-FileText([string]$s, [string]$eol) {            # a text given -> the file's bytes, as Latin-1
      $l1.GetString($enc.GetBytes(($s -replace "`r`n", "`n").Replace("`n", $eol)))   # no {NL} token: taken as written
   }
   $hits = @()
   for ($k = 0; $k -lt $Old.Count; $k++) {
      $no = $k + 1
      if (-not $Old[$k]) { throw "-Old $no is empty" }
      $o = ConvertTo-FileText $Old[$k] $nlB
      $n = ConvertTo-FileText $New[$k] $nlB
      if ([string]::Equals($o, $n, [StringComparison]::Ordinal)) { throw "replacement ${no}: -Old and -New are the same - nothing to stage" }
      $at = @(); $i = $raw.IndexOf($o, [StringComparison]::Ordinal)
      while ($i -ge 0) { $at += $i; $i = $raw.IndexOf($o, $i + 1, [StringComparison]::Ordinal) }
      if ($at.Count -ne 1) { throw "replacement ${no}: -Old found $($at.Count) times in $baseRef - it must be there exactly once (make it longer, or copy it from $baseRef)" }
      if ($n -and $wrk.IndexOf((ConvertTo-FileText $New[$k] $nl), [StringComparison]::Ordinal) -lt 0) {
         throw "replacement ${no}: -New is not in the working file - the index would get text the file does not have"
      }
      $hits += [pscustomobject]@{ At = $at[0]; Len = $o.Length; New = $n; No = $no }
   }
   $hits = @($hits | Sort-Object At)
   for ($k = 1; $k -lt $hits.Count; $k++) {
      if ($hits[$k].At -lt $hits[$k - 1].At + $hits[$k - 1].Len) { throw "replacements $($hits[$k - 1].No) and $($hits[$k].No) overlap in $baseRef" }
   }
   $out = $raw
   for ($k = $hits.Count - 1; $k -ge 0; $k--) { $out = $out.Remove($hits[$k].At, $hits[$k].Len).Insert($hits[$k].At, $hits[$k].New) }   # last first: earlier places stay put
   [IO.File]::WriteAllBytes($tmp, $l1.GetBytes($out))
   "$rel : $baseRef + $($hits.Count) replacement(s)"
} else {
   $BlockStart = $BlockStart.Replace('{NL}', $nl); $BlockEnd = $BlockEnd.Replace('{NL}', $nl); $Anchor = $Anchor.Replace('{NL}', $nlB)

   $i = $cur.IndexOf($BlockStart, [StringComparison]::Ordinal)
   if ($i -lt 0) { throw "block start not found in the working file" }
   $j = $cur.IndexOf($BlockEnd, $i, [StringComparison]::Ordinal)
   if ($j -lt 0) { throw "block end not found after the block start" }
   $block = $cur.Substring($i, $j + $BlockEnd.Length - $i)
   if ($nl -ne $nlB) { $block = $block.Replace($nl, $nlB) }               # staged with the line ends HEAD has
   if ($base.IndexOf($block, [StringComparison]::Ordinal) -ge 0) { throw "$baseRef already holds this block - nothing to stage" }
   $a = $base.IndexOf($Anchor, [StringComparison]::Ordinal)
   if ($a -lt 0) { throw "anchor not found in $baseRef" }
   if ($base.IndexOf($Anchor, $a + 1, [StringComparison]::Ordinal) -ge 0) { throw "anchor found more than once in $baseRef - make it longer" }

   $staged = $base.Insert($a + $Anchor.Length, $block)                 # not $new: that is -New (names ignore case)
   $bytes = $enc.GetBytes($staged)
   if ($bom) { $bytes = [byte[]](0xEF, 0xBB, 0xBF) + $bytes }
   [IO.File]::WriteAllBytes($tmp, $bytes)
   $lines = ($block -split "`r?`n").Count - $(if ($block.EndsWith("`n")) { 1 } else { 0 })
   "$rel : $baseRef + block of $lines line(s), inserted after the anchor"
}
$baseTmp = "$tmp.base"
[IO.File]::WriteAllBytes($baseTmp, $baseBytes)
git -c core.autocrlf=false --no-pager diff --no-index --no-color -U1 -- $baseTmp $tmp | Select-Object -Skip 4
Remove-Item $baseTmp -Force

if (-not $Apply) { 'dry run - nothing staged; -Apply to stage it'; return }
$mode = ((git ls-files -s -- $full) -split '\s+')[0]
$hash = (git hash-object -w --no-filters -- $tmp).Trim()            # exactly the bytes built, no line-end conversion
git update-index --cacheinfo "$mode,$hash,$rel"
if ($LASTEXITCODE) { throw "git update-index failed" }
Remove-Item $tmp -Force
"staged. git diff --cached -- $rel shows it; the working file is unchanged (git status: MM)"
