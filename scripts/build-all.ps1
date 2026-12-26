# KOU-Lab: tum projeleri dist\ altina uretir (exe; telefon uygulamalari icin apk).
#   scripts\build-all.ps1                      -> hepsi
#   scripts\build-all.ps1 -Only java,native    -> secili gruplar
param([string[]]$Only = @("java", "native", "dotnet", "mobile", "unity"))
$ErrorActionPreference = "Stop"
$groups = "java", "native", "dotnet", "mobile", "unity"
$Only = @((@($Only) + $args) -split "," | ForEach-Object { "$_".Trim() } | Where-Object { $_ })
$unknown = @($Only | Where-Object { $_ -notin $groups })
if ($unknown.Count) { Write-Error "Bilinmeyen grup: $($unknown -join ', '). Gecerli: $($groups -join ', ')" }

& powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot "bootstrap-tools.ps1")
if ($LASTEXITCODE -ne 0) { exit 1 }

# Gruplar sirayla calisir; her grup kendi icinde paralel derler.
$failed = @()
foreach ($g in $groups | Where-Object { $_ -in $Only }) {
  Write-Host "`n== $g" -ForegroundColor Cyan
  & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot "build-$g.ps1")
  if ($LASTEXITCODE -ne 0) { $failed += $g }
}
if ($failed.Count) { Write-Host "`nHatali gruplar: $($failed -join ', ') (ayrinti: dist\_logs)" -ForegroundColor Red; exit 1 }
Write-Host "`nTum gruplar tamam: dist\" -ForegroundColor Green
