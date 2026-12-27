<#
.SYNOPSIS
    Sync a single canonical skills directory across multiple AI coding agent skill roots on Windows.
.EXAMPLE
    .\scripts\sync-skills.ps1 -SourceDir "E:\SDK\CodexData\.codex\skills" -DryRun
    .\scripts\sync-skills.ps1 -SourceDir "E:\SDK\CodexData\.codex\skills" -Mode Copy
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$SourceDir,

    [string[]]$TargetDirs = @(
        (Join-Path $HOME ".agents\skills"),
        (Join-Path $HOME ".claude\skills"),
        (Join-Path $HOME ".codex\skills"),
        (Join-Path $HOME ".gemini\config\skills")
    ),

    [ValidateSet("Junction", "Copy")]
    [string]$Mode = "Junction",

    [switch]$Force,
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$resolvedSource = (Resolve-Path -LiteralPath $SourceDir).Path
$skills = Get-ChildItem -LiteralPath $resolvedSource -Directory | Where-Object {
    Test-Path -LiteralPath (Join-Path $_.FullName "SKILL.md")
}

if (-not $skills) {
    Write-Warning "No skill folders containing SKILL.md found under $resolvedSource"
    exit 0
}

Write-Host "Source: $resolvedSource ($($skills.Count) skills, mode=$Mode, dryRun=$DryRun)"

foreach ($targetRoot in $TargetDirs) {
    $normTarget = [System.IO.Path]::GetFullPath($targetRoot)
    if ($normTarget.TrimEnd('\') -ieq $resolvedSource.TrimEnd('\')) {
        Write-Host "[SKIP] Target equals source: $normTarget"
        continue
    }

    if (-not (Test-Path -LiteralPath $normTarget)) {
        if ($DryRun) {
            Write-Host "[DRY] mkdir $normTarget"
        } else {
            New-Item -ItemType Directory -Path $normTarget -Force | Out-Null
        }
    }

    foreach ($skill in $skills) {
        $dest = Join-Path $normTarget $skill.Name
        if (Test-Path -LiteralPath $dest) {
            if (-not $Force) {
                Write-Host "[KEEP] Exists (use -Force to replace): $dest"
                continue
            }
            if ($DryRun) {
                Write-Host "[DRY] remove existing $dest"
            } else {
                Remove-Item -LiteralPath $dest -Recurse -Force
            }
        }

        if ($DryRun) {
            Write-Host "[DRY] $Mode $($skill.FullName) -> $dest"
            continue
        }

        if ($Mode -eq "Junction") {
            New-Item -ItemType Junction -Path $dest -Target $skill.FullName | Out-Null
        } else {
            Copy-Item -LiteralPath $skill.FullName -Destination $dest -Recurse -Force
        }
        Write-Host "[SYNC] $($skill.Name) -> $dest"
    }
}
