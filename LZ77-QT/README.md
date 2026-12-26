# LZ77 – Qt Arayüzlü Metin Sıkıştırma

Qt Widgets ile LZ77 kullanarak basit metin sıkıştırma / açma aracı.

## Gereksinimler

`RUN.bat` için kurulum gerekmez: Qt 6.13.0, CMake ve derleyici `.tools` altına iner, çıktı `dist\LZ77-QT\lz77_qt.exe` olur (Qt DLL'leriyle birlikte). Elle:

```powershell
powershell -ExecutionPolicy Bypass -File ..\scripts\build-native.ps1 -Project LZ77-QT
```

Visual Studio ile derlemek için:

- [Qt](https://www.qt.io/download) **6.x** (veya 5.15+), Visual Studio ile uyumlu kit (ör. `msvc2022_64`).
- Visual Studio 2022 veya 2026 (C++ iş yükü) ve CMake (“C++ CMake tools for Windows”).

## Qt Creator

`MetinAzalt.pro` dosyasını açıp derleyin (çıktı: `lz77_qt.exe`).

## Visual Studio + CMake

PowerShell’de Qt kurulum yolunu `CMAKE_PREFIX_PATH` olarak verin, sonra:

```powershell
cd LZ77-QT
.\build-vs.ps1 -QtPath "C:\Qt\6.x.x\msvc2022_64"
```

Çıktı: `build\Release\lz77_qt.exe`. Çalışma dizinine `encoded_LZ77.data` ve `decoded_LZ77.data` yazar.

Exe’yi Qt kurulumu dışında çalıştıracaksanız: `windeployqt build\Release\lz77_qt.exe` (Qt’nin `bin` klasöründen).
