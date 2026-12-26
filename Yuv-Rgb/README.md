# YUV → RGB (saf C++)

YUV ham video dosyasını **ITU-R BT.601** ile RGB’ye çevirip her kareyi **BMP** olarak yazar. Qt veya başka bir GUI kütüphanesi yok.

## Özellikler

- **4:4:4**, **4:2:2**, **4:2:0** düzenleri
- Çıktı: `frame_00000.bmp`, …

## Çalıştırma (en kolay)

`RUN.bat` dosyasına çift tıklayın: `dist\Yuv-Rgb\yuv_rgb_cli.exe` açılır (yoksa önce derlenir) ve dosya, çözünürlük, format sorulur. İsterseniz `.yuv` dosyasını exe'nin üzerine sürükleyip bırakın; yalnızca genişlik / yükseklik / format ve çıkış klasörü sorulur.

## Gereksinim

- `RUN.bat` için kurulum gerekmez (derleyici `.tools` altına iner)
- İsteğe bağlı: **Visual Studio** ile `compile-cli-msvc.bat` veya **CMake** ile `CMakeLists.txt`

## Komut satırı

```
yuv_rgb_cli.exe <dosya.yuv> <genişlik> <yükseklik> <format> [çıkış_klasörü]
```

- `format`: `0` = 4:4:4, `1` = 4:2:2, `2` = 4:2:0  
- `çıkış_klasörü` yoksa `frames`

## Dosyalar

| Dosya | Açıklama |
|--------|-----------|
| `main.cpp` | Giriş noktası, BMP yazımı |
| `YuvToRgbCore.cpp` / `.h` | YUV okuma ve dönüşüm |
| `compile-cli-msvc.bat` | MSVC ile derleme |
| `RUN.bat` | Hazır exe'yi açar, yoksa derler |
| `CMakeLists.txt` | CMake hedefi `yuv_rgb_cli` |

## Teknik (BT.601)

- R = Y + 1.402 × (V − 128)  
- G = Y − 0.344136 × (U − 128) − 0.714136 × (V − 128)  
- B = Y + 1.772 × (U − 128)
