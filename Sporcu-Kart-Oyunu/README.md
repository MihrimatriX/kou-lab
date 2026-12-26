# Sporcu Kart Oyunu 🎮⚽🏀

JavaFX ile geliştirilmiş futbolcu ve basketbolcu kartlarıyla puan kazanma temalı interaktif kart oyunu.

## 📋 İçindekiler

- [Proje Hakkında](#proje-hakkında)
- [Özellikler](#özellikler)
- [Gereksinimler](#gereksinimler)
- [Kurulum](#kurulum)
- [Çalıştırma](#çalıştırma)
- [Oyun Kuralları](#oyun-kuralları)
- [Proje Yapısı](#proje-yapısı)
- [Geliştirme](#geliştirme)

## 🎯 Proje Hakkında

Bu proje, kullanıcının bilgisayara karşı futbolcu ve basketbolcu kartlarıyla oynadığı bir kart oyunudur. Her oyuncu 8 karta sahiptir (4 futbolcu, 4 basketbolcu) ve rastgele seçilen özelliklere göre kartlar karşılaştırılır. Daha yüksek puana sahip kart kazanır ve oyuncu puan kazanır.

## ✨ Özellikler

- 🎴 8 futbolcu ve 8 basketbolcu kartı
- 🎲 Rastgele özellik karşılaştırması
- 🎯 Her turda +5 puan kazanma sistemi
- 🖼️ Görsel kart arayüzü
- 💻 Bilgisayar rakip ile oynama
- 📊 Anlık skor takibi

### Futbolcu Kartları Özellikleri
- **Penaltı**: Penaltı atışı puanı
- **Kaleci Karşı Karşıya**: Kaleciyle karşılaşma puanı
- **Serbest Vuruş**: Serbest vuruş puanı

### Basketbolcu Kartları Özellikleri
- **İkilik**: 2 sayılık atış puanı
- **Üçlük**: 3 sayılık atış puanı
- **Serbest Atış**: Serbest atış puanı

## 📦 Gereksinimler

- **Exe**: ek kurulum gerekmez (Java ve JavaFX pakete gömülüdür)
- **Kaynaktan derleme**: JDK 25 ve Maven 3.6+ (JavaFX 27, Maven ile otomatik indirilir)

### Kontrol Etme

```bash
# Java versiyonunu kontrol edin
java -version

# Maven versiyonunu kontrol edin (opsiyonel)
mvn -version
```

## 🚀 Kurulum

### 1. Projeyi İndirin

```bash
git clone <repository-url>
cd Sporcu-Kart-Oyunu
```

### 2. Maven Bağımlılıklarını İndirin

```bash
mvn clean install
```

Bu komut:
- JavaFX bağımlılıklarını otomatik indirir
- Projeyi derler
- Tüm bağımlılıkları yükler

## ▶️ Çalıştırma

### Exe

```powershell
# depo kökünde; çıktı: dist\Sporcu-Kart-Oyunu\SporcuKartOyunu.exe
.\scripts\build-java.ps1 -Project Sporcu-Kart-Oyunu
```

### Yöntem 1: Maven ile Çalıştırma

```bash
mvn javafx:run
```

### Yöntem 2: IDE ile Çalıştırma

1. **IntelliJ IDEA / Eclipse / NetBeans** gibi bir IDE'de projeyi açın
2. Maven projesi olarak import edin
3. `src/oyun/Oyun.java` dosyasını bulun
4. `main` metodunu çalıştırın

### Yöntem 3: JAR Dosyası Oluşturma ve Çalıştırma

```bash
# JAR dosyası oluştur
mvn clean package

# JAR dosyasını çalıştır (JavaFX modül yolu ile)
java --module-path <javafx-sdk-path>/lib --add-modules javafx.controls,javafx.fxml -jar target/sporcu-kart-oyunu-1.0.0.jar
```

**Not**: JavaFX için modül yolu gereklidir. Maven ile çalıştırma en kolay yöntemdir.

## 🎮 Oyun Kuralları

1. **Kart Dağıtma**: 
   - "Kart Dağıt" butonuna tıklayın
   - Her oyuncu 8 kart alır (4 futbolcu + 4 basketbolcu)

2. **Kart Seçme**:
   - Oyuncu kartlarından birine tıklayın
   - Bilgisayar otomatik olarak bir kart seçer

3. **Karşılaştırma**:
   - "KARŞILAŞTIR" butonuna tıklayın
   - Rastgele bir özellik seçilir ve karşılaştırma yapılır
   - Daha yüksek puana sahip kart kazanır

4. **Puan Sistemi**:
   - Kazanan taraf +5 puan alır
   - Berabere durumunda kartlar geri verilir
   - 8 kart bitince oyun sona erer

5. **Kazanma**:
   - En yüksek puana sahip oyuncu kazanır
   - Berabere durumunda özel mesaj gösterilir

## 📁 Proje Yapısı

```
Sporcu-Kart-Oyunu/
├── src/
│   ├── oyun/
│   │   ├── Oyun.java              # Ana uygulama sınıfı
│   │   ├── OyunController.java    # FXML controller
│   │   ├── OyunPencere.fxml       # UI tanım dosyası
│   │   └── Test.java              # Test ve kart oluşturma
│   ├── siniflar/
│   │   ├── Sporcu.java            # Temel sporcu sınıfı
│   │   ├── Futbolcu.java          # Futbolcu sınıfı
│   │   ├── Basketbolcu.java       # Basketbolcu sınıfı
│   │   ├── Oyuncu.java            # Oyuncu temel sınıfı
│   │   ├── Kullanici.java         # Kullanıcı sınıfı
│   │   └── Bilgisayar.java        # Bilgisayar sınıfı
│   └── texture/
│       ├── oyuncu_resimler/       # Kart resimleri
│       └── *.jpg, *.png           # UI resimleri
├── pom.xml                        # Maven konfigürasyonu
└── README.md                      # Bu dosya
```

## 🔧 Geliştirme

### Projeyi Geliştirmek İçin

1. Projeyi bir IDE'de açın
2. Maven bağımlılıklarını güncelleyin (`pom.xml`)
3. Kod değişikliklerini yapın
4. Test edin: `mvn javafx:run`

### Yeni Kart Ekleme

1. `Test.java` dosyasını açın
2. Yeni `Futbolcu` veya `Basketbolcu` nesnesi oluşturun
3. İlgili listeye ekleyin (`futbolKartlari` veya `basketKartlari`)
4. Resim dosyasını `src/texture/oyuncu_resimler/` klasörüne ekleyin

### Hata Ayıklama

- Console logları kontrol edin (kart dağıtımı ve karşılaştırma sonuçları)
- FXML dosyasındaki `fx:id` değerlerinin `OyunController.java` ile eşleştiğinden emin olun
- Resim dosyalarının doğru yolda olduğunu kontrol edin

## 🐛 Bilinen Sorunlar

- Kartların kullanım durumu takibi bazı durumlarda sorun çıkarabilir
- Berabere durumunda kart geri verme mekanizması geliştirilebilir