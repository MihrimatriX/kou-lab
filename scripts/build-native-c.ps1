# Build small C projects with llvm-mingw from .tools (no Visual Studio).
$ErrorActionPreference = "Stop"
$repoRoot = Split-Path -Parent $PSScriptRoot
$toolBin = Join-Path $repoRoot ".tools\llvm-mingw-20241119-ucrt-x86_64\bin"
$cc = Join-Path $toolBin "gcc.exe"
$cxx = Join-Path $toolBin "g++.exe"
if (-not (Test-Path $cc)) {
  Write-Error "gcc not found at $cc"
}

$targets = @(
  @{ Dir = "Snake-C";       Src = "main.c";           Out = "snake.exe" },
  @{ Dir = "Dijkstra-Algorithm-Prolab"; Src = "main.c"; Out = "dijkstra.exe" },
  @{ Dir = "Matematik-Carki"; Src = "main.c";          Out = "carki.exe" }
)

$noktaMain = Get-ChildItem -Path $repoRoot -Recurse -Filter "main.c" -File -ErrorAction SilentlyContinue |
  Where-Object { $_.DirectoryName -match "Nokta" } | Select-Object -First 1
if ($noktaMain) {
  $targets += @{ ProjDir = $noktaMain.DirectoryName; Src = "main.c"; Out = "prolab-build.exe" }
}

$fail = @()
foreach ($t in $targets) {
  $projDir = if ($t.ProjDir) { $t.ProjDir } else { Join-Path $repoRoot $t.Dir }
  $src = Join-Path $projDir $t.Src
  $out = Join-Path $projDir $t.Out
  if (-not (Test-Path $src)) { $fail += "missing $src"; continue }
  Write-Host "==> gcc: $out"
  & $cc $src -o $out -O2 -s -lm
  if ($LASTEXITCODE -ne 0) { $fail += $out }
}

if ($fail.Count -gt 0) {
  Write-Host "`nFailed:"
  $fail | ForEach-Object { Write-Host "  $_" }
  exit 1
}

if (Test-Path $cxx) {
  $hd = Join-Path $repoRoot "Huffman-Deflate"
  $hdOut = Join-Path $hd "huffman-deflate.exe"
  $hdSrc = @(
    "src/main.cpp", "src/deflate.cpp", "src/huffman.cpp", "src/fixedhuffman.cpp", "src/lz77.cpp"
  ) | ForEach-Object { Join-Path $hd $_ }
  if (($hdSrc | ForEach-Object { Test-Path $_ }) -notcontains $false) {
    Write-Host "==> g++: $hdOut"
    & $cxx -std=c++11 -O2 -s -Wall -I (Join-Path $hd "src") -o $hdOut @hdSrc
    if ($LASTEXITCODE -ne 0) { $fail += $hdOut }
  }
}

if ($fail.Count -gt 0) {
  Write-Host "`nFailed:"
  $fail | ForEach-Object { Write-Host "  $_" }
  exit 1
}

$prolabScript = Join-Path $PSScriptRoot "build-prolab1-mingw.ps1"
if (Test-Path $prolabScript) {
  & $prolabScript
  if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}

Write-Host "`nNative C/C++ builds OK."
