@echo off
chcp 65001 >nul
cd /d "%~dp0"
echo Smurf Maze - Maven ile derleme ve calistirma (LWJGL native: target\natives)
echo.

where mvn >nul 2>&1
if errorlevel 1 (
  echo Maven PATH'te yok. KOU-Lab icin once scripts\set-java-maven-env.ps1 ile ortam ayarlayin veya RUN.bat kullanin.
  pause
  exit /b 1
)

mvn -q compile exec:java
set ERR=%ERRORLEVEL%
if %ERR% neq 0 echo [Cikis kodu] %ERR%
pause
exit /b %ERR%
