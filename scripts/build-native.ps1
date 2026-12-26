# KOU-Lab: C/C++ ve Python projelerini tek basina calisan exe'lere cevirir.
#   scripts\build-native.ps1                              -> hepsi (en fazla 6'si ayni anda)
#   scripts\build-native.ps1 -Project Snake-C,Paint-Demo  -> secilenler
# Cikti: dist\<Proje>\   Ayrinti: dist\_logs\<Proje>.log   Ara dosyalar: dist\_build\<Proje>\
param([string[]]$Project)
$ErrorActionPreference = "Stop"
$Project = @((@($Project) + $args) -split "," | ForEach-Object { "$_".Trim() } | Where-Object { $_ })
$Worker = $env:KOU_NATIVE_WORKER   # ana surec tek projelik alt surecleri bununla baslatir
$repoRoot = Split-Path -Parent $PSScriptRoot
$tools = Join-Path $repoRoot ".tools"
$mingw = Join-Path $tools "llvm-mingw\bin"
$dist = Join-Path $repoRoot "dist"
$logs = Join-Path $dist "_logs"
$bgiDir = Join-Path $repoRoot "Prolab1-Kavsak"   # WinBGIm (graphics.h) kaynaklari burada
$bgiLib = Join-Path $dist "_build\_bgi\libbgi.a"

$pythonVersion = "3.15.3"
$pyinstaller = "pyinstaller==6.22.3", "pyinstaller-hooks-contrib==2026.11"

# Kind  : mingw (kaynaktan tek komutla), kruskal, qt, opencv, python
# Exes  : ad -> kaynaklar; run-project.ps1 alfabetik ilk exe'yi varsayilan sayar
# Data  : exe'nin yanina kopyalanan dosyalar (proje klasorune goreli)
# Utf8  : exe'ye UTF-8 kod sayfasi bildirimi eklenir (Turkce dosya adlari)
$catalog = [ordered]@{
  "Dijkstra-Algorithm-Prolab"        = @{ Kind = "mingw"; Exes = @{ "dijkstra.exe" = "main.c" }; Data = "sehir kod.txt", "sehir mesafe.txt" }
  "En-Kisa-Yol-Algoritmasi"          = @{ Kind = "kruskal"; Bgi = $true; Need = "cmake", "sfml" }
  "Hashing"                          = @{ Kind = "mingw"; Bgi = $true; Exes = @{ "hashing.exe" = "prolab_optimized.cpp"; "hashing_grafik.exe" = "prolab.cpp" } }
  "Huffman-Deflate"                  = @{ Kind = "mingw"; Utf8 = $true; Exes = @{ "huffman-deflate.exe" = "src\*.cpp" }; Data = "input.txt" }
  "LZ77-QT"                          = @{ Kind = "qt"; Need = "cmake", "qt" }
  "Matematik-Carki"                  = @{ Kind = "mingw"; Exes = @{ "carki.exe" = "main.c" } }
  "Nokta-Dosyalar*"                  = @{ Kind = "mingw"; Exes = @{ "nokta.exe" = "main.c" }; Data = "ek-dosyalar\*.nkt" }
  "OpenCV-Image-Processing"          = @{ Kind = "opencv"; Need = "opencv" }
  "Paint-Demo"                       = @{ Kind = "mingw"; Bgi = $true; Flags = "-mwindows"; Exes = @{ "paint.exe" = "main.cpp" }; Data = "*.bmp", "*.txt" }
  "Prolab1-Kavsak"                   = @{ Kind = "mingw"; Bgi = $true; Exes = @{ "kavsak.exe" = "main.cxx" }; Data = "*.jpg" }
  "Snake-C"                          = @{ Kind = "mingw"; Exes = @{ "snake.exe" = "main.c" } }
  "Yuv-Rgb"                          = @{ Kind = "mingw"; Utf8 = $true; Icon = "YazLab3.ico"; Exes = @{ "yuv_rgb_cli.exe" = "*.cpp" } }
  "Fuzzy-Logic-Chip-Quality-Control" = @{ Kind = "python"; Entry = "main.py"; Exe = "chip_kalite"; Data = "data.txt" }
  "Maze-Q-Learning"                  = @{ Kind = "python"; Entry = "Maze_Training.py"; Exe = "labirent"; Data = "src" }
}
# Klasor adindaki Turkce harf bu dosyanin kodlamasina bagli kalmasin diye joker ile bulunur.
$projects = [ordered]@{}
foreach ($key in $catalog.Keys) {
  $dir = Get-Item -Path (Join-Path $repoRoot $key) -ErrorAction SilentlyContinue | Select-Object -First 1
  if ($dir) { $projects[$dir.Name] = $catalog[$key] + @{ Dir = $dir.FullName } }
}

