# Gezgin Kargo Problemi (Traveling Salesman Problem)

Türkiye'nin 81 ili için Gezgin Kargo Problemi (TSP) çözücü Java uygulaması. Bu uygulama, birden fazla şehir arasındaki en kısa rotayı bulmak için A* algoritması ve genetik algoritma kullanmaktadır.

## 🎯 Özellikler

- **A* Algoritması**: İki şehir arasındaki en kısa yolu bulmak için kullanılır
- **Genetik Algoritma**: Çoklu şehir rotalarını optimize etmek için kullanılır
- **Görsel Arayüz**: Swing ile geliştirilmiş interaktif harita
- **Gerçek Veri**: Türkiye'nin 81 ilinin gerçek mesafe ve komşuluk verileri

## 📋 Gereksinimler

- JDK 17 veya üzeri
- Maven 3.6+ (derleme için)
- `res_mesafeler.txt` ve `res_sehirler.txt` dosyaları (proje kök dizininde)

## 🚀 Kurulum ve Çalıştırma

### Windows exe

`RUN.bat` hazır `dist\Gezgin-Kargo-Problemi\GezginKargo.exe` dosyasını açar, yoksa önce üretir. Elle üretmek için depo kökünde:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\build-java.ps1 -Project Gezgin-Kargo-Problemi
```

Java çalışma ortamı pakete dahildir; başka bilgisayara taşırken `dist\Gezgin-Kargo-Problemi` klasörünün tamamını kopyalayın.

### Maven ile Derleme ve Çalıştırma

```bash
# Proje dizinine gidin
cd Gezgin-Kargo-Problemi

# Maven ile derleyin
cd maven
mvn clean compile

# Uygulamayı çalıştırın
mvn exec:java -Dexec.mainClass="Main"
```

### JAR Olarak Derleme

```bash
cd maven
mvn clean package

# Oluşturulan JAR'ı çalıştırın
java -jar target/gezgin-kargo-problemi-1.0-SNAPSHOT.jar
```

### Manuel Derleme

```bash
# Kaynak dosyaları derleyin
cd src
javac -encoding UTF-8 *.java

# Uygulamayı çalıştırın
java Main
```

## 📁 Proje Yapısı

```
Gezgin-Kargo-Problemi/
├── src/
│   ├── Main.java                    # Ana giriş noktası
│   ├── City.java                    # Şehir veri modeli
│   ├── Path.java                    # Rota veri modeli
│   ├── PathCity.java                # A* algoritması düğüm modeli
│   ├── PathFinder.java              # A* algoritması implementasyonu
│   ├── PathOptimizer.java           # Genetik algoritma optimizasyonu
│   ├── PathOptimizerListener.java   # Optimizer event listener interface
│   └── MapDrawer.java               # Swing GUI implementasyonu
├── maven/
│   └── pom.xml                      # Maven yapılandırması
├── res_mesafeler.txt                # Şehirler arası mesafe matrisi
├── res_sehirler.txt                 # Şehir bilgileri (plaka, ad, koordinatlar, komşular)
└── README.md                         # Bu dosya
```

## 🎮 Kullanım

1. **Uygulamayı Başlatın**: Yukarıdaki komutlardan birini kullanarak uygulamayı çalıştırın.

2. **Şehir Seçimi**: 
   - Harita üzerindeki şehirlere tıklayarak gidilecek şehirleri seçin
   - Seçilen şehirler mavi renkte görünecektir
   - Kocaeli (41) yeşil renktedir (başlangıç noktası)

3. **Rota Bulma**:
   - "ROTA BUL" butonuna tıklayın
   - Uygulama önce greedy (en yakın komşu) algoritması ile başlangıç rotasını bulur
   - Ardından genetik algoritma ile rotayı optimize eder

4. **Rota Optimizasyonu**:
   - Optimizasyon işlemi arka planda çalışır
   - Bulunan her yeni daha iyi rota otomatik olarak gösterilir
   - "DUR" butonu ile optimizasyonu durdurabilirsiniz

5. **Rotaları Görüntüleme**:
   - Alt panelde bulunan tüm rotalar listelenir
   - Her rota için mesafe (km) ve bulunma süresi (saniye) gösterilir
   - "GÖSTER" checkbox'ı ile herhangi bir rotayı haritada görüntüleyebilirsiniz

## 🔧 Algoritmalar

### A* Algoritması
- **Kullanım**: İki şehir arasındaki en kısa yolu bulmak için
- **Heuristic**: Doğrudan mesafe (Euclidean değil, gerçek yol mesafesi)
- **Özellikler**: Kapalı set kullanarak tekrar ziyaretleri önler

### Genetik Algoritma
- **Popülasyon Boyutu**: 300 birey
- **Mutasyon Oranı**: Başlangıçta %40, zamanla %10'a düşer
- **Çaprazlama**: İki rotanın rastgele aralıklarını birleştirir
- **Seçilim**: Fitness değerine göre ağırlıklı rastgele seçilim

### Greedy Algoritma (En Yakın Komşu)
- İlk optimizasyon için kullanılır
- Her adımda en yakın ziyaret edilmemiş şehri seçer
- Hızlı ama optimal olmayan bir çözüm sağlar

## 📊 Veri Formatı

### res_sehirler.txt
Her satır bir şehri temsil eder:
```
plaka=1 ad=Adana enlem=37.0 boylam=35.3213 komsular=31,80,46,38,51,33
```

### res_mesafeler.txt
Her satır bir şehrin diğer tüm şehirlere olan mesafelerini (km) içerir:
```
-1 335 575 966 603 492 535 ...
```

## 🐛 Bilinen Sorunlar ve Limitasyonlar

- Çok fazla şehir seçildiğinde optimizasyon süreci uzun sürebilir
- GUI thread optimizasyon sırasında bloke olmaz (ayrı thread kullanılır)
- Bazı şehirler arasında doğrudan bağlantı olmayabilir (aracı şehirler kullanılır)

## 🔄 Optimizasyon İyileştirmeleri

Bu projede yapılan optimizasyonlar:

1. **Dosya Yolu Yönetimi**: Çalışma dizininden bağımsız çalışma
2. **Bellek Yönetimi**: Liste kopyalamaları optimize edildi
3. **Hata Kontrolü**: Null pointer ve dizin sınır kontrolleri eklendi
4. **A* İyileştirmesi**: Kapalı set ile gereksiz hesaplamalar önlendi
5. **Kod Kalitesi**: Try-with-resources ve proper resource management

## 👨‍💻 Geliştirme

### Katkıda Bulunma

1. Fork yapın
2. Feature branch oluşturun (`git checkout -b feature/yeni-ozellik`)
3. Değişikliklerinizi commit edin (`git commit -am 'Yeni özellik eklendi'`)
4. Branch'inizi push edin (`git push origin feature/yeni-ozellik`)
5. Pull Request oluşturun

## 📝 Lisans

Bu proje eğitim amaçlı geliştirilmiştir.

## 🙏 Teşekkürler

- Türkiye'nin 81 ili için veri sağlayan kaynaklar
- A* ve Genetik Algoritma literatürü

## 📞 İletişim

Sorularınız ve önerileriniz için issue açabilirsiniz.

