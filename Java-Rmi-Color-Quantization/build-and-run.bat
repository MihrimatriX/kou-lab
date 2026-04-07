@echo off
echo ========================================
echo Proje derleniyor...
echo ========================================
call mvn clean compile package
if %ERRORLEVEL% NEQ 0 (
    echo Derleme hatasi! Maven yuklu mu?
    pause
    exit /b 1
)

echo.
echo ========================================
echo Bagimlililar indiriliyor...
echo ========================================
call mvn dependency:copy-dependencies
if %ERRORLEVEL% NEQ 0 (
    echo Bagimlilik indirme hatasi!
    pause
    exit /b 1
)

echo.
echo ========================================
echo Derleme tamamlandi!
echo ========================================
echo.
echo Simdi sunuculari baslatabilirsiniz:
echo 1. start-octree-server.bat
echo 2. start-median-cut-server.bat
echo 3. start-client.bat
echo.
pause

