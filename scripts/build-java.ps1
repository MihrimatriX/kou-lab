# KOU-Lab: Java projelerini kendi Java calisma ortamini tasiyan exe'lere cevirir.
#   scripts\build-java.ps1                          -> exe.psd1 dosyasi olan tum projeler
#   scripts\build-java.ps1 -Project Tic-Tac-Toe     -> tek proje
# Cikti: dist\<Proje>\<Name>.exe  (hedef makinede Java kurulu olmasi gerekmez)
#
# Proje klasorundeki exe.psd1:
#   @{
#     Name    = 'TicTacToe'        # exe adi, ASCII
#     Main    = 'TicTacToe'        # main sinifi
#     Console = $true              # konsol programi ise
#     PomDir  = 'maven'            # pom.xml alt klasordeyse (varsayilan '.')
#     Data    = @('ek', 'a.txt')   # exe'nin yanina ayni goreli yolla kopyalanacaklar
#     JavaOptions = @('-Dx=y')     # ek JVM secenekleri
#     Launchers   = @{ Sunucu = 'server.Main' }  # ayni pakette ek exe'ler (Ad = main sinifi)
#                   # konsol penceresi gerekiyorsa: @{ Sunucu = @{ Main = 'server.Main'; Console = $true } }
#   }
[CmdletBinding(PositionalBinding = $false)]
param(
  [Parameter(Position = 0)][string[]]$Project,
  [int]$Parallel = 6,
  [Parameter(ValueFromRemainingArguments = $true)][string[]]$Rest
)
# "powershell -File" listeyi bolmez: "A,B" tek metin, "A, B" ise ayri arguman olarak gelir.
$Project = @((@($Project) + $Rest) -split "," | ForEach-Object { "$_".Trim() } | Where-Object { $_ })
$ErrorActionPreference = "Stop"
$repoRoot = Split-Path -Parent $PSScriptRoot
$jdk = Join-Path $repoRoot ".tools\jdk-25"
$mvn = Join-Path $repoRoot ".tools\maven\bin\mvn.cmd"
if (-not (Test-Path $mvn) -or -not (Test-Path "$jdk\bin\jpackage.exe")) {
  & (Join-Path $PSScriptRoot "bootstrap-tools.ps1") -Only jdk, maven
}
$dist = Join-Path $repoRoot "dist"
$logs = Join-Path $dist "_logs"
New-Item -ItemType Directory -Force -Path $logs | Out-Null

$dirs = Get-ChildItem -LiteralPath $repoRoot -Directory |
  Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName "exe.psd1") }
if ($Project) {
  $missing = $Project | Where-Object { $_ -notin $dirs.Name }
  if ($missing) { Write-Error "exe.psd1 yok: $($missing -join ', ')" }
  $dirs = $dirs | Where-Object { $_.Name -in $Project }
}

