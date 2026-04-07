@echo off
echo ========================================
echo   OCR Fis Okuma - Build and Run
echo ========================================
echo.

REM Maven'in yüklü olup olmadığını kontrol et
where mvn >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo HATA: Maven bulunamadı!
    echo Lütfen Maven'i yükleyin: https://maven.apache.org/download.cgi
    pause
    exit /b 1
)

echo [1/3] Maven bağımlılıkları indiriliyor...
call mvn dependency:resolve

echo.
echo [2/3] Proje derleniyor ve paketleniyor...
call mvn clean package

if %ERRORLEVEL% NEQ 0 (
    echo.
    echo HATA: Derleme başarısız!
    pause
    exit /b 1
)

echo.
echo [3/3] JAR dosyası oluşturuldu: target\fis-okuma-1.0.0.jar
echo.
echo Uygulama başlatılıyor...
echo.

REM JAR dosyasını çalıştır
java -jar target\fis-okuma-1.0.0.jar

if %ERRORLEVEL% NEQ 0 (
    echo.
    echo HATA: Uygulama çalıştırılamadı!
    echo Alternatif: mvn exec:java -Dexec.mainClass="Tesseract.AnaEkran"
    pause
    exit /b 1
)

pause

