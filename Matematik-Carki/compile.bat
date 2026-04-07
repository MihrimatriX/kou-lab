@echo off
setlocal
cd /d "%~dp0"
echo Matematik Carki derleniyor (MSVC)...

set "VSINST=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer"
if not exist "%VSINST%\vswhere.exe" (
  echo HATA: vswhere bulunamadi. Visual Studio veya "Build Tools for Visual Studio" kurulu olmali.
  goto :fail
)

pushd "%VSINST%"
for /f "delims=" %%i in ('vswhere.exe -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath') do set "VSLATEST=%%i"
popd

if not defined VSLATEST (
  echo HATA: MSVC ^(C++ x64/x86 build tools^) bulunamadi.
  goto :fail
)

set "VCVARS=%VSLATEST%\VC\Auxiliary\Build\vcvars64.bat"
if not exist "%VCVARS%" (
  echo HATA: vcvars64.bat bulunamadi: %VCVARS%
  goto :fail
)

call "%VCVARS%"
if not defined VCToolsInstallDir (
  echo HATA: MSVC ortam degiskenleri yuklenemedi.
  goto :fail
)

cl /nologo /O2 /TC /W3 /utf-8 /D_CRT_SECURE_NO_WARNINGS /Fe:carki.exe main.c
set "CL_ERR=%errorlevel%"
if exist main.obj del /q main.obj 2>nul
if %CL_ERR% neq 0 goto :fail

echo Derleme basarili: %cd%\carki.exe
exit /b 0

:fail
echo Derleme basarisiz.
exit /b 1
