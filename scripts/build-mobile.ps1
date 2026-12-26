# KOU-Lab: telefon projelerini kurulabilir APK'ya cevirir (debug anahtariyla imzali, magaza icin degildir).
#   scripts\build-mobile.ps1                                       -> dort projenin hepsi
#   scripts\build-mobile.ps1 -Project Yazlab-Haritali              -> tek proje
#   scripts\build-mobile.ps1 -Project GVision-Api-ReactNative,Yazlab-Haritali
# Cikti: dist\<Proje>\*.apk    Kayit: dist\_logs\<Proje>.log
#
# Gerekenler: Node.js 22.13+, Flutter ve Android SDK (ANDROID_HOME). Eksik SDK paketi kendiliginden inmez;
#   sdkmanager "platforms;android-37.0" "build-tools;36.0.0" "ndk;28.2.13676358" "cmake;3.22.1"
# JDK .tools\jdk-25 altindan kullanilir, yoksa indirilir.
#
# Anahtarlar (depoya yazilmaz):
#   Android-GoogleMaps-RestFul : MAPS_API_KEY          (ortam degiskeni ya da local.properties)
#   GVision-Api-ReactNative    : GOOGLE_VISION_API_KEY (ortam degiskeni ya da android\local.properties)
#   Mobil-Haber-Uygulamasi     : EXPO_PUBLIC_API_URL   (ortam degiskeni ya da .env)
#   Yazlab-Haritali            : android\app\google-services.json, Windows icin firebase.windows.json
#
# "powershell -File" listeyi bolmez; param blogunda oznitelik kullanilmaz ki fazlasi $args'a dussun.
param([string[]]$Project)
$Project = @((@($Project) + $args) -split "," | ForEach-Object { "$_".Trim() } | Where-Object { $_ })
$ErrorActionPreference = "Stop"
$repoRoot = Split-Path -Parent $PSScriptRoot
$parallel = 4

# Dir: projenin depodaki yeri. Work: .tools altindaki derleme kopyasi. Ad bilerek tek harf:
# yerel kod (CMake/ninja) derlemesi 260 karakter yol sinirina takiliyor.
$catalog = [ordered]@{
  "Android-GoogleMaps-RestFul" = @{ Kind = "gradle";  Dir = "Android\YazLab23";     Apk = "android\YazLab23.apk" }
  "GVision-Api-ReactNative"    = @{ Kind = "rn";      Dir = "";                     Apk = "NesneFind.apk"; Work = "g" }
  "Mobil-Haber-Uygulamasi"     = @{ Kind = "expo";    Dir = "Mobil - React Native"; Apk = "HaberUygulamasi.apk"; Work = "h" }
  "Yazlab-Haritali"            = @{ Kind = "flutter"; Dir = "";                     Apk = "YazlabHaritali.apk"; Work = "f" }
}
$unknown = @($Project | Where-Object { -not $catalog.Contains($_) })
if ($unknown.Count) { Write-Host "Bilinmeyen proje: $($unknown -join ', '). Gecerli: $($catalog.Keys -join ', ')" -ForegroundColor Red; exit 1 }
$names = @($catalog.Keys | Where-Object { -not $Project.Count -or $_ -in $Project })
$kinds = @($names | ForEach-Object { $catalog[$_].Kind })

$jdk = Join-Path $repoRoot ".tools\jdk-25"
if (-not (Test-Path -LiteralPath "$jdk\bin\java.exe")) {
  & (Join-Path $PSScriptRoot "bootstrap-tools.ps1") -Only jdk
}

$missing = @()
$sdk = @($env:ANDROID_HOME, $env:ANDROID_SDK_ROOT, "$env:LOCALAPPDATA\Android\Sdk") |
  Where-Object { $_ -and (Test-Path -LiteralPath (Join-Path $_ "platforms")) } | Select-Object -First 1
if (-not $sdk) { $missing += "Android SDK bulunamadi (ANDROID_HOME tanimli degil): https://developer.android.com/studio" }
if (@($kinds | Where-Object { $_ -in "rn", "expo" }).Count) {
  $node = Get-Command node -ErrorAction SilentlyContinue
  if (-not $node) { $missing += "Node.js bulunamadi: https://nodejs.org" }
  elseif ([version]((& node --version).TrimStart("v") -replace "-.*$", "") -lt [version]"22.13.0") { $missing += "Node.js 22.13 veya ustu gerekli" }
}
if ("flutter" -in $kinds -and -not (Get-Command flutter -ErrorAction SilentlyContinue)) {
  $missing += "Flutter bulunamadi: https://docs.flutter.dev/get-started/install/windows"
}
if ($missing.Count) { $missing | ForEach-Object { Write-Host $_ -ForegroundColor Red }; exit 1 }

