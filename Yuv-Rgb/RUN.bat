@echo off
setlocal EnableExtensions
chcp 65001 >nul
cd /d "%~dp0"

echo === YUV -^> BMP (Qt yok, saf C++) ===
echo.

call "%~dp0compile-cli-msvc.bat"
if errorlevel 1 (
  echo Derleme basarisiz.
  pause
  exit /b 1
)

set "EXE=%~dp0build-msvc\yuv_rgb_cli.exe"
if not exist "%EXE%" (
  echo HATA: %EXE% bulunamadi.
  pause
  exit /b 1
)

if not "%~1"=="" (
  set "YUVFILE=%~1"
  goto ASK_DIMS
)

echo .yuv dosyasini bu pencereye surukleyip birakabilir veya yolu yazabilirsiniz.
set /p "YUVFILE=YUV dosyasi yolu: "
if "%YUVFILE%"=="" (
  echo Iptal.
  pause
  exit /b 1
)

:ASK_DIMS
set "W=1920"
set "H=1080"
set "FMT=2"
set "OUTDIR=frames"
set /p "W2=Genislik [varsayilan %W%]: "
if not "%W2%"=="" set "W=%W2%"
set /p "H2=Yukseklik [varsayilan %H%]: "
if not "%H2%"=="" set "H=%H2%"
set /p "FMT2=Format 0=4:4:4  1=4:2:2  2=4:2:0 [varsayilan %FMT%]: "
if not "%FMT2%"=="" set "FMT=%FMT2%"
set /p "OUT2=Cikis klasoru [varsayilan %OUTDIR%]: "
if not "%OUT2%"=="" set "OUTDIR=%OUT2%"

echo.
"%EXE%" "%YUVFILE%" "%W%" "%H%" "%FMT%" "%OUTDIR%"
set ERR=%ERRORLEVEL%
echo.
if %ERR% neq 0 echo [Cikis kodu] %ERR%
pause
exit /b %ERR%
