# Kavşak Trafik Simülasyonu (Prolab1-Kavsak)

Bu proje, bir kavşak trafik simülasyonu uygulamasıdır. WinBGI grafik kütüphanesi kullanılarak geliştirilmiştir ve Windows platformunda çalışmaktadır.

## 📋 İçindekiler

- [Özellikler](#özellikler)
- [Gereksinimler](#gereksinimler)
- [Kurulum](#kurulum)
- [Kullanım](#kullanım)
- [Proje Yapısı](#proje-yapısı)
- [Derleme](#derleme)

## ✨ Özellikler

- **İki Harita Seçeneği**: Kullanıcı iki farklı harita arasından seçim yapabilir
- **Giriş/Çıkış Noktaları**: Her harita için iki giriş ve iki çıkış noktası seçimi
- **Görsel Arayüz**: WinBGI grafik kütüphanesi ile görsel haritalar
- **Trafik Hesaplamaları**: Araç miktarları ve yol yoğunlukları hesaplama
- **Animasyonlu Gösterim**: Kavşak üzerinde animasyonlu gösterimler

## 🔧 Gereksinimler

- **İşletim Sistemi**: Windows (32-bit veya 64-bit)
- **Derleyici**: `RUN.bat` için gerekmez (llvm-mingw `.tools` altına iner); isteğe bağlı Visual Studio 2026 (v145)
- **C++ Standardı**: C++14 veya üzeri

## 📦 Kurulum

1. Projeyi klonlayın veya indirin:
```bash
git clone <repository-url>
cd kou-lab/Prolab1-Kavsak
```

2. Visual Studio ile `Prolab1.sln` dosyasını açın

3. Görüntü dosyalarının (`Yollar.jpg`, `Yol1.jpg`, `Yol2.jpg`, `SecT.JPG`) proje dizininde olduğundan emin olun

## 🚀 Kullanım

### Program Akışı

1. **Başlangıç Ekranı**: Program açıldığında hoş geldiniz mesajı gösterilir
2. **Harita Seçimi**: Kullanıcıdan 1 veya 2 seçeneği ile harita seçimi istenir
3. **Giriş Noktaları**: Seçilen harita için iki giriş noktası seçilir (T, X, Y, Z arasından)
4. **Çıkış Noktaları**: İki çıkış noktası seçilir (T, X, Y, Z arasından)
5. **Araç Miktarları**: Her giriş noktası için araç miktarı girilir
6. **Yoğunluk Bilgileri**: Yolların yoğunluk değerleri girilir

### Giriş Formatları

- **Harita Seçimi**: `1` veya `2`
- **Giriş/Çıkış Noktaları**: `T`, `X`, `Y`, veya `Z` (büyük harf)
- **Araç Miktarları**: Tam sayı değerler
- **Yoğunluk Değerleri**: Sayısal değerler

### Örnek Kullanım

```
Lutfen Harita Seciminizi Yapiniz :
Seciminiz : 1

Giris Yollarini Seciniz :
Birinci Giris : T
Ikinci Giris : X

Birinci Cikis : Y
Ikinci Cikis : Z

Girislerdeki Arac Miktarlarini Giriniz :
T : 50
X : 30
Y : 40
Z : 25

Yollarin Yogunluklarini Giriniz :
a : 10
b : 15
c : 12
d : 8
```

## 📁 Proje Yapısı

```
Prolab1-Kavsak/
├── main.cxx              # Ana program dosyası
├── graphics.h            # Grafik kütüphanesi başlık dosyası
├── winbgi.cxx            # WinBGI uygulama dosyası
├── winbgi.h              # WinBGI başlık dosyası
├── drawing.cxx           # Çizim fonksiyonları
├── text.cxx              # Metin işleme fonksiyonları
├── file.cxx              # Dosya işleme fonksiyonları
├── misc.cxx              # Yardımcı fonksiyonlar
├── mouse.cxx             # Fare işleme
├── palette.cxx           # Renk paleti
├── winthread.cxx         # Thread işlemleri
├── dibutil.cxx           # DIB (Device Independent Bitmap) yardımcıları
├── Yollar.jpg            # Ana harita görüntüsü
├── Yol1.jpg              # Harita 1 görüntüsü
├── Yol2.jpg              # Harita 2 görüntüsü
├── SecT.JPG              # Bölüm görüntüsü
├── bgi.vcxproj           # Visual Studio proje dosyası
└── Prolab1.sln           # Visual Studio solution dosyası
```

## 🔨 Derleme

### Tek Komutla (önerilen)

```powershell
powershell -ExecutionPolicy Bypass -File ..\scripts\build-native.ps1 -Project Prolab1-Kavsak
```

Çıktı: `dist\Prolab1-Kavsak\kavsak.exe` (resimler yanında). `RUN.bat` da aynı exe'yi açar.

### Visual Studio ile Derleme

1. Visual Studio'yu açın
2. `Prolab1.sln` dosyasını açın
3. `Debug` veya `Release` yapılandırması seçin
4. `Build > Build Solution` (Ctrl+Shift+B) ile derleyin
5. `Debug > Start Without Debugging` (Ctrl+F5) ile çalıştırın

### Komut Satırı ile Derleme

```powershell
# MSBuild ile derleme (Debug)
& "$env:ProgramFiles\Microsoft Visual Studio\18\Community\MSBuild\Current\Bin\MSBuild.exe" Prolab1.sln /p:Configuration=Debug /p:Platform=Win32

# Release derleme
& "$env:ProgramFiles\Microsoft Visual Studio\18\Community\MSBuild\Current\Bin\MSBuild.exe" Prolab1.sln /p:Configuration=Release /p:Platform=Win32
```

**Not**: Proje v145 toolset kullanır; daha eski Visual Studio'da **Retarget Projects** ile kendi sürümünüzü seçin.

## ▶️ Çalıştırma

### Executable Dosyası

Derleme işlemi tamamlandıktan sonra executable dosyası şu konumda oluşur:
- **Debug**: `Debug\Prolab I 1.Proje.exe`
- **Release**: `Release\Prolab I 1.Proje.exe`

### Çalıştırma Adımları

1. Executable dosyasının bulunduğu dizine (Debug veya Release) gidin
2. Görüntü dosyalarının (`Yollar.jpg`, `Yol1.jpg`, `Yol2.jpg`, `SecT.JPG`) aynı dizinde olduğundan emin olun
3. `Prolab I 1.Proje.exe` dosyasını çift tıklayarak çalıştırın

**Önemli**: 
- Program hem konsol penceresi hem de grafik penceresi açar. Her iki pencereyi de açık tutun.
- Görüntü dosyaları executable ile aynı dizinde olmalıdır. Debug/Release klasörlerine otomatik olarak kopyalanmıştır.

## 🐛 Bilinen Sorunlar

- Görüntü dosyaları program ile aynı dizinde olmalıdır
- Türkçe karakter desteği sınırlı olabilir (kodlama sorunları)
- Sadece Windows platformunda çalışmaktadır

## 📝 Notlar

- Program WinBGI kütüphanesine bağımlıdır (proje içinde dahil edilmiştir)
- Görüntü dosyaları JPEG formatındadır
- Program konsol ve grafik penceresi birlikte kullanmaktadır
---

**Not**: Program çalıştırıldığında görüntü dosyalarının executable ile aynı dizinde bulunması gerekmektedir.

