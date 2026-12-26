@echo off
chcp 65001 >nul
cd /d "%~dp0"
rem Kendi Java ortamini tasiyan exe'yi uretir ve acar: dist\OCR-Fis-Okuma
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0..\scripts\run-project.ps1" -ProjectDir "%~dp0." -Build
if errorlevel 1 pause
