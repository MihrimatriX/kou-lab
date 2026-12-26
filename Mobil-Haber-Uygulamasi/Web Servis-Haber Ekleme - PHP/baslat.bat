@echo off
chcp 65001 >nul
title PHP Backend Server

echo ========================================
echo   PHP Backend Başlatılıyor...
echo ========================================
echo.

cd /d "%~dp0"

REM baslat.bat     : yalnızca bu bilgisayar (Android emülatörü de 10.0.2.2 ile erişir)
REM baslat.bat ag  : aynı ağdaki gerçek telefon da erişebilir
set ADRES=127.0.0.1
if /i "%~1"=="ag" set ADRES=0.0.0.0

REM PHP yollarını kontrol et
if exist "C:\xampp\php\php.exe" (
    echo ✅ XAMPP PHP bulundu
    echo.
    echo 📍 Yerel Erişim: http://localhost:8000
    if "%ADRES%"=="0.0.0.0" echo 📱 Mobil Erişim: http://BILGISAYAR_IP:8000  ^(ipconfig ile bakın^)
    echo.
    echo ⏹️  Durdurmak için Ctrl+C tuşlarına basın
    echo.
    "C:\xampp\php\php.exe" -S %ADRES%:8000
    goto :end
)

if exist "C:\wamp64\bin\php\php8.3.0\php.exe" (
    echo ✅ WAMP PHP bulundu
    "C:\wamp64\bin\php\php8.3.0\php.exe" -S %ADRES%:8000
    goto :end
)

REM PATH'de PHP kontrolü
where php >nul 2>&1
if %ERRORLEVEL% == 0 (
    echo ✅ PHP PATH'de bulundu
    php -S %ADRES%:8000
    goto :end
)

echo ❌ PHP bulunamadı!
echo.
echo Lütfen XAMPP veya WAMP kurun:
echo   1. XAMPP: https://www.apachefriends.org/download.html
echo   2. WAMP: https://www.wampserver.com/
echo.
echo XAMPP kurduysanız, şu komutu kullanın:
echo   C:\xampp\php\php.exe -S 127.0.0.1:8000
echo.
pause

:end

