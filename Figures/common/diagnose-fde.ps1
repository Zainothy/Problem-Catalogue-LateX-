param(
  [string]$FigureDir = (Get-Location).Path
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Write-Status {
  param(
    [string]$Name,
    [bool]$Ok,
    [string]$Detail = ""
  )

  $marker = if ($Ok) { "OK" } else { "MISSING" }
  if ($Detail) {
    Write-Host "[$marker] $Name - $Detail"
  } else {
    Write-Host "[$marker] $Name"
  }
}

function Find-Up {
  param(
    [string]$Start,
    [string]$RelativePath
  )

  $cursor = (Resolve-Path -LiteralPath $Start).Path
  $item = Get-Item -LiteralPath $cursor
  if (-not $item.PSIsContainer) {
    $cursor = Split-Path -Parent $item.FullName
  }

  while ($cursor) {
    $candidate = Join-Path $cursor $RelativePath
    if (Test-Path -LiteralPath $candidate) {
      return (Resolve-Path -LiteralPath $candidate).Path
    }
    $parent = Split-Path -Parent $cursor
    if ($parent -eq $cursor) { break }
    $cursor = $parent
  }

  return $null
}

function Find-FigureRoot {
  param([string]$Start)

  $cursor = (Resolve-Path -LiteralPath $Start).Path
  $item = Get-Item -LiteralPath $cursor
  if (-not $item.PSIsContainer) {
    $cursor = Split-Path -Parent $item.FullName
  }

  while ($cursor) {
    if (Test-Path -LiteralPath (Join-Path $cursor "figure.tex")) {
      return (Resolve-Path -LiteralPath $cursor).Path
    }
    $parent = Split-Path -Parent $cursor
    if ($parent -eq $cursor) { break }
    $cursor = $parent
  }

  return $null
}

$repoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$figureRoot = Find-FigureRoot -Start $FigureDir

Write-Host "FDE diagnostics"
Write-Host "Repository: $repoRoot"
Write-Host "Input path:  $FigureDir"
Write-Host ""

Write-Status "Figures/common/build-figure.ps1" (Test-Path -LiteralPath (Join-Path $repoRoot "Figures/common/build-figure.ps1"))
Write-Status ".vscode/settings.json" (Test-Path -LiteralPath (Join-Path $repoRoot ".vscode/settings.json"))
Write-Status ".vscode/tasks.json" (Test-Path -LiteralPath (Join-Path $repoRoot ".vscode/tasks.json"))

if ($figureRoot) {
  Write-Status "figure root" $true $figureRoot
  Write-Status "figure.tex" (Test-Path -LiteralPath (Join-Path $figureRoot "figure.tex"))
  Write-Status "figure.pdf" (Test-Path -LiteralPath (Join-Path $figureRoot "figure.pdf"))
  Write-Status "figure.svg" (Test-Path -LiteralPath (Join-Path $figureRoot "figure.svg"))
} else {
  Write-Status "figure root" $false "No figure.tex found at or above input path."
}

Write-Host ""
foreach ($command in @("latexmk", "pdflatex", "dvisvgm", "pdf2svg", "inkscape", "magick", "python", "chktex", "lacheck", "latexindent")) {
  $found = Get-Command $command -ErrorAction SilentlyContinue
  Write-Status $command ([bool]$found) $(if ($found) { $found.Source } else { "" })
}

Write-Host ""
Write-Host "Recommended checks inside VSCode:"
Write-Host "1. Open a figure.tex file, not README.md, before running LaTeX Workshop recipes."
Write-Host "2. Use the default latexmk recipe for fast PDF preview."
Write-Host "3. Use FDE: current figure PDF+SVG only when you need final outputs."
