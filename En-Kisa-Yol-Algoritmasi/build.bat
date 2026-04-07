@echo off
echo ========================================
echo Kruskal Algorithm Build Script
echo ========================================

REM Build klasörü oluştur
if not exist build mkdir build
cd build

REM CMake konfigürasyonu
echo CMake konfigürasyonu yapılıyor...
cmake .. -G "Visual Studio 16 2019" -A x64
if %ERRORLEVEL% neq 0 (
    echo CMake konfigürasyonu başarısız!
    pause
    exit /b 1
)

REM Projeyi derle
echo Proje derleniyor...
cmake --build . --config Release
if %ERRORLEVEL% neq 0 (
    echo Derleme başarısız!
    pause
    exit /b 1
)

echo.
echo ========================================
echo Derleme tamamlandı!
echo ========================================
echo.
echo Çalıştırılabilir dosyalar:
echo - kruskal_basic.exe (Temel konsol uygulaması)
echo - kruskal_simple_visual.exe (Basit görsel uygulama)
echo - kruskal_visual.exe (Gelişmiş görsel uygulama - SFML gerekli)
echo - kruskal_test.exe (Test uygulaması)
echo.

REM Test çalıştır
echo Test uygulaması çalıştırılıyor...
Release\kruskal_test.exe

echo.
echo Build script tamamlandı!
pause
