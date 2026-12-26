# KOU-Lab: .NET projelerini hedef makinede .NET kurulu olmasini gerektirmeyen tek dosyalik exe'lere cevirir.
#   scripts\build-dotnet.ps1                              -> hepsi
#   scripts\build-dotnet.ps1 -Project E-Library           -> tek proje
#   scripts\build-dotnet.ps1 -Project Puzzle-Game,E-Library
# Cikti: dist\<Proje>\<Ad>.exe   (YazLab23 API: dist\Android-GoogleMaps-RestFul\api\)
# Gunluk: dist\_logs\<Proje>.log
param([string[]]$Project)
# "powershell -File" listeyi bolmez: "A,B" tek metin, "A, B" ise ayri arguman olarak gelir.
$Project = @((@($Project) + $args) -split "," | ForEach-Object { "$_".Trim() } | Where-Object { $_ })
$ErrorActionPreference = "Stop"
$repoRoot = Split-Path -Parent $PSScriptRoot
$dist = Join-Path $repoRoot "dist"
$logs = Join-Path $dist "_logs"
$parallel = 6

# Keep: yeniden uretimde silinmeyecek kullanici verisi (veritabani, yuklenen dosyalar, skorlar, ayarlar).
$catalog = @(
  @{ Name = "Puzzle-Game"; Csproj = "Puzzle-Game\Puzzle Oyunu.csproj"; Out = "Puzzle-Game"; Keep = @("enyuksekskor.txt") }
  @{ Name = "Puzzle-Game-RGB"; Csproj = "Puzzle-Game-RGB\YazLab21.csproj"; Out = "Puzzle-Game-RGB"; Keep = @("score.txt") }
  @{ Name = "E-Library"; Csproj = "E-Library\E-Library.csproj"; Out = "E-Library"; Keep = @("appsettings.json") }
  @{ Name = "Kutuphane-Otomasyon"; Csproj = "Kutuphane-Otomasyon\SahaneKutuphane.csproj"; Out = "Kutuphane-Otomasyon"; Keep = @("appsettings.json", "App_Data", "Uploads") }
  @{ Name = "Muggle-Analyzer-Engine"; Csproj = "Muggle-Analyzer-Engine\MuggleAnalyzerEngine.csproj"; Out = "Muggle-Analyzer-Engine"; Keep = @("appsettings.json") }
  @{ Name = "Android-GoogleMaps-RestFul"; Csproj = "Android-GoogleMaps-RestFul\YazLab23\YazLab23.csproj"; Out = "Android-GoogleMaps-RestFul\api"; Keep = @("appsettings.json", "App_Data") }
)
$selected = $catalog
if ($Project.Count) {
  $unknown = @($Project | Where-Object { $_ -notin $catalog.Name })
  if ($unknown.Count) {
    Write-Host "Bilinmeyen proje: $($unknown -join ', '). Gecerli: $($catalog.Name -join ', ')" -ForegroundColor Red
    exit 1
  }
  $selected = @($catalog | Where-Object { $_.Name -in $Project })
}

# Kurulu SDK (10 veya ustu) kullanilir; yoksa .tools\dotnet-sdk altina tasinabilir surum indirilir.
function Find-Sdk {
  $candidates = @((Join-Path $repoRoot ".tools\dotnet-sdk\dotnet.exe"))
  $cmd = Get-Command dotnet.exe -ErrorAction SilentlyContinue
  if ($cmd) { $candidates += $cmd.Source }
  $candidates += (Join-Path $env:ProgramFiles "dotnet\dotnet.exe")
  foreach ($c in $candidates) {
    if (-not (Test-Path -LiteralPath $c)) { continue }
    $majors = @(& $c --list-sdks | ForEach-Object { [int]($_ -split '\.')[0] })
    if (@($majors | Where-Object { $_ -ge 10 }).Count) { return $c }
  }
  return $null
}
$dotnet = Find-Sdk
if (-not $dotnet) {
  $url = "https://builds.dotnet.microsoft.com/dotnet/Sdk/10.0.405/dotnet-sdk-10.0.405-win-x64.zip"
  $sha512 = "0f6f74b00a3a610520f722ae54ef00fdd5039df797eae23f42ed705a0d7d156759ca4aedbf888f5039d60d75e9a547e330e03e3f73a567a06c519fb09237c282"
  $sdkDir = Join-Path $repoRoot ".tools\dotnet-sdk"
  New-Item -ItemType Directory -Force -Path $sdkDir | Out-Null
  $zip = Join-Path $repoRoot ".tools\dotnet-sdk.zip"
  Write-Host "indiriliyor: .NET SDK 10.0.405"
  & curl.exe -fsSL --retry 5 -o $zip $url
  if ($LASTEXITCODE -ne 0) { Write-Host ".NET SDK indirilemedi: $url" -ForegroundColor Red; exit 1 }
  if ((Get-FileHash -LiteralPath $zip -Algorithm SHA512).Hash -ne $sha512) {
    Remove-Item -LiteralPath $zip -Force
    Write-Host ".NET SDK ozeti uyusmuyor, dosya silindi." -ForegroundColor Red; exit 1
  }
  & "$env:SystemRoot\System32\tar.exe" -xf $zip -C $sdkDir
  if ($LASTEXITCODE -ne 0) { Write-Host ".NET SDK acilamadi." -ForegroundColor Red; exit 1 }
  Remove-Item -LiteralPath $zip -Force
  $dotnet = Join-Path $sdkDir "dotnet.exe"
}
New-Item -ItemType Directory -Force -Path $logs | Out-Null