function Invoke-Tool([string]$Exe, [string[]]$Argv) {
  Write-Host "> $(Split-Path $Exe -Leaf) $($Argv -join ' ')"
  & $Exe @Argv
  if ($LASTEXITCODE -ne 0) { throw "$(Split-Path $Exe -Leaf) cikis kodu $LASTEXITCODE" }
}

$bgiLibs = "-lgdi32", "-luser32", "-lgdiplus", "-lcomdlg32", "-lcomctl32", "-lshell32", "-lole32", "-loleaut32", "-luuid"

function Build-Bgi {
  $out = Split-Path $bgiLib -Parent
  New-Item -ItemType Directory -Force -Path $out | Out-Null
  $objects = @()
  # bgi.cxx ve bgiout.cxx ornek program / eski cikti katmani; kutuphaneye girmez.
  foreach ($s in "dibutil", "drawing", "file", "misc", "mouse", "palette", "text", "winbgi", "winthread") {
    $o = Join-Path $out "$s.o"
    Invoke-Tool "$mingw\g++.exe" @("-std=c++17", "-O2", "-I$bgiDir", "-c", "$bgiDir\$s.cxx", "-o", $o)
    $objects += $o
  }
  if (Test-Path -LiteralPath $bgiLib) { Remove-Item -LiteralPath $bgiLib -Force }
  Invoke-Tool "$mingw\ar.exe" (@("rcs", $bgiLib) + $objects)
}

function Build-Mingw($cfg, [string]$build, [string]$stage) {
  $extra = @()
  if ($cfg.Utf8 -or $cfg.Icon) {
    $rc = @()
    if ($cfg.Icon) { Copy-Item -LiteralPath (Join-Path $cfg.Dir $cfg.Icon) -Destination "$build\app.ico"; $rc += '1 ICON "app.ico"' }
    if ($cfg.Utf8) {
      $rc += '1 24 "app.manifest"'
      Set-Content -LiteralPath "$build\app.manifest" -Encoding ASCII -Value @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<assembly xmlns="urn:schemas-microsoft-com:asm.v1" manifestVersion="1.0">
  <application xmlns="urn:schemas-microsoft-com:asm.v3">
    <windowsSettings>
      <activeCodePage xmlns="http://schemas.microsoft.com/SMI/2019/WindowsSettings">UTF-8</activeCodePage>
    </windowsSettings>
  </application>
</assembly>
'@
    }
    Set-Content -LiteralPath "$build\app.rc" -Value $rc -Encoding ASCII
    Push-Location -LiteralPath $build
    try { Invoke-Tool "$mingw\windres.exe" @("app.rc", "-O", "coff", "-o", "app.res.o") } finally { Pop-Location }
    $extra += "$build\app.res.o"
  }
  if ($cfg.Bgi) { $extra += @("-I$bgiDir", $bgiLib) + $bgiLibs }
  foreach ($exe in $cfg.Exes.Keys) {
    $src = @(Get-ChildItem -Path (Join-Path $cfg.Dir $cfg.Exes[$exe]) -File | ForEach-Object { $_.FullName })
    if (-not $src.Count) { throw "kaynak yok: $($cfg.Exes[$exe])" }
    $isC = $src[0] -like "*.c"
    $argv = @(if (-not $isC) { "-std=c++17" }) + @("-O2", "-s", "-static", "-Wall", "-Wextra", "-o", "$stage\$exe") + $src + $extra
    if ($cfg.Flags) { $argv += $cfg.Flags }
    Invoke-Tool $(if ($isC) { "$mingw\gcc.exe" } else { "$mingw\g++.exe" }) $argv
  }
}

function Build-Cmake([string]$dir, [string]$build, [string]$prefix, [string[]]$more) {
  $env:PATH = "$mingw;$tools\venv-native\Scripts;$env:PATH"
  Invoke-Tool "$tools\venv-native\Scripts\cmake.exe" (@("--fresh", "-S", $dir, "-B", "$build\cmake", "-G", "Ninja", "-DCMAKE_BUILD_TYPE=Release",
    "-DCMAKE_CXX_COMPILER=clang++", "-DCMAKE_PREFIX_PATH=$($prefix -replace '\\', '/')") + $more)
  Invoke-Tool "$tools\venv-native\Scripts\cmake.exe" @("--build", "$build\cmake")
}

function Build-Kruskal($cfg, [string]$build, [string]$stage) {
  Build-Cmake $cfg.Dir $build "$tools\sfml-3.1.0" @("-DCMAKE_EXE_LINKER_FLAGS=-static")
  Copy-Item -LiteralPath "$build\cmake\kruskal_visual.exe" -Destination "$stage\en_kisa_yol.exe"
  Copy-Item -LiteralPath "$build\cmake\kruskal_basic.exe" -Destination "$stage\kruskal_konsol.exe"
  Copy-Item -LiteralPath "$build\cmake\kruskal_simple_visual.exe" -Destination "$stage\kruskal_ascii.exe"
  Build-Mingw ($cfg + @{ Exes = @{ "matris.exe" = "Matris\main.cpp" } }) $build $stage
}

