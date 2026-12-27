# Smoke test for built Z-FontStudio binaries (run scripts/build.ps1 first).
#   1) zfontstudio-cli selfcheck --json
#   2) zfontstudio-cli scan on built-in demo fonts
#   3) zfontstudio-mcp initialize + tools/list + fontstudio_selfcheck over stdio
$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$bin = Join-Path $repo 'demos\lazarus\Binary'
$cli = Join-Path $bin 'zfontstudio-cli.exe'
$mcp = Join-Path $bin 'zfontstudio-mcp.exe'
$fail = 0

if (-not (Test-Path $cli)) { Write-Host "missing $cli (build first)"; exit 2 }
if (-not (Test-Path $mcp)) { Write-Host "missing $mcp (build first)"; exit 2 }

Write-Host '--- cli selfcheck'
$outCli = & $cli selfcheck --json
Write-Host $outCli
if ($LASTEXITCODE -ne 0 -or ($outCli -notmatch '"selfcheck"\s*:\s*"PASS"')) { Write-Host 'CLI SELFCHECK FAIL'; $fail++ } else { Write-Host 'CLI SELFCHECK OK' }

Write-Host '--- cli scan demo fonts'
$fontsDir = Join-Path $bin 'fonts'
if (Test-Path $fontsDir) {
  $outScan = & $cli scan $fontsDir --json
  Write-Host $outScan
  if ($LASTEXITCODE -ne 0 -or ($outScan -notmatch '"ok"\s*:\s*true')) { Write-Host 'CLI SCAN FAIL'; $fail++ } else { Write-Host 'CLI SCAN OK' }
} else {
  Write-Host 'demo fonts directory absent, scan skipped'
}

Write-Host '--- mcp stdio selfcheck'
$lines = @(
  '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":{},"clientInfo":{"name":"smoke","version":"1"}}}',
  '{"jsonrpc":"2.0","method":"notifications/initialized"}',
  '{"jsonrpc":"2.0","id":2,"method":"tools/list","params":{}}',
  '{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"fontstudio_selfcheck","arguments":{}}}'
)
$psi = New-Object System.Diagnostics.ProcessStartInfo
$psi.FileName = $mcp
$psi.RedirectStandardInput = $true
$psi.RedirectStandardOutput = $true
$psi.UseShellExecute = $false
$p = [System.Diagnostics.Process]::Start($psi)
$p.StandardInput.Write(($lines -join "`n") + "`n")
$p.StandardInput.Close()
$out = $p.StandardOutput.ReadToEnd()
$p.WaitForExit()
$hasInit = $out -match '"serverInfo"'
$hasTools = $out -match 'fontstudio_build_font'
$hasOk = $out -match '"ok\\?":\\?true'
Write-Host ("mcp exit=" + $p.ExitCode + " init=" + $hasInit + " tools=" + $hasTools + " selfcheck=" + $hasOk)
if ($p.ExitCode -ne 0 -or -not ($hasInit -and $hasTools -and $hasOk)) { Write-Host 'MCP SELFCHECK FAIL'; $fail++ } else { Write-Host 'MCP SELFCHECK OK' }

if ($fail -gt 0) { exit 1 }
Write-Host 'ALL SMOKE TESTS PASS'