@echo off
echo Building Gezgin Zeplin Project...

if not exist "out" mkdir out

echo Compiling Java files...
javac --module-path "javafx\javafx-sdk-17.0.2\lib" --add-modules javafx.controls,javafx.fxml -d out -cp src src/node/*.java src/gui/*.java

if %ERRORLEVEL% EQU 0 (
    echo Build successful!
    echo Run the application with: run.bat
) else (
    echo Build failed!
    pause
)