# Flutter Windows surumu yalnizca Visual Studio'nun CMake bileseni ve Gelistirici Modu (eklenti baglantilari icin) varsa uretilir.
$windowsSkip = @()
if ("flutter" -in $kinds) {
  $vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
  $vs = if (Test-Path -LiteralPath $vswhere) {
    & $vswhere -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 Microsoft.VisualStudio.Component.VC.CMake.Project -property installationPath
  }
  if (-not $vs) { $windowsSkip += "Visual Studio 'C++ CMake tools for Windows' bileseni (Microsoft.VisualStudio.Component.VC.CMake.Project) kurulu degil" }
  $dev = Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock" -ErrorAction SilentlyContinue
  if (-not $dev -or $dev.AllowDevelopmentWithoutDevLicense -ne 1) { $windowsSkip += "Windows Gelistirici Modu kapali" }
}

$dist = Join-Path $repoRoot "dist"
$logs = Join-Path $dist "_logs"
New-Item -ItemType Directory -Force -Path $logs | Out-Null

$work = {
  param($name, $cfg, $repoRoot, $jdk, $sdk, $dist, $logs, $buildWindows)
  $ErrorActionPreference = "Stop"
  $log = Join-Path $logs "$name.log"
  $src = (Join-Path (Join-Path $repoRoot $name) $cfg.Dir).TrimEnd("\")
  Set-Content -LiteralPath $log -Value "== $name $(Get-Date -Format s)" -Encoding UTF8

  # Cikti cmd uzerinden loga yazilir (PS 5.1 stderr'i hata sayar).
  function Invoke-Logged([string]$dir, [string]$line, [int]$maxOk = 0) {
    Add-Content -LiteralPath $log -Value "`r`n> $line" -Encoding UTF8
    $psi = New-Object System.Diagnostics.ProcessStartInfo $env:ComSpec, "/d /s /c `"$line >> `"$log`" 2>&1`""
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $psi.WorkingDirectory = $dir
    $p = [System.Diagnostics.Process]::Start($psi)
    $p.WaitForExit()
    if ($p.ExitCode -gt $maxOk -or $p.ExitCode -lt 0) { throw "'$line' cikis kodu $($p.ExitCode)" }
  }
  # Kaynaklari derleme klasorune esitler; derleme ciktilari ve node_modules yerinde kalir.
  function Sync-Source([string]$to, [string[]]$skipDirs) {
    New-Item -ItemType Directory -Force -Path $to | Out-Null
    # robocopy 8'den kucuk kodlarda basarilidir
    Invoke-Logged $src "robocopy . `"$to`" /MIR /NFL /NDL /NJH /NJS /NP /R:2 /W:1 /XD $($skipDirs -join ' ')" 7
  }
  function Install-Npm([string]$dir) {
    $hash = (Get-FileHash -LiteralPath (Join-Path $dir "package-lock.json") -Algorithm SHA256).Hash
    $stamp = Join-Path $dir "node_modules\.kou-lab-lock"
    if ((Test-Path -LiteralPath $stamp) -and (Get-Content -LiteralPath $stamp -Raw).Trim() -eq $hash) { return }
    # Bu ortamda NODE_ENV=production; babel gibi gelistirme paketleri derleme icin gerekli
    Invoke-Logged $dir "npm.cmd ci --include=dev --no-audit --no-fund"
    Set-Content -LiteralPath $stamp -Value $hash -Encoding ASCII
  }
  function Invoke-Gradle([string]$dir, [string]$extra = "") {
    Invoke-Logged $dir ".\gradlew.bat --no-daemon --console=plain -Pandroid.builder.sdkDownload=false $extra assembleRelease"
  }

  $env:JAVA_HOME = $jdk
  $env:ANDROID_HOME = $sdk
  $env:ANDROID_SDK_ROOT = $sdk
  $env:NODE_ENV = "production"
  $env:CI = "1"
  $env:EXPO_NO_TELEMETRY = "1"
  $env:GRADLE_OPTS = "-Dorg.gradle.daemon=false"

  $notes = @()
  $dir = if ($cfg.Work) { Join-Path $repoRoot ".tools\$($cfg.Work)" } else { $src }
  $gradleApk = "app\build\outputs\apk\release\app-release.apk"
  switch ($cfg.Kind) {
    "gradle" {
      Invoke-Gradle $dir
      $apk = Join-Path $dir $gradleApk
    }
    "rn" {
      Sync-Source $dir "node_modules", "build", ".cxx", ".gradle", ".kotlin", ".idea"
      Install-Npm $dir
      Invoke-Gradle (Join-Path $dir "android")
      $apk = Join-Path $dir "android\$gradleApk"
    }
    "expo" {
      # Depodaki android klasoru Expo oncesinden kalmadir; dogrusu her seferinde app.json'dan uretilir.
      Sync-Source $dir "node_modules", "android", ".expo"
      Install-Npm $dir
      Invoke-Logged $dir "npx.cmd expo prebuild --platform android --no-install --clean"
      # Expo, CMake'in uzun nesne yollarini kisaltmasini kapatir; SDK'daki ninja 260 karakteri asamadigi icin geri acilir.
      Invoke-Gradle (Join-Path $dir "android") "-Pexpo.android.cmakeObjectPathMax=0"
      $apk = Join-Path $dir "android\$gradleApk"
    }
    "flutter" {
      # windows klasoru sonra eklenir: Gelistirici Modu kapaliyken eklenti baglantilari kurulamiyor.
      Sync-Source $dir "build", ".dart_tool", "windows", ".gradle", ".kotlin", ".idea"
      if (Test-Path -LiteralPath (Join-Path $dir "windows")) { Remove-Item -LiteralPath (Join-Path $dir "windows") -Recurse -Force }
      Invoke-Logged $dir "flutter.bat pub get --enforce-lockfile"
      Invoke-Logged $dir "flutter.bat build apk --release --no-pub --android-project-arg=android.builder.sdkDownload=false"
      $apk = Join-Path $dir "build\app\outputs\flutter-apk\app-release.apk"
    }
  }

  $to = Join-Path (Join-Path $dist $name) $cfg.Apk
  New-Item -ItemType Directory -Force -Path (Split-Path $to -Parent) | Out-Null
  Copy-Item -LiteralPath $apk -Destination $to -Force
  "dist\$name\$($cfg.Apk)"

  if ($cfg.Kind -eq "flutter" -and $buildWindows) {
    Copy-Item -LiteralPath (Join-Path $src "windows") -Destination (Join-Path $dir "windows") -Recurse
    $define = if (Test-Path -LiteralPath (Join-Path $dir "firebase.windows.json")) { " --dart-define-from-file=firebase.windows.json" } else { "" }
    Invoke-Logged $dir "flutter.bat build windows --release$define"
    $out = Join-Path $dist "$name\windows"
    if (Test-Path -LiteralPath $out) { Remove-Item -LiteralPath $out -Recurse -Force }
    Copy-Item -LiteralPath (Join-Path $dir "build\windows\x64\runner\Release") -Destination $out -Recurse
    "dist\$name\windows"
  }

  # Anahtar verilmeden uretilen APK acilir ama ilgili ozellik calismaz.
  function Test-Key([string]$key, [string]$props) {
    if ([Environment]::GetEnvironmentVariable($key)) { return $true }
    $f = Join-Path $src $props
    (Test-Path -LiteralPath $f) -and [bool](Select-String -LiteralPath $f -Pattern "^\s*$key\s*=\s*\S" -Quiet)
  }
  switch ($name) {
    "Android-GoogleMaps-RestFul" { if (-not (Test-Key "MAPS_API_KEY" "local.properties")) { "NOT: MAPS_API_KEY verilmedi, harita bos gorunur" } }
    "GVision-Api-ReactNative" { if (-not (Test-Key "GOOGLE_VISION_API_KEY" "android\local.properties")) { "NOT: GOOGLE_VISION_API_KEY verilmedi, nesne tespiti calismaz" } }
    "Mobil-Haber-Uygulamasi" { if (-not (Test-Key "EXPO_PUBLIC_API_URL" ".env")) { "NOT: EXPO_PUBLIC_API_URL verilmedi, emulator adresi kullanildi (http://10.0.2.2:8000)" } }
    "Yazlab-Haritali" {
      if (Select-String -LiteralPath (Join-Path $src "android\app\google-services.json") -Pattern "demo-placeholder|REPLACE_WITH" -Quiet) {
        "NOT: android\app\google-services.json sablon, kendi Firebase dosyaniz olmadan veri gelmez"
      }
    }
  }
}

$queue = [System.Collections.Queue]::new($names)
$running = @(); $failed = @()
while ($queue.Count -or $running.Count) {
  while ($queue.Count -and $running.Count -lt $parallel) {
    $n = $queue.Dequeue()
    Write-Host "BASLADI $n"
    $running += Start-Job -Name $n -ScriptBlock $work -ArgumentList $n, $catalog[$n], $repoRoot, $jdk, $sdk, $dist, $logs, (-not $windowsSkip.Count)
  }
  $done = Wait-Job -Job $running -Any
  try {
    foreach ($line in @(Receive-Job -Job $done -ErrorAction Stop)) {
      if ($line -like "NOT: *") { Write-Host "       $line" -ForegroundColor Yellow }
      else { Write-Host "TAMAM  $line" -ForegroundColor Green }
    }
  }
  catch { Write-Host "HATA   $($done.Name): $_  (dist\_logs\$($done.Name).log)" -ForegroundColor Red; $failed += $done.Name }
  if ($done.Name -eq "Yazlab-Haritali" -and $windowsSkip.Count) {
    Write-Host "ATLANDI Yazlab-Haritali Windows surumu: $($windowsSkip -join '; ')" -ForegroundColor Yellow
  }
  $running = @($running | Where-Object { $_.Id -ne $done.Id })
  Remove-Job -Job $done -Force
}
if ($failed.Count) { exit 1 }
exit 0
