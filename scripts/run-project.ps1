# KOU-Lab: Proje klasorunden calistirma (RUN.bat tarafindan cagrilir).
param(
  [Parameter(Mandatory = $true)]
  [string]$ProjectDir
)
$ErrorActionPreference = "Stop"
$ProjectDir = (Resolve-Path -LiteralPath $ProjectDir).Path

function Get-RepoRoot {
  param([string]$from)
  $d = $from
  while ($true) {
    if (Test-Path (Join-Path $d "scripts\run-project.ps1")) { return $d }
    $p = Split-Path $d -Parent
    if ($p -eq $d) { return $null }
    $d = $p
  }
}

function Use-DotnetFromTools {
  param([string]$RepoRoot)
  $dotnet = Join-Path $RepoRoot ".tools\dotnet-sdk\dotnet.exe"
  if (Test-Path $dotnet) {
    $sdkHome = Split-Path $dotnet -Parent
    $env:DOTNET_ROOT = $sdkHome
    $env:PATH = "$sdkHome;$env:PATH"
    return $true
  }
  return $false
}

function Use-Mingw {
  param([string]$RepoRoot)
  $b = Join-Path $RepoRoot ".tools\llvm-mingw-20241119-ucrt-x86_64\bin"
  if (Test-Path $b) {
    $env:PATH = "$b;$env:PATH"
    return (Join-Path $b "g++.exe"), (Join-Path $b "gcc.exe")
  }
  return $null, $null
}

function Use-OpenCvEnv {
  param([string]$RepoRoot)
  $bd = Join-Path $RepoRoot ".tools\opencv\build"
  if (-not (Test-Path (Join-Path $bd "include\opencv2\opencv.hpp"))) { return }
  $env:OPENCV_DIR = $bd
  $bin = Join-Path $bd "x64\vc16\bin"
  if (Test-Path $bin) { $env:PATH = "$bin;$env:PATH" }
}

$repoRoot = Get-RepoRoot $ProjectDir
if (-not $repoRoot) {
  Write-Error "KOU-Lab kok bulunamadi (scripts\run-project.ps1 yok)."
}
$leaf = Split-Path $ProjectDir -Leaf
Set-Location -LiteralPath $ProjectDir
Write-Host ">> Proje: $leaf"
Write-Host ">> Dizin: $ProjectDir"

# --- Ozel: OpenCV WinForms ---
if ($leaf -eq "OpenCV-Image-Processing" -and (Test-Path "yazLabProject1.sln")) {
  Use-OpenCvEnv $repoRoot
  & (Join-Path $repoRoot "scripts\build-opencv-msbuild.ps1")
  $exe = Join-Path $ProjectDir "x64\Release\yazLabProject1.exe"
  if (-not (Test-Path $exe)) { Write-Error "yazLabProject1.exe olusmadi." }
  Start-Process -FilePath $exe
  return
}

# --- Android-GoogleMaps-RestFul: ASP.NET Web API (IIS Express) ---
if ($leaf -eq "Android-GoogleMaps-RestFul") {
  $startApi = Join-Path $repoRoot "scripts\start-yazlab23-api.ps1"
  if (-not (Test-Path $startApi)) { Write-Error "start-yazlab23-api.ps1 bulunamadi." }
  Write-Host "YazLab23 Web API baslatiliyor (ayri pencere, port 5050)."
  Write-Host "Once veritabani: Android-GoogleMaps-RestFul\Database\Schema.sql (localdb)"
  Write-Host "Android: app/src/main/res/values/api_config.xml -> api_base_url"
  Start-Process powershell -ArgumentList "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", $startApi
  return
}

# --- Yuv-Rgb (C++ CLI, Qt yok) ---
if ($leaf -eq "Yuv-Rgb") {
  $runBat = Join-Path $ProjectDir "RUN.bat"
  if (Test-Path $runBat) {
    Start-Process cmd.exe -WorkingDirectory $ProjectDir -ArgumentList "/c", "RUN.bat"
    return
  }
  Write-Host "Yuv-Rgb\RUN.bat bulunamadi."
  return
}

