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
