# Backend (YazLab23 Web API) çalıştırma scripti
#   .\run-backend.ps1        -> yalnızca bu bilgisayar ve Android emülatörü
#   .\run-backend.ps1 -Ag    -> aynı Wi-Fi'daki gerçek telefon da bağlanabilir
param([switch]$Ag)
& (Join-Path $PSScriptRoot "..\scripts\start-yazlab23-api.ps1") -Ag:$Ag
exit $LASTEXITCODE
