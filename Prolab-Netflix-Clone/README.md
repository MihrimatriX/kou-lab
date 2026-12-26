# Netflix Clone - Film/Dizi Takip Uygulaması

Netflix benzeri bir film ve dizi takip uygulaması. Kullanıcılar kayıt olabilir, film/dizi izleyebilir, puan verebilir ve takip edebilirler.

## 🎬 Özellikler

- **Kullanıcı Yönetimi**: Kayıt olma ve giriş yapma
- **Film/Dizi Kataloğu**: Tüm içerikleri görüntüleme ve arama
- **İzleme Takibi**: İzlediğiniz içerikleri takip etme
- **Puanlama Sistemi**: İzlediğiniz içeriklere 0-10 arası puan verme
- **Tür Bazlı Arama**: Türlerine göre içerik arama
- **Öneri Sistemi**: Kayıt sırasında seçilen türlere göre içerik önerileri

## 🛠️ Teknolojiler

- **Java 17+**: Programlama dili
- **Java Swing**: GUI framework
- **MS Access**: Veritabanı (UCanAccess 5.5 ile; Access kurulu olması gerekmez)
- **Maven**: Bağımlılık yönetimi

## 📋 Gereksinimler

- Exe için ek kurulum gerekmez (Java pakete gömülüdür)
- Kaynaktan derlemek için JDK 17 veya üzeri ve Maven 3.6+

## 🚀 Kurulum

### 1. Projeyi İndirin

```bash
git clone <repository-url>
cd Prolab-Netflix-Clone
```

### 2. Maven Bağımlılıklarını Yükleyin

```bash
mvn clean install
```

Bu komut tüm bağımlılıkları indirecek ve projeyi derleyecektir.

### 3. Veritabanı

Uygulama ilk çalıştırıldığında otomatik olarak `data/netflix_db.accdb` dosyasını oluşturacak ve gerekli tabloları hazırlayacaktır. Eğer `data` klasörü yoksa otomatik oluşturulur.

## 💻 Çalıştırma

### Exe

```powershell
# depo kökünde; çıktı: dist\Prolab-Netflix-Clone\NetflixClone.exe
.\scripts\build-java.ps1 -Project Prolab-Netflix-Clone
```

Veritabanı exe'nin yanındaki `data` klasöründe oluşturulur.

### Maven ile Çalıştırma

```bash
mvn exec:java
```

veya

```bash
mvn exec:java -Dexec.mainClass="prolab3.AnaSayfa"
```

### JAR Dosyası Oluşturup Çalıştırma

```bash
# JAR dosyası oluştur
mvn clean package

# Çalıştır
java -jar target/netflix-clone-1.0.0.jar
```

**Not**: UCanAccess ve bağımlılıklar JAR içine dahil edilmediği için, JAR çalıştırılırken classpath'e tüm bağımlılıklar eklenmelidir.

### IDE ile Çalıştırma

1. Projeyi IDE'nize (IntelliJ IDEA, Eclipse, NetBeans) import edin
2. `prolab3.AnaSayfa` sınıfını main class olarak çalıştırın
3. IDE otomatik olarak Maven bağımlılıklarını yükleyecektir

## 📖 Kullanım

### Kayıt Olma

1. Uygulamayı başlattığınızda ana sayfa açılır
2. "Kayıt Ol" butonuna tıklayın
3. İsim, email, parola ve doğum tarihi bilgilerinizi girin
4. İlginizi çeken türleri seçin (3 türe kadar seçebilirsiniz)
5. "Kayıt Ol" butonuna tıklayın
6. Kayıt sonrası seçtiğiniz türlere göre öneriler gösterilir

### Giriş Yapma

1. Ana sayfada "Giriş Yap" butonuna tıklayın
2. Email ve parolanızı girin
3. Giriş yaptıktan sonra menü ekranına yönlendirilirsiniz

### İçerik İzleme

1. Menü ekranında "TÜM İÇERİKLER" tablosunda içeriklere tıklayarak izleyebilirsiniz
2. İlk kez izliyorsanız otomatik olarak kaydedilir
3. Dizi izliyorsanız bölüm numarası otomatik artar
4. Tüm bölümleri izlediyseniz puan verebilirsiniz

### Puanlama

1. İzlediğiniz bir içeriğe puan vermek için:
   - Program ID'sini girin
   - "PUANLA!" butonuna tıklayın
   - 0-10 arası bir değer girin

### Arama

- **Dizi/Film Ara**: İçerik adına göre arama yapar
- **Tür Ara**: Tür adına göre arama yapar (örn: "Drama", "Aksiyon")
- **Yenile**: Tüm içerikleri tekrar listeler

