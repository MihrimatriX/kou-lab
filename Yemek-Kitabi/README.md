# 🍳 Yemek Kitabı Uygulaması

JavaFX ile geliştirilmiş, SQLite veritabanı kullanan yemek tarifi yönetim uygulaması.

## ✨ Özellikler

- **Tarif Yönetimi**: Ekleme, düzenleme, silme ve arama
- **Malzeme Yönetimi**: Stok takibi ve maliyet hesaplama
- **Stok Kontrolü**: Malzeme yeterliliği (yeşil/kırmızı renk kodlaması)
- **Arama**: Tarif adı ve malzeme bazında arama
- **Kategoriler**: Tarifleri kategorilere göre organize etme

## 🚀 Hızlı Başlangıç

### Gereksinimler
- **Java 17+** (JDK 17 veya üzeri)
- **Maven 3.6+** (Proje içinde Maven Wrapper dahildir)

### Kurulum ve Çalıştırma

#### Yöntem 1: Maven Wrapper ile (Önerilen)
```bash
# Windows
.\mvnw.cmd clean compile
.\mvnw.cmd javafx:run

# Linux/Mac  
./mvnw clean compile
./mvnw javafx:run
```

#### Yöntem 2: IDE ile
1. Projeyi IDE'nize import edin (IntelliJ IDEA, Eclipse, VS Code vb.)
2. `com.yazlab.TarifUygulamasi` sınıfını bulun
3. Run/Debug olarak çalıştırın

#### Yöntem 3: JAR Dosyası Oluşturma
```bash
# JAR oluştur
mvn clean package

# JAR çalıştır (JavaFX modülü gerektirir)
java --module-path <javafx-path> --add-modules javafx.controls,javafx.fxml -cp target/yazlab-1.0-SNAPSHOT.jar com.yazlab.TarifUygulamasi
```

## 📁 Proje Yapısı

```
src/main/java/com/yazlab/
├── TarifUygulamasi.java          # Ana uygulama
├── MainController.java           # Ana ekran kontrolcüsü
├── AddIngredientController.java  # Malzeme ekleme
├── RecipeDetailController.java   # Tarif detayları
├── Recipe.java                   # Tarif modeli
├── Ingredient.java               # Malzeme modeli
├── RecipeIngredient.java         # Tarif-Malzeme ilişkisi
└── DbConnection.java             # Veritabanı bağlantısı
```

## 🗄️ Veritabanı

- **SQLite**: Otomatik oluşturulan `yemek_kitabi.db` dosyası
- **Tablolar**: Tarifler, Malzemeler, TarifMalzeme
- **Örnek Veriler**: İlk çalıştırmada otomatik eklenir

## 🎯 Kullanım

### Tarif Ekleme
1. Sol panelde tarif bilgilerini girin
2. Malzeme seçin ve miktar belirleyin
3. "Tarif Kaydet" butonuna tıklayın

### Malzeme Ekleme
1. "Malzeme Ekle" butonuna tıklayın
2. Malzeme bilgilerini girin
3. "Kaydet" butonuna tıklayın

### Tarif Arama
- Üst kısımdaki arama kutusuna yazın
- Enter tuşuna basın

### Tarif Detayları
- Tabloda bir tarife çift tıklayın
- Tarif bilgileri, malzemeler ve toplam maliyet görüntülenir

### Stok Durumu
- **Yeşil satır**: Tarif için yeterli malzeme mevcut
- **Kırmızı satır**: Tarif için yeterli malzeme yok

## 🔧 Teknik Detaylar

### Kullanılan Teknolojiler
- **JavaFX 17.0.6**: Modern UI framework
- **SQLite JDBC 3.44.1.0**: Hafif ve güvenilir veritabanı
- **Maven**: Bağımlılık yönetimi ve build aracı
- **Java 17**: Module system ve modern Java özellikleri
- **ControlsFX 11.2.1**: Gelişmiş UI kontrolleri

### Mimari
- **MVC Pattern**: Controller, Model ve View ayrımı
- **DAO Pattern**: Veritabanı işlemleri için DbConnection sınıfı
- **Observer Pattern**: JavaFX ObservableList kullanımı

## 🐛 Sorun Giderme

### JAVA_HOME Hatası
```bash
# Windows
set JAVA_HOME=C:\Program Files\Java\jdk-17

# Linux/Mac
export JAVA_HOME=/path/to/java17
```

### Veritabanı Hatası
- `yemek_kitabi.db` dosyasını silin ve yeniden başlatın

### JavaFX Hatası
- Java 17+ kullandığınızdan emin olun
- JavaFX modüllerinin classpath'te olduğundan emin olun
- Module path ayarlarını kontrol edin

### Compile Hatası
```bash
# Temiz build için
mvn clean compile

# Bağımlılıkları kontrol et
mvn dependency:tree
```

### Veritabanı Bağlantı Hatası
- `yemek_kitabi.db` dosyasının yazılabilir olduğundan emin olun
- SQLite JDBC sürücüsünün doğru yüklendiğini kontrol edin

## 📝 Notlar

- Veritabanı dosyası (`yemek_kitabi.db`) proje kök dizininde otomatik oluşturulur
- İlk çalıştırmada örnek tarifler ve malzemeler otomatik eklenir
- Tüm veriler SQLite veritabanında saklanır (taşınabilir)

---

**Versiyon**: 2.0 (Optimized)  
**Geliştirici**: YAZLAB Projesi  
**Lisans**: MIT (varsayılan) 