# C/C++ ve Python projelerinin ek bagimliliklarini .tools altina kurar (build-native.ps1 cagirir).
# Sisteme bir sey kurmaz. Kurulu olani atlar; tekrar calistirilabilir.
#   powershell -ExecutionPolicy Bypass -File scripts\bootstrap-native.ps1
#   powershell -ExecutionPolicy Bypass -File scripts\bootstrap-native.ps1 -Only qt,sfml
# Once scripts\bootstrap-tools.ps1 (llvm-mingw ve uv) calismis olmali.
param([string[]]$Only = @("cmake", "qt", "sfml", "opencv"))
$ErrorActionPreference = "Stop"
$Only = @((@($Only) + $args) -split "," | ForEach-Object { "$_".Trim() } | Where-Object { $_ })
$repoRoot = Split-Path -Parent $PSScriptRoot
$tools = Join-Path $repoRoot ".tools"
$mingw = Join-Path $tools "llvm-mingw\bin"
$venv = Join-Path $tools "venv-native"
$tar = "$env:SystemRoot\System32\tar.exe"

$cmakeVersion = "4.5.1"
$ninjaVersion = "1.13.2"
$pythonVersion = "3.15.3"

# Surum yukseltmek icin Url ve Hash birlikte guncellenir.
$qtUrl = "https://download.qt.io/online/qtsdkrepository/windows_x86/desktop/qt6_6130/qt6_6130_llvm_mingw/qt.qt6.6130.win64_llvm_mingw/6.13.0-0-202612141029qtbase-Windows-Windows_11_24H2-Clang-Windows-Windows_11_24H2-X86_64.7z"
$qtSha1 = "cbeda8e230c513b9677bbf872d8fa061364fe752" # Qt sunucusunun yayimladigi .sha1
$sfmlUrl = "https://github.com/SFML/SFML/archive/refs/tags/3.1.0.tar.gz"
$opencvUrl = "https://github.com/opencv/opencv/releases/download/5.1.0/opencv-5.1.0-windows.exe"
$opencvSha256 = "7f3365154dcc3543eb75855e9dd1e144e94c7f666be16ed2e563faa5d93b0b7b"

$unknown = @($Only | Where-Object { @("cmake", "qt", "sfml", "opencv") -notcontains $_ })
if ($unknown.Count) { Write-Error "Bilinmeyen bilesen: $($unknown -join ', ')" }

