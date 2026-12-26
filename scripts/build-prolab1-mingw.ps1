# Eski ad; artik scripts\build-native.ps1 calisir. Cikti: dist\Prolab1-Kavsak\kavsak.exe
& (Join-Path $PSScriptRoot "build-native.ps1") -Project "Prolab1-Kavsak"
exit $LASTEXITCODE
