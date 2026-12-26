# KOU-Lab: exe uretimi icin gereken tasinabilir araclari .tools altina kurar.
# Sisteme bir sey kurmaz, PATH'i kalici degistirmez. Kurulu olani atlar; tekrar calistirilabilir.
#   powershell -ExecutionPolicy Bypass -File scripts\bootstrap-tools.ps1
#   powershell -ExecutionPolicy Bypass -File scripts\bootstrap-tools.ps1 -Only jdk,maven
param(
  [string[]]$Only = @("jdk", "maven", "mingw", "uv")
)
$ErrorActionPreference = "Stop"
# 'powershell -File' dizileri ayri argumanlar olarak iletir; fazlasi $args icinde gelir.
$Only = @((@($Only) + $args) -split "," | ForEach-Object { $_.Trim() } | Where-Object { $_ })
$repoRoot = Split-Path -Parent $PSScriptRoot
$tools = Join-Path $repoRoot ".tools"
New-Item -ItemType Directory -Force -Path $tools | Out-Null

# Surum yukseltmek icin: Url + Hash + Dir + Marker birlikte guncellenir.
$catalog = @{
  jdk = @{
    Url    = "https://github.com/adoptium/temurin25-binaries/releases/download/jdk-25.0.5.1%2B2/OpenJDK25U-jdk_x64_windows_hotspot_25.0.5.1_2.zip"
    Algo   = "SHA256"; Hash = "849d380ab0a64d9098e7d3a2de28beb73841c3b255c8284f019ccd8748c5eb5b"
    Dir    = "jdk-25"; Marker = "bin\jpackage.exe"
  }
  maven = @{
    Url    = "https://archive.apache.org/dist/maven/maven-3/3.9.16/binaries/apache-maven-3.9.16-bin.zip"
    Algo   = "SHA512"; Hash = "ed41650d42485cfc243fad22158caf9cbb5dc408ce7a09ddb94dd42a019de929ca43065bfa450612cf12bf78b5cafa3884b96c090de326ff590448c933454af3"
    Dir    = "maven"; Marker = "bin\mvn.cmd"
  }
  mingw = @{
    Url    = "https://github.com/mstorsjo/llvm-mingw/releases/download/20261215/llvm-mingw-20261215-ucrt-x86_64.zip"
    Algo   = "SHA256"; Hash = "3a8a99a53ba23f48e8f9c41214e3170a97aeb1b0b7d9dd2eb4e2c514669a2797"
    Dir    = "llvm-mingw"; Marker = "bin\g++.exe"
  }
  uv = @{
    Url    = "https://github.com/astral-sh/uv/releases/download/0.14.0/uv-x86_64-pc-windows-msvc.zip"
    Algo   = "SHA256"; Hash = "4599e5fcab7f4eb1c1524c2ead0a95f825971b5d32015cdc22477193b4b7e27f"
    Dir    = "uv"; Marker = "uv.exe"
  }
}

$unknown = @($Only | Where-Object { -not $catalog.ContainsKey($_) })
if ($unknown.Count) { Write-Error "Bilinmeyen arac: $($unknown -join ', '). Gecerli: $($catalog.Keys -join ', ')" }

$todo = @($Only | Where-Object {
  $m = Join-Path (Join-Path $tools $catalog[$_].Dir) $catalog[$_].Marker
  if (Test-Path -LiteralPath $m) { Write-Host "var    : $_"; $false } else { $true }
})
if ($todo.Count -eq 0) { Write-Host "Tum araclar hazir: $tools"; exit 0 }

$jobs = foreach ($name in $todo) {
  Start-Job -Name $name -ArgumentList $name, $catalog[$name], $tools -ScriptBlock {
    param($name, $t, $tools)
    $ErrorActionPreference = "Stop"
    $zip = Join-Path $tools "$name.zip"
    $tmp = Join-Path $tools "_$name"
    # GitHub baglanti basina hizi kisabiliyor: dosya parcalar halinde ayni anda indirilir.
    $ready = (Test-Path -LiteralPath $zip) -and ((Get-FileHash -LiteralPath $zip -Algorithm $t.Algo).Hash -eq $t.Hash)
    if (-not $ready) {
      $len = [int64]((& curl.exe -fsSIL $t.Url | Select-String '^content-length:\s*(\d+)').Matches | Select-Object -Last 1).Groups[1].Value
      $count = if ($len -gt 4MB) { 16 } else { 1 }
      $step = [int64][math]::Ceiling($len / $count)
      $parts = @(); $conf = @()
      for ($i = 0; $i -lt $count; $i++) {
        $part = "$zip.$('{0:d2}' -f $i)"; $parts += $part
        if ($i) { $conf += "next" }
        $conf += "url = `"$($t.Url)`"", "output = `"$($part -replace '\\', '/')`"", "fail", "silent", "location", "retry = 5"
        if ($count -gt 1) { $conf += "range = `"$($i * $step)-$([math]::Min($len, ($i + 1) * $step) - 1)`"" }
      }
      # Ayar dosyadan okunur: PS 5.1 boruya BOM ekleyebiliyor, curl bunu kabul etmiyor.
      [IO.File]::WriteAllLines("$zip.conf", [string[]]$conf)
      & curl.exe --parallel --parallel-immediate --parallel-max 16 -K "$zip.conf"
      $code = $LASTEXITCODE; Remove-Item -LiteralPath "$zip.conf" -Force
      if ($code -ne 0) { throw "$name indirilemedi (curl $code)" }
      $out = [IO.File]::Create($zip)
      try { foreach ($p in $parts) { $s = [IO.File]::OpenRead($p); try { $s.CopyTo($out) } finally { $s.Dispose() } } } finally { $out.Dispose() }
      $parts | Remove-Item -Force
    }
    $got = (Get-FileHash -LiteralPath $zip -Algorithm $t.Algo).Hash
    if ($got -ne $t.Hash) { Remove-Item -LiteralPath $zip -Force; throw "$name ozeti uyusmuyor: $got" }
    if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Recurse -Force }
    New-Item -ItemType Directory -Path $tmp | Out-Null
    & "$env:SystemRoot\System32\tar.exe" -xf $zip -C $tmp
    if ($LASTEXITCODE -ne 0) { throw "$name acilamadi (tar $LASTEXITCODE)" }
    # Zip icinde tek ust klasor varsa onu, yoksa hepsini hedefe tasi.
    $inner = @(Get-ChildItem -LiteralPath $tmp)
    $src = if ($inner.Count -eq 1 -and $inner[0].PSIsContainer) { $inner[0].FullName } else { $tmp }
    Move-Item -LiteralPath $src -Destination (Join-Path $tools $t.Dir)
    if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Recurse -Force }
    Remove-Item -LiteralPath $zip -Force
    "kuruldu: $name"
  }
}
$failed = $false
foreach ($j in $jobs) {
  try { Receive-Job -Job $j -Wait -ErrorAction Stop | Write-Host }
  catch { Write-Host "HATA   : $($j.Name): $_" -ForegroundColor Red; $failed = $true }
}
$jobs | Remove-Job -Force
if ($failed) { exit 1 }