## 🗄️ Veritabanı Yapısı

### Tablolar

- **kullanici**: Kullanıcı bilgileri (id, isim, email, parola, dogumTarihi)
- **program**: Film/Dizi bilgileri (id, adi, tipi, uzunluk, bolum)
- **tur**: İçerik türleri (id, adi)
- **programtur**: Program-Tür ilişki tablosu (çoktan çoğa)
- **kullaniciprogram**: Kullanıcı-Program ilişki tablosu (izleme takibi ve puanlama)

## 🎯 Örnek Kullanıcılar ve İçerikler

Uygulama ilk çalıştırıldığında örnek içerikler otomatik eklenir:

**Filmler:**
- Inception (Bilim Kurgu, Aksiyon, Gerilim)
- The Matrix (Bilim Kurgu, Aksiyon)
- Interstellar (Bilim Kurgu, Drama)

**Diziler:**
- Breaking Bad (Drama, Gerilim) - 62 bölüm
- Game of Thrones (Drama, Fantastik, Macera) - 73 bölüm
- Stranger Things (Bilim Kurgu, Gerilim, Drama) - 34 bölüm

**Türler:**
- Aksiyon, Bilim Kurgu, Anime, Belgesel, Bilim ve Doğa, Çocuk ve Aile, Drama, Fantastik Yapımlar, Macera, Korku, Komedi, Gerilim, Romantik, Reality Program

## 🔧 Geliştirme

### Proje Yapısı

```
Prolab-Netflix-Clone/
├── src/
│   └── main/
│       └── java/
│           └── prolab3/
│               ├── AnaSayfa.java          # Ana sayfa (giriş/kayıt seçimi)
│               ├── GirisSayfa.java        # Giriş sayfası
│               ├── KayitSayfa.java        # Kayıt sayfası
│               ├── Menu.java              # Ana menü (içerik listesi)
│               ├── Baglanti.java          # Veritabanı bağlantı sınıfı
│               ├── PasswordHash.java      # Parola özetleme (PBKDF2)
│               └── DatabaseInitializer.java # Veritabanı başlatma
├── data/                      # Veritabanı dosyası (otomatik oluşturulur)
├── pom.xml                    # Maven yapılandırması
└── README.md                  # Bu dosya
```

### Kod Stili

- Java kodlama standartlarına uygun
- Türkçe değişken ve metod isimleri kullanılmış
- Swing GUI bileşenleri NetBeans Form Editor ile oluşturulmuş

### Derleme

```bash
# Temizle ve derle
mvn clean compile

# Test et (varsa)
mvn test

# Paketle
mvn package
```

## ⚠️ Bilinen Sorunlar ve Çözümler

### MS Access Veritabanı

- Veritabanı dosyası kilitlenirse uygulama çalışmayabilir (Access dosyasını kapatın)
- Veritabanı dosyası `data/netflix_db.accdb` konumunda oluşturulur

### Bağımlılık Sorunları

- Eğer UCanAccess bağımlılığı indirilemezse, Maven'in internet bağlantısı olduğundan emin olun
- Maven repository erişim sorunlarında, Maven ayarlarınızı kontrol edin

### SQL Sorgu Hataları

- MS Access'te `LIMIT` yerine `TOP` kullanılır (kodda düzeltildi)
- Bazı SQL fonksiyonları Access'te farklı çalışabilir

## 🐛 Hata Ayıklama

### Veritabanı Bağlantı Hatası

Eğer veritabanı bağlantısı kurulamıyorsa:

1. `data` klasörünün yazma izni olduğundan emin olun
2. MS Access dosyasının başka bir program tarafından açılmadığından emin olun
3. UCanAccess kütüphanesinin doğru yüklendiğini kontrol edin

### Uygulama Başlamıyor

1. Java versiyonunuzun 17 veya üzeri olduğunu kontrol edin: `java -version`
2. Maven'in doğru yüklendiğini kontrol edin: `mvn -version`
3. Bağımlılıkların yüklendiğini kontrol edin: `mvn dependency:resolve`

## 📝 Lisans

Bu proje eğitim amaçlı geliştirilmiştir.

## 👥 Yazarlar

- Taha (Orijinal geliştirici)

## 🔄 Güncellemeler

### v1.0.1
- pom.xml'deki sourceDirectory düzeltildi
- SQL sorgularında LIMIT yerine TOP kullanımı (MS Access uyumluluğu)
- README dokümantasyonu güncellendi

### v1.0.0
- İlk stabil sürüm
- Otomatik veritabanı başlatma
- Maven desteği eklendi
- README dokümantasyonu

## 📞 Destek

Sorun yaşarsanız veya sorularınız varsa, lütfen bir issue oluşturun.
