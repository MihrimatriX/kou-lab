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
- `ek/Harita.png`, `ek/harita-buyuk.png`: Harita görselleri

## Gereksinimler
- Java 11 veya üzeri
- JavaFX 17 (OpenJFX)

## Kurulum ve Çalıştırma

### Maven ile (Önerilen)
```bash
mvn clean compile
mvn javafx:run
```

### Manuel Build
```bash
# Windows
build.bat
run.bat

# Linux/Mac
./build.sh
./run.sh
```

### Manuel Java Komutları
```bash
# Compile
javac --module-path "path/to/javafx/lib" --add-modules javafx.controls,javafx.fxml -d out -cp src src/module-info.java src/node/*.java src/gui/*.java

# Run
java --module-path "path/to/javafx/lib" --add-modules javafx.controls,javafx.fxml -cp out gui.MainObject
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
│   ├── node/
│   │   ├── Sehir.java              # Şehir sınıfı
│   │   ├── DosyaIslem.java         # Dosya okuma işlemleri
│   │   └── YolHesap.java           # Rota hesaplama algoritmaları
│   └── module-info.java            # Java modül tanımı
├── ek/                             # Veri dosyaları ve görseller
├── pom.xml                         # Maven konfigürasyonu
├── build.bat / build.sh            # Build scriptleri
└── run.bat / run.sh                # Çalıştırma scriptleri
```
