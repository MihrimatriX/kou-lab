# Star Wars Maze

Star Wars temalı labirent oyunu. Java Swing kullanılarak geliştirilmiştir.

## 📋 Özellikler

- **5 Farklı Karakter**: Luke Skywalker, Darth Vader, Master Yoda, Kylo Ren, Storm Trooper
- **Labirent Oyunu**: Harita dosyasından yüklenen labirent içinde karakter hareket ettirme
- **Görsel Arayüz**: Swing ile grafik arayüz
- **Can Sistemi**: Her karakterin can puanı bulunur
- **Ses Efektleri**: Arka plan müziği desteği (opsiyonel)

## 🎮 Karakterler

| Karakter | Can | Hız | Özellikler |
|----------|-----|-----|------------|
| **Luke Skywalker** | 3 | 1 | Normal hız |
| **Darth Vader** | 3 | 1 | Normal hız |
| **Master Yoda** | 6 | 1 | Yüksek can |
| **Kylo Ren** | 3 | 2 | Yüksek hız |
| **Storm Trooper** | 3 | 1 | Normal hız |

## 📁 Proje Yapısı

```
Star-Wars-Maze/
├── src/
│   ├── Main.java                 # Ana giriş noktası
│   ├── GirisEkrani.java          # Oyun ekranı ve görsel arayüz
│   ├── HaritaCizim.java          # Labirent haritasını yükler
│   ├── KarakterSec.java          # Karakter seçim sistemi
│   ├── Karakter.java             # Ana karakter sınıfı
│   ├── LukeSkywalker.java        # Luke Skywalker karakteri
│   ├── DarthVader.java           # Darth Vader karakteri
│   ├── MasterYoda.java           # Master Yoda karakteri
│   ├── KyloRen.java              # Kylo Ren karakteri
│   ├── StormTrooper.java         # Storm Trooper karakteri
│   ├── SesFX.java                # Ses efektleri
│   ├── Lokasyon.java             # Konum sınıfı
│   ├── KısaYolBul.java           # Yol bulma algoritması (opsiyonel)
│   ├── Texture/                  # Görsel dosyaları
│   │   ├── Harita.txt            # Labirent haritası (0=duvar, 1=yol)
│   │   ├── Karakterler.txt       # Seçilecek karakter bilgisi
│   │   ├── Duvar.png
│   │   ├── Yol.png
│   │   ├── Can.png
│   │   ├── FinalLukeSkywalker.png
│   │   ├── FinalDartVader.png
│   │   ├── FinalMasterYoda.png
│   │   ├── FinalKyloRen.png
│   │   └── FinalStormTrooper.png
│   └── Sesler/
│       └── ImperialMarch.mp3     # Arka plan müziği
├── jl1.0.1.jar                   # MP3 çalma kütüphanesi (JavaZoom)
└── README.md
```

## 🚀 Kurulum ve Çalıştırma

### Gereksinimler

- Java JDK 8 veya üzeri
- IDE (IntelliJ IDEA, Eclipse, VS Code vb.) veya komut satırı

### IDE ile Çalıştırma

1. Projeyi IDE'nize import edin
2. `jl1.0.1.jar` dosyasını classpath'e ekleyin (project libraries)
3. `Main.java` dosyasını çalıştırın

### Komut Satırı ile Çalıştırma

```bash
# Proje dizinine gidin
cd Star-Wars-Maze

# Java dosyalarını derleyin
javac -cp "jl1.0.1.jar" src/*.java

# Programı çalıştırın
java -cp "jl1.0.1.jar;src" Main
```

**Not:** Windows'ta classpath ayırıcısı `;`, Linux/Mac'te `:` kullanılır.

## 🎯 Oyun Kontrolleri

- **Ok Tuşları** (↑ ↓ ← →): Karakteri hareket ettir
  - **↑**: Yukarı
  - **↓**: Aşağı
  - **←**: Sol
  - **→**: Sağ

## 📝 Karakter Seçimi

Karakter seçimi `src/Texture/Karakterler.txt` dosyasından yapılır:

```
Karakter:LukeSkywalker,Kapi:A
Karakter:DarthVader,Kapi:B
Karakter:MasterYoda,Kapi:A
Karakter:KyloRen,Kapi:B
Karakter:Stormtrooper,Kapi:A
```

Dosyadaki ilk geçerli karakter seçilir. Eğer hiçbir karakter bulunamazsa, varsayılan olarak Luke Skywalker seçilir.

## 🗺️ Labirent Haritası

Labirent haritası `src/Texture/Harita.txt` dosyasında tanımlıdır:
- `0`: Duvar (geçilemez)
- `1`: Yol (geçilebilir)

Harita boyutu: 11x14 (satır x sütun)

## 🔊 Ses Efektleri

Ses efektlerini aktif etmek için `GirisEkrani.java` dosyasında ilgili satırın yorumunu kaldırın:

```java
SesFX ses = new SesFX();
ses.sesCal(); // Bu satırın yorumunu kaldırın
```

## 🛠️ Geliştirme Notları

### Düzeltilen Hatalar

- ✅ `Karakter.setLocation()` metodu düzeltildi (ters atama hatası)
- ✅ Karakter sınıflarındaki sonsuz recursion hataları düzeltildi
- ✅ KeyListener eklendi ve tuş işlemleri aktif edildi
- ✅ Karakter görüntüleme sistemi eklendi
- ✅ Karakter seçim sistemi düzeltildi ve aktif edildi

### Özellik Geliştirmeleri

- Karakter hareket sistemi düzgün çalışıyor
- Labirent sınır kontrolü eklendi
- Karakter can sistemi görselleştirildi
- Farklı karakterlerin görüntüleri doğru şekilde yükleniyor

---

**Not:** Oyunu çalıştırmadan önce `jl1.0.1.jar` kütüphanesinin classpath'te olduğundan emin olun.
