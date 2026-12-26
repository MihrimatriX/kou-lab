# Eski ad; artik scripts\build-native.ps1 calisir (OpenCV yoksa .tools altina indirilir).
# Cikti: dist\OpenCV-Image-Processing\yazLabProject1.exe
& (Join-Path $PSScriptRoot "build-native.ps1") -Project "OpenCV-Image-Processing"
exit $LASTEXITCODE
