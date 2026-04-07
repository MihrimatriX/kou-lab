# yazLabProject1.sln derlemesi (C++/CLI + OpenCV). OPENCV_DIR gerekir; yoksa bootstrap-opencv.ps1 çalıştırın.
$ErrorActionPreference = "Stop"
$repoRoot = Split-Path -Parent $PSScriptRoot
$sln = Join-Path $repoRoot "OpenCV-Image-Processing\yazLabProject1.sln"
$opencvDir = Join-Path $repoRoot "OpenCV-Image-Processing"
$pkgMarker = Join-Path $opencvDir "packages\Microsoft.NETFramework.ReferenceAssemblies.net472.1.0.3"
if (-not (Test-Path $pkgMarker)) {
  $nuget = Join-Path $repoRoot ".tools\nuget.exe"
  if (-not (Test-Path $nuget)) {
    Write-Host "nuget.exe indiriliyor -> .tools\nuget.exe"
    New-Item -ItemType Directory -Force -Path (Split-Path $nuget) | Out-Null
    Invoke-WebRequest -Uri "https://dist.nuget.org/win-x86-commandline/latest/nuget.exe" -OutFile $nuget -UseBasicParsing
  }
  Write-Host "NuGet: Reference Assemblies (net472) kuruluyor..."
  & $nuget restore (Join-Path $opencvDir "packages.config") -PackagesDirectory (Join-Path $opencvDir "packages") -NonInteractive
  if ($LASTEXITCODE -ne 0) { Write-Error "nuget restore basarisiz." }
}

if (-not $env:OPENCV_DIR) {
  $guess = Join-Path $repoRoot ".tools\opencv\build" # bootstrap-opencv.ps1 ile aynı yol
  if (Test-Path (Join-Path $guess "include\opencv2\opencv.hpp")) {
    $env:OPENCV_DIR = $guess
    Write-Host "OPENCV_DIR otomatik: $env:OPENCV_DIR"
  }
}
if (-not $env:OPENCV_DIR) {
  Write-Error "OPENCV_DIR tanımlı değil. Önce: scripts\bootstrap-opencv.ps1 sonra bu oturumda `$env:OPENCV_DIR = '...\\build'"
}

$opencvBin = Join-Path $env:OPENCV_DIR "x64\vc16\bin"
if (Test-Path $opencvBin) {
  $env:PATH = "$opencvBin;$env:PATH"
  Write-Host "PATH on eki (OpenCV bin): $opencvBin"
}

$vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
if (-not (Test-Path $vswhere)) { Write-Error "vswhere bulunamadı. Visual Studio 2022 veya Build Tools kurun." }

$installPath = & $vswhere -latest -products * -requires Microsoft.Component.MSBuild -property installationPath
if (-not $installPath) { Write-Error "MSBuild içeren VS kurulumu bulunamadı." }

$msbuild = Join-Path $installPath "MSBuild\Current\Bin\MSBuild.exe"
if (-not (Test-Path $msbuild)) {
  $msbuild = Join-Path $installPath "MSBuild\15.0\Bin\MSBuild.exe"
}
if (-not (Test-Path $msbuild)) { Write-Error "MSBuild.exe bulunamadı: $installPath" }

Write-Host "MSBuild: $msbuild"
& $msbuild $sln /p:Configuration=Release /p:Platform=x64 /m
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
Write-Host "Derleme bitti. Çıktı genelde OpenCV-Image-Processing\x64\Release\ altında."
