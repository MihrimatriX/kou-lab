# ASP.NET Web API (YazLab23) - IIS Express ile yerel sunucu.
# Android emilator: api_base_url = http://10.0.2.2:5050
# Gercek cihaz: PC'nin LAN IP'si, ornegin http://192.168.1.10:5050
$ErrorActionPreference = "Stop"
$port = 5050
if ($env:YAZLAB23_API_PORT) { $port = [int]$env:YAZLAB23_API_PORT }

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$apiPath = Join-Path $scriptDir "..\Android-GoogleMaps-RestFul\YazLab23" | Resolve-Path

$iis = Join-Path ${env:ProgramFiles} "IIS Express\iisexpress.exe"
if (-not (Test-Path $iis)) {
  $iis = Join-Path ${env:ProgramFiles(x86)} "IIS Express\iisexpress.exe"
}
if (-not (Test-Path $iis)) {
  Write-Error "IIS Express bulunamadi. Visual Studio ile 'ASP.NET ve web gelistirme' is yukunu kurun."
}

Write-Host "YazLab23 API: $apiPath"
Write-Host "URL: http://localhost:$port/  |  Emulator: http://10.0.2.2:$port/"
Write-Host "Test: http://localhost:$port/api/Kullanici"
Write-Host ""
& $iis /path:$apiPath /port:$port
