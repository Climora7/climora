# Climora workspace check script
# Put this file in C:\climora_ws\tools\check.ps1
#
# Usage (from PowerShell):
#   .\tools\check.ps1            -> full run: pub get, codegen, l10n, analyze, all tests
#   .\tools\check.ps1 -Quick     -> pub get + l10n + analyze only (no codegen, no tests)
#   .\tools\check.ps1 -NoTests   -> everything except tests
#   .\tools\check.ps1 -NoGen     -> skip build_runner (use when no Drift/annotated files changed)

param(
    [switch]$Quick,
    [switch]$NoTests,
    [switch]$NoGen
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
if (-not (Test-Path (Join-Path $root "pubspec.yaml"))) { $root = "C:\climora_ws" }

function Step($text) {
    Write-Host ""
    Write-Host "==> $text" -ForegroundColor Cyan
}

function Run($cmd) {
    Invoke-Expression $cmd
    if ($LASTEXITCODE -ne 0) {
        Write-Host "FAILED: $cmd" -ForegroundColor Red
        Set-Location $root
        exit 1
    }
}

Set-Location $root

Step "dart pub get"
Run "dart pub get"

if (-not $Quick -and -not $NoGen) {
    Step "build_runner (apps/staff)"
    Set-Location (Join-Path $root "apps\staff")
    Run "dart run build_runner build --delete-conflicting-outputs"
}

Step "flutter gen-l10n (apps/staff)"
Set-Location (Join-Path $root "apps\staff")
Run "flutter gen-l10n"

Step "flutter analyze"
Set-Location $root
Run "flutter analyze"

if (-not $Quick -and -not $NoTests) {
    Step "tests: packages/data"
    Set-Location (Join-Path $root "packages\data")
    Run "flutter test"

    Step "tests: packages/data_sync"
    Set-Location (Join-Path $root "packages\data_sync")
    Run "dart test"

    Step "tests: packages/kit_ui"
    Set-Location (Join-Path $root "packages\kit_ui")
    Run "flutter test"

    Step "tests: apps/staff"
    Set-Location (Join-Path $root "apps\staff")
    Run "flutter test"
}

Set-Location $root
Write-Host ""
Write-Host "ALL DONE - everything passed." -ForegroundColor Green
