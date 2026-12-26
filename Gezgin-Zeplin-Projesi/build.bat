@echo off
chcp 65001 >nul
rem Kendi Java ortamini tasiyan exe'yi uretir: dist\Gezgin-Zeplin-Projesi
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0..\scripts\build-java.ps1" -Project Gezgin-Zeplin-Projesi
if errorlevel 1 (
    echo Derleme basarisiz! Ayrinti: dist\_logs\Gezgin-Zeplin-Projesi.log
    pause
    exit /b 1
)
echo Derleme tamam: dist\Gezgin-Zeplin-Projesi
pause
