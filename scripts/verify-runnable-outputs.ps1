# Native (llvm-mingw) + OpenCV MSVC ciktilarini derler ve kisa smoke testleri calistirir.
# OpenCV bin bu oturumda PATH'e eklenir; yazLabProject1 icin DLL ayrica OutDir'e kopyalanir (build sonrasi hedef).
$ErrorActionPreference = "Stop"
$repoRoot = Split-Path -Parent $PSScriptRoot

# MinGW UCRT DLL'leri (llvm-mingw ile derlenen .exe'ler icin)
$mingwBin = Join-Path $repoRoot ".tools\llvm-mingw-20241119-ucrt-x86_64\bin"
if (Test-Path $mingwBin) {
  $env:PATH = "$mingwBin;$env:PATH"
}

# OpenCV PATH
$opencvBuild = $env:OPENCV_DIR
if (-not $opencvBuild -or -not (Test-Path (Join-Path $opencvBuild "include\opencv2\opencv.hpp"))) {
  $opencvBuild = Join-Path $repoRoot ".tools\opencv\build"
}
$opencvBin = Join-Path $opencvBuild "x64\vc16\bin"
if (Test-Path $opencvBin) {
  $env:PATH = "$opencvBin;$env:PATH"
  $env:OPENCV_DIR = $opencvBuild
  Write-Host "PATH + OpenCV bin: $opencvBin"
} else {
  Write-Warning "OpenCV bin yok; opencv_version / yazLabProject1 DLL yuklemesi atlanabilir."
}

# Derlemeler
& (Join-Path $PSScriptRoot "build-native-c.ps1")
$ocvExe = Join-Path $repoRoot "OpenCV-Image-Processing\x64\Release\yazLabProject1.exe"
if (-not (Test-Path $ocvExe)) {
  Write-Host "yazLabProject1.exe yok; MSBuild calistiriliyor..."
  & (Join-Path $PSScriptRoot "build-opencv-msbuild.ps1")
}

$failed = @()

# 1) OpenCV CLI
if (Test-Path $opencvBin) {
  $ver = & (Join-Path $opencvBin "opencv_version.exe") 2>&1
  $txt = $ver | Out-String
  if ($txt -notmatch "4\.") { $failed += "opencv_version ciktisi beklenen formatta degil: $txt" }
  else { Write-Host "OK: opencv_version`n$txt" }
} else { $failed += "OpenCV bin eksik" }

# 2) Dijkstra (menu 3 = cikis)
$dijkDir = Join-Path $repoRoot "Dijkstra-Algorithm-Prolab"
$dijkExe = Join-Path $dijkDir "dijkstra.exe"
if (Test-Path $dijkExe) {
  Push-Location $dijkDir
  try {
    $out = "3`n" | & $dijkExe 2>&1 | Out-String
    if ($LASTEXITCODE -ne 0) { $failed += "dijkstra exit $LASTEXITCODE" }
    if ($out -notmatch "Toplam|sehir|sonland") { $failed += "dijkstra beklenmeyen cikti" }
    else { Write-Host "OK: dijkstra`n$out" }
  } finally { Pop-Location }
} else { $failed += "dijkstra.exe yok" }

# 3) Huffman-Deflate
$hd = Join-Path $repoRoot "Huffman-Deflate"
$hdExe = Join-Path $hd "huffman-deflate.exe"
if (Test-Path $hdExe) {
  Push-Location $hd
  try {
    Set-Content -Path "input.txt" -Value "verify-runnable-outputs test" -Encoding UTF8
    Remove-Item "output.txt" -ErrorAction SilentlyContinue
    & $hdExe "input.txt" "output.txt" 2>&1 | Out-Host
    if ($LASTEXITCODE -ne 0) { $failed += "huffman-deflate exit $LASTEXITCODE" }
    if (-not (Test-Path "output.txt")) { $failed += "huffman-deflate output.txt uretmedi" }
    else { Write-Host "OK: huffman-deflate (output.txt $($((Get-Item output.txt).Length)) byte)" }
  } finally { Pop-Location }
} else { $failed += "huffman-deflate.exe yok" }

# 4) yazLabProject1 + DLL
if (Test-Path $ocvExe) {
  $dll = Join-Path (Split-Path $ocvExe) "opencv_world4100.dll"
  if (-not (Test-Path $dll) -and (Test-Path (Join-Path $opencvBin "opencv_world4100.dll"))) {
    Copy-Item (Join-Path $opencvBin "opencv_world4100.dll") (Split-Path $ocvExe) -Force
  }
  $p = Start-Process -FilePath $ocvExe -PassThru -WindowStyle Minimized
  Start-Sleep -Seconds 2
  if ($p.HasExited -and $p.ExitCode -ne 0) {
    $failed += "yazLabProject1 hemen cikti, ExitCode=$($p.ExitCode)"
  } else {
    if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue }
    Write-Host "OK: yazLabProject1 (2 sn GUI smoke)"
  }
} else { $failed += "yazLabProject1.exe yok" }

# 5) Prolab1 GUI (MinGW)
$prolab = Join-Path $repoRoot "Prolab1-Kavsak\prolab1-build.exe"
if (Test-Path $prolab) {
  $p2 = Start-Process -FilePath $prolab -PassThru -WindowStyle Minimized
  Start-Sleep -Seconds 2
  if ($p2.HasExited -and $p2.ExitCode -ne 0) {
    $failed += "prolab1-build hemen cikti, ExitCode=$($p2.ExitCode)"
  } else {
    if (-not $p2.HasExited) { Stop-Process -Id $p2.Id -Force -ErrorAction SilentlyContinue }
    Write-Host "OK: prolab1-build (2 sn GUI smoke)"
  }
} else { $failed += "prolab1-build.exe yok" }

# 6) Basit konsol: snake.exe var mi (etkilesimli; sadece calistirilabilirlik)
$snake = Join-Path $repoRoot "Snake-C\snake.exe"
if (Test-Path $snake) {
  Write-Host "OK: snake.exe mevcut (etkilesimli; otomatik calistirilmadi)"
} else { $failed += "snake.exe yok" }

$carki = Join-Path $repoRoot "Matematik-Carki\carki.exe"
if (Test-Path $carki) { Write-Host "OK: carki.exe mevcut (etkilesimli; otomatik calistirilmadi)" }
else { $failed += "carki.exe yok" }

if ($failed.Count -gt 0) {
  Write-Host "`nBasarisizliklar:"
  $failed | ForEach-Object { Write-Host "  - $_" }
  exit 1
}
Write-Host "`nTum smoke testleri tamam."