# --- Matematik-Carki: MSVC compile.bat + carki.exe ---
if ($leaf -eq "Matematik-Carki") {
  $compileBat = Join-Path $ProjectDir "compile.bat"
  $exe = Join-Path $ProjectDir "carki.exe"
  if (-not (Test-Path $compileBat)) { Write-Error "Matematik-Carki\compile.bat bulunamadi." }
  $proc = Start-Process -FilePath "cmd.exe" -ArgumentList "/c", "call `"$compileBat`"" `
    -WorkingDirectory $ProjectDir -Wait -PassThru -NoNewWindow
  if ($proc.ExitCode -ne 0) { Write-Error "Matematik-Carki derlemesi basarisiz (compile.bat)." }
  if (-not (Test-Path $exe)) { Write-Error "carki.exe olusmadi." }
  Start-Process $exe
  return
}

# --- Ozel: Prolab1 MinGW ---
if ($leaf -eq "Prolab1-Kavsak") {
  $cxx, $null = Use-Mingw $repoRoot
  if (-not $cxx) { Write-Error "llvm-mingw .tools altinda yok." }
  & (Join-Path $repoRoot "scripts\build-prolab1-mingw.ps1")
  Start-Process (Join-Path $ProjectDir "prolab1-build.exe")
  return
}

# --- Huffman-Deflate ---
if ($leaf -eq "Huffman-Deflate") {
  $cxx, $null = Use-Mingw $repoRoot
  if (-not $cxx) { Write-Error "llvm-mingw yok." }
  $out = Join-Path $ProjectDir "huffman-deflate.exe"
  if (-not (Test-Path $out)) {
    $hdSrc = @("src/main.cpp", "src/deflate.cpp", "src/huffman.cpp", "src/fixedhuffman.cpp", "src/lz77.cpp") |
      ForEach-Object { Join-Path $ProjectDir $_ }
    & $cxx -std=c++11 -O2 -s -Wall -I (Join-Path $ProjectDir "src") -o $out @hdSrc
  }
  Start-Process $out
  return
}

# --- Hashing (compile.bat veya exe) ---
if ($leaf -eq "Hashing") {
  if (Test-Path "compile.bat") { cmd /c compile.bat; return }
  $e = Join-Path $ProjectDir "hashing_prolab.exe"
  if (Test-Path $e) { Start-Process $e; return }
  $cxx, $null = Use-Mingw $repoRoot
  if ($cxx) {
    & $cxx -std=c++11 -O2 -s -Wall -o hashing_prolab.exe prolab_optimized.cpp
    Start-Process .\hashing_prolab.exe
  }
  return
}

# --- Nokta (.nkt) dosyalari (klasor adi Turkce i / ASCII i farkli olabilir) ---
$nktMain = Join-Path $ProjectDir "main.c"
$nktMarker = Join-Path $ProjectDir "ek-dosyalar\veriler1.nkt"
if ((Test-Path $nktMain) -and (Test-Path $nktMarker)) {
  $target = Join-Path $ProjectDir "prolab-1-1.exe"
  $null, $gcc = Use-Mingw $repoRoot
  if (-not $gcc) {
    $wg = Get-Command gcc -ErrorAction SilentlyContinue
    if ($wg) { $gcc = $wg.Source }
  }
  if (-not $gcc) { Write-Error "gcc yok (.tools\llvm-mingw veya PATH)." }
  $needBuild = -not (Test-Path $target)
  if (-not $needBuild) {
    if ((Get-Item $nktMain).LastWriteTime -gt (Get-Item $target).LastWriteTime) { $needBuild = $true }
  }
  if ($needBuild) {
    & $gcc $nktMain -o $target -O2 -s -Wall -lm -finput-charset=UTF-8 -fexec-charset=UTF-8
  }
  Start-Process $target
  return
}

