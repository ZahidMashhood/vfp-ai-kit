# check-libraries.ps1 - is docs/14-community-libraries.md still true? Asks GitHub about every repository the page
# links to and flags what changed. Read only: it prints, and writes nothing.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\check-libraries.ps1
#   .\tools\check-libraries.ps1 -Only atlopes          # only links containing this text
#
# Flags:  NOT FOUND  the repository is gone (or private)
#         MOVED      GitHub answers with another name - update the link
#         ARCHIVED   read-only now: keep only if nothing better exists
#         FORK       a fork with nothing of its own - link its source instead (shown)
#                    (a fork with commits its source lacks is the kept-up copy: a note, not counted)
#         NEWER      pushed after the page's "last change" month - update the date (and look at what changed)
#         QUIET      no push for 4 years or more - fine for finished tools, but say so
#         LICENCE    the licence GitHub sees differs from the page's column
# GitHub allows 60 requests an hour without a login. For more, set GITHUB_TOKEN to a token with no scopes
# (it is read from the environment and never printed). The script stops before it would run out.
param([string]$Page = '', [string]$Only = '')
if (-not $Page) { $Page = Join-Path $PSScriptRoot '..\docs\14-community-libraries.md' }   # $PSScriptRoot is empty in a param() default
$Page = (Resolve-Path $Page).Path
$headers = @{ 'User-Agent' = 'vfp-ai-kit-check'; Accept = 'application/vnd.github+json' }
if ($env:GITHUB_TOKEN) { $headers.Authorization = "Bearer $env:GITHUB_TOKEN" }

# every table row with a github.com/<owner>/<repo> link; the licence and last-change columns come from the row
$rows = @(foreach ($line in (Get-Content $Page -Encoding UTF8)) {   # @(): one row is still an array (.Count)
   if ($line -notmatch '^\|\s*\[([^\]]+)\]\(https://github\.com/([\w.-]+/[\w.-]+)\)') { continue }
   $repo = $Matches[2]
   if ($Only -and $repo -notlike "*$Only*") { continue }
   $cells = $line.Trim('|').Split('|') | ForEach-Object { $_.Trim() }
   [pscustomobject]@{ Repo = $repo; Licence = $cells[-2]; Last = $cells[-1] }
})
if (-not $rows) { "no repository links found in $Page$(if ($Only) { " matching '$Only'" })"; exit 1 }

$rl = (Invoke-RestMethod https://api.github.com/rate_limit -Headers $headers).resources.core
if ($rl.remaining -lt $rows.Count) {
   $when = [DateTimeOffset]::FromUnixTimeSeconds($rl.reset).LocalDateTime.ToString('HH:mm')
   "GitHub allows $($rl.remaining) more requests until $when, and $($rows.Count) are needed - use -Only, wait, or set GITHUB_TOKEN"
   exit 1
}

$problems = 0
foreach ($r in $rows) {
   try { $x = Invoke-RestMethod "https://api.github.com/repos/$($r.Repo)" -Headers $headers -ErrorAction Stop }
   catch { "{0,-40} NOT FOUND" -f $r.Repo; $problems++; continue }
   $flags = @(); $notes = @()
   if ($x.full_name -ne $r.Repo) { $flags += "MOVED to $($x.full_name)" }
   if ($x.archived) { $flags += 'ARCHIVED' }
   # a fork with commits its source lacks is the copy that is kept up (VFPX/GoFish, VFPX/DynamicForms): a note,
   # not a flag. Asked with GitHub's compare (one more request); a later push date alone proves nothing - a copy
   # made after the source's last change has a later date too (vfp9/FoxUnit: forked 2024-06, source 2024-05)
   if ($x.fork) {
      $ahead = $null
      try {
         $cmp = Invoke-RestMethod ("https://api.github.com/repos/{0}/compare/{1}...{2}:{3}" -f $x.source.full_name, `
                   $x.source.default_branch, $x.owner.login, $x.default_branch) -Headers $headers -ErrorAction Stop
         $ahead = [int]$cmp.ahead_by
      } catch { }
      if ($ahead -gt 0) { $notes += "fork of $($x.source.full_name), $ahead commits ahead of it" }
      elseif ($null -eq $ahead) { $flags += "FORK of $($x.source.full_name) (could not compare)" }
      else { $flags += "FORK of $($x.source.full_name), nothing of its own" }
   }
   $pushed = ([datetime]$x.pushed_at).ToString('yyyy-MM')
   if ($r.Last -match '^\d{4}-\d{2}$' -and $pushed -gt $r.Last) { $flags += "NEWER (pushed $pushed, page says $($r.Last))" }
   if (([datetime]$x.pushed_at) -lt (Get-Date).AddYears(-4)) { $flags += "QUIET since $pushed" }
   $lic = if ($x.license -and $x.license.spdx_id -ne 'NOASSERTION') { $x.license.spdx_id } else { '' }
   # the page's "no licence" mark is an em dash; written as [char]0x2014 because PowerShell 5.1 reads a script
   # saved without a BOM in the ANSI code page, and a literal em dash here would never match
   $pageLic = if ($r.Licence -in [string][char]0x2014, '-', 'see repo') { '' } else { $r.Licence }
   if ($r.Licence -ne 'see repo' -and $lic -ne $pageLic) { $flags += "LICENCE now '$(if ($lic) { $lic } else { 'none' })', page says '$($r.Licence)'" }
   if ($flags | Where-Object { $_ -notmatch '^QUIET' }) { $problems++ }
   $text = if ($flags) { $flags -join '; ' } else { "ok ($pushed, $($x.stargazers_count) stars)" }
   if ($notes) { $text += '; ' + ($notes -join '; ') }
   "{0,-40} {1}" -f $r.Repo, $text
}
''
"$($rows.Count) checked, $problems to look at."
exit ([int]($problems -gt 0))
