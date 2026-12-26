# Gezgin Zeplin – Basit Simülasyon (Java)

Zeplin ile şehirler arası basit hareket simülasyonu. Arayüz ve mantık `src/Zeplin.java` içinde; giriş noktası `Main` (`src/Main.java`).

## Özellikler

- **Grafik Arayüz**: Swing tabanlı modern kullanıcı arayüzü
- **Dijkstra Algoritması**: En kısa yol hesaplama
- **Yolcu Kapasitesi**: Yolcu sayısına göre uçuş açısı hesaplama
- **Kar Optimizasyonu**: Maksimum kar hesaplama
- **Görsel Harita**: Rota çizimi ve şehir seçimi
- **Parametrik Ayarlar**: Tüm değerler kullanıcı tarafından ayarlanabilir

## Gereksinimler

- JDK 17 veya üzeri
- Windows/Linux/macOS işletim sistemi

## Kurulum ve Çalıştırma

### Windows exe

`RUN.bat` hazır `dist\Gezgin-Zeplin\GezginZeplin.exe` dosyasını açar, yoksa önce üretir. Elle üretmek için depo kökünde:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\build-java.ps1 -Project Gezgin-Zeplin
```

Java çalışma ortamı pakete dahildir; başka bilgisayara taşırken `dist\Gezgin-Zeplin` klasörünün tamamını kopyalayın.

### Windows için:
```bash
# Proje dizinine gidin
cd Gezgin-Zeplin

# Derleme ve çalıştırma
build.bat
```

### Linux/macOS için:
```bash
# Proje dizinine gidin
cd Gezgin-Zeplin

# Çalıştırma izni verin (sadece ilk seferde)
chmod +x build.sh

# Derleme ve çalıştırma
./build.sh
```

### Manuel derleme:
```bash
# Derleme
javac -encoding UTF-8 -d out src/Zeplin.java src/Main.java

# Çalıştırma
java -cp out Main
```

## Kullanım

1. **Uygulamayı başlatın** - Yukarıdaki komutlardan birini kullanın
2. **Parametreleri ayarlayın**:
   - Rakım Çarpanı: Yükseklik hesaplama çarpanı (varsayılan: 1000)
   - Min/Max Yolcu: Yolcu sayısı sınırları (varsayılan: 5-50)
   - Yolcu Ücreti: Kişi başı ücret (varsayılan: 20 TL)
   - Yolcu Ağırlık: Yolcu başına açı azaltma (varsayılan: 1 derece)
   - Max Açı: Maksimum uçuş açısı (varsayılan: 80 derece)
   - Yükseklik: Kalkış/iniş yüksekliği (varsayılan: 50 km)
   - Maliyet: Kilometre başına maliyet (varsayılan: 10 TL)

3. **Rota seçin**:
   - Başlangıç ve bitiş şehirlerini haritadan tıklayarak seçin
   - Veya plaka kodlarını manuel olarak girin

4. **Hesaplama yapın**:
   - **Max. Hesapla**: Maksimum kar için optimal yolcu sayısını bulur
   - **%50 Hesapla**: Belirtilen yolcu sayısı ile %50 kar hesaplar

## Dosya Yapısı

```
Gezgin-Zeplin/
├── src/
│   ├── Zeplin.java          # Simülasyon + Swing arayüzü (Ekran.main)
│   └── Main.java            # Program girişi (java / Maven exec)
├── latlong.txt              # Şehir koordinatları (enlem, boylam, rakım)
├── komsular.txt             # Şehir komşuluk ilişkileri
├── tr.png                   # Türkiye harita dosyası (opsiyonel)
├── build.bat                # Windows derleme scripti
├── build.sh                 # Linux/macOS derleme scripti
└── README.md                # Bu dosya
```

## Algoritma Açıklaması

### Dijkstra Algoritması
- Her şehir için en kısa mesafeyi hesaplar
- Yolcu sayısına göre uçuş açısı sınırlaması uygular
- Eğim hesaplaması: `atan2(yükseklik_farkı, yatay_mesafe) * 180 / π`

### Kar Hesaplama
- **Gelir**: Yolcu sayısı × Yolcu ücreti
- **Maliyet**: Toplam mesafe × Kilometre başına maliyet
- **Kar**: Gelir - Maliyet

### Uçuş Kısıtlamaları
- Maksimum açı: `maxAçı - (yolcu_sayısı × yolcu_ağırlığı)`
- Yükseklik farkı: Kalkış/iniş için ekstra 50km yükseklik
- Komşuluk kontrolü: Sadece komşu şehirler arası uçuş

## Örnek Kullanım

1. Başlangıç şehri: İstanbul (plaka: 34)
2. Bitiş şehri: Ankara (plaka: 6)
3. Yolcu sayısı: 20
4. "Max. Hesapla" butonuna tıklayın
5. Sonuç: Optimal yolcu sayısı ve maksimum kar bilgisi

## Teknik Detaylar

- **Dil**: Java 17+
- **GUI**: Swing
- **Algoritma**: Dijkstra + Açı kısıtlaması
- **Veri Yapısı**: PriorityQueue, ArrayList
- **Görselleştirme**: Graphics2D, BufferedImage

## Sorun Giderme

### Font Hatası
- Montserrat fontu bulunamazsa otomatik olarak Arial kullanılır
- Hata mesajı: "Font yuklenirken hata! Arial kullaniliyor."

### Harita Hatası
- `tr.png` dosyası bulunamazsa varsayılan arka plan oluşturulur
- Şehir konumları koordinat dosyasından alınır

### Dosya Hatası
- `latlong.txt` veya `komsular.txt` bulunamazsa uygulama hata penceresi gösterip kapanır
- Dosyaların proje dizininde olduğundan emin olun