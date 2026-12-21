<#
.SYNOPSIS
  vetted-claude-skills installer for Windows (Windows PowerShell 5.1 or PowerShell 7+).

.DESCRIPTION
  Does the same as install.sh, and nothing more:
    1. reads skills.tsv (next to this file)
    2. downloads each chosen skill from its original GitHub repo at the exact
       commit that was reviewed (never a newer, unreviewed version)
    3. copies the skill folder into %USERPROFILE%\.claude\skills (or -Dest)
  It never runs the skills' own scripts and never edits Claude Code settings.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\install.ps1 -List
  powershell -ExecutionPolicy Bypass -File .\install.ps1 think agents
  powershell -ExecutionPolicy Bypass -File .\install.ps1 -All -DryRun
  powershell -ExecutionPolicy Bypass -File .\install.ps1 -Uninstall teach
#>
[CmdletBinding()]
param(
  [Parameter(Position = 0, ValueFromRemainingArguments = $true)]
  [string[]] $Names = @(),
  [switch] $List,
  [switch] $All,
  [switch] $DryRun,
  [switch] $Uninstall,
  [switch] $Help,
  [string] $Dest = ''
)

Set-StrictMode -Version 2
$ErrorActionPreference = 'Stop'

$Marker = '.vetted-claude-skills'
$Manifest = Join-Path $PSScriptRoot 'skills.tsv'
if (-not $Dest) {
  if ($env:CLAUDE_SKILLS_DIR) { $Dest = $env:CLAUDE_SKILLS_DIR }
  else { $Dest = Join-Path (Join-Path $HOME '.claude') 'skills' }
}

function Show-Usage {
  @'
Usage: .\install.ps1 [options] <pack|skill>...

  .\install.ps1 -List                show every pack and skill
  .\install.ps1 think agents         install whole packs
  .\install.ps1 mcp-builder teach    install single skills
  .\install.ps1 -All                 install everything

Options:
  -List         list packs and skills, install nothing
  -All          select every skill
  -DryRun       show what would happen, change nothing
  -Dest DIR     install into DIR (default: %USERPROFILE%\.claude\skills)
  -Uninstall    remove the named skills (only ones this script installed)
  -Help         show this help

If Windows blocks the script, run it as:
  powershell -ExecutionPolicy Bypass -File .\install.ps1 -List

Run it again later to update skills it installed to the newest reviewed version.
'@ | Write-Host
}

# Run git without letting its progress messages on stderr stop the script (a Windows PowerShell 5.1 quirk).
function Invoke-Git([string[]] $GitArgs) {
  $old = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  try { $out = & git @GitArgs 2>&1 } finally { $ErrorActionPreference = $old }
  if ($LASTEXITCODE -ne 0) { throw "git $($GitArgs -join ' ') failed:`n$($out | Out-String)" }
  return $out
}

if ($Help) { Show-Usage; exit 0 }
if (-not (Test-Path -LiteralPath $Manifest)) { Write-Error 'skills.tsv not found next to install.ps1'; exit 1 }
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
  Write-Error 'git is required. Install it from https://git-scm.com/download/win and open a new terminal.'
  exit 1
}

$rows = @(Get-Content -LiteralPath $Manifest -Encoding UTF8 |
  Where-Object { $_.Trim() -and -not $_.StartsWith('#') } |
  ForEach-Object {
    $f = $_ -split "`t"
    if ($f.Count -ne 8) { throw "Bad row in skills.tsv (needs 8 tab-separated columns): $_" }
    [pscustomobject]@{ Name = $f[0]; Pack = $f[1]; Repo = $f[2]; Commit = $f[3]
                       Path = $f[4]; License = $f[5]; Needs = $f[6]; Summary = $f[7] }
  })

if ($List) {
  $last = ''
  foreach ($r in $rows) {
    if ($r.Pack -ne $last) { Write-Host ''; Write-Host "[$($r.Pack)]"; $last = $r.Pack }
    Write-Host ('  {0,-30} {1}' -f $r.Name, $r.Summary)
  }
  Write-Host ''
  Write-Host 'Install a pack: .\install.ps1 <pack>    One skill: .\install.ps1 <skill>    Everything: .\install.ps1 -All'
  exit 0
}

if (-not $All -and $Names.Count -eq 0) { Show-Usage; exit 1 }

foreach ($w in $Names) {
  if (-not ($rows | Where-Object { $_.Name -eq $w -or $_.Pack -eq $w })) {
    Write-Error "Unknown pack or skill: $w   (see .\install.ps1 -List)"
    exit 1
  }
}

# Selected skill names. Installing also pulls in skills a choice depends on.
$selected = New-Object System.Collections.Generic.List[string]
foreach ($r in $rows) {
  if ($All -or ($Names -contains $r.Name) -or ($Names -contains $r.Pack)) {
    if (-not $selected.Contains($r.Name)) { $selected.Add($r.Name) }
    if (-not $Uninstall -and $r.Needs -ne '-') {
      foreach ($d in ($r.Needs -split ',')) { if (-not $selected.Contains($d)) { $selected.Add($d) } }
    }
  }
}

$tmp = Join-Path ([IO.Path]::GetTempPath()) ('vetted-skills-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
$sources = @{}

function Get-Source([string] $Repo, [string] $Commit) {
  if (-not $sources.ContainsKey($Commit)) {
    $dir = Join-Path $tmp "src-$Commit"
    Write-Host "  downloading $Repo @ $($Commit.Substring(0, 7))"
    Invoke-Git @('init', '-q', $dir) | Out-Null
    Invoke-Git @('-C', $dir, 'fetch', '-q', '--depth', '1', "https://github.com/$Repo.git", $Commit) | Out-Null
    # keep files byte-for-byte as reviewed (no CRLF conversion)
    Invoke-Git @('-C', $dir, '-c', 'core.autocrlf=false', '-c', 'advice.detachedHead=false', 'checkout', '-q', 'FETCH_HEAD') | Out-Null
    $sources[$Commit] = $dir
  }
  return $sources[$Commit]
}

function Read-Stamp([string] $Dir) {
  $p = Join-Path $Dir $Marker
  if (Test-Path -LiteralPath $p) { return ([IO.File]::ReadAllText($p)).Trim() }
  return $null
}

$changed = 0
$unchanged = 0
try {
  if (-not $DryRun -and -not $Uninstall) { New-Item -ItemType Directory -Force -Path $Dest | Out-Null }

  foreach ($r in $rows) {
    if (-not $selected.Contains($r.Name)) { continue }
    if (-not $r.Name -or $r.Name.StartsWith('.') -or $r.Name -match '[\\/]') { throw "Bad skill name in skills.tsv: '$($r.Name)'" }
    $target = Join-Path $Dest $r.Name

    if ($r.Repo -eq '.') {
      try { $sha = ((Invoke-Git @('-C', $PSScriptRoot, 'rev-parse', '--short', 'HEAD')) | Select-Object -First 1).ToString().Trim() }
      catch { $sha = 'local' }
      $stamp = "vetted-claude-skills:$sha"
    } else {
      $stamp = "$($r.Repo)@$($r.Commit)"
    }
    $current = Read-Stamp $target

    if ($Uninstall) {
      if ($current) {
        if ($DryRun) { Write-Host "would remove   $($r.Name)" }
        else { Remove-Item -LiteralPath $target -Recurse -Force; Write-Host "removed        $($r.Name)" }
        $changed++
      } elseif (Test-Path -LiteralPath $target) {
        Write-Host "left alone     $($r.Name) (not installed by this script)"; $unchanged++
      } else {
        Write-Host "not installed  $($r.Name)"; $unchanged++
      }
      continue
    }

    $verb = 'install'
    if (Test-Path -LiteralPath $target) {
      if (-not $current) { Write-Host "skipped        $($r.Name) (you already have a skill with this name)"; $unchanged++; continue }
      if ($current -eq $stamp) { Write-Host "up to date     $($r.Name)"; $unchanged++; continue }
      $verb = 'update'
    }

    if ($DryRun) {
      Write-Host "would $verb  $($r.Name)   <- $($r.Repo)/$($r.Path) ($($r.License))"; $changed++; continue
    }

    if ($r.Repo -eq '.') { $src = Join-Path $PSScriptRoot $r.Path }
    else {
      if (-not (Test-Path -LiteralPath $tmp)) { New-Item -ItemType Directory -Path $tmp | Out-Null }
      $src = Join-Path (Get-Source $r.Repo $r.Commit) $r.Path
    }
    if (-not (Test-Path -LiteralPath (Join-Path $src 'SKILL.md'))) { throw "No SKILL.md for $($r.Name) at $($r.Repo)/$($r.Path)" }

    if (Test-Path -LiteralPath $target) { Remove-Item -LiteralPath $target -Recurse -Force }
    Copy-Item -LiteralPath $src -Destination $target -Recurse
    [IO.File]::WriteAllText((Join-Path $target $Marker), "$stamp`n")
    Write-Host ('{0,-15}{1}' -f ($verb.TrimEnd('e') + 'ed'), $r.Name)
    $changed++
  }
}
finally {
  if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue }
}

Write-Host ''
if ($Uninstall) { Write-Host "Removed $changed, skipped $unchanged." }
elseif ($DryRun) { Write-Host "Dry run: $changed would change, $unchanged unchanged. Nothing was written." }
else {
  Write-Host "Done: $changed installed or updated, $unchanged unchanged, in $Dest"
  Write-Host "Start a new Claude Code session if the new skills don't show up yet."
}
