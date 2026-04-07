# Huffman-Deflate Sıkıştırma Algoritması

Bu proje, **LZ77** ve **Huffman** kodlama algoritmalarını birleştirerek **Deflate** algoritmasını uygulayan bir C++ uygulamasıdır.

## 📋 İçindekiler

- [Özellikler](#özellikler)
- [Algoritmalar](#algoritmalar)
- [Kurulum](#kurulum)
- [Kullanım](#kullanım)
- [Proje Yapısı](#proje-yapısı)
- [Teknik Detaylar](#teknik-detaylar)
- [Örnekler](#örnekler)

## ✨ Özellikler

- **LZ77 Sıkıştırma**: Sliding window algoritması ile tekrarlanan dizileri bulur
- **Huffman Kodlama**: Sabit ve değişken uzunlukta Huffman kodları üretir
- **Adaptif Deflate**: En verimli sıkıştırma yöntemini otomatik seçer
- **Block Tabanlı İşleme**: Verileri bloklar halinde işleyerek optimizasyon sağlar
- **Performans Optimizasyonu**: Sıkıştırma oranını hesaplayarak en iyi yöntemi seçer

## 🔧 Algoritmalar

### 1. LZ77 (Lempel-Ziv 77)
- **Amaç**: Tekrarlanan karakter dizilerini referans ile değiştirir
- **Çalışma Prensibi**: 
  - Bir arama tamponu (search buffer) içinde eşleşme arar
  - Eşleşme bulunursa: `(offset, length, next_char)` formatında saklar
  - Eşleşme bulunamazsa: `(0, 0, char)` formatında saklar

### 2. Huffman Kodlama
- **Fixed Huffman**: Sabit uzunlukta kodlar (tüm karakterler için aynı bit sayısı)
- **Variable Huffman**: Değişken uzunlukta kodlar (sıklığa göre optimize edilmiş)
- Algoritma, hangisinin daha verimli olduğunu hesaplayarak seçim yapar

### 3. Deflate Algoritması
1. Metni LZ77 ile sıkıştırır
2. LZ77 çıktısını bloklara böler
3. Her blok için Huffman kodlama yapar (Fixed veya Variable)
4. Sıkıştırma oranını hesaplar ve en iyisini seçer
5. Sonuçları dosyaya yazar

## 📦 Kurulum

### Gereksinimler
- C++11 veya üzeri destekleyen derleyici (g++, clang++, MSVC)
- Make (isteğe bağlı)

### Windows

```bash
# build.bat dosyasını çalıştırın
build.bat

# Veya manuel derleme:
g++ -std=c++11 -Wall -Wextra -O2 -Isrc -c src/main.cpp -o src/main.o
g++ -std=c++11 -Wall -Wextra -O2 -Isrc -c src/deflate.cpp -o src/deflate.o
g++ -std=c++11 -Wall -Wextra -O2 -Isrc -c src/huffman.cpp -o src/huffman.o
g++ -std=c++11 -Wall -Wextra -O2 -Isrc -c src/fixedhuffman.cpp -o src/fixedhuffman.o
g++ -std=c++11 -Wall -Wextra -O2 -Isrc -c src/lz77.cpp -o src/lz77.o
g++ -std=c++11 -Wall -Wextra -O2 -Isrc -o huffman-deflate.exe src/main.o src/deflate.o src/huffman.o src/fixedhuffman.o src/lz77.o
```

### Linux/macOS

```bash
# Build scriptini çalıştırın
chmod +x build.sh
./build.sh

# Veya Makefile kullanın
make

# Veya manuel derleme
g++ -std=c++11 -Wall -Wextra -O2 -Isrc -c src/main.cpp src/deflate.cpp src/huffman.cpp src/fixedhuffman.cpp src/lz77.cpp
g++ -std=c++11 -Wall -Wextra -O2 -Isrc -o huffman-deflate src/main.o src/deflate.o src/huffman.o src/fixedhuffman.o src/lz77.o
```

## 🚀 Kullanım

### Temel Kullanım

```bash
# Windows
huffman-deflate.exe input.txt output.txt

# Linux/macOS
./huffman-deflate input.txt output.txt
```

### Parametreler

- **input.txt**: Sıkıştırılacak dosya
- **output.txt**: Sıkıştırma tablosunun yazılacağı dosya

Eğer parametreler verilmezse, varsayılan olarak `input.txt` ve `output.txt` kullanılır.

### Çıktı Formatı

Çıktı dosyası şu formatta olacaktır:

```
char      ascii       code
A         65          001
B         66          010
...
```

Her satır bir karakter, ASCII değeri ve Huffman kodu içerir.

## 📁 Proje Yapısı

```
Huffman-Deflate/
├── src/
│   ├── main.cpp              # Ana program dosyası
│   ├── deflate.cpp           # Deflate algoritması implementasyonu
│   ├── huffman.cpp           # Variable Huffman kodlama implementasyonu
│   ├── fixedhuffman.cpp      # Fixed Huffman kodlama implementasyonu
│   ├── lz77.cpp              # LZ77 sıkıştırma algoritması implementasyonu
│   └── header/
│       ├── deflate.h         # Deflate algoritması header
│       ├── huffman.h         # Variable Huffman kodlama header
│       ├── fixedhuffman.h    # Fixed Huffman kodlama header
│       └── lz77.h            # LZ77 sıkıştırma algoritması header
├── input.txt                 # Test için örnek dosya
├── Makefile                  # Linux/macOS için build scripti
├── build.bat                 # Windows için build scripti
├── build.sh                  # Linux/macOS için build scripti
└── README.md                 # Bu dosya
```

## 🔬 Teknik Detaylar

### LZ77 Parametreleri
- **Buffer Size**: 256 (ayarlanabilir)
- **Format**: `(x, y, z)` 
  - `x`: Offset (kaç karakter geriye)
  - `y`: Uzunluk (kaç karakter eşleşti)
  - `z`: Sonraki karakter

### Huffman Kodlama
- **Fixed Huffman**: 
  - Karakter sayısına göre gerekli bit sayısını hesaplar
  - `log₂(unique_chars)` bit kullanır
- **Variable Huffman**:
  - Sıklığa göre ağaç oluşturur
  - Sık kullanılan karakterler daha kısa kod alır

### Deflate Optimizasyonu
- Her blok için sıkıştırma oranını hesaplar
- Eğer sıkıştırma faydasızsa (oran < 0), blok sıkıştırılmadan saklanır
- Dynamic block sizing ile optimum blok boyutunu bulur

## 📊 Örnekler

### Örnek 1: Basit Metin

**Girdi (input.txt):**
```
Merhaba dünya! Bu bir test dosyasıdır.
```

**Çıktı:**
```
char      ascii       code
M         77          1010
e         101         011
...
```

### Örnek 2: Tekrarlayan Metin

Tekrarlayan metinlerde LZ77 daha verimli çalışır:
```
test test test
```

Bu metinde "test " dizisi tekrarlandığı için LZ77 bunu referans ile değiştirir.

## ⚙️ Performans Notları

- **Küçük dosyalar**: Sıkıştırma tablosu boyutu nedeniyle büyük dosyalar daha verimlidir
- **Tekrarlayan içerik**: LZ77 ile yüksek sıkıştırma oranları elde edilir
- **Rastgele içerik**: Sıkıştırma oranı düşük olabilir veya sıkıştırma yapılmayabilir

## 🐛 Bilinen Sorunlar

- Memory leak'ler: Bazı `new` ile oluşturulan objeler `delete` edilmiyor (gelecek güncellemede düzeltilecek)
- Büyük dosyalar: Çok büyük dosyalar için bellek kullanımı optimize edilebilir

## 👨‍💻 Geliştirme

### Hata Ayıklama
Derleme sırasında uyarıları görmek için:
```bash
g++ -std=c++11 -Wall -Wextra -g -o huffman-deflate ...
```

### Test
```bash
# Windows
make test

# Linux/macOS  
./build.sh && ./huffman-deflate input.txt output.txt
```

## 📚 Kaynaklar

- [Deflate Algorithm](https://en.wikipedia.org/wiki/Deflate)
- [LZ77 Algorithm](https://en.wikipedia.org/wiki/LZ77_and_LZ78)
- [Huffman Coding](https://en.wikipedia.org/wiki/Huffman_coding)