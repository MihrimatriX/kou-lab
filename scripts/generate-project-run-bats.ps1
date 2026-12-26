# Her ust duzey proje klasorune cift tiklanabilir RUN.bat yazar.
$ErrorActionPreference = "Stop"
$repoRoot = Split-Path -Parent $PSScriptRoot
$bat = @"
@echo off
chcp 65001 >nul
cd /d "%~dp0"
for %%I in ("%~dp0.") do set "PROJ=%%~fI"
for %%I in ("%~dp0..") do set "ROOT=%%~fI"
if not exist "%ROOT%\scripts\run-project.ps1" (
  echo HATA: KOU-Lab kok bulunamadi ^(scripts\run-project.ps1^).
  pause
  exit /b 1
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%ROOT%\scripts\run-project.ps1" -ProjectDir "%PROJ%"
set ERR=%ERRORLEVEL%
if %ERR% neq 0 echo [Cikis kodu] %ERR%
pause
exit /b %ERR%
"@

$skip = @("scripts", "docs", "dist", ".tools", ".git")
Get-ChildItem -LiteralPath $repoRoot -Directory | ForEach-Object {
  if ($skip -contains $_.Name) { return }
  $out = Join-Path $_.FullName "RUN.bat"
  Set-Content -LiteralPath $out -Value $bat -Encoding ASCII
  Write-Host "Yazildi: $out"
}
Write-Host "`nTamam. Guncellemek icin bu scripti tekrar calistirin."
