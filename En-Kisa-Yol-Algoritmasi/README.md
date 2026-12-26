# Kruskal Algoritması - En Kısa Yol Bulma

Bu proje, Manhattan mesafesi kullanarak minimum spanning tree (MST) bulan modern bir C++ uygulamasıdır.

## 🚀 Özellikler

- **Modern C++17** standartları kullanılarak yazılmış
- **Union-Find** veri yapısı ile optimize edilmiş Kruskal algoritması
- **SFML** ile görsel arayüz (opsiyonel)
- **Kapsamlı hata yönetimi** ve input validation
- **Unit testler** ile doğrulama
- **CMake** build sistemi

## 📁 Dosya Yapısı

```
En-Kisa-Yol-Algoritmasi/
├── modern_kruskal.hpp          # Ana algoritma sınıfları
├── modern_kruskal.cpp          # Temel konsol uygulaması
├── simple_visualizer.hpp       # ASCII görselleştirme sınıfı
├── simple_visual_kruskal.cpp   # Basit görsel uygulama
├── graphics_visualizer.hpp     # SFML görselleştirme sınıfı
├── visual_kruskal.cpp          # Gelişmiş görsel uygulama
├── test_kruskal.cpp            # Unit testler
├── CMakeLists.txt              # CMake build dosyası
├── build.bat                   # Windows build script
├── build.sh                    # Linux/macOS build script
└── README.md                   # Bu dosya
```

## 🛠️ Kurulum ve Derleme

### Gereksinimler

- **C++17** uyumlu derleyici (GCC 7+, Clang 5+, MSVC 2017+)
- **CMake** 3.16+
- **SFML** 3.x (görsel uygulama için opsiyonel)

### Windows (kurulumsuz)

`RUN.bat` ya da aşağıdaki komut; derleyici, CMake ve SFML 3.1.0 `.tools` altına iner:

```powershell
powershell -ExecutionPolicy Bypass -File ..\scripts\build-native.ps1 -Project En-Kisa-Yol-Algoritmasi
```

Çıktı `dist\En-Kisa-Yol-Algoritmasi\`: `en_kisa_yol.exe` (SFML görsel), `kruskal_konsol.exe`, `kruskal_ascii.exe` ve `matris.exe` (`Matris` klasöründeki BGI programı).

### Windows (Visual Studio)

```bash
# SFML'i indirin ve kurun: https://www.sfml-dev.org/download.php
# CMake'i kurun: https://cmake.org/download/

mkdir build
cd build
cmake .. -A x64
cmake --build . --config Release
```

### Linux (Ubuntu/Debian)

```bash
# Gerekli paketleri kurun
sudo apt update
sudo apt install build-essential cmake libsfml-dev

# Derleyin
mkdir build
cd build
cmake ..
make -j4
```

### macOS

```bash
# Homebrew ile gerekli paketleri kurun
brew install cmake sfml

# Derleyin
mkdir build
cd build
cmake ..
make -j4
```

## 🎯 Kullanım

### Temel Konsol Uygulaması

```bash
./kruskal_basic
```

Bu uygulama:
- Düğüm sayısını ve koordinatlarını alır
- Kruskal algoritmasını çalıştırır
- Sonuçları konsola yazdırır

### Basit Görsel Uygulama (SFML gerekmez)

```bash
./kruskal_simple_visual
```

Bu uygulama:
- Konsol uygulamasının tüm özelliklerini içerir
- ASCII karakterlerle görselleştirme yapar
- MST'yi grid üzerinde gösterir
- `O` = Düğümler
- `=` = MST kenarları
- `-` = Diğer kenarlar

### Gelişmiş Görsel Uygulama (SFML gerekli)

```bash
./kruskal_visual
```

Bu uygulama:
- Konsol uygulamasının tüm özelliklerini içerir
- Ek olarak grafik penceresi açar
- MST'yi görsel olarak gösterir
- Kırmızı çizgiler: MST kenarları
- Gri çizgiler: Diğer kenarlar
- Mavi daireler: Düğümler

### Test Uygulaması

```bash
./kruskal_test
```

Unit testleri çalıştırır ve algoritmanın doğruluğunu kontrol eder.

## 🔧 API Kullanımı

```cpp
#include "modern_kruskal.hpp"

using namespace KruskalAlgorithm;

// MST oluştur
KruskalMST mst;

// Düğüm ekle
mst.addNode(Point(0, 0));
mst.addNode(Point(1, 1));
mst.addNode(Point(2, 0));

// MST hesapla
mst.findMST();

// Sonuçları al
int totalWeight = mst.getTotalWeight();
const auto& edges = mst.getMSTEdges();
```

## 📊 Algoritma Karmaşıklığı

- **Zaman Karmaşıklığı**: O(E log E) - E kenar sayısı
- **Uzay Karmaşıklığı**: O(V) - V düğüm sayısı
- **Union-Find**: Path compression ve union by rank ile optimize edilmiş

## 🧪 Test Edilen Durumlar

- ✅ Minimum düğüm sayısı (2 düğüm)
- ✅ Maksimum düğüm sayısı (100 düğüm)
- ✅ Aynı koordinat kontrolü
- ✅ Manhattan mesafesi hesaplama
- ✅ Union-Find veri yapısı
- ✅ Performans testleri

## 🔄 Eski Kod ile Karşılaştırma

| Özellik | Eski Kod | Yeni Kod |
|---------|----------|----------|
| C++ Standardı | C++98/03 | C++17 |
| Grafik Kütüphanesi | BGI (eski) | SFML (modern) |
| Veri Yapıları | C-style arrays | STL containers |
| Hata Yönetimi | Minimal | Kapsamlı |
| Kod Organizasyonu | Monolitik | Modüler |
| Test Coverage | Yok | Unit testler |
| Build Sistemi | Manuel | CMake |

## 🐛 Bilinen Sorunlar

- SFML kurulu değilse görsel uygulama derlenmez
- SFML 3 gerekir; dağıtım paketindeki SFML 2.x ile derlenmez
