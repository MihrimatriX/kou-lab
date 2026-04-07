# Kitap Okuma Öneri Sistemi

Kullanıcı tabanlı işbirlikçi filtreleme (UBCF - User-Based Collaborative Filtering) algoritması kullanan JavaFX tabanlı kitap öneri sistemi.

## Özellikler

- ✅ Kullanıcı kayıt ve giriş sistemi
- ✅ Kitap listeleme ve arama
- ✅ Kitap değerlendirme (1-10 arası puanlama)
- ✅ Popüler ve en iyi kitapları görüntüleme
- ✅ Kişiselleştirilmiş kitap önerileri (UBCF algoritması)
- ✅ Admin paneli (kitap/kullanıcı ekleme-silme)

## Gereksinimler

- **Java**: JDK 11 veya üzeri
- **Maven**: 3.6+ (otomatik bağımlılık yönetimi için)
- **MySQL**: 5.7+ veya 8.0+
- **İşletim Sistemi**: Windows, Linux, macOS

## Kurulum

### 1. Veritabanı Kurulumu

1. MySQL sunucunuzu başlatın
2. Veritabanı şemasını oluşturun:

```bash
mysql -u root -p < database/schema.sql
```

3. (Opsiyonel) Örnek verileri ekleyin:

```bash
mysql -u root -p < database/sample_data.sql
```

### 2. Veritabanı Bağlantı Ayarları

Parola ve kullanıcı adı repoda tutulmaz. Ortam değişkenleri ile verin (PowerShell örneği):

```powershell
$env:KITAP_DB_URL = "jdbc:mysql://localhost:3306/kitap?useUnicode=yes&characterEncoding=UTF-8"
$env:KITAP_DB_USER = "root"
$env:KITAP_DB_PASSWORD = "kendi_sifreniz"
```

Varsayılan: `root` kullanıcı, boş şifre, yukarıdaki JDBC URL (yerel MySQL).

### 3. Projeyi Derleme

Maven ile projeyi derleyin:

```bash
cd Kitap-Okuma-Oneri
mvn clean compile
```

## Çalıştırma

### Maven ile Çalıştırma

```bash
mvn javafx:run
```

veya

```bash
mvn exec:java
```

### IDE ile Çalıştırma

1. IDE'nizde (IntelliJ IDEA, Eclipse, VS Code) projeyi açın
2. `controller.YazLab1` sınıfını ana sınıf olarak ayarlayın
3. JavaFX modül yolu (module path) ayarlarını yapın (gerekirse)
4. Uygulamayı çalıştırın

## Kullanım

### Kullanıcı İşlemleri

1. **Kayıt Ol**: Yeni kullanıcı hesabı oluşturun
2. **Giriş Yap**: Mevcut hesabınızla giriş yapın
3. **Kitap Değerlendirme**: 
   - En az 10 kitap değerlendirmeniz gerekir
   - Her kitaba 1-10 arası puan verin
4. **Öneri Al**: 10 kitap değerlendirdikten sonra "Öneri Al" butonuna tıklayın

### Admin İşlemleri

Admin hesabıyla giriş yaptığınızda (varsayılan: `admin` / `admin123`):

- Kitap ekleme/silme
- Kullanıcı ekleme/silme

## Proje Yapısı

```
Kitap-Okuma-Oneri/
├── controller/          # Controller sınıfları (UI ve iş mantığı)
│   ├── YazLab1.java    # Ana uygulama sınıfı
│   ├── Database.java   # Veritabanı işlemleri
│   ├── UBCF.java       # Öneri algoritması
│   └── *.fxml          # JavaFX UI tanımları
├── model/              # Veri modelleri
│   ├── BookModel.java
│   ├── UserRegisterModel.java
│   ├── BookRateModel.java
│   └── BookRegisterModel.java
├── database/           # Veritabanı dosyaları
│   ├── schema.sql      # Veritabanı şeması
│   └── sample_data.sql # Örnek veriler
├── pom.xml            # Maven yapılandırması
└── README.md          # Bu dosya
```

## Algoritma: UBCF (User-Based Collaborative Filtering)

Uygulama, Cosine Similarity kullanarak benzer kullanıcıları bulur ve onların beğendiği kitapları önerir.

**Formül:**
```
Similarity(A, B) = (A · B) / (||A|| × ||B||)
```

A ve B: iki kullanıcının kitap değerlendirme vektörleri

## Sorun Giderme

### Veritabanı Bağlantı Hatası

- MySQL servisinin çalıştığından emin olun
- Veritabanı adının `kitap` olduğunu kontrol edin
- Kullanıcı adı ve şifrenin doğru olduğunu kontrol edin

### JavaFX Modül Hatası

Java 11+ kullanıyorsanız, JavaFX'i module path'e eklemeniz gerekebilir. Maven plugin'i bunu otomatik yönetir.

### FXML Dosyaları Bulunamıyor

FXML dosyalarının `controller/` klasöründe olduğundan emin olun ve classpath'in doğru ayarlandığından emin olun.

## Katkıda Bulunma

1. Projeyi fork edin
2. Feature branch oluşturun (`git checkout -b feature/amazing-feature`)
3. Değişikliklerinizi commit edin (`git commit -m 'Add amazing feature'`)
4. Branch'inizi push edin (`git push origin feature/amazing-feature`)
5. Pull Request oluşturun

## Lisans

Bu proje eğitim amaçlıdır.

## İletişim

Sorularınız için issue açabilirsiniz.