function Build-Qt($cfg, [string]$build, [string]$stage) {
  Build-Cmake $cfg.Dir $build "$tools\Qt" @()
  Copy-Item -LiteralPath "$build\cmake\lz77_qt.exe" -Destination $stage
  $env:PATH = "$tools\Qt\bin;$env:PATH"
  Invoke-Tool "$tools\Qt\bin\windeployqt.exe" @("--no-translations", "--no-system-d3d-compiler", "--compiler-runtime", "$stage\lz77_qt.exe")
  foreach ($f in "Qt6Widgets.dll", "platforms\qwindows.dll", "libc++.dll", "libunwind.dll") {
    if (-not (Test-Path -LiteralPath "$stage\$f")) { throw "windeployqt eksik birakti: $f" }
  }
}

function Build-OpenCv($cfg, [string]$build, [string]$stage) {
  $vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
  $vs = if (Test-Path -LiteralPath $vswhere) {
    & $vswhere -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
  }
  if (-not $vs) { throw "Visual Studio 2026 (C++ masaustu is yuku) gerekli" }
  $msbuild = Join-Path $vs "MSBuild\Current\Bin\MSBuild.exe"
  $proj = Join-Path $cfg.Dir "yazLabProject1.vcxproj"
  $opencv = Join-Path $tools "opencv\build"
  # .NET Framework 4.8 hedef paketi kurulu degilse ayni dosyalar NuGet'ten gelir.
  if (-not (Test-Path -LiteralPath "${env:ProgramFiles(x86)}\Reference Assemblies\Microsoft\Framework\.NETFramework\v4.8\mscorlib.dll")) {
    Invoke-Tool $msbuild @($proj, "/nologo", "/v:minimal", "/nr:false", "/t:Restore", "/p:RestorePackagesConfig=true", "/p:SolutionDir=$($cfg.Dir)/")
  }
  Invoke-Tool $msbuild @($proj, "/nologo", "/v:minimal", "/nr:false", "/p:Configuration=Release", "/p:Platform=x64",
    "/p:OutDir=$build/out/", "/p:IntDir=$build/obj/", "/p:OpenCvRoot=$opencv")
  Copy-Item -LiteralPath "$build\out\yazLabProject1.exe", "$build\out\opencv_world510.dll" -Destination $stage
  # VC++ calisma zamani exe'nin yaninda: hedef makinede kurulum gerekmez.
  $crt = Get-ChildItem -Path "$vs\VC\Redist\MSVC\*\x64\Microsoft.VC*.CRT" -Directory | Sort-Object { [version]$_.Parent.Parent.Name } | Select-Object -Last 1
  if (-not $crt) { throw "VC++ yeniden dagitilabilir dosyalari yok" }
  Copy-Item -Path (Join-Path $crt.FullName "*.dll") -Destination $stage
}

function Build-Python($cfg, [string]$build, [string]$stage) {
  $env:UV_PYTHON_INSTALL_DIR = Join-Path $tools "python"
  $env:UV_CACHE_DIR = Join-Path $tools "uv-cache"
  $env:UV_PYTHON_PREFERENCE = "only-managed"
  $uv = Join-Path $tools "uv\uv.exe"
  $venv = Join-Path $tools "venv-$($cfg.Exe)"
  Invoke-Tool $uv @("venv", "--quiet", "--allow-existing", "--python", $pythonVersion, $venv)
  Invoke-Tool $uv (@("pip", "install", "--quiet", "--python", "$venv\Scripts\python.exe", "-r", (Join-Path $cfg.Dir "requirements.txt")) + $pyinstaller)
  # Pillow 13.0.0'daki CVE-2026-137940 yalnizca ImageMath'i etkiliyor ve henuz duzeltilmis surum yok;
  # projeler de matplotlib de bu modulu kullanmadigi icin pakete hic konmaz.
  Invoke-Tool "$venv\Scripts\pyinstaller.exe" @("--noconfirm", "--clean", "--log-level", "WARN", "--onedir", "--console", "--name", $cfg.Exe,
    "--exclude-module", "PIL.ImageMath", "--exclude-module", "PIL._imagingmath",
    "--distpath", "$build\out", "--workpath", "$build\work", "--specpath", $build, (Join-Path $cfg.Dir $cfg.Entry))
  if (Get-ChildItem -LiteralPath "$build\out" -Recurse -Filter "_imagingmath*") { throw "PIL._imagingmath pakete girmis" }
  Copy-Item -Path "$build\out\$($cfg.Exe)\*" -Destination $stage -Recurse
}