$work = {
  param($p, $repoRoot, $dist, $logs, $dotnet)
  $ErrorActionPreference = "Stop"
  $log = Join-Path $logs "$($p.Name).log"
  $env:DOTNET_CLI_TELEMETRY_OPTOUT = "1"
  $env:DOTNET_NOLOGO = "1"
  Set-Content -LiteralPath $log -Value "== $($p.Name) $(Get-Date -Format s)" -Encoding UTF8

  $stage = Join-Path $dist "_stage\$($p.Name)"
  if (Test-Path -LiteralPath $stage) { Remove-Item -LiteralPath $stage -Recurse -Force }
  $new = Join-Path $stage "yeni"
  $argv = @("publish", (Join-Path $repoRoot $p.Csproj), "-c", "Release", "-r", "win-x64", "--self-contained", "true",
    # Ara dosyalar depodaki obj/bin klasorlerine degil dist altina yazilir.
    "--artifacts-path", (Join-Path $dist "_build\$($p.Name)"), "-o", $new, "-v", "minimal", "-nodeReuse:false",
    "-p:PublishSingleFile=true", "-p:IncludeNativeLibrariesForSelfExtract=true", "-p:EnableCompressionInSingleFile=true",
    "-p:DebugType=none", "-p:DebugSymbols=false", "-p:SatelliteResourceLanguages=tr")
  # Cikti cmd uzerinden loga yazilir (PS 5.1 stderr'i hata sayar).
  $line = '"{0}" {1}' -f $dotnet, (($argv | ForEach-Object { if ($_ -match '[\s,;=&]') { '"{0}"' -f $_ } else { $_ } }) -join ' ')
  $psi = New-Object System.Diagnostics.ProcessStartInfo $env:ComSpec, "/d /s /c `"$line >> `"$log`" 2>&1`""
  $psi.UseShellExecute = $false
  $psi.CreateNoWindow = $true
  $psi.WorkingDirectory = $repoRoot
  $proc = [System.Diagnostics.Process]::Start($psi)
  $proc.WaitForExit()
  if ($proc.ExitCode -ne 0) { throw "dotnet publish cikis kodu $($proc.ExitCode)" }
  $exe = @(Get-ChildItem -LiteralPath $new -Filter "*.exe" -File)
  if ($exe.Count -ne 1) { throw "publish klasorunde tek exe bekleniyordu, bulunan: $($exe.Count)" }

  # Eski klasor once kenara alinir: program aciksa burada hata verir ve hicbir sey silinmemis olur.
  $out = Join-Path $dist $p.Out
  $old = Join-Path $stage "eski"
  if (Test-Path -LiteralPath $out) {
    try { Move-Item -LiteralPath $out -Destination $old }
    catch { throw "dist\$($p.Out) degistirilemedi, program acik olabilir; kapatip tekrar deneyin" }
    foreach ($k in $p.Keep) {
      $src = Join-Path $old $k
      if (-not (Test-Path -LiteralPath $src)) { continue }
      if (Test-Path -LiteralPath $src -PathType Container) {
        $dst = Join-Path $new $k
        New-Item -ItemType Directory -Force -Path $dst | Out-Null
        Get-ChildItem -LiteralPath $src -Force | Copy-Item -Destination $dst -Recurse -Force
      }
      else { Copy-Item -LiteralPath $src -Destination (Join-Path $new $k) -Force }
    }
  }
  New-Item -ItemType Directory -Force -Path (Split-Path $out -Parent) | Out-Null
  Move-Item -LiteralPath $new -Destination $out
  Remove-Item -LiteralPath $stage -Recurse -Force
  # Ara dosyalar proje basina ~120 MB; dist sade kalsin.
  Remove-Item -LiteralPath (Join-Path $dist "_build\$($p.Name)") -Recurse -Force -ErrorAction SilentlyContinue
  "dist\$($p.Out)\$($exe[0].Name)"
}

$queue = [System.Collections.Queue]::new(@($selected))
$running = @(); $failed = @()
while ($queue.Count -or $running.Count) {
  while ($queue.Count -and $running.Count -lt $parallel) {
    $p = $queue.Dequeue()
    $running += Start-Job -Name $p.Name -ScriptBlock $work -ArgumentList $p, $repoRoot, $dist, $logs, $dotnet
  }
  $done = Wait-Job -Job $running -Any
  try { Write-Host "TAMAM  $(Receive-Job -Job $done -ErrorAction Stop)" -ForegroundColor Green }
  catch { Write-Host "HATA   $($done.Name): $_  (dist\_logs\$($done.Name).log)" -ForegroundColor Red; $failed += $done.Name }
  $running = @($running | Where-Object { $_.Id -ne $done.Id })
  Remove-Job -Job $done -Force
}
if ($failed.Count) { exit 1 }
