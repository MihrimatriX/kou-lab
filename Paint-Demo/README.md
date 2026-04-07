# 🎨 Paint Demo - C++ Grafik Uygulaması

Bu proje, C++ programlama dili kullanılarak geliştirilmiş basit bir Paint uygulamasıdır. Windows Graphics API (GDI32) ve özel WinBGIm benzeri grafik kütüphanesi kullanılarak oluşturulmuştur.

## ✨ Özellikler

- **Çizim Araçları**: Kalem, çizgi, dikdörtgen, daire, üçgen
- **Silgi**: Çizimleri silme özelliği
- **Renk Seçimi**: 16 farklı renk seçeneği
- **Çizgi Kalınlığı**: Ayarlanabilir çizgi kalınlığı
- **Dosya İşlemleri**: Çizimleri BMP formatında kaydetme ve yükleme
- **Arayüz**: Kullanıcı dostu grafik arayüz

## 🛠️ Teknolojiler

- **C++** (MinGW-W64 GCC 15.2.0)
- **Windows Graphics API** (GDI32)
- **Custom Graphics Library** (WinBGIm benzeri)
- **Bitmap Image Library** (bitmap_image.hpp)

## 📋 Gereksinimler

- Windows işletim sistemi
- MinGW-W64 derleyicisi
- GDI32 kütüphanesi

## 🚀 Kurulum ve Çalıştırma

### 1. MinGW Kurulumu
```bash
# Winget ile MinGW kurulumu
winget install BrechtSanders.WinLibs.POSIX.UCRT
```

### 2. Projeyi Derleme
```bash
# Proje dizinine gidin
cd Paint-Demo

# Projeyi derleyin
g++ -I./winbgim -o paint.exe main.cpp winbgim/graphics.cpp -lgdi32
```

### 3. Uygulamayı Çalıştırma
```bash
# Uygulamayı başlatın
./paint.exe
```

## 🎮 Kullanım

### Arayüz Bölümleri
- **Sol Üst (0-100px)**: Araç çubuğu
- **Alt Kısım (100-600px)**: Çizim alanı

### Araçlar
1. **Kaydet** (Sol üst): Çizimi BMP olarak kaydet
2. **Yükle** (İkinci): Kaydedilmiş çizimi yükle
3. **Kalem** (Üçüncü): Serbest çizim
4. **Çizgi** (Dördüncü): Düz çizgi çizme
5. **Daire** (Beşinci): Daire çizme
6. **Dikdörtgen** (Altıncı): Dikdörtgen çizme
7. **Üçgen** (Yedinci): Üçgen çizme
8. **Silgi** (Sekizinci): Çizimleri silme
9. **Temizle** (Dokuzuncu): Tüm çizim alanını temizle
10. **Çizgi Kalınlığı** (Sağ üst): Çizgi kalınlığını artır/azalt

### Renk Seçimi
- **Renk Paleti**: Arayüzün alt kısmında bulunan renk kutusuna çift tıklayarak renk seçin
- **Mevcut Renkler**: Siyah, Mavi, Yeşil, Cyan, Kırmızı, Magenta, Kahverengi, Gri tonları, Beyaz

## 📁 Proje Yapısı

```
Paint-Demo/
├── main.cpp              # Ana program dosyası
├── bitmap_image.hpp      # BMP dosya işlemleri kütüphanesi
├── winbgim/              # Grafik kütüphanesi
│   ├── graphics.h        # Grafik fonksiyonları header
│   └── graphics.cpp      # Grafik fonksiyonları implementasyonu
├── *.bmp                 # Arayüz ve arka plan resimleri
├── *.txt                 # Geçici dosyalar
└── README.md             # Bu dosya
```

## 🎯 Özellik Detayları

### Çizim Araçları
- **Kalem**: Mouse ile sürükleyerek serbest çizim
- **Çizgi**: İki nokta arasında düz çizgi
- **Daire**: Merkez nokta ve yarıçap ile daire
- **Dikdörtgen**: Köşe noktaları ile dikdörtgen
- **Üçgen**: Üç nokta ile üçgen

### Dosya İşlemleri
- **Kaydetme**: Çizim alanındaki tüm pikselleri BMP formatında kaydeder
- **Yükleme**: Daha önce kaydedilmiş çizimi yükler
- **Geçici Dosya**: `ekrangoruntusu.txt` dosyasında piksel verilerini saklar

## 🔧 Geliştirme Notları

### Graphics Kütüphanesi
Proje, WinBGIm benzeri özel bir grafik kütüphanesi kullanır:
- Windows GDI32 API'sini sarmalayan fonksiyonlar
- Mouse olayları için Windows mesaj sistemi
- Bitmap dosya okuma/yazma desteği

### Renk Sistemi
- 16 renk sabiti tanımlanmıştır
- RGB değerleri Windows COLORREF formatına dönüştürülür
- BMP kaydetme sırasında renk eşleştirmesi yapılır

## 🐛 Bilinen Sorunlar

- Çok hızlı mouse hareketlerinde çizgi kesintileri olabilir
- Büyük dosyalar yüklenirken gecikme yaşanabilir
- Sadece Windows işletim sisteminde çalışır

## 📝 Lisans

Bu proje eğitim amaçlı geliştirilmiştir. Ticari kullanım için lisans kontrolü yapılmalıdır.

## 👥 Geliştiriciler

- **Mehmet Samet YILDIZ**
- **Adem YILMAZ**

## 📞 İletişim

Proje hakkında sorularınız için GitHub Issues bölümünü kullanabilirsiniz.

---

**Not**: Bu uygulama Yazılım Laboratuvarı dersi kapsamında geliştirilmiştir.