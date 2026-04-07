# Prolab1-Kavsak: WinBGI + MinGW (llvm-mingw). bgiout.cxx derlemeye dahil edilmez (text.cxx ile çakışır).
$ErrorActionPreference = "Stop"
$repoRoot = Split-Path -Parent $PSScriptRoot
$toolBin = Join-Path $repoRoot ".tools\llvm-mingw-20241119-ucrt-x86_64\bin"
$cxx = Join-Path $toolBin "g++.exe"
$proj = Join-Path $repoRoot "Prolab1-Kavsak"
if (-not (Test-Path $cxx)) { Write-Error "g++ not found: $cxx" }

$sources = @(
  "dibutil.cxx", "drawing.cxx", "file.cxx", "misc.cxx", "mouse.cxx",
  "palette.cxx", "main.cxx", "text.cxx", "winbgi.cxx", "winthread.cxx"
) | ForEach-Object { Join-Path $proj $_ }

$missing = $sources | Where-Object { -not (Test-Path $_) }
if ($missing) { Write-Error "Eksik kaynak: $($missing -join ', ')" }

$out = Join-Path $proj "prolab1-build.exe"
Write-Host "==> g++: $out"
& $cxx -std=c++11 -O2 -s -Wall -mwindows -o $out @sources `
  -lgdi32 -luser32 -lgdiplus -lcomdlg32 -lcomctl32 -lshell32 -lole32 -loleaut32 -luuid
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
Write-Host "Prolab1 MinGW derlemesi tamam."
