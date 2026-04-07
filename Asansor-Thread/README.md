# 🏢 Asansör Simülasyonu (Multi-thread)

Modern bir AVM asansör sisteminin çok iş parçacıklı (multi-thread) simülasyonu. Gerçek zamanlı veri akışı, yolcu yönetimi ve asansör koordinasyonu ile kapsamlı bir sistem simülasyonu.

## ✨ Özellikler

### 🎯 Temel Özellikler
- **Multi-threading**: 5 asansör, giriş/çıkış thread'leri eşzamanlı çalışır
- **Gerçek zamanlı simülasyon**: Dinamik yolcu akışı ve asansör hareketi
- **Kat bazlı yönetim**: Her kat için ayrı yolcu kuyrukları ve istatistikler
- **Modern Web UI**: Responsive, gerçek zamanlı dashboard

### 🚀 Gelişmiş Özellikler
- **Rastgele veri üretimi**: Gerçekçi yolcu gelişi simülasyonu
- **Asansör koordinasyonu**: Akıllı asansör atama ve hareket planlama
- **İstatistik takibi**: Detaylı performans metrikleri
- **Web arayüzü**: Modern, kullanıcı dostu dashboard

## 🛠️ Teknoloji Stack

### Backend
- **Java 8+**: Ana simülasyon motoru
- **Multi-threading**: Eşzamanlı işlem yönetimi
- **Synchronized methods**: Thread-safe veri erişimi

### Frontend
- **HTML5**: Semantik yapı
- **Tailwind CSS**: Modern, responsive tasarım
- **Vanilla JavaScript**: Hafif, hızlı frontend
- **Font Awesome**: İkonlar ve görsel öğeler

## 📁 Proje Yapısı

```
AsansorThread/
├── src/com/asansor/thread/
│   ├── Asansor.java                 # Asansör mantığı ve hareket yönetimi
│   ├── AsansorProgrami.java         # Ana program giriş noktası
│   ├── AsansorSimulasyonu.java      # Simülasyon orkestrasyonu
│   ├── AvmCikis.java                # Çıkış thread'i
│   ├── AvmGiris.java                # Giriş thread'i
│   ├── AvmManager.java              # AVM yönetim sistemi
│   ├── binakatlari.java             # Kat veri yapısı
│   ├── ElevatorEvent.java           # Asansör olay modeli
│   ├── SimClock.java                # Simülasyon saati
│   └── YolcuGelisi.java             # Yolcu davranış modeli
├── web-ui/
│   ├── index.html                   # Modern web arayüzü
│   └── app.js                       # Frontend JavaScript
├── out/                             # Derlenmiş Java sınıfları
└── README.md                        # Bu dosya
```

## 🚀 Kurulum ve Çalıştırma

### Gereksinimler
- **Java 8+** (JDK)
- **Modern web tarayıcısı** (Chrome, Firefox, Safari, Edge)
- **IDE** (IntelliJ IDEA, Eclipse, VS Code) - Opsiyonel

### 1. Java Simülasyonunu Çalıştırma

#### Komut Satırı ile:
```bash
# Projeyi derle
javac -d out src/com/asansor/thread/*.java

# Simülasyonu başlat
java -cp out com.asansor.thread.AsansorProgrami
```

#### IDE ile:
1. Projeyi IDE'ye import edin
2. `AsansorProgrami.java` dosyasını açın
3. Run/Debug butonuna tıklayın

### 2. Web Arayüzünü Çalıştırma

```bash
# Web arayüzünü aç
cd web-ui
# index.html dosyasını tarayıcıda açın
# Veya basit HTTP sunucusu ile:
python -m http.server 8000
# http://localhost:8000 adresine gidin
```

## 🎮 Kullanım

### Java Simülasyonu
- Program otomatik olarak 10 saniye çalışır
- Konsol çıktısında gerçek zamanlı veriler görünür
- Thread'ler eşzamanlı olarak çalışır

### Web Arayüzü
- **Başlat/Durdur**: Simülasyonu kontrol edin
- **Gerçek zamanlı görselleştirme**: Asansörlerin hareketini izleyin
- **İstatistikler**: Anlık verileri takip edin
- **Aktivite günlüğü**: Tüm olayları görün

## 📊 Simülasyon Parametreleri

### AsansorProgrami.java
```java
int simulasyon_suresi = 10000;  // Simülasyon süresi (ms)
int rateSimTime = 1;            // Zaman ölçeği
```

### Rastgele Veri Üretimi
- **Yolcu sayısı**: 1-9 arası rastgele
- **Hedef kat**: 1-4 arası rastgele
- **Geliş sıklığı**: 200ms periyotlarla

## 🔧 Özelleştirme

### Simülasyon Parametrelerini Değiştirme
```java
// AsansorProgrami.java içinde
int simulasyon_suresi = 30000;  // 30 saniye
int rateSimTime = 2;            // 2x hız
```

### Web Arayüzü Özelleştirme
```javascript
// app.js içinde
generateSimulationData() {
    // Yolcu gelişi olasılığını değiştir
    if (Math.random() < 0.5) {  // %50 olasılık
        // ...
    }
}
```

## 📈 Performans Metrikleri

### İzlenen Veriler
- **Toplam yolcu sayısı**: Sistemdeki toplam yolcu
- **İşlenen istek sayısı**: Tamamlanan asansör çağrıları
- **Kat bazlı istatistikler**: Her kat için ayrı veriler
- **Asansör kullanımı**: Her asansörün performansı

### Thread Performansı
- **AVM Giriş Thread**: 500ms periyotlarla çalışır
- **AVM Çıkış Thread**: 1000ms periyotlarla çalışır
- **Asansör Thread'leri**: Sürekli çalışır, olay bazlı

## 🐛 Sorun Giderme

### Yaygın Sorunlar

#### Java Derleme Hatası
```bash
# Sınıf yolu kontrolü
javac -cp . -d out src/com/asansor/thread/*.java
```

#### Thread Deadlock
- `synchronized` metodları kontrol edin
- Deadlock durumlarını önlemek için timeout kullanın

#### Web Arayüzü Çalışmıyor
- Tarayıcı konsolunu kontrol edin
- CORS politikalarını kontrol edin
- HTTP sunucusu kullanın (file:// protokolü sınırlıdır)
