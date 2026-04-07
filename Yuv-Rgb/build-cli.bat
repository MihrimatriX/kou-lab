@echo off
chcp 65001 >nul
cd /d "%~dp0"
if not exist build-cli mkdir build-cli
cd build-cli
cmake .. -G "Visual Studio 17 2022" -A x64
if errorlevel 1 (
  cmake .. -G "Visual Studio 16 2019" -A x64
)
if errorlevel 1 (
  echo CMake ile cozum uretilemedi. MinGW icin: cmake .. -G "MinGW Makefiles"
  exit /b 1
)
cmake --build . --config Release
if errorlevel 1 exit /b 1
echo.
echo Derleme: %cd%\Release\yuv_rgb_cli.exe veya Debug\yuv_rgb_cli.exe
exit /b 0
