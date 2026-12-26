# Hashing – Ayrık Taşma ve Doğrudan Erişimli Dosyalar (C++)

Çeşitli hashing yöntemleri (bölen-kalan, kare ortası, katlama), açık adresleme varyasyonları ve performans karşılaştırmaları.

## Dosyalar
- `*ayrikTasma*.txt`, `*lineerYoklama*.txt`: Deney sonuçları
- `prolab_optimized.cpp`: Konsol sürümü
- `prolab.cpp`: Sonunda BGI ile çubuk grafik çizen ilk sürüm (`graphics.h` kaynakları `../Prolab1-Kavsak` içinde)

## Derleme
`RUN.bat` ile ya da:
```powershell
powershell -ExecutionPolicy Bypass -File ..\scripts\build-native.ps1 -Project Hashing
```
Çıktı: `dist\Hashing\hashing.exe` (konsol) ve `hashing_grafik.exe` (grafikli).
