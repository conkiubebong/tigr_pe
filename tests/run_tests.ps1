# Runs the tests of tigr_pe from a clean checkout.
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File tests\run_tests.ps1 [-Daomai PATH] [-BytesUtil DIR]
# -BytesUtil is a checkout of tigr_bytesutil; default: ..\tigr_bytesutil.
# The test writes its images into out\ under the current directory, so it runs in a temporary folder.
param([string]$Daomai = 'daomai', [string]$BytesUtil = '')
$root = Split-Path $PSScriptRoot -Parent
if ($BytesUtil -eq '') { $BytesUtil = Join-Path (Split-Path $root -Parent) 'tigr_bytesutil' }
$out = Join-Path ([IO.Path]::GetTempPath()) ('tigr_pe-tests-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory (Join-Path $out 'out') | Out-Null
$failed = 0

$exe = Join-Path $out 'test_pe_writer.exe'
& $Daomai build (Join-Path $PSScriptRoot 'test_pe_writer.tg') --path $root --path $BytesUtil -o $exe
if ($LASTEXITCODE -ne 0) { Write-Host 'FAILED test_pe_writer (build)'; $failed++ }
else {
    Push-Location $out
    $lines = & $exe
    $code = $LASTEXITCODE
    Pop-Location
    $lines
    if ($code -ne 0 -or -not ($lines -match '^RESULT: passed=\d+ failed=0$')) {
        Write-Host "FAILED test_pe_writer (exit $code)"; $failed++
    }
}

Remove-Item -Recurse -Force $out
if ($failed -gt 0) { Write-Host "FAILED: $failed test file(s)"; exit 1 }
Write-Host 'ALL TEST FILES PASSED'
exit 0
