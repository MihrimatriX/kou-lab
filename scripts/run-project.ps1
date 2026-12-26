# KOU-Lab: Proje klasorundeki RUN.bat tarafindan cagrilir.
# Hazir exe varsa (dist\<Proje>\) onu acar, yoksa once uretir.
#   -Build : exe hazir olsa da yeniden uretir
param(
  [Parameter(Mandatory = $true)]
  [string]$ProjectDir,
  [switch]$Build
)
$ErrorActionPreference = "Stop"
$ProjectDir = (Resolve-Path -LiteralPath $ProjectDir).Path
$repoRoot = Split-Path -Parent $PSScriptRoot
$leaf = Split-Path $ProjectDir -Leaf
$dist = Join-Path $repoRoot "dist\$leaf"

$mobile = "GVision-Api-ReactNative", "Mobil-Haber-Uygulamasi", "Yazlab-Haritali"
$dotnet = "Android-GoogleMaps-RestFul", "E-Library", "Kutuphane-Otomasyon", "Muggle-Analyzer-Engine", "Puzzle-Game", "Puzzle-Game-RGB"
$group =
  if (Test-Path -LiteralPath (Join-Path $ProjectDir "exe.psd1")) { "java" }
  elseif ($leaf -eq "Swipe-Correct-Word-Game") { "unity" }
  elseif ($leaf -in $mobile) { "mobile" }
  elseif ($leaf -in $dotnet) { "dotnet" }
  else { "native" }

function Get-Output {
  foreach ($d in $dist, (Join-Path $dist "api"), (Join-Path $dist "windows")) {
    if (Test-Path -LiteralPath $d) {
      $exe = Get-ChildItem -LiteralPath $d -Filter "*.exe" -File | Where-Object { $_.Name -notlike "UnityCrashHandler*" }
      if ($exe) { return @($exe) }
    }
  }
  if (Test-Path -LiteralPath $dist) { return @(Get-ChildItem -LiteralPath $dist -Filter "*.apk" -File -Recurse) }
  return @()
}

Write-Host ">> Proje: $leaf"
$output = @(Get-Output)
if ($Build -or -not $output.Count) {
  Write-Host ">> Uretiliyor (ilk seferde araclar da indirilir)..."
  if ($group -ne "unity") {
    & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot "bootstrap-tools.ps1")
    if ($LASTEXITCODE -ne 0) { exit 1 }
  }
  & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot "build-$group.ps1") -Project $leaf
  if ($LASTEXITCODE -ne 0) { Write-Host "Uretilemedi. Ayrinti: dist\_logs\$leaf.log" -ForegroundColor Red; exit 1 }
  $output = @(Get-Output)
  if (-not $output.Count) { Write-Host "dist\$leaf altinda exe/apk yok." -ForegroundColor Red; exit 1 }
}

if ($output[0].Extension -eq ".apk") {
  Write-Host "Telefon uygulamasi, bilgisayarda exe olarak calismaz. Telefona veya emulatore kurun:"
  $output | ForEach-Object { Write-Host "  adb install -r `"$($_.FullName)`"" }
  exit 0
}

$pick = $output[0]
if ($output.Count -gt 1) {
  for ($i = 0; $i -lt $output.Count; $i++) { Write-Host "  $($i + 1)) $($output[$i].Name)" }
  $n = 0
  if ([int]::TryParse((Read-Host "Hangisi acilsin? [1]"), [ref]$n) -and $n -ge 1 -and $n -le $output.Count) { $pick = $output[$n - 1] }
}
Write-Host ">> $($pick.FullName)"
Start-Process -FilePath $pick.FullName -WorkingDirectory $pick.DirectoryName
