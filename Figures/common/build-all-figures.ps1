param(
  [string]$FiguresRoot = (Split-Path -Parent $PSScriptRoot),
  [switch]$NoPng
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$root = (Resolve-Path -LiteralPath $FiguresRoot).Path
$builder = Join-Path $root "common/build-figure.ps1"

if (-not (Test-Path -LiteralPath $builder)) {
  throw "Could not find builder at $builder"
}

$figures = Get-ChildItem -LiteralPath $root -Recurse -Filter "figure.tex" -File |
  Where-Object { $_.FullName -notmatch "\\build\\" } |
  Sort-Object FullName

if ($figures.Count -eq 0) {
  Write-Host "No figure.tex files found under $root"
  return
}

$failed = @()

foreach ($figure in $figures) {
  $dir = $figure.Directory.FullName
  $relative = Resolve-Path -LiteralPath $dir -Relative
  Write-Host ""
  Write-Host "==> Building $relative"

  try {
    & $builder -FigureDir $dir -NoPng:$NoPng
    if ($LASTEXITCODE) {
      throw "build-figure.ps1 exited with $LASTEXITCODE"
    }
  } catch {
    $failed += [pscustomobject]@{
      Figure = $dir
      Error = $_.Exception.Message
    }
    Write-Warning $_.Exception.Message
  }
}

Write-Host ""
if ($failed.Count -gt 0) {
  Write-Host "Failed figures:"
  foreach ($failure in $failed) {
    Write-Host "- $($failure.Figure): $($failure.Error)"
  }
  exit 1
}

Write-Host "All $($figures.Count) figures built successfully."
