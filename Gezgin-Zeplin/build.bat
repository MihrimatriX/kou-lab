@echo off
echo Gezgin Zeplin - Derleme ve Calistirma
echo =====================================

echo.
echo Java dosyalari derleniyor...
javac -encoding UTF-8 -d out src/Zeplin.java src/Main.java

if %errorlevel% neq 0 (
    echo HATA: Derleme basarisiz!
    pause
    exit /b 1
)

echo.
echo Derleme basarili!
echo.
echo Uygulama calistiriliyor...
echo.

java -cp out Main

pause
