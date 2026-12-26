# YazLab23 Web API: hazir exe'yi baslatir, yoksa once uretir.
# Android emulator: api_base_url = http://10.0.2.2:5050  (varsayilan ayar yeterli)
# Gercek telefon  : -Ag ile baslatin, api_base_url = http://PC_LAN_IP:5050 (guvenlik duvarinda 5050'ye izin verin)
# Port            : $env:YAZLAB23_API_PORT = 8080
param([switch]$Ag)
$ErrorActionPreference = "Stop"
$repoRoot = Split-Path -Parent $PSScriptRoot
$api = Join-Path $repoRoot "dist\Android-GoogleMaps-RestFul\api"
$exe = Join-Path $api "YazLab23.exe"
if (-not (Test-Path -LiteralPath $exe)) {
  & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot "build-dotnet.ps1") -Project Android-GoogleMaps-RestFul
  if ($LASTEXITCODE -ne 0) { exit 1 }
}
# Komut satiri ayarlari appsettings.json'dan onceliklidir.
$ayar = @()
if ($env:YAZLAB23_API_PORT) { $ayar += "--Sunucu:Port=$([int]$env:YAZLAB23_API_PORT)" }
if ($Ag) { $ayar += "--Sunucu:Adres=0.0.0.0" }
Push-Location -LiteralPath $api
try { & $exe @ayar } finally { Pop-Location }
exit $LASTEXITCODE
