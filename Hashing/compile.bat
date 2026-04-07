@echo off
cd /d "%~dp0"
echo Hash Tablosu Uygulamasi Derleniyor (Visual Studio MSVC)...

set "VSINST=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer"
if not exist "%VSINST%\vswhere.exe" (
  echo HATA: vswhere bulunamadi. Visual Studio veya "Build Tools for Visual Studio" kurulu olmali.
  goto :fail
)

rem VSINSTALLDIR vcvars tarafindan kullanilir; onceden set etmek VsDevCmd'i bozar. Yol icin VSLATEST kullan.
rem for /f icinde "Program Files (x86)" parantezleri CMD'yi kirar; vswhere icin pushd yeterli.
pushd "%VSINST%"
for /f "delims=" %%i in ('vswhere.exe -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath') do set "VSLATEST=%%i"
popd

if not defined VSLATEST (
  echo HATA: MSVC ^(C++ x64/x86 build tools^) bulunamadi.
  echo Visual Studio Installer - "Desktop development with C++" veya esdegeri is yukunu secin.
  goto :fail
)

set "VCVARS=%VSLATEST%\VC\Auxiliary\Build\vcvars64.bat"
if not exist "%VCVARS%" (
  echo HATA: vcvars64.bat bulunamadi: %VCVARS%
  goto :fail
)

call "%VCVARS%"
if not defined VCToolsInstallDir (
  echo HATA: MSVC ortam degiskenleri yuklenemedi ^(vcvars64 / cl yolu yok^).
  goto :fail
)

cl /nologo /EHsc /std:c++17 /utf-8 /O2 /Fe:hashing_prolab.exe prolab_optimized.cpp
set "CL_ERR=%errorlevel%"
if exist prolab_optimized.obj del /q prolab_optimized.obj 2>nul
if %CL_ERR% neq 0 goto :fail

echo Derleme basarili!
echo Program calistiriliyor...
echo.
hashing_prolab.exe
goto :eof

:fail
echo Derleme hatasi!
pause
