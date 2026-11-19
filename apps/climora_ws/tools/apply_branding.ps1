# يطبّق اسم Climora وأيقونته على مجلد web الذي ولّده flutter create. شغّله من جذر المشروع:
#   powershell -ExecutionPolicy Bypass -File tools\apply_branding.ps1
$root = Split-Path $PSScriptRoot -Parent
$web  = Join-Path $root 'apps\staff\web'
$src  = Join-Path $root 'apps\staff\web_branding'
if (-not (Test-Path $web)) { Write-Error "لا يوجد $web. شغّل flutter create أولًا."; exit 1 }

Copy-Item (Join-Path $src 'favicon.png') (Join-Path $web 'favicon.png') -Force
New-Item -ItemType Directory -Force (Join-Path $web 'icons') | Out-Null
Copy-Item (Join-Path $src 'icons\*') (Join-Path $web 'icons') -Force

$index = Join-Path $web 'index.html'
if (Test-Path $index) {
  (Get-Content $index -Raw) `
    -replace '<title>staff</title>', '<title>Climora</title>' `
    -replace 'content="staff"', 'content="Climora"' |
    Set-Content $index -Encoding utf8
}
$manifest = Join-Path $web 'manifest.json'
if (Test-Path $manifest) {
  (Get-Content $manifest -Raw) `
    -replace '"name":\s*"staff"', '"name": "Climora"' `
    -replace '"short_name":\s*"staff"', '"short_name": "Climora"' `
    -replace '"description":\s*"[^"]*"', '"description": "Climora - Smart Clinic Management"' `
    -replace '"background_color":\s*"#[0-9A-Fa-f]{6}"', '"background_color": "#F5F7F9"' `
    -replace '"theme_color":\s*"#[0-9A-Fa-f]{6}"', '"theme_color": "#153B49"' |
    Set-Content $manifest -Encoding utf8
}
Write-Host 'تم تطبيق هوية Climora على apps\staff\web'