# Sunucular baglanti basina hizi kisabiliyor: dosya 16 parca halinde ayni anda indirilir.
function Get-Archive([string]$Url, [string]$OutFile, [string]$Algorithm, [string]$Hash) {
  if ((Test-Path -LiteralPath $OutFile) -and $Hash -and
      (Get-FileHash -LiteralPath $OutFile -Algorithm $Algorithm).Hash -eq $Hash) { return }
  $match = & curl.exe -fsSIL $Url | Select-String '^content-length:\s*(\d+)' | Select-Object -Last 1
  $len = if ($match) { [int64]$match.Matches[0].Groups[1].Value } else { 0 }
  $count = if ($len -gt 4MB) { 16 } else { 1 }
  $step = [int64][math]::Ceiling($len / $count)
  $parts = @(); $conf = @()
  for ($i = 0; $i -lt $count; $i++) {
    $part = "$OutFile.$('{0:d2}' -f $i)"; $parts += $part
    if ($i) { $conf += "next" }
    $conf += "url = `"$Url`"", "output = `"$($part -replace '\\', '/')`"", "fail", "silent", "location", "retry = 5"
    if ($count -gt 1) { $conf += "range = `"$($i * $step)-$([math]::Min($len, ($i + 1) * $step) - 1)`"" }
  }
  # Boru hatti UTF-8 konsolda basa BOM ekliyor ve curl bunu okuyamiyor; ayar dosyadan verilir.
  $confFile = "$OutFile.curl"
  [IO.File]::WriteAllLines($confFile, [string[]]$conf)
  & curl.exe --parallel --parallel-immediate --parallel-max 16 -K $confFile
  $code = $LASTEXITCODE
  Remove-Item -LiteralPath $confFile -Force
  if ($code -ne 0) { throw "indirilemedi (curl $code): $Url" }
  $out = [IO.File]::Create($OutFile)
  try {
    foreach ($p in $parts) { $s = [IO.File]::OpenRead($p); try { $s.CopyTo($out) } finally { $s.Dispose() } }
  } finally { $out.Dispose() }
  $parts | Remove-Item -Force
  if ($Hash) {
    $got = (Get-FileHash -LiteralPath $OutFile -Algorithm $Algorithm).Hash
    if ($got -ne $Hash) { Remove-Item -LiteralPath $OutFile -Force; throw "ozet uyusmuyor ($got): $Url" }
  }
}

function Expand-Into([string]$Archive, [string]$Dir) {
  if (Test-Path -LiteralPath $Dir) { Remove-Item -LiteralPath $Dir -Recurse -Force }
  New-Item -ItemType Directory -Path $Dir | Out-Null
  & $tar -xf $Archive -C $Dir
  if ($LASTEXITCODE -ne 0) { throw "acilamadi (tar $LASTEXITCODE): $Archive" }
}

function Install-Cmake {
  $cmake = Join-Path $venv "Scripts\cmake.exe"
  $ninja = Join-Path $venv "Scripts\ninja.exe"
  if ((Test-Path $cmake) -and (Test-Path $ninja)) { return }
  $uv = Join-Path $tools "uv\uv.exe"
  if (-not (Test-Path $uv)) { throw "uv yok. Once: scripts\bootstrap-tools.ps1" }
  $env:UV_PYTHON_INSTALL_DIR = Join-Path $tools "python"
  $env:UV_CACHE_DIR = Join-Path $tools "uv-cache"
  $env:UV_PYTHON_PREFERENCE = "only-managed"
  & $uv venv --quiet --allow-existing --python $pythonVersion $venv
  if ($LASTEXITCODE -ne 0) { throw "Python ortami kurulamadi" }
  & $uv pip install --quiet --python "$venv\Scripts\python.exe" "cmake==$cmakeVersion" "ninja==$ninjaVersion"
  if ($LASTEXITCODE -ne 0) { throw "cmake/ninja kurulamadi" }
}

function Install-Qt {
  $marker = Join-Path $tools "Qt\bin\windeployqt.exe"
  if ((Test-Path $marker) -and (Test-Path (Join-Path $tools "Qt\sbom\qtbase-6.13.0.spdx"))) { Write-Host "var    : qt"; return }
  $archive = Join-Path $tools "qtbase-6.13.0.7z"
  Get-Archive $qtUrl $archive "SHA1" $qtSha1
  Expand-Into $archive (Join-Path $tools "Qt")
  $found = Get-ChildItem -LiteralPath (Join-Path $tools "Qt") -Recurse -Filter windeployqt.exe | Select-Object -First 1
  if (-not $found) { throw "Qt arsivinde windeployqt yok" }
  Remove-Item -LiteralPath $archive -Force
  Write-Host "kuruldu: qt -> $(Split-Path -Parent (Split-Path -Parent $found.FullName))"
}

function Install-Sfml {
  $prefix = Join-Path $tools "sfml-3.1.0"
  if (Test-Path (Join-Path $prefix "lib\cmake\SFML\SFMLConfig.cmake")) { Write-Host "var    : sfml"; return }
  Install-Cmake
  $archive = Join-Path $tools "sfml-3.1.0.tar.gz"
  if (-not (Test-Path -LiteralPath $archive)) { Get-Archive $sfmlUrl $archive "" "" }
  $src = Join-Path $tools "_sfml-src"
  Expand-Into $archive $src
  $env:PATH = "$mingw;$venv\Scripts;$env:PATH"
  $sourceDir = Join-Path $src "SFML-3.1.0"
  $buildDir = Join-Path $src "build"
  # Resmi SFML paketleri libstdc++ ile derli; llvm-mingw (libc++) icin kaynaktan statik derlenir.
  & cmake.exe -S $sourceDir -B $buildDir -G Ninja -DCMAKE_BUILD_TYPE=Release `
    -DCMAKE_C_COMPILER=clang -DCMAKE_CXX_COMPILER=clang++ -DBUILD_SHARED_LIBS=OFF `
    -DSFML_USE_STATIC_STD_LIBS=ON -DSFML_BUILD_AUDIO=OFF -DSFML_BUILD_NETWORK=OFF `
    -DSFML_BUILD_EXAMPLES=OFF -DSFML_BUILD_DOC=OFF -DSFML_BUILD_TEST_SUITE=OFF "-DCMAKE_INSTALL_PREFIX=$prefix"
  if ($LASTEXITCODE -ne 0) { throw "SFML yapilandirilamadi" }
  & cmake.exe --build $buildDir --target install
  if ($LASTEXITCODE -ne 0) { throw "SFML derlenemedi" }
  Write-Host "kuruldu: sfml -> $prefix"
}

function Install-OpenCv {
  $build = Join-Path $tools "opencv\build"
  if (Get-ChildItem -Path "$build\x64\vc*\bin\opencv_world510.dll" -ErrorAction SilentlyContinue) { Write-Host "var    : opencv"; return }
  $archive = Join-Path $tools "opencv-5.1.0-windows.exe"
  Get-Archive $opencvUrl $archive "SHA256" $opencvSha256
  # Kendi acilan 7-Zip arsivi: -o ust klasor, -y sessiz; icinden opencv\build cikar.
  $p = Start-Process -FilePath $archive -ArgumentList "-o`"$tools`"", "-y" -Wait -PassThru
  if ($p.ExitCode -ne 0) { throw "OpenCV acilamadi: $($p.ExitCode)" }
  Write-Host "kuruldu: opencv -> $build"
}

if ($Only -contains "cmake") { Install-Cmake }
if ($Only -contains "qt") { Install-Qt }
if ($Only -contains "sfml") { Install-Sfml }
if ($Only -contains "opencv") { Install-OpenCv }
