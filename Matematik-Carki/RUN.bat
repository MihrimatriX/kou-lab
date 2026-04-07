@echo off
setlocal EnableExtensions
chcp 65001 >nul
cd /d "%~dp0"

call "%~dp0compile.bat"
if errorlevel 1 (
  echo Derleme basarisiz.
  pause
  exit /b 1
)

if not exist "%~dp0carki.exe" (
  echo HATA: carki.exe bulunamadi.
  pause
  exit /b 1
)

echo.
"%~dp0carki.exe"
set ERR=%ERRORLEVEL%
echo.
if %ERR% neq 0 echo [Cikis kodu] %ERR%
pause
exit /b %ERR%
