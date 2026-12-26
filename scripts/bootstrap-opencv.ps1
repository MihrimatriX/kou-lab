# Eski ad; OpenCV'yi scripts\bootstrap-native.ps1 indirir (SHA-256 dogrulamali) -> .tools\opencv\build
& (Join-Path $PSScriptRoot "bootstrap-native.ps1") -Only opencv
exit $LASTEXITCODE
