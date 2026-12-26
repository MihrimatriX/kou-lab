# YazLab 1-2 – Asansör Simülasyonu (Java)

AVM asansörlerinin kat, kuyruk ve yoğunluklara göre dinamik olarak yönetildiği çok thread'li Java simülasyon uygulaması.

## 📋 Özellikler

- **5 Katlı AVM Simülasyonu**: Zemin kat (0) ve 4 üst kat (1-4)
- **Dinamik Asansör Yönetimi**: Bekleyen müşteri sayısına göre otomatik asansör açma/kapama
- **Gerçek Zamanlı Görsel Arayüz**: Swing tabanlı GUI ile anlık durum takibi
- **Çok Thread'li Yapı**: 
  - Giriş Thread'i: Yeni müşteriler üretir
  - Çıkış Thread'i: Müşterilerin çıkışını simüle eder
  - Kontrol Thread'i: Asansör sayısını optimize eder
  - Asansör Thread'leri: Her asansör bağımsız thread'de çalışır
  - Arayüz: Durumu görselleştirir

## 🏗️ Proje Yapısı

```
src/
├── mantik/              # İş mantığı paketi
│   ├── AVM.java         # Ana AVM sınıfı (katlar ve asansörler)
│   ├── Asansor.java     # Asansör thread sınıfı
│   ├── Kat.java         # Kat yönetimi
│   ├── Musteri.java     # Müşteri modeli
│   ├── Giris.java       # Müşteri giriş thread'i
│   ├── Cikis.java       # Müşteri çıkış thread'i
│   ├── Kontrol.java     # Asansör kontrol thread'i
│   └── Main.java        # Ana giriş noktası
└── arayuz/              # Kullanıcı arayüzü paketi
    └── Arayuz.java      # Swing GUI sınıfı
```

## 🔧 Gereksinimler

- **Java**: JDK 17 veya üzeri
- **Maven**: 3.x (proje derleme için)

## 🚀 Kurulum ve Çalıştırma

### Windows exe

`RUN.bat` hazır `dist\YazLab-Asansor-Thread\YazLabAsansor.exe` dosyasını açar, yoksa önce üretir. Elle üretmek için depo kökünde:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\build-java.ps1 -Project YazLab-Asansor-Thread
```

Java çalışma ortamı pakete dahildir; başka bilgisayara taşırken `dist\YazLab-Asansor-Thread` klasörünün tamamını kopyalayın.

### 1. Projeyi Derleme

```bash
cd YazLab-Asansor-Thread
mvn clean compile
```

veya test atlayarak paketleme:

```bash
mvn clean package -DskipTests
```

### 2. Uygulamayı Çalıştırma

#### Seçenek 1: Maven ile
```bash
mvn exec:java -Dexec.mainClass="mantik.Main"
```

#### Seçenek 2: Java ile
```bash
java -cp target/classes mantik.Main
```

#### Seçenek 3: Arayüz ile başlatmak için
```bash
java -cp target/classes arayuz.Arayuz
```

**Not**: Arayüz otomatik olarak Main.java içinden başlatılır.

## 📊 Kullanım

Uygulama başlatıldığında bir GUI penceresi açılır ve şunları gösterir:

### Asansör Bilgileri
- **Çalışıyor**: Asansörün aktif durumu (Yeşil: Aktif, Kırmızı: Pasif)
- **Olduğu Kat**: Asansörün bulunduğu kat
- **Hedef Kat**: Gitmek istediği kat
- **Yön**: Yukarı veya aşağı
- **İçindeki Kişi Sayısı**: Anlık yolcu sayısı
- **Kat Dağılımı**: Her kat için kaç yolcu bekliyor

### Kat Bilgileri
- Her kat için:
  - **Kattaki Kişi Sayısı**: Katın toplam nüfusu
  - **Bekleyen Kişi Sayısı**: Asansör bekleyenler
  - **Hedef Dağılımı**: Her hedef kata kaç kişi gidecek

### Toplam Bekleyen Sayısı
Tüm katlardaki bekleyen müşteri toplamı

## ⚙️ Sistem Mantığı

### Asansör Hareketi
- Asansörler zemin kat (0) ve en üst kat (4) arasında sürekli gidip gelir
- Her kat değişiminde 200ms bekleme süresi vardır
- Her katta:
  - Asansördeki yolcular indirilir (hedef katta ise)
  - Kattan yolcu alınır (kapasite 10 kişi)

### Asansör Yönetimi
- **Bekleyen kişi sayısı > 20**: Yeni asansör açılır (maksimum 5)
- **Bekleyen kişi sayısı < 10**: Fazla asansör kapatılır (en az 1 asansör çalışır)

### Müşteri Giriş/Çıkış
- **Giriş**: Her 500ms'de 1-10 kişi giriş yapar (hedef kat: 1-4)
- **Çıkış**: Her 1000ms'de 1-5 kişi çıkış yapar (rastgele kattan)

## 🔒 Thread Safety

Uygulama thread-safe çalışacak şekilde tasarlanmıştır:
- `synchronized` bloklar kritik bölgeleri korur
- `volatile` değişkenler thread'ler arası görünürlüğü garanti eder
- `LinkedList` ve `ArrayList` yapıları senkronize erişimle korunur

## 📝 Notlar

- Asansör kapasitesi: 10 kişi
- Toplam asansör sayısı: 5 (1'i her zaman aktif)
- Kat sayısı: 5 (0-4)
- Görsel güncelleme: Her 50ms'de bir

## 🐛 Sorun Giderme

Eğer uygulama çalışmazsa:

1. Java versiyonunu kontrol edin:
   ```bash
   java -version
   ```

2. Maven yüklü mü kontrol edin:
   ```bash
   mvn -version
   ```

3. Projeyi temizleyip yeniden derleyin:
   ```bash
   mvn clean compile
   ```

4. Eğer "package does not exist" hatası alırsanız, önce derleyin:
   ```bash
   mvn compile
   ```

## 📄 Lisans

Bu proje eğitim amaçlı geliştirilmiştir.

## 👨‍💻 Geliştirme

Projeyi geliştirmek için:

1. IDE'de projeyi açın (IntelliJ IDEA, Eclipse, VS Code)
2. Maven bağımlılıklarını yükleyin
3. Kod değişikliklerini yapın
4. Test edin ve derleyin

---

**Not**: Bu simülasyon gerçek zamanlı bir asansör sistemini modellemektedir. Sistem sürekli çalışır ve pencereyi kapatana kadar devam eder.
