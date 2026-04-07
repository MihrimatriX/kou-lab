# LZ77 – Qt Arayüzlü Metin Sıkıştırma

Qt Widgets ile LZ77 kullanarak basit metin sıkıştırma / açma aracı.

## Gereksinimler

- [Qt](https://www.qt.io/download) **5.15+** veya **6.x**, Visual Studio ile uyumlu kit (ör. `msvc2022_64`).
- Visual Studio 2022 (C++ iş yükü) ve CMake (“C++ CMake tools for Windows”).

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
