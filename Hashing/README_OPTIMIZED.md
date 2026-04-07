# Hash Tablosu Uygulaması - Optimize Edilmiş Versiyon

## Genel Bakış

Bu uygulama, çeşitli hash tablosu yöntemlerinin performans karşılaştırmasını yapar. Orijinal kod modern C++ standartlarına uyarlanmış ve optimize edilmiştir.

## Yapılan İyileştirmeler

### 1. Modern C++ Standartları
- **C++11 standartları** kullanıldı
- `std::vector` ve `std::string` kullanımı (bellek yönetimi iyileştirildi)
- `goto` ifadeleri kaldırıldı, modern kontrol yapıları kullanıldı
- RAII prensipleri uygulandı

### 2. Grafik Bağımlılıkları Kaldırıldı
- Eski BGI (Borland Graphics Interface) kütüphanesi kaldırıldı
- Konsol tabanlı görselleştirme eklendi
- Bar grafik ve performans tablosu konsolda gösteriliyor

### 3. Kod Optimizasyonu
- OOP (Object-Oriented Programming) yaklaşımı uygulandı
- Sınıflar ve namespace kullanımı
- Daha okunabilir ve bakımı kolay kod yapısı

### 4. Performans İyileştirmeleri
- Gereksiz sayaç artırımları optimize edildi
- Daha verimli veri yapıları kullanıldı
- Bellek yönetimi iyileştirildi

## Kullanılan Hash Yöntemleri

### Lineer Yoklama Yöntemleri
1. **Bölen Kalan (Division Method)**: `h(k) = k mod 631`
2. **Katlama (Folding)**: Numarayı 3'er 3'er katlayıp toplama
3. **Kare Ortası (Mid-Square)**: Numaranın karesinin ortasından 3 basamak alınır

### Ayrık Taşma Yöntemleri
1. **Bölen Kalan**: Ana alan (0-500), taşma alanı (501-899)
2. **Katlama**: Aynı hash fonksiyonları, taşma alanı kullanımı
3. **Kare Ortası**: Aynı hash fonksiyonları, taşma alanı kullanımı

### Lineer Arama
- Hash kullanmayan geleneksel lineer arama yöntemi (karşılaştırma için)

## Derleme ve Çalıştırma

### Windows (MinGW/MSYS2)

```bash
# Derleme
g++ -std=c++11 -O2 -Wall -o hashing_prolab prolab_optimized.cpp

# Veya batch dosyası ile
compile.bat

# Çalıştırma
.\hashing_prolab.exe
```

### Linux/Mac

```bash
# Makefile ile
make

# Veya direkt
g++ -std=c++11 -O2 -Wall -o hashing_prolab prolab_optimized.cpp
./hashing_prolab
```

## Çıktı Dosyaları

Program şu dosyaları oluşturur:

1. **Kayit.txt**: Ana kayıt dosyası (500 öğrenci)
2. **lineerYoklamaBolenKalan.txt**: Lineer yoklama bölen kalan sonuçları
3. **lineerYoklamaKatlama.txt**: Lineer yoklama katlama sonuçları
4. **lineerYoklamaKareOrtasi.txt**: Lineer yoklama kare ortası sonuçları
5. **ayrikTasmaBolenKalan.txt**: Ayrık taşma bölen kalan sonuçları
6. **ayrikTasmaKatlama.txt**: Ayrık taşma katlama sonuçları
7. **ayrikTasmaKareOrtasi.txt**: Ayrık taşma kare ortası sonuçları

## Performans Metrikleri

Program her yöntem için şu metrikleri hesaplar:
- **Kayıt adım sayısı**: Hash tablosuna kayıt yaparken toplam adım sayısı
- **Arama adım sayısı**: 500 kaydı ararken toplam adım sayısı
- **Toplam adım sayısı**: Kayıt + Arama

## Konsol Çıktısı

Program çalıştığında:
1. Her yöntem için kayıt ve arama işlemleri yapılır
2. Her yöntemin adım sayısı gösterilir
3. Son olarak tüm yöntemler performans tablosunda sıralanır
4. Bar grafik ile görsel karşılaştırma yapılır

## Kod Yapısı

```
prolab_optimized.cpp
├── Sabitler ve Global Değişkenler
├── HashFonksiyonlari (Static Sınıf)
│   ├── bolenKalan()
│   ├── katlama()
│   └── kareOrtasi()
├── Yardımcı Fonksiyonlar
│   ├── NumaraUret()
│   └── RasgeleIsimUret()
├── Hash Tablosu Sınıfları
│   ├── LineerYoklamaBolenKalan
│   ├── LineerYoklamaKatlama
│   ├── LineerYoklamaKareOrt
│   ├── AyrikTasmaBolenKalan
│   ├── AyrikTasmaKatlama
│   └── AyrikTasmaKareOrt
└── main()
```

## Notlar

- Program yaklaşık 500 öğrenci kaydı üzerinde çalışır
- Her yöntem için ayrı hash tablosu oluşturulur
- Performans karşılaştırması sonunda gösterilir
- Windows için `Sleep()` ve `system("cls")` kullanılır (Linux'ta değiştirilebilir)

## Sorun Giderme

### Derleme Hatası
- C++11 destekli bir derleyici kullandığınızdan emin olun
- Windows'ta MinGW veya MSYS2 önerilir

### Çalışma Zamanı Hatası
- Program çok sayıda kayıt işlediği için biraz zaman alabilir
- Çıktı dosyalarının yazma izni olduğundan emin olun

## Orijinal Kod ile Farklar

1. **Grafik**: BGI grafik kütüphanesi kaldırıldı, konsol tabanlı görselleştirme eklendi
2. **Bellek**: `char*` yerine `std::string` kullanılıyor
3. **Kontrol Akışı**: `goto` yerine `while` döngüleri
4. **Yapı**: Sınıflar ve modern C++ özellikleri
5. **Performans**: Daha verimli veri yapıları ve algoritmalar