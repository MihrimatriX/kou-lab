# YUV → RGB (saf C++)

YUV ham video dosyasını **ITU-R BT.601** ile RGB’ye çevirip her kareyi **BMP** olarak yazar. Qt veya başka bir GUI kütüphanesi yok.

## Özellikler

- **4:4:4**, **4:2:2**, **4:2:0** düzenleri
- Çıktı: `frame_00000.bmp`, …

## Çalıştırma (en kolay)

`RUN.bat` dosyasına çift tıklayın: derler, ardından çözünürlük ve format sorar. İsterseniz `.yuv` dosyasını `RUN.bat` üzerine sürükleyip bırakın; yalnızca genişlik / yükseklik / format ve çıkış klasörü sorulur.

## Gereksinim

- Windows: **Visual Studio** (C++ iş yükü) — `compile-cli-msvc.bat` `cl.exe` kullanır  
- İsteğe bağlı: **CMake** ile `CMakeLists.txt`

## Komut satırı

```
build-msvc\yuv_rgb_cli.exe <dosya.yuv> <genişlik> <yükseklik> <format> [çıkış_klasörü]
```

- `format`: `0` = 4:4:4, `1` = 4:2:2, `2` = 4:2:0  
- `çıkış_klasörü` yoksa `frames`

## Dosyalar

| Dosya | Açıklama |
|--------|-----------|
| `main.cpp` | Giriş noktası, BMP yazımı |
| `YuvToRgbCore.cpp` / `.h` | YUV okuma ve dönüşüm |
| `compile-cli-msvc.bat` | MSVC ile derleme |
| `RUN.bat` | Derle + etkileşimli çalıştır |
| `CMakeLists.txt` | CMake hedefi `yuv_rgb_cli` |

## Teknik (BT.601)

- R = Y + 1.402 × (V − 128)  
- G = Y − 0.344136 × (U − 128) − 0.714136 × (V − 128)  
- B = Y + 1.772 × (U − 128)