# --- Tek main.c -> bilinen exe adi ---
$singleMain = Join-Path $ProjectDir "main.c"
$exeByFolder = @{
  "Snake-C"                   = "snake.exe"
  "Dijkstra-Algorithm-Prolab" = "dijkstra.exe"
}
if ((Test-Path $singleMain) -and $exeByFolder.ContainsKey($leaf)) {
  $target = Join-Path $ProjectDir $exeByFolder[$leaf]
  $null, $gcc = Use-Mingw $repoRoot
  if (-not $gcc) {
    $wg = Get-Command gcc -ErrorAction SilentlyContinue
    if ($wg) { $gcc = $wg.Source }
  }
  if (-not $gcc) { Write-Error "gcc yok (.tools\llvm-mingw veya PATH)." }
  $needBuild = -not (Test-Path $target)
  if (-not $needBuild) {
    if ((Get-Item $singleMain).LastWriteTime -gt (Get-Item $target).LastWriteTime) { $needBuild = $true }
  }
  if ($needBuild) {
    if ($leaf -eq "Dijkstra-Algorithm-Prolab") {
      & $gcc $singleMain -o $target -O2 -s -lm -finput-charset=UTF-8 -fexec-charset=UTF-8
    } else {
      & $gcc $singleMain -o $target -O2 -s -lm
    }
  }
  Start-Process $target
  return
}

# --- Paint-Demo exe ---
if ($leaf -eq "Paint-Demo" -and (Test-Path "paint.exe")) {
  Start-Process (Join-Path $ProjectDir "paint.exe")
  return
}

# --- Gezgin-Kargo: maven alt klasoru ---
if ($leaf -eq "Gezgin-Kargo-Problemi" -and (Test-Path "maven\pom.xml")) {
  . (Join-Path $repoRoot "scripts\set-java-maven-env.ps1")
  Push-Location (Join-Path $ProjectDir "maven")
  try {
    mvn -q package -DskipTests
    $jar = Get-ChildItem "target\*.jar" -ErrorAction SilentlyContinue | Where-Object { $_.Name -notmatch "sources|javadoc|original" } | Select-Object -First 1
    if ($jar) { java -jar $jar.FullName }
    else { Write-Error "target\*.jar bulunamadi." }
  } finally { Pop-Location }
  return
}

# --- pom.xml (kok) ---
$pom = Join-Path $ProjectDir "pom.xml"
if (Test-Path $pom) {
  . (Join-Path $repoRoot "scripts\set-java-maven-env.ps1")
  $xml = Get-Content $pom -Raw
  if ($xml -match "exec-maven-plugin") {
    # exec:java tek basina compile tetiklemez; eski class + eksik resources = sahte hatalar.
    mvn -q compile exec:java
  } elseif ($xml -match "javafx-maven-plugin") {
    # Ince JAR + JavaFX: java -jar yeterli degil; javafx-maven-plugin modul yolunu ayarlar.
    mvn -q javafx:run
  } else {
    mvn -q package -DskipTests
    $jar = Get-ChildItem "target\*.jar" -ErrorAction SilentlyContinue | Where-Object { $_.Name -notmatch "sources|javadoc|original" } | Select-Object -First 1
    if ($jar) { java -jar $jar.FullName }
    else { Write-Host "JAR uretilemedi veya exec-maven-plugin yok. mvn package ciktisini kontrol edin." }
  }
  return
}

# --- Tek .csproj (klasor koku) ---
$cs = Get-ChildItem -LiteralPath $ProjectDir -Filter "*.csproj" -File -ErrorAction SilentlyContinue
if ($cs.Count -eq 1) {
  Use-DotnetFromTools $repoRoot | Out-Null
  if (-not (Get-Command dotnet -ErrorAction SilentlyContinue)) {
    Write-Error "dotnet yok (.tools\dotnet-sdk veya PATH)."
  }
  $csRaw = Get-Content -LiteralPath $cs[0].FullName -Raw
  # Eski (non-SDK) WinForms/WPF: dotnet run WinExe desteklemez; derle + exe baslat.
  if ($csRaw -notmatch '<Project\s+Sdk=') {
    dotnet build $cs[0].FullName -c Release -v minimal
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    $exe = Get-ChildItem -Path $ProjectDir -Recurse -Include "*.exe" -File -ErrorAction SilentlyContinue |
      Where-Object { $_.FullName -match '\\bin\\Release\\' -and $_.DirectoryName -notmatch '\\obj\\' } |
      Sort-Object Length -Descending | Select-Object -First 1
    if (-not $exe) { Write-Error "Release exe bulunamadi: $($cs[0].Name)" }
    Start-Process $exe.FullName
    return
  }
  dotnet run --project $cs[0].FullName -c Release --no-launch-profile
  return
}

