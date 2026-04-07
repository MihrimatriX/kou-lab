@echo off
chcp 65001 >nul
title PHP Backend Server

echo ========================================
echo   PHP Backend Başlatılıyor...
echo ========================================
echo.

cd /d "%~dp0"

REM PHP yollarını kontrol et
if exist "C:\xampp\php\php.exe" (
    echo ✅ XAMPP PHP bulundu
    echo.
    echo 📍 Yerel Erişim: http://localhost:8000
    echo 📱 Mobil Erişim: http://192.168.1.107:8000
    echo.
    echo ⏹️  Durdurmak için Ctrl+C tuşlarına basın
    echo.
    "C:\xampp\php\php.exe" -S 0.0.0.0:8000
    goto :end
)

if exist "C:\wamp64\bin\php\php8.3.0\php.exe" (
    echo ✅ WAMP PHP bulundu
    "C:\wamp64\bin\php\php8.3.0\php.exe" -S 0.0.0.0:8000
    goto :end
)

REM PATH'de PHP kontrolü
where php >nul 2>&1
if %ERRORLEVEL% == 0 (
    echo ✅ PHP PATH'de bulundu
    php -S 0.0.0.0:8000
    goto :end
)

echo ❌ PHP bulunamadı!
echo.
echo Lütfen XAMPP veya WAMP kurun:
echo   1. XAMPP: https://www.apachefriends.org/download.html
echo   2. WAMP: https://www.wampserver.com/
echo.
echo XAMPP kurduysanız, şu komutu kullanın:
echo   C:\xampp\php\php.exe -S 0.0.0.0:8000
echo.
pause

:end