if ($Worker) {
  # Tek proje; cikti ana surec tarafindan loga yonlendirilir.
  [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding $false
  try {
    $cfg = $projects[$Worker]
    $build = Join-Path $dist "_build\$Worker"
    $stage = Join-Path $dist "_stage\$Worker"
    foreach ($d in $build, $stage) {
      if (Test-Path -LiteralPath $d) { Remove-Item -LiteralPath $d -Recurse -Force }
      New-Item -ItemType Directory -Force -Path $d | Out-Null
    }
    & "Build-$($cfg.Kind)" $cfg $build $stage
    foreach ($d in $cfg.Data) {
      $items = @(Get-Item -Path (Join-Path $cfg.Dir $d))
      if (-not $items.Count) { throw "veri dosyasi yok: $d" }
      $items | Copy-Item -Destination $stage -Recurse -Force
    }
    $out = Join-Path $dist $Worker
    if (Test-Path -LiteralPath $out) { Remove-Item -LiteralPath $out -Recurse -Force }
    # Yeni yazilan exe'yi virus tarayicisi kisa sure kilitleyebiliyor.
    for ($try = 1; ; $try++) {
      try { Move-Item -LiteralPath $stage -Destination $out; break } catch { if ($try -ge 5) { throw }; Start-Sleep -Seconds $try }
    }
    Write-Host "TAMAM: $out"
    exit 0
  } catch {
    Write-Host "HATA: $($_.Exception.Message)"
    Write-Host $_.ScriptStackTrace
    exit 1
  }
}

$names = @($projects.Keys)
if ($Project.Count) {
  $unknown = @($Project | Where-Object { $_ -notin $names })
  if ($unknown.Count) { Write-Error "Bilinmeyen proje: $($unknown -join ', '). Gecerli: $($names -join ', ')" }
  $names = @($names | Where-Object { $_ -in $Project })
}
New-Item -ItemType Directory -Force -Path $logs | Out-Null

# Araclar: eksik olan indirilir, hazir olan atlanir.
if (-not (Test-Path "$mingw\g++.exe") -or -not (Test-Path "$tools\uv\uv.exe")) {
  & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot "bootstrap-tools.ps1") -Only "mingw,uv"
  if ($LASTEXITCODE -ne 0) { exit 1 }
}
$need = @($names | ForEach-Object { $projects[$_].Need } | Where-Object { $_ } | Select-Object -Unique)
if ($need.Count) {
  & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot "bootstrap-native.ps1") -Only ($need -join ",")
  if ($LASTEXITCODE -ne 0) { exit 1 }
}
if (@($names | Where-Object { $projects[$_].Bgi }).Count) { Build-Bgi }

$queue = New-Object System.Collections.Queue (, $names)
$running = @(); $failed = @()
while ($queue.Count -or $running.Count) {
  while ($queue.Count -and $running.Count -lt 6) {
    $name = $queue.Dequeue()
    # stderr PowerShell'de hata sayilmasin diye log yonlendirmesini cmd yapar.
    $line = 'powershell -NoProfile -ExecutionPolicy Bypass -File "{0}" > "{1}" 2>&1' -f $PSCommandPath, (Join-Path $logs "$name.log")
    $psi = New-Object System.Diagnostics.ProcessStartInfo $env:ComSpec, "/d /s /c `"$line`""
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $psi.EnvironmentVariables["KOU_NATIVE_WORKER"] = $name
    $running += @{ Name = $name; Process = [System.Diagnostics.Process]::Start($psi) }
  }
  Start-Sleep -Milliseconds 200
  $done = @($running | Where-Object { $_.Process.HasExited })
  $running = @($running | Where-Object { $_ -notin $done })
  foreach ($r in $done) {
    if ($r.Process.ExitCode -eq 0) {
      $exes = (Get-ChildItem -LiteralPath (Join-Path $dist $r.Name) -Filter "*.exe" | ForEach-Object { $_.Name }) -join ", "
      Write-Host "OK    $($r.Name): $exes" -ForegroundColor Green
    } else {
      $failed += $r.Name
      Write-Host "HATA  $($r.Name) (dist\_logs\$($r.Name).log)" -ForegroundColor Red
      Get-Content -LiteralPath (Join-Path $logs "$($r.Name).log") -Encoding UTF8 -Tail 15 | ForEach-Object { Write-Host "      $_" }
    }
  }
}
if ($failed.Count) { Write-Host "`nHatali: $($failed -join ', ')" -ForegroundColor Red; exit 1 }
Write-Host "`nC/C++ ve Python projeleri tamam: dist\" -ForegroundColor Green
exit 0
