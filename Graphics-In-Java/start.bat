@echo off
chcp 65001 >nul
title Java Robot Simulasyon Projesi
color 0A

echo.
echo  ██████╗  █████╗ ██████╗  ██████╗ ███████╗    ██████╗ ██████╗ ██████╗ ████████╗
echo ██╔════╝ ██╔══██╗██╔══██╗██╔═══██╗██╔════╝   ██╔═══██╗██╔══██╗██╔══██╗╚══██╔══╝
echo ██║  ███╗███████║██████╔╝██║   ██║███████╗   ██║   ██║██████╔╝██████╔╝   ██║   
echo ██║   ██║██╔══██║██╔══██╗██║   ██║╚════██║   ██║   ██║██╔══██╗██╔══██╗   ██║   
echo ╚██████╔╝██║  ██║██████╔╝╚██████╔╝███████║   ╚██████╔╝██║  ██║██████╔╝   ██║   
echo  ╚═════╝ ╚═╝  ╚═╝╚═════╝  ╚═════╝ ╚══════╝    ╚═════╝ ╚═╝  ╚═╝╚═════╝    ╚═╝   
echo.
echo                    Robot Simulasyon Projesi v1.0
echo ================================================================
echo.

REM Build klasörünü oluştur
if not exist "build\classes" (
    mkdir "build\classes" 2>nul
    echo [INFO] Build klasörü oluşturuldu.
)

echo [INFO] Proje derleniyor...
javac -encoding UTF-8 -d build/classes -cp src src/prolab1/pkg3/*.java

if %errorlevel% neq 0 (
    echo.
    echo [HATA] Derleme başarısız oldu!
    echo [INFO] Lütfen Java JDK'nın yüklü olduğundan emin olun.
    echo.
    pause
    exit /b 1
)

echo [OK] Derleme başarılı!
echo.

echo [INFO] Proje çalıştırılıyor...
echo ================================================================
echo.

java -Dfile.encoding=UTF-8 -cp build/classes prolab1.pkg3.ProLab13

if %errorlevel% neq 0 (
    echo.
    echo [HATA] Program çalıştırılamadı!
    echo [INFO] Lütfen Java Runtime Environment'ın yüklü olduğundan emin olun.
    echo.
    pause
    exit /b 1
)

echo.
echo [OK] Program başarıyla tamamlandı.
echo.
pause