$work = {
  param($dir, $jdk, $mvn, $dist, $logs)
  $ErrorActionPreference = "Stop"
  $name = Split-Path $dir -Leaf
  $log = Join-Path $logs "$name.log"
  # Cikti cmd uzerinden loga yazilir (PS 5.1 stderr'i hata sayar). "&" ile cagirmak tirnaklari bozdugu icin Process kullanilir.
  function Invoke-Logged([string]$exe, [string[]]$argv) {
    $line = '"{0}" {1}' -f $exe, (($argv | ForEach-Object { if ($_ -match '[\s,;=&]') { '"{0}"' -f $_ } else { $_ } }) -join ' ')
    $psi = New-Object System.Diagnostics.ProcessStartInfo $env:ComSpec, "/d /s /c `"$line >> `"$log`" 2>&1`""
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $psi.WorkingDirectory = (Get-Location).ProviderPath
    $p = [System.Diagnostics.Process]::Start($psi)
    $p.WaitForExit()
    if ($p.ExitCode -ne 0) { throw "$(Split-Path $exe -Leaf) cikis kodu $($p.ExitCode)" }
  }
  Set-Content -LiteralPath $log -Value "== $name $(Get-Date -Format s)" -Encoding UTF8
  $cfg = Import-PowerShellDataFile -LiteralPath (Join-Path $dir "exe.psd1")
  $pomDir = if ($cfg.PomDir) { Join-Path $dir $cfg.PomDir } else { $dir }
  $env:JAVA_HOME = $jdk
  Set-Location -LiteralPath $pomDir

  # Eski derlemeden kalan siniflar pakete karismasin.
  $target = Join-Path $pomDir "target"
  foreach ($d in "classes", "exe-input", "exe-fx") {
    $p = Join-Path $target $d
    if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p -Recurse -Force }
  }
  # Paralel Maven surecleri ~/.m2'yi paylasir; dosya kilidi yarim inmis dosyalarin okunmasini onler.
  # Kilit dosyalari silinmez: Windows'ta silinirken acmaya calisan diger surec hata veriyor.
  Invoke-Logged $mvn @("-B", "-ntp", "-DskipTests",
    "-Daether.syncContext.named.factory=file-lock", "-Daether.syncContext.named.nameMapper=file-gav", "-Daether.syncContext.named.time=300",
    "-Daether.named.file-lock.deleteLockFiles=false",
    "package", "org.apache.maven.plugins:maven-dependency-plugin:3.11.0:copy-dependencies",
    "-DincludeScope=runtime", "-DoutputDirectory=target/exe-input")

  [xml]$pom = Get-Content -LiteralPath (Join-Path $pomDir "pom.xml") -Raw -Encoding UTF8
  $final = if ($pom.project.build.finalName) { $pom.project.build.finalName } else { "$($pom.project.artifactId)-$($pom.project.version)" }
  $jar = Join-Path $target "$final.jar"
  if (-not (Test-Path -LiteralPath $jar)) { throw "jar uretilmedi: $jar" }
  $in = Join-Path $target "exe-input"
  New-Item -ItemType Directory -Force -Path $in | Out-Null
  Copy-Item -LiteralPath $jar -Destination $in

  # JavaFX modul yolundan jlink ile calisma ortamina gomulur; geri kalan kutuphaneler classpath'te kalir.
  $modules = "java.se,jdk.unsupported,jdk.charsets,jdk.localedata,jdk.zipfs,jdk.accessibility"
  $opts = @($cfg.JavaOptions | Where-Object { $_ })
  $fxArgs = @()
  $fx = @(Get-ChildItem -LiteralPath $in -Filter "javafx-*.jar")
  if ($fx.Count) {
    $fxDir = Join-Path $target "exe-fx"
    New-Item -ItemType Directory -Force -Path $fxDir | Out-Null
    $fx | Where-Object { $_.Name -like "*-win.jar" } | Move-Item -Destination $fxDir
    Get-ChildItem -LiteralPath $in -Filter "javafx-*.jar" | Remove-Item -Force
    $fxMods = (Get-ChildItem -LiteralPath $fxDir -Filter "*.jar" | ForEach-Object { $_.Name -replace '^javafx-([a-z]+)-.*$', 'javafx.$1' }) -join ","
    $modules = "$modules,$fxMods"
    $fxArgs = @("--module-path", $fxDir)
    $opts += "--enable-native-access=javafx.graphics"
  }

  $stage = Join-Path $dist "_stage\$($cfg.Name)"
  $jp = @("--type", "app-image", "--name", $cfg.Name, "--input", $in, "--main-jar", "$final.jar",
    "--main-class", $cfg.Main, "--dest", $stage, "--add-modules", $modules,
    "--jlink-options", "--strip-debug --no-header-files --no-man-pages --compress=zip-6") + $fxArgs
  foreach ($o in $opts) { $jp += @("--java-options", $o) }
  if ($cfg.Console) { $jp += "--win-console" }
  if ($cfg.Launchers) {
    foreach ($k in $cfg.Launchers.Keys) {
      $l = $cfg.Launchers[$k]
      if ($l -isnot [hashtable]) { $l = @{ Main = $l; Console = $cfg.Console } }
      $prop = Join-Path $target "launcher-$k.properties"
      Set-Content -LiteralPath $prop -Value "main-class=$($l.Main)", "win-console=$(if ($l.Console) { 'true' } else { 'false' })" -Encoding ASCII
      $jp += @("--add-launcher", "$k=$prop")
    }
  }
  # Yeni yazilan exe virus tarayicisinca kisa sure kilitlenebiliyor (ResourceEditor hatasi); yalnizca o durumda yeniden denenir.
  for ($try = 1; ; $try++) {
    if (Test-Path -LiteralPath $stage) { Remove-Item -LiteralPath $stage -Recurse -Force }
    New-Item -ItemType Directory -Force -Path $stage | Out-Null
    try { Invoke-Logged "$jdk\bin\jpackage.exe" $jp; break }
    catch {
      if ($try -ge 5 -or -not ((Get-Content -LiteralPath $log -Tail 15) -match "ResourceEditor")) { throw }
      Start-Sleep -Seconds $try
    }
  }

  $image = Join-Path $stage $cfg.Name
  foreach ($d in $cfg.Data) {
    $src = Join-Path $dir $d
    if (-not (Test-Path -LiteralPath $src)) { throw "veri dosyasi yok: $d" }
    $dst = Join-Path $image $d
    New-Item -ItemType Directory -Force -Path (Split-Path $dst -Parent) | Out-Null
    Copy-Item -LiteralPath $src -Destination $dst -Recurse -Force
  }
  $out = Join-Path $dist $name
  if (Test-Path -LiteralPath $out) { Remove-Item -LiteralPath $out -Recurse -Force }
  for ($try = 1; ; $try++) {
    try { Move-Item -LiteralPath $image -Destination $out; break }
    catch { if ($try -ge 5) { throw }; Start-Sleep -Seconds $try }
  }
  Remove-Item -LiteralPath $stage -Recurse -Force
  "dist\$name\$($cfg.Name).exe"
}

$queue = [System.Collections.Queue]::new(@($dirs))
$running = @(); $failed = @()
while ($queue.Count -or $running.Count) {
  while ($queue.Count -and $running.Count -lt $Parallel) {
    $d = $queue.Dequeue()
    $running += Start-Job -Name $d.Name -ScriptBlock $work -ArgumentList $d.FullName, $jdk, $mvn, $dist, $logs
  }
  $done = Wait-Job -Job $running -Any
  try { Write-Host "TAMAM  $(Receive-Job -Job $done -ErrorAction Stop)" -ForegroundColor Green }
  catch { Write-Host "HATA   $($done.Name): $_  (dist\_logs\$($done.Name).log)" -ForegroundColor Red; $failed += $done.Name }
  $running = @($running | Where-Object { $_.Id -ne $done.Id })
  Remove-Job -Job $done -Force
}
if ($failed) { exit 1 }
