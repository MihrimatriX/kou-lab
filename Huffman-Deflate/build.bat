@echo off
echo Huffman-Deflate Derleme Scripti
echo.

REM C++ derleyici kontrolü (PowerShell uyumlu)
g++ --version >nul 2>&1
if %errorlevel% neq 0 (
    echo Hata: g++ bulunamadı!
    echo Lütfen MinGW veya başka bir C++ derleyici yükleyin.
    pause
    exit /b 1
)

echo Derleme başlatılıyor...
g++ -std=c++11 -Wall -Wextra -O2 -Isrc -c src/main.cpp -o src/main.o
g++ -std=c++11 -Wall -Wextra -O2 -Isrc -c src/deflate.cpp -o src/deflate.o
g++ -std=c++11 -Wall -Wextra -O2 -Isrc -c src/huffman.cpp -o src/huffman.o
g++ -std=c++11 -Wall -Wextra -O2 -Isrc -c src/fixedhuffman.cpp -o src/fixedhuffman.o
g++ -std=c++11 -Wall -Wextra -O2 -Isrc -c src/lz77.cpp -o src/lz77.o

echo Linking...
g++ -std=c++11 -Wall -Wextra -O2 -s -Isrc -o huffman-deflate.exe src/main.o src/deflate.o src/huffman.o src/fixedhuffman.o src/lz77.o

if %errorlevel% equ 0 (
    echo.
    echo Derleme başarılı!
    echo Çalıştırmak için: huffman-deflate.exe input.txt output.txt
) else (
    echo.
    echo Derleme başarısız!
)

pause
