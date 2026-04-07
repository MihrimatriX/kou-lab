# OpenCV x64 vc16 bin klasorunu kullanici PATH'ine ekler (yalnizca yoksa; yeni oturumlarda gecerli).
$ErrorActionPreference = "Stop"
$repoRoot = Split-Path -Parent $PSScriptRoot
$candidates = @(
  $env:OPENCV_DIR,
  (Join-Path $repoRoot ".tools\opencv\build")
) | Where-Object { $_ -and (Test-Path (Join-Path $_ "include\opencv2\opencv.hpp")) }

if (-not $candidates -or $candidates.Count -eq 0) {
  Write-Error "OpenCV build bulunamadi. Once: .\scripts\bootstrap-opencv.ps1"
}

$buildRoot = $candidates[0]
$bin = [System.IO.Path]::GetFullPath((Join-Path $buildRoot "x64\vc16\bin"))
if (-not (Test-Path $bin)) {
  Write-Error "OpenCV bin yok: $bin"
}

$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
if ([string]::IsNullOrEmpty($userPath)) { $userPath = "" }
if ($userPath -like "*${bin}*") {
  Write-Host "Zaten PATH'te: $bin"
  exit 0
}

$newPath = "$bin;$userPath"
[Environment]::SetEnvironmentVariable("Path", $newPath, "User")
Write-Host "Kullanici PATH'e eklendi: $bin"
Write-Host "Mevcut terminalde denemek icin: `$env:PATH = `"$bin;`$env:PATH`""
