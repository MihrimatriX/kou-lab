# Eski ad; artik scripts\build-dotnet.ps1 calisir (SDK tarzi projeler, dist\ altina tek dosyalik exe).
param([string[]]$Project)
$Project = @((@($Project) + $args) -split "," | ForEach-Object { "$_".Trim() } | Where-Object { $_ })
& (Join-Path $PSScriptRoot "build-dotnet.ps1") -Project $Project
exit $LASTEXITCODE
