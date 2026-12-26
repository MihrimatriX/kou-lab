# Renk İndirgeme (RMI) – Octree ve Median Cut

İstemci-sunucu mimarisinde Java RMI ile renk indirgeme: Octree ve Median Cut yöntemleri.

## 📋 İçindekiler

- [Gereksinimler](#gereksinimler)
- [Proje Yapısı](#proje-yapısı)
- [Kurulum](#kurulum)
- [Çalıştırma](#çalıştırma)
- [Kullanım](#kullanım)
- [Teknik Detaylar](#teknik-detaylar)
- [Sorun Giderme](#sorun-giderme)

## 🔧 Gereksinimler

- **Exe için**: ek kurulum gerekmez (Java pakete gömülüdür)
- **Kaynaktan derleme için**: JDK 17 veya üzeri ve Maven 3.6 veya üzeri
- **İşletim Sistemi**: Windows, Linux veya macOS

### Java Kurulumunu Kontrol Etme

```bash
java -version
# Java 17 veya üzeri olmalı

mvn -version
# Maven 3.6 veya üzeri olmalı
```

## 📁 Proje Yapısı

```
Java-Rmi-Color-Quantization/
├── src/
│   └── main/
│       └── java/
│           ├── DSClient/              # İstemci uygulaması
│           │   └── Client.java
│           ├── DSOctreeServer/        # Octree renk indirgeme sunucusu
│           │   ├── OctreeServer.java
│           │   ├── OctreeServerInterface.java
│           │   ├── Octree.java
│           │   ├── Quantize.java
│           │   └── ...
│           └── DSMedianCutServer/     # Median Cut renk indirgeme sunucusu
│               ├── MedianCutServer.java
│               └── MedianCutServerInterface.java
├── pom.xml                            # Maven yapılandırma dosyası
└── README.md
```

## 🚀 Kurulum

1. **Projeyi klonlayın veya indirin**

2. **Projeyi derleyin:**
```bash
cd Java-Rmi-Color-Quantization
mvn clean compile
```

3. **Bağımlılıkları indirin ve paketleyin:**
```bash
mvn package
```

Bağımlılıklar `target/lib/` klasörüne indirilecektir.

## ▶️ Çalıştırma

**⚠️ ÖNEMLİ:** Sunucuları istemciden **ÖNCE** başlatmanız gerekir!

### Exe ile

```powershell
# depo kökünde; çıktı: dist\Java-Rmi-Color-Quantization
.\scripts\build-java.ps1 -Project Java-Rmi-Color-Quantization
```

Sırasıyla `OctreeSunucu.exe`, `MedianCutSunucu.exe` ve `RenkIndirgeme.exe` (istemci) dosyalarını açın.

### Windows'ta Çalıştırma

#### 1. Octree Sunucusunu Başlatın (Terminal 1)

```powershell
# Bağımlılıklarla birlikte çalıştır
java -cp "target/classes;target/lib/*" DSOctreeServer.OctreeServer
```

Başarılı başlatmada şu mesajı görmelisiniz:
```
========================================
Octree Sunucu başlatıldı!
Port: 1099
Bağlantı için hazır.
========================================
```

#### 2. Median Cut Sunucusunu Başlatın (Terminal 2)

```powershell
java -cp "target/classes;target/lib/*" DSMedianCutServer.MedianCutServer
```

Başarılı başlatmada şu mesajı görmelisiniz:
```
========================================
Median Cut Sunucu başlatıldı!
Port: 1100
Bağlantı için hazır.
========================================
```

#### 3. İstemciyi Başlatın (Terminal 3)

```powershell
java -cp "target/classes;target/lib/*" DSClient.Client
```

### Linux/macOS'ta Çalıştırma

Classpath ayırıcı farklıdır (`:` yerine `;`):

```bash
# Octree Sunucu
java -cp "target/classes:target/lib/*" DSOctreeServer.OctreeServer

# Median Cut Sunucu
java -cp "target/classes:target/lib/*" DSMedianCutServer.MedianCutServer

# İstemci
java -cp "target/classes:target/lib/*" DSClient.Client
```

### Hızlı Başlatma (PowerShell Script)

Windows için `start-servers.ps1` dosyası oluşturabilirsiniz:

```powershell
# Terminal 1
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$PWD'; java -cp 'target/classes;target/lib/*' DSOctreeServer.OctreeServer"

# Terminal 2
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$PWD'; java -cp 'target/classes;target/lib/*' DSMedianCutServer.MedianCutServer"
```

## 💻 Kullanım

1. **İstemci penceresinde "Upload" butonuna tıklayın**
   - Bir dosya seçim penceresi açılacaktır

2. **Bir resim dosyası seçin**
   - Desteklenen formatlar: JPG, JPEG, PNG, GIF, BMP

3. **Renk seviyesini seçin**
   - Seçenekler: 8, 16, 32, 64, 128, 256 renk
   - Daha düşük değerler daha az renk kullanır (daha fazla sıkıştırma)

4. **Sonuçları görüntüleyin**
   - Her iki sunucu da sonucu ayrı bir dialog penceresinde gösterecektir
   - Her dialog'da işlem süresi (milisaniye cinsinden) gösterilir
   - Sonuçlar otomatik olarak karşılaştırılabilir

## 🔬 Teknik Detaylar

### Octree Algoritması

- **Port**: 1099
- **Yöntem**: Ağaç tabanlı renk kümeleme
- **Avantajları**: 
  - Hızlı işleme
  - Geniş resimler için uygun
  - Bellek verimli

### Median Cut Algoritması

- **Port**: 1100
- **Yöntem**: K-ortalamalı benzeri renk kümeleme
- **Avantajları**:
  - Daha iyi renk dağılımı
  - Özellikle doğal resimler için iyi sonuçlar
  - Daha hassas renk seçimi

### RMI (Remote Method Invocation)

- **Protokol**: Java RMI
- **Registry**: Yerel kayıt defteri (localhost)
- **İletişim**: TCP/IP üzerinden
- **Serileştirme**: Java serialization (sunucular yalnızca ilkel dizileri kabul eder, `ObjectInputFilter`)

## 🔍 Sorun Giderme

### Sunucu Başlatılamıyor

**Hata**: `Address already in use` veya port hatası

**Çözüm**:
```bash
# Port kullanımını kontrol edin
netstat -ano | findstr :1099  # Windows
netstat -an | grep 1099       # Linux/macOS

# Eğer port kullanılıyorsa, kullanan işlemi sonlandırın
# veya kodda farklı port kullanın
```

### Bağımlılık Hatası

**Hata**: `ClassNotFoundException` veya `NoClassDefFoundError`

**Çözüm**:
```bash
# Bağımlılıkları temizleyip yeniden indirin
mvn clean
mvn dependency:copy-dependencies
mvn compile
```

### İstemci Sunucuya Bağlanamıyor

**Hata**: `Connection refused` veya `NotBoundException`

**Çözüm**:
1. Sunucuların çalıştığından emin olun
2. Portların doğru olduğunu kontrol edin (1099 ve 1100)
3. Güvenlik duvarının bu portları engellemediğinden emin olun
4. `127.0.0.1` yerine `localhost` kullanmayı deneyin (kod değişikliği gerekir)

### Resim Okunamıyor

**Hata**: `IOException` veya geçersiz format

**Çözüm**:
- Desteklenen formatları kullanın (JPG, PNG, etc.)
- Dosya yolunda Türkçe karakter olmamasına dikkat edin
- Dosyanın bozuk olmadığından emin olun

### Performans Sorunları

**Büyük resimler için**:
- Daha düşük renk seviyeleri kullanın (8-32)
- Resim boyutunu küçültün (max 2000x2000 piksel önerilir)
- JVM heap size'ı artırın:
  ```bash
  java -Xmx2g -cp "..." DSClient.Client
  ```

## 📊 Örnek Kullanım Senaryosu

1. Her iki sunucuyu da başlatın
2. İstemciyi açın
3. Büyük bir doğa fotoğrafı yükleyin (örn: 1920x1080)
4. Renk seviyesi olarak 32 seçin
5. Her iki yöntemin sonuçlarını karşılaştırın:
   - **Octree**: Genellikle daha hızlı
   - **Median Cut**: Genellikle daha iyi renk kalitesi

## 🔄 Geliştirme

### Kod Yapısı

- **Client**: Swing GUI ve RMI istemci mantığı
- **Servers**: RMI sunucu implementasyonları
- **Algorithms**: Octree ve Median Cut algoritmaları

### Yeni Özellikler Eklemek

1. Yeni bir renk indirgeme algoritması eklemek için:
   - Yeni bir server paketi oluşturun
   - `Remote` interface extend eden bir interface tanımlayın
   - Server nesnesini `UnicastRemoteObject.exportObject` ile, yalnızca 127.0.0.1'i dinleyen soket ve serileştirme filtresiyle dışa açın
   - Registry'ye kaydedin

2. Paralel işleme eklemek:
   - `ExecutorService` kullanarak sunucu çağrılarını paralelleştirin
   - `CompletableFuture` ile asenkron işlemler yapın

## 📝 Notlar

- **Port Çakışması**: Eğer 1099 veya 1100 portları kullanılıyorsa, kodda değişiklik yapmanız gerekebilir
- **Güvenlik**: Bu proje sadece yerel ağ kullanımı için tasarlanmıştır (127.0.0.1)
- **Performans**: Büyük resimler için işlem süresi artabilir (30 saniye+)
- **Bellek**: Her sunucu yaklaşık 100-200MB RAM kullanabilir

## 👥 Katkıda Bulunma

1. Fork yapın
2. Feature branch oluşturun (`git checkout -b feature/AmazingFeature`)
3. Commit yapın (`git commit -m 'Add some AmazingFeature'`)
4. Push yapın (`git push origin feature/AmazingFeature`)
5. Pull Request açın

## 📄 Lisans

Bu proje eğitim amaçlıdır.

---

**İyi kullanımlar!** 🎨
