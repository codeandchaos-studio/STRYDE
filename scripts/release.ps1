param(
  [ValidateSet("patch", "minor", "major")]
  [string]$Bump = "patch",
  [switch]$DryRun
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Push-Location $root

try {
  $pubspecPath = Join-Path $root "pubspec.yaml"
  if (-not (Test-Path $pubspecPath)) {
    throw "pubspec.yaml not found at $pubspecPath"
  }

  $content = Get-Content -Path $pubspecPath -Raw
  $match = [regex]::Match($content, "(?m)^version:\s*(\d+)\.(\d+)\.(\d+)\+(\d+)\s*$")
  if (-not $match.Success) {
    throw "Could not parse version line in pubspec.yaml (expected X.Y.Z+N)."
  }

  $maj = [int]$match.Groups[1].Value
  $min = [int]$match.Groups[2].Value
  $pat = [int]$match.Groups[3].Value
  $bld = [int]$match.Groups[4].Value

  switch ($Bump) {
    "major" { $maj += 1; $min = 0; $pat = 0 }
    "minor" { $min += 1; $pat = 0 }
    "patch" { $pat += 1 }
  }
  $bld += 1

  $nextSemver = "$maj.$min.$pat"
  $nextFull = "$nextSemver+$bld"
  $tag = "v$nextSemver"

  Write-Host "Current version : $($match.Groups[1].Value).$($match.Groups[2].Value).$($match.Groups[3].Value)+$($match.Groups[4].Value)"
  Write-Host "Next version    : $nextFull ($tag)"

  if ($DryRun) {
    Write-Host "Dry run complete. No files changed and nothing pushed."
    exit 0
  }

  if (-not (Test-Path (Join-Path $root ".git"))) {
    throw "This folder is not a git repository yet. Initialize and push main first."
  }

  $updated = [regex]::Replace(
    $content,
    "(?m)^version:\s*\d+\.\d+\.\d+\+\d+\s*$",
    "version: $nextFull",
    1
  )
  Set-Content -Path $pubspecPath -Value $updated -NoNewline

  git add pubspec.yaml
  if ($LASTEXITCODE -ne 0) { throw "git add failed" }

  git commit -m "Release $nextSemver"
  if ($LASTEXITCODE -ne 0) { throw "git commit failed" }

  git tag -a $tag -m "STRYDE $nextSemver"
  if ($LASTEXITCODE -ne 0) { throw "git tag failed" }

  git push origin HEAD
  if ($LASTEXITCODE -ne 0) { throw "git push HEAD failed" }

  git push origin $tag
  if ($LASTEXITCODE -ne 0) { throw "git push tag failed" }

  Write-Host ""
  Write-Host "Done! Pushed $tag to GitHub."
  Write-Host "GitHub Actions will now sign, build, and publish the release APK automatically."
  Write-Host "Installed apps will show 'New Feature Available' once the release is live."
} finally {
  Pop-Location
}
