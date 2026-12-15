# Wires up the generated platform runners so every target opens the same
# product: one window titled "Antigravity Bypass", sized for the dashboard, with
# our branding, and (on Windows) always elevated.
#
# usage: powershell -File tool/setup_platforms.ps1 -Project . -Scaffold C:\path\scaffold

param(
  [string]$Project = ".",
  [string]$Scaffold = ""
)

$ErrorActionPreference = "Stop"
$project = (Resolve-Path $Project).Path
if (-not $Scaffold) { throw "Scaffold directory is required" }
$scaffold = (Resolve-Path $Scaffold).Path

function Copy-Tree([string]$from, [string]$to) {
  if (Test-Path $to) { Remove-Item $to -Recurse -Force }
  New-Item -ItemType Directory -Force -Path $to | Out-Null
  Copy-Item -Path (Join-Path $from '*') -Destination $to -Recurse -Force
}

foreach ($platform in @('windows', 'macos', 'linux', 'android')) {
  $from = Join-Path $scaffold $platform
  if (Test-Path $from) {
    Copy-Tree $from (Join-Path $project $platform)
    Write-Host "copied $platform/"
  }
}

foreach ($rel in @('.metadata', 'analysis_options.yaml')) {
  $from = Join-Path $scaffold $rel
  if (Test-Path $from) {
    Copy-Item $from (Join-Path $project $rel) -Force
    Write-Host "copied $rel"
  }
}

# ── Windows ─────────────────────────────────────────────────────────────────
$icon = Join-Path $project 'assets/branding/icon.ico'
if (Test-Path $icon) {
  Copy-Item $icon (Join-Path $project 'windows/runner/resources/app_icon.ico') -Force
  Write-Host 'windows icon replaced'
}

$mainCpp = Join-Path $project 'windows/runner/main.cpp'
if (Test-Path $mainCpp) {
  $text = Get-Content $mainCpp -Raw -Encoding UTF8
  $text = [regex]::Replace($text, 'window\.Create\(L"[^"]*", origin, size\)', 'window.Create(L"Antigravity Bypass", origin, size)')
  $text = [regex]::Replace($text, 'Win32Window::Size size\(\d+, \d+\)', 'Win32Window::Size size(1180, 860)')
  Set-Content -Path $mainCpp -Value $text -Encoding UTF8 -NoNewline
  Write-Host 'windows window title/size patched'
}

# NOTE: elevation is handled at runtime by lib/core/privileges.dart instead of a
# manifest, because the MSVC linker already emits /MANIFESTUAC:level='asInvoker'
# and mt.exe rejects two conflicting levels (LNK1327 / c1010001).

# ── Linux ───────────────────────────────────────────────────────────────────
$linuxApp = Join-Path $project 'linux/runner/my_application.cc'
if (Test-Path $linuxApp) {
  $text = Get-Content $linuxApp -Raw -Encoding UTF8
  $text = $text -replace '"antigravity_bypass"', '"Antigravity Bypass"'
  $text = [regex]::Replace($text, 'gtk_window_set_default_size\(window, \d+, \d+\)', 'gtk_window_set_default_size(window, 1180, 860)')
  Set-Content -Path $linuxApp -Value $text -Encoding UTF8 -NoNewline
  Write-Host 'linux window title/size patched'
}

# ── macOS ───────────────────────────────────────────────────────────────────
$macMain = Join-Path $project 'macos/Runner/MainFlutterWindow.swift'
if (Test-Path $macMain) {
  $text = Get-Content $macMain -Raw -Encoding UTF8
  $text = [regex]::Replace($text, 'self\.title = "[^"]*"', 'self.title = "Antigravity Bypass"')
  Set-Content -Path $macMain -Value $text -Encoding UTF8 -NoNewline
  Write-Host 'macos window title patched'
}

$macInfo = Join-Path $project 'macos/Runner/Configs/AppInfo.xcconfig'
if (Test-Path $macInfo) {
  $text = Get-Content $macInfo -Raw -Encoding UTF8
  $text = [regex]::Replace($text, 'PRODUCT_NAME = .*', 'PRODUCT_NAME = Antigravity Bypass')
  Set-Content -Path $macInfo -Value $text -Encoding UTF8 -NoNewline
  Write-Host 'macos product name patched'
}

# ── Android ─────────────────────────────────────────────────────────────────
$androidManifest = Join-Path $project 'android/app/src/main/AndroidManifest.xml'
if (Test-Path $androidManifest) {
  $text = Get-Content $androidManifest -Raw -Encoding UTF8
  $text = [regex]::Replace($text, 'android:label="[^"]*"', 'android:label="Antigravity Bypass"')
  Set-Content -Path $androidManifest -Value $text -Encoding UTF8 -NoNewline
  Write-Host 'android label patched'
}

Write-Host 'platform setup complete'
