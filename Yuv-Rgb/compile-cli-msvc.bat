@echo off
setlocal
cd /d "%~dp0"
if not exist build-msvc mkdir build-msvc
cd build-msvc

set "VSDEV="
if exist "C:\Program Files\Microsoft Visual Studio\2022\Community\Common7\Tools\VsDevCmd.bat" (
  set "VSDEV=C:\Program Files\Microsoft Visual Studio\2022\Community\Common7\Tools\VsDevCmd.bat"
)
if exist "C:\Program Files\Microsoft Visual Studio\18\Community\Common7\Tools\VsDevCmd.bat" (
  set "VSDEV=C:\Program Files\Microsoft Visual Studio\18\Community\Common7\Tools\VsDevCmd.bat"
)
if "%VSDEV%"=="" (
  echo HATA: VsDevCmd.bat bulunamadi. Visual Studio C++ is yuku kurulu olmali.
  exit /b 1
)

call "%VSDEV%" -arch=x64
cl /nologo /EHsc /std:c++17 /O2 /utf-8 /W3 /Fe:yuv_rgb_cli.exe ..\main.cpp ..\YuvToRgbCore.cpp
if errorlevel 1 exit /b 1
echo.
echo yuv_rgb_cli.exe: %cd%\yuv_rgb_cli.exe
exit /b 0
