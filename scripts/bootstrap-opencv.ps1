# OpenCV Windows ön derlemesini .tools altına indirip açar (kurulum klasörü: .tools\opencv\build).
# 7-Zip veya benzeri gerekmez; resmi .exe kendi kendine açılır.
$ErrorActionPreference = "Stop"
$repoRoot = Split-Path -Parent $PSScriptRoot
$destParent = Join-Path $repoRoot ".tools"
# Resmi .exe -o ile belirtilen klasöre "opencv" alt klasörü açar
$opencvBuild = Join-Path $destParent "opencv\build"
$marker = Join-Path $opencvBuild "include\opencv2\opencv.hpp"

if (Test-Path $marker) {
  Write-Host "OpenCV zaten var: $marker"
  Write-Host "OPENCV_DIR=$opencvBuild"
  exit 0
}

New-Item -ItemType Directory -Force -Path $destParent | Out-Null
$ver = "4.10.0"
$exeName = "opencv-$ver-windows.exe"
$exePath = Join-Path $destParent $exeName
$uri = "https://github.com/opencv/opencv/releases/download/$ver/$exeName"

if (-not (Test-Path $exePath)) {
  Write-Host "Indiriliyor: $uri"
  Invoke-WebRequest -Uri $uri -OutFile $exePath -UseBasicParsing
}

Write-Host "Cikartiliyor (bir kac dakika surebilir) -> $destParent\opencv\"
# OpenCV SFX: -o ust klasor -y sessiz; icinde opencv\build olusur
$p = Start-Process -FilePath $exePath -ArgumentList @("-o$destParent", "-y") -Wait -PassThru
if ($p.ExitCode -ne 0) { Write-Error "OpenCV cikartma hatasi, cikis: $($p.ExitCode)" }

if (-not (Test-Path $marker)) {
  Write-Error "Beklenen dosya yok: $marker - kurulum yolunu kontrol edin."
}

Write-Host "Tamam. PowerShell oturumunda OPENCV_DIR ornegi:"
Write-Host ('  $env:OPENCV_DIR = "' + $opencvBuild + '"')
