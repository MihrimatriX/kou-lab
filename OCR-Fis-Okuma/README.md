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

- **Java**: JDK 8 veya üzeri
- **Maven**: 3.6 veya üzeri
- **MySQL**: 5.7 veya üzeri (veya MariaDB)
- **Tesseract OCR**: Windows için [Tesseract installer](https://github.com/UB-Mannheim/tesseract/wiki) veya Linux için `apt-get install tesseract-ocr`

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
mysql -u root -p < database.sql
```

Veya MySQL Workbench veya phpMyAdmin kullanarak `database.sql` dosyasını çalıştırın.

**Varsayılan veritabanı ayarları** (`DB.java` dosyasında):
- **Host**: localhost
- **Port**: 3306
- **Veritabanı**: Fish
- **Kullanıcı**: root
- **Şifre**: (boş)

Bu ayarları `src/Tesseract/DB.java` dosyasından değiştirebilirsiniz.

### 3. Tesseract OCR Kurulumu

#### Windows
1. [Tesseract installer](https://github.com/UB-Mannheim/tesseract/wiki)'ı indirin ve kurun
2. Tesseract'i kurduktan sonra, `Tess4J/tessdata` klasörüne Türkçe dil dosyasını ekleyin:
   - `tur.traineddata` dosyasını [buradan](https://github.com/tesseract-ocr/tessdata) indirin
   - `OCR-Fis-Okuma/Tess4J/tessdata/` klasörüne kopyalayın

#### Linux
```bash
sudo apt-get install tesseract-ocr tesseract-ocr-tur
```

#### macOS
```bash
brew install tesseract tesseract-lang
```

### 4. Maven Bağımlılıklarını İndirin

```bash
mvn dependency:resolve
```

## Kullanım

### Hızlı Başlangıç

#### Windows:
```cmd
build-and-run.bat
```

#### Linux/macOS:
```bash
chmod +x build-and-run.sh
./build-and-run.sh
```

### Manuel Çalıştırma

#### 1. Projeyi Derleyin

```bash
mvn clean compile
```

#### 2. Uygulamayı Çalıştırın

```bash
mvn exec:java -Dexec.mainClass="Tesseract.AnaEkran"
```

Veya JAR dosyası oluşturup çalıştırın:

```bash
mvn clean package
java -jar target/fis-okuma-1.0.0.jar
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
   - **ARAMA YAP**: Şirket adı ve tarihe göre arama yapın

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
│       ├── DB.java                 # Veritabanı yapılandırması
│       └── FisEkleme.java         # Manuel veri ekleme ekranı
├── Tess4J/
│   └── tessdata/                   # Tesseract dil dosyaları
│       ├── eng.traineddata
│       ├── tur.traineddata        # Türkçe dil desteği (eklemelisiniz)
│       └── ...
├── database.sql                    # Veritabanı şeması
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
1. `Tess4J/tessdata` klasörünün varlığını kontrol edin
2. Türkçe dil dosyasını (`tur.traineddata`) ekleyin
3. Uygulama otomatik olarak aşağıdaki konumları kontrol eder:
   - `{proje-dizini}/Tess4J/tessdata`
   - `{kullanıcı-dizini}/Tess4J/tessdata`
   - `{proje-dizini}/tessdata`

### Veritabanı Bağlantı Hatası

**Sorun**: `Bağlantı Başarısız...`

**Çözüm**:
1. MySQL servisinin çalıştığından emin olun
2. `src/Tesseract/DB.java` dosyasındaki bağlantı bilgilerini kontrol edin
3. Veritabanının oluşturulduğundan emin olun: `mysql -u root -p < database.sql`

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

`src/Tesseract/DB.java` dosyasını düzenleyerek veritabanı bağlantı bilgilerini değiştirebilirsiniz:

```java
public static final String kullanici_adi = "root";
public static final String parola = "";
public static final String db_ismi = "Fish";
public static final String host = "localhost";
public static final int port = 3306;
```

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
- Tesseract Türkçe dil desteği için `tur.traineddata` dosyası gereklidir