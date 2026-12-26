# Matematik Çarkı – Lineer Cebir Araçları

Bu C programı, lineer cebirde kullanılan çeşitli matematiksel işlemleri rastgele seçerek gerçekleştiren bir araçtır. Program, rastgele bir işlem seçmek için bir "çark" mekanizması kullanır.

## Özellikler

Program aşağıdaki dört matematiksel işlemi destekler:

1. **Öz Değer Bulma (Eigenvalue)**: Bir matrisin özdeğerlerini hesaplar
   - 1x1, 2x2 ve 3x3 matrisler için desteklenir
   - Sonuçlar `ozdeger.txt` dosyasına kaydedilir

2. **Schur Teoremi**: Matrisin özdeğer karelerinin toplamı ile köşegen elemanlarının karelerinin toplamını karşılaştırır
   - Sonuçlar `schur.txt` dosyasına kaydedilir

3. **Öz Vektör Bulma (Eigenvector)**: Özdeğerlere karşılık gelen öz vektörleri hesaplar
   - 2x2 ve 3x3 matrisler için basit implementasyon

4. **Nilpotent Matris Kontrolü**: Rastgele oluşturulan bir matrisin nilpotent olup olmadığını kontrol eder
   - Matrisin kuvvetlerini (A², A³, ..., Aⁿ) hesaplar
   - Sonuçlar `nilpotent.txt` dosyasına kaydedilir

## Gereksinimler

- **Windows (önerilen)**: Visual Studio veya “Build Tools for Visual Studio” (C/C++ MSVC x64)
- **Linux/macOS / MinGW**: GCC veya Clang; `math.h` (`-lm` gerekebilir)

## Derleme ve Çalıştırma

### Windows (MSVC)

`RUN.bat` hazır exe'yi açar (`dist\Matematik-Carki\carki.exe`, yoksa önce derler). MSVC ile derlemek için `compile.bat`.

### Windows (MinGW / MSYS2) ve Linux / macOS

```bash
gcc -std=c99 -o carki main.c -lm
./carki
```

**Not**: GCC’de `-lm` matematik kütüphanesini bağlar. Matris boyutu en fazla 32 (`MC_MAX_N`).

## Kullanım

1. Program çalıştığında, çarkın kaç defa döneceğini sorar
2. Rastgele bir işlem seçilir (Öz Değer Bul, Schur Teoremi, Öz Vektör Bul, Nilpotent Matris)
3. Matris boyutunu (n) girmeniz istenir
4. Seçilen işleme göre:
   - **Öz Değer/Öz Vektör/Schur**: Matris elemanlarını manuel olarak girmeniz gerekir
   - **Nilpotent**: Program otomatik olarak rastgele bir matris oluşturur

## Örnek Kullanım

```
Cark kac defa donsun: 5
Cark donuyor
Rastgele sayiniz: 142
...
Secilen sayi: 2
Secilen islem:"Oz Vektor Bul"
Matris boyutu icin bir n sayisi giriniz: 2
[0][0]: 3
[0][1]: 1
[1][0]: 0
[1][1]: 2
```

## Çıktı Dosyaları

Program aşağıdaki dosyaları oluşturur/günceller:

- `ozdeger.txt`: Özdeğer hesaplamalarının sonuçları
- `schur.txt`: Schur teoremi sonuçları
- `nilpotent.txt`: Nilpotent matris kontrolü sonuçları

## Teknik Detaylar

### Öz Değer Hesaplama

- **1x1 Matris**: Direkt matris elemanı
- **2x2 Matris**: Karakteristik polinomun kökleri (kuadratik formül)
- **3x3 Matris**: Cardano metodu ile kübik denklemin kökleri

### Schur Teoremi

Schur teoremi, bir kare matrisin özdeğer karelerinin toplamının, köşegen elemanlarının karelerinin toplamına eşit veya daha büyük olduğunu belirtir.

### Nilpotent Matris

Bir matris A, eğer bir k pozitif tamsayısı için Aᵏ = 0 (sıfır matris) ise nilpotenttir. Program, A²'den Aⁿ'ye kadar kuvvetleri kontrol eder.

## Sınırlamalar

- Öz değer hesaplama sadece 1x1, 2x2 ve 3x3 matrisler için desteklenir
- Öz vektör hesaplama 2x2 ve 3x3 matrisler için basit bir implementasyondur
- Nilpotent kontrolü maksimum n iterasyon yapar
