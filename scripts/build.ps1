# Build all Z-FontStudio programs with PascalMake (pmmake) in the repository root.
# Requirements on PATH (or pass explicit paths): pmmake.exe and Lazarus/FPC (lazbuild/fpc).
# Output: demos/lazarus/Binary/zfontstudio-cli.exe, zfontstudio-mcp.exe, zfontstudio.exe
param(
  [string]$Pmmake = 'pmmake',
  [switch]$Rebuild,
  [switch]$DryRun
)
$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$script = Join-Path $repo 'pmmake.pms'
$args = @($script, '--build')
if ($Rebuild) { $args += '--rebuild' }
if ($DryRun) { $args = @($script, '--dry-run') }
Push-Location $repo
try {
  & $Pmmake @args
  $code = $LASTEXITCODE
} finally {
  Pop-Location
}
if ($code -ne 0) { Write-Host ("pmmake failed, exit=" + $code); exit $code }
Write-Host 'build OK'