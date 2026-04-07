# Build all .NET solutions under the repo using the portable SDK in .tools/dotnet-sdk.
$ErrorActionPreference = "Stop"
$repoRoot = Split-Path -Parent $PSScriptRoot
$dotnetHome = Join-Path $repoRoot ".tools\dotnet-sdk"
$dotnet = Join-Path $dotnetHome "dotnet.exe"
if (-not (Test-Path $dotnet)) {
  Write-Error "dotnet.exe not found at $dotnet. Run dotnet-install.ps1 or install SDK."
}
$env:DOTNET_ROOT = $dotnetHome
$env:PATH = "$dotnetHome;$env:PATH"

$slns = Get-ChildItem -Path $repoRoot -Recurse -Filter "*.sln" -File -ErrorAction SilentlyContinue |
  Where-Object {
    $p = $_.FullName
    $p -notmatch "\\\.tools\\" -and $p -notmatch "\\node_modules\\"
  }

# .sln files that only wrap missing native (vcxproj) projects — build in Visual Studio + C++ workload.
$skipRegex = @(
  '\\OpenCV-Image-Processing\\yazLabProject1\.sln$',
  '\\Prolab1-Kavsak\\Prolab1\.sln$'
)
$skipped = @()
$slns = $slns | ForEach-Object {
  $p = $_.FullName
  $skip = $false
  foreach ($re in $skipRegex) { if ($p -match $re) { $skip = $true; break } }
  if ($skip) { $skipped += $p } else { $_ }
}
foreach ($s in $skipped) { Write-Host "SKIP (eksik vcxproj / MSVC): $s" }

$fail = @()
foreach ($sln in $slns) {
  Write-Host "==> dotnet build: $($sln.FullName)"
  & $dotnet build $sln.FullName -c Release -v minimal `
    -p:GenerateResourceMSBuildArchitecture=CurrentArchitecture `
    -p:GenerateResourceUsePreserializedResources=true `
    -p:RestorePackagesConfig=true
  if ($LASTEXITCODE -ne 0) { $fail += $sln.FullName }
}

if ($fail.Count -gt 0) {
  Write-Host "`nFailed builds:"
  $fail | ForEach-Object { Write-Host "  $_" }
  exit 1
}
Write-Host "`nAll .NET solutions built successfully."
