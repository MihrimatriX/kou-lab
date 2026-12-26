# Visual Studio + CMake ile LZ77 Qt arayüzünü derler.
# Önkoşul: Qt 5.15+ veya Qt 6 (msvc2019_64 / msvc2022_64 kiti).
#
# Kullanım (PowerShell):
#   $env:CMAKE_PREFIX_PATH = "C:\Qt\6.8.0\msvc2022_64"
#   .\build-vs.ps1
#
# veya:
#   .\build-vs.ps1 -QtPath "C:\Qt\6.8.0\msvc2022_64"

param(
    [string] $QtPath = $env:CMAKE_PREFIX_PATH,
    [string] $Generator = "",   # boş: kurulu en yeni Visual Studio
    [string] $BuildDir = "build"
)

$ErrorActionPreference = "Stop"

if (-not $QtPath -or -not (Test-Path $QtPath)) {
    Write-Host "Qt yolu gerekli. Örnek:" -ForegroundColor Yellow
    Write-Host '  $env:CMAKE_PREFIX_PATH = "C:\Qt\6.x.x\msvc2022_64"' -ForegroundColor Cyan
    Write-Host '  .\build-vs.ps1' -ForegroundColor Cyan
    exit 1
}

$cmake = Get-Command cmake -ErrorAction SilentlyContinue
if (-not $cmake) {
    $candidates = @(
        "${env:ProgramFiles}\Microsoft Visual Studio\18\Community\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe",
        "${env:ProgramFiles}\Microsoft Visual Studio\2022\Community\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe",
        "${env:ProgramFiles}\Microsoft Visual Studio\2022\Professional\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe",
        "${env:ProgramFiles}\Microsoft Visual Studio\2022\Enterprise\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe",
        "${env:ProgramFiles(x86)}\Microsoft Visual Studio\2022\BuildTools\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe"
    )
    foreach ($p in $candidates) {
        if (Test-Path $p) { $cmake = $p; break }
    }
}
if (-not $cmake) {
    Write-Host "cmake bulunamadı. Visual Studio yükleyicisinden 'C++ CMake tools for Windows' ekleyin veya CMake'i PATH'e ekleyin." -ForegroundColor Red
    exit 1
}

$cmakeExe = if ($cmake -is [string]) { $cmake } else { $cmake.Source }
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
Push-Location $root

try {
    $gen = @()
    if ($Generator) { $gen = @("-G", $Generator) }
    & $cmakeExe -B $BuildDir @gen -A x64 `
        "-DCMAKE_PREFIX_PATH=$QtPath" `
        "-DCMAKE_BUILD_TYPE=Release"
    if ($LASTEXITCODE -ne 0) { exit 1 }
    & $cmakeExe --build $BuildDir --config Release
    if ($LASTEXITCODE -ne 0) { exit 1 }
    Write-Host ""
    Write-Host "Çıktı: $BuildDir\Release\lz77_qt.exe" -ForegroundColor Green
    Write-Host "Qt DLL'leri için (exe'yi klasör dışında çalıştırırken): windeployqt Release\lz77_qt.exe" -ForegroundColor DarkGray
}
finally {
    Pop-Location
}
