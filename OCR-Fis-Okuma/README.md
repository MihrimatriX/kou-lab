# OCR Fiş Okuma Sistemi

OCR (Optical Character Recognition) teknolojisi kullanarak fiş görsellerinden metin çıkarma ve veritabanı yönetimi yapan Java Swing uygulaması.

## Özellikler

- 📸 Fiş görsellerinden OCR ile metin çıkarma (Tesseract)
- 💾 MySQL veritabanı entegrasyonu
- 🖼️ Görüntü ön işleme (OpenCV ile)
- 🔍 Fiş bilgilerini otomatik ayıklama:
  - Fiş numarası
  - İşletme adı
  - Tarih
  - Ürün KDV fiyatı
  - Toplam fiyat
- 📊 Veritabanı yönetimi (ekleme, silme, arama)
- 🔐 Kullanıcı giriş sistemi

## Gereksinimler

### Yazılım Gereksinimleri

- **MySQL**: 5.7 veya üzeri
- Exe için başka kurulum gerekmez: Java, Tesseract, OpenCV ve dil dosyaları pakete gömülüdür
- Kaynaktan derlemek için JDK 17 veya üzeri ve Maven 3.6 veya üzeri

### Sistem Gereksinimleri

- **İşletim Sistemi**: Windows, Linux veya macOS
- **RAM**: Minimum 2GB (önerilen 4GB)
- **Disk Alanı**: Minimum 500MB

## Kurulum

### 1. Projeyi İndirin

```bash
git clone <repository-url>
cd OCR-Fis-Okuma
```

### 2. MySQL Veritabanını Kurun

MySQL'i başlatın ve veritabanını oluşturun:

```bash
mysql -u root -p < database/schema.sql
```

Betik `Fish` veritabanını, `admin` / `admin123` girişini ve uygulamanın `kou` / `kou_lab` MySQL hesabını oluşturur.

Bağlantı ayarları programın yanındaki `db.properties` dosyasındadır (`db.host`, `db.port`, `db.name`, `db.user`, `db.password`).
`OCR_DB_URL`, `OCR_DB_USER`, `OCR_DB_PASSWORD` ortam değişkenleri varsa önceliklidir.

### 3. Tesseract Dil Dosyaları

Türkçe ve İngilizce dil dosyaları `tessdata/` klasöründe hazır gelir ([tessdata_fast](https://github.com/tesseract-ocr/tessdata_fast) 4.1.0). Ayrıca Tesseract kurmak gerekmez.

### 4. Maven Bağımlılıklarını İndirin

```bash
mvn dependency:resolve
```

## Kullanım

### Hızlı Başlangıç

#### Exe (Windows):
```powershell
# depo kökünde; çıktı: dist\OCR-Fis-Okuma\OcrFisOkuma.exe
.\scripts\build-java.ps1 -Project OCR-Fis-Okuma
```

#### Kaynaktan:
```bash
mvn compile exec:java
```

### Kullanım Adımları

1. **Giriş Yapın**
   - Varsayılan kullanıcı adı: `admin`
   - Varsayılan şifre: `admin123`

2. **Fiş Görseli Seçin**
   - "DOSYA SEC" butonuna tıklayın
   - Bir fiş görseli seçin (PNG, JPG formatları desteklenir)

3. **OCR İşlemini Başlatın**
   - "PARSE" butonuna tıklayın
   - Sistem görseli analiz edip metni çıkaracaktır

4. **Verileri Görüntüleyin**
   - Ayıklanan bilgiler otomatik olarak veritabanına kaydedilir
   - Tabloda tüm kayıtları görebilirsiniz
   - Arama yaparak filtreleme yapabilirsiniz

5. **Veri Yönetimi**
   - **EKLE**: Manuel olarak veri ekleyin
   - **SIL**: Seçili kaydı silin
   - **ARAMA YAP**: Şirket adı ve tarihe göre arama yapın (şirket adının bir parçası yeter, tarih tam yazılmalıdır)

## Proje Yapısı

```
OCR-Fis-Okuma/
├── src/
│   └── Tesseract/
│       ├── AnaEkran.java          # Ana giriş noktası
│       ├── Panel.java              # Giriş ekranı
│       ├── PrograminKendisi.java   # Ana uygulama ekranı
│       ├── Program.java            # Veritabanı işlemleri
│       ├── ParseIslem.java         # Metin ayıklama işlemleri
│       ├── Veri.java               # Veri model sınıfı
│       ├── DB.java                 # db.properties / ortam değişkeni ayarları
│       └── FisEkleme.java         # Manuel veri ekleme ekranı
├── tessdata/                       # Tesseract dil dosyaları (tur, eng)
├── database/schema.sql             # Veritabanı şeması
├── db.properties                   # Veritabanı bağlantı ayarları
├── exe.psd1                        # Exe paketleme ayarları
├── pom.xml                         # Maven yapılandırması
├── run.bat                         # Windows çalıştırma scripti
├── build-and-run.bat               # Windows build & run scripti
├── run.sh                          # Linux/macOS çalıştırma scripti
└── build-and-run.sh                # Linux/macOS build & run scripti
```

## Sorun Giderme

### Tesseract Bulunamadı Hatası

**Sorun**: `TesseractException: Tesseract data path not found`

**Çözüm**:
1. Programın yanında `tessdata` klasörünün ve içinde `tur.traineddata` ile `eng.traineddata` dosyalarının olduğunu kontrol edin

### Veritabanı Bağlantı Hatası

**Sorun**: `Bağlantı Başarısız...`

**Çözüm**:
1. MySQL servisinin çalıştığından emin olun
2. `db.properties` dosyasındaki bağlantı bilgilerini kontrol edin
3. Veritabanının oluşturulduğundan emin olun: `mysql -u root -p < database/schema.sql`

### OpenCV Native Library Hatası

**Sorun**: `UnsatisfiedLinkError` veya OpenCV yüklenemedi mesajı

**Çözüm**:
- Bu hata uygulamanın çalışmasını engellemez
- Görüntü ön işleme özellikleri devre dışı kalır
- OCR işlevselliği normal çalışmaya devam eder

### Derleme Hataları

**Sorun**: Maven bağımlılıkları indirilemiyor

**Çözüm**:
```bash
mvn clean
mvn dependency:purge-local-repository
mvn dependency:resolve
```

## Yapılandırma

### Veritabanı Ayarları

`db.properties` dosyasını düzenleyin; derleme gerekmez.

### Tesseract Dil Ayarları

`PrograminKendisi.java` dosyasında dil ayarlarını değiştirebilirsiniz:

```java
tesseract.setLanguage("tur+eng"); // Türkçe ve İngilizce
```

Sadece İngilizce için:
```java
tesseract.setLanguage("eng");
```

## Notlar

- İlk çalıştırmada Maven tüm bağımlılıkları indirecektir (birkaç dakika sürebilir)
- OCR işlemi görsel kalitesine bağlı olarak farklı sonuçlar verebilir
- Veritabanı şifresini güvenlik için değiştirmeniz önerilir
- Giriş şifreleri PBKDF2 özeti olarak saklanır; eski düz metin kayıtlar ilk girişte özetle değiştirilir
