# Restore packages.config-based solutions (dotnet restore alone may not populate .\packages).
$ErrorActionPreference = "Stop"
$repoRoot = Split-Path -Parent $PSScriptRoot
$nuget = Join-Path $repoRoot ".tools\nuget.exe"
if (-not (Test-Path $nuget)) {
  New-Item -ItemType Directory -Force -Path (Split-Path $nuget) | Out-Null
  Invoke-WebRequest -Uri "https://dist.nuget.org/win-x86-commandline/latest/nuget.exe" -OutFile $nuget -UseBasicParsing
}

$restores = @(
  @{ Sln = "Android-GoogleMaps-RestFul\YazLab23.sln"; Dir = "Android-GoogleMaps-RestFul" }
)

foreach ($r in $restores) {
  $sln = Join-Path $repoRoot $r.Sln
  $dir = Join-Path $repoRoot $r.Dir
  if (-not (Test-Path $sln)) { continue }
  Write-Host "==> nuget restore: $sln"
  & $nuget restore $sln -SolutionDirectory $dir -NonInteractive
  if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}
Write-Host "Legacy NuGet restore finished."
