# Gezgin Zeplin Projesi (Java)

Dosyalardan şehir/komşuluk verilerini okuyup güzergah hesaplayan JavaFX tabanlı simülasyon uygulaması.

## Özellikler
- Türkiye'deki 81 ilin koordinat ve komşuluk verilerini kullanır
- Zeplin için optimal rota hesaplama
- Maksimum kar ve %50 kar hesaplama seçenekleri
- Görsel harita üzerinde rota gösterimi
- JavaFX tabanlı modern arayüz

## Önemli Dosyalar
- `ek/komsuluklar.txt`, `ek/koordinat.txt`, `ek/lat-long.txt`, `ek/Sehir.txt`: Girdi veri setleri
- `src/node/*.java`: Veri okuma ve yol hesabı algoritmaları
- `src/gui/MainObject.java`: JavaFX arayüzü
- `ek/harita.png`, `ek/harita-buyuk.png`: Harita görselleri

## Gereksinimler
- Exe için ek kurulum gerekmez (Java ve JavaFX pakete gömülüdür)
- Kaynaktan derlemek için JDK 25 ve Maven (JavaFX 27, Maven ile iner)

## Kurulum ve Çalıştırma

### Exe
```powershell
# depo kökünde; çıktı: dist\Gezgin-Zeplin-Projesi\GezginZeplin.exe
.\scripts\build-java.ps1 -Project Gezgin-Zeplin-Projesi
```
`ek/` klasörü exe'nin yanında durmalıdır; sonuçlar konsol penceresine ve `ek/maksimumKar.txt` / `ek/elliKar.txt` dosyalarına yazılır.

### Maven ile
```bash
mvn clean compile
mvn javafx:run
```

## Kullanım
1. Uygulamayı çalıştırın
2. Sol tarafta Türkiye haritası görünecek
3. Sağ tarafta hesaplama türünü seçin (Maksimum Kâr veya %50 Kâr)
4. Kalkış ve varış şehirlerini seçin
5. "Gönder" butonuna tıklayın
6. Sonuçlar konsola yazdırılacak ve dosyalara kaydedilecek

## Proje Yapısı
```
Gezgin-Zeplin-Projesi/
├── src/
│   ├── gui/
│   │   └── MainObject.java          # Ana JavaFX uygulaması
│   └── node/
│       ├── Sehir.java              # Şehir sınıfı
│       ├── DosyaIslem.java         # Dosya okuma işlemleri
│       └── YolHesap.java           # Rota hesaplama algoritmaları
├── ek/                             # Veri dosyaları ve görseller
├── pom.xml                         # Maven konfigürasyonu
├── build.bat / build.sh            # Build scriptleri
├── exe.psd1                        # Exe paketleme ayarları
└── run.bat / run.sh                # Çalıştırma scriptleri
```