# --- .sln + dotnet (SDK stili) ---
$sln = Get-ChildItem -LiteralPath $ProjectDir -Filter "*.sln" -File -ErrorAction SilentlyContinue | Select-Object -First 1
if ($sln) {
  Use-DotnetFromTools $repoRoot | Out-Null
  if (-not (Get-Command dotnet -ErrorAction SilentlyContinue)) {
    Write-Host "dotnet yok. cozum dosyasini Visual Studio ile acin: $($sln.Name)"
    return
  }
  dotnet build $sln.FullName -c Release -v minimal
  $exe = Get-ChildItem -Path $ProjectDir -Recurse -Include "*.exe" -File -ErrorAction SilentlyContinue |
    Where-Object { $_.FullName -match "\\bin\\Release\\" -and $_.DirectoryName -notmatch "\\obj\\" } |
    Sort-Object Length -Descending | Select-Object -First 1
  if ($exe) { Start-Process $exe.FullName; return }
  Write-Host "Release exe bulunamadi. dotnet build ciktisina bakin veya IDE kullanin."
  return
}

# --- package.json (ilk bulunan, derinlik siniri) ---
$pkg = Get-ChildItem -LiteralPath $ProjectDir -Filter "package.json" -File -Recurse -Depth 4 -ErrorAction SilentlyContinue | Select-Object -First 1
if ($pkg) {
  Set-Location $pkg.DirectoryName
  if (-not (Test-Path "node_modules")) { npm install }
  $j = Get-Content $pkg.FullName -Raw | ConvertFrom-Json
  if ($j.scripts.start) { npm run start }
  elseif ($j.scripts.android) { Write-Host 'Ornek: npm run android - Android SDK/emulator gerekir.' }
  else { Write-Host "package.json icinde start script yok. Mevcut scriptler: $($j.scripts | ConvertTo-Json -Compress)" }
  return
}

# --- Python (requirements varsa once kur) ---
if (Test-Path (Join-Path $ProjectDir "main.py")) {
  if (Test-Path "requirements.txt") {
    pip install -q -r requirements.txt 2>$null
  }
  $env:PYTHONDONTWRITEBYTECODE = "1"
  $py = Get-Command py -ErrorAction SilentlyContinue
  if ($py) { py -3 -O main.py }
  else { python -O main.py }
  return
}

# --- En-Kisa-Yol: on derlenmis exe ---
if ($leaf -eq "En-Kisa-Yol-Algoritmasi") {
  $mx = Join-Path $ProjectDir "Matris\main.exe"
  if (Test-Path $mx) { Start-Process $mx; return }
  Write-Host "Matris\main.exe yok. Eski BGI/Visual C++ ile derlenmis olabilir; kaynaktan yeniden derleyin."
  return
}

# --- LZ77-QT: Qt arayüzü ---
if ($leaf -eq "LZ77-QT") {
  $candidates = @(
    (Join-Path $ProjectDir "build\Release\lz77_qt.exe"),
    (Join-Path $ProjectDir "release\lz77_qt.exe"),
    (Join-Path $ProjectDir "debug\lz77_qt.exe")
  )
  foreach ($qtExe in $candidates) {
    if (Test-Path $qtExe) {
      Start-Process $qtExe
      return
    }
  }
  Write-Host "lz77_qt.exe yok. Qt + CMake: LZ77-QT\build-vs.ps1 -QtPath `"C:\Qt\6.x\msvc2022_64`""
  Write-Host "veya Qt Creator'da MetinAzalt.pro derleyin (release\ veya build\Release\)."
  exit 1
}

# --- README fallback ---
Write-Host "Otomatik calistirma kurali yok veya eksik arac."
if (Test-Path 'README.md') { Write-Host 'Okuyun: README.md' }
exit 1
