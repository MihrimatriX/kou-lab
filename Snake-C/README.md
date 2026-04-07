# 🐍 Snake Game in C

Klasik yılan oyununun C programlama dili ile geliştirilmiş Windows konsol uygulaması.

A classic snake game implementation in C programming language for Windows console.

## 📋 Özellikler / Features

- ✅ Temiz ve optimize edilmiş kod yapısı
- ✅ Bağlı liste (Linked List) kullanımı ile dinamik yılan büyümesi
- ✅ Skor takibi
- ✅ Duvar ve kendine çarpma kontrolü
- ✅ Kullanıcı dostu konsol arayüzü

- ✅ Clean and optimized code structure
- ✅ Dynamic snake growth using Linked List
- ✅ Score tracking
- ✅ Wall and self-collision detection
- ✅ User-friendly console interface

## 🛠️ Gereksinimler / Requirements

- **Windows İşletim Sistemi** (Windows Operating System)
- **C Derleyicisi** (GCC, MinGW, Visual Studio vb.)
- **Terminal/Console Erişimi**

- **Windows Operating System**
- **C Compiler** (GCC, MinGW, Visual Studio, etc.)
- **Terminal/Console Access**

## 📦 Kurulum / Installation

### Windows (GCC/MinGW ile)

1. Projeyi klonlayın veya indirin:
```bash
git clone <repository-url>
cd Snake-C
```

2. Derleyin:
```bash
gcc main.c -o snake.exe
```

3. Çalıştırın:
```bash
snake.exe
```

### Visual Studio ile

1. Visual Studio'yu açın
2. `main.c` dosyasını açın
3. F7 ile derleyin veya Ctrl+F5 ile çalıştırın

## 🎮 Kullanım / How to Play

### Kontroller / Controls

- **W** veya **w**: Yukarı hareket (Move Up)
- **S** veya **s**: Aşağı hareket (Move Down)
- **A** veya **a**: Sola hareket (Move Left)
- **D** veya **d**: Sağa hareket (Move Right)

### Oyun Kuralları / Game Rules

1. Yılanı yön tuşları ile hareket ettirin
2. Yemleri (●) toplayarak yılanınızı büyütün
3. Duvarlara çarpmamaya dikkat edin
4. Kendi bedeninize çarpmayın
5. Her yem 5 puan değerindedir

1. Move the snake using directional keys
2. Collect food (●) to grow your snake
3. Avoid hitting the walls
4. Don't hit your own body
5. Each food item is worth 5 points

## 📁 Proje Yapısı / Project Structure

```
Snake-C/
│
├── main.c          # Ana oyun kodu / Main game code
├── README.md       # Bu dosya / This file
└── .gitattributes  # Git yapılandırması / Git configuration
```

## 🔧 Kod Yapısı / Code Structure

### Ana Fonksiyonlar / Main Functions

- `initBoard()`: Oyun tahtasını başlangıç durumuna getirir
- `initSnake()`: Yılanı oluşturur ve başlangıç pozisyonuna yerleştirir
- `moveSnake()`: Yılanı belirtilen yönde hareket ettirir
- `placeFood()`: Rastgele bir konuma yem yerleştirir
- `printBoard()`: Oyun tahtasını ekrana yazdırır
- `validateDirection()`: Yön değişikliğini doğrular
- `freeSnake()`: Bellekteki yılan verilerini temizler

- `initBoard()`: Initializes the game board
- `initSnake()`: Creates and positions the snake
- `moveSnake()`: Moves the snake in specified direction
- `placeFood()`: Places food at a random location
- `printBoard()`: Prints the game board to screen
- `validateDirection()`: Validates direction changes
- `freeSnake()`: Cleans up snake memory

### Veri Yapıları / Data Structures

- **Snake**: Yılanın her bir segmentini temsil eden bağlı liste düğümü
- **Board**: 30x30 boyutunda oyun tahtası matrisi

- **Snake**: Linked list node representing each snake segment
- **Board**: 30x30 game board matrix

## 🎯 Optimizasyonlar / Optimizations

Bu versiyonda yapılan iyileştirmeler:

- ✅ Magic number'lar `#define` ile sabitlere dönüştürüldü
- ✅ Tekrarlayan kodlar fonksiyonlara ayrıldı
- ✅ Yön kontrolü optimize edildi
- ✅ Bellek yönetimi iyileştirildi (bellek kontrolü eklendi)
- ✅ Kod okunabilirliği artırıldı
- ✅ Enum kullanımı ile tip güvenliği sağlandı
- ✅ Fonksiyon dokümantasyonu eklendi

Optimizations made in this version:

- ✅ Magic numbers converted to `#define` constants
- ✅ Repeated code refactored into functions
- ✅ Direction control optimized
- ✅ Memory management improved (added memory checks)
- ✅ Code readability increased
- ✅ Type safety with enum usage
- ✅ Function documentation added

## 🐛 Bilinen Sorunlar / Known Issues

- Oyun sadece Windows işletim sisteminde çalışmaktadır (Windows API kullanımı nedeniyle)
- Terminal boyutu değiştirildiğinde görünüm bozulabilir

- Game only works on Windows operating system (due to Windows API usage)
- Display may be distorted if terminal size is changed

## 🔮 Gelecek İyileştirmeler / Future Improvements

- [ ] Linux/Mac desteği eklenmesi
- [ ] Zorluk seviyeleri (hız ayarları)
- [ ] Yüksek skor kaydı
- [ ] Menü sistemi
- [ ] Farklı harita düzenleri

- [ ] Add Linux/Mac support
- [ ] Difficulty levels (speed settings)
- [ ] High score record
- [ ] Menu system
- [ ] Different map layouts

## 📝 Lisans / License

Bu proje eğitim amaçlıdır. İstediğiniz gibi kullanabilirsiniz.

This project is for educational purposes. Feel free to use it as you wish.

## 👨‍💻 Geliştirici Notları / Developer Notes

### Derleme İpuçları / Compilation Tips

Eğer derleme hatası alırsanız, aşağıdaki kütüphanelerin yüklü olduğundan emin olun:
- `windows.h` (Windows API)
- `conio.h` (Konsol giriş/çıkış)

If you get compilation errors, make sure the following libraries are installed:
- `windows.h` (Windows API)
- `conio.h` (Console I/O)

### Hata Ayıklama / Debugging

Oyunu debug modunda derlemek için:
```bash
gcc -g main.c -o snake.exe
```

To compile in debug mode:
```bash
gcc -g main.c -o snake.exe
```

## 🎓 Öğrenme Kaynakları / Learning Resources

Bu proje şu konuları öğrenmek için iyi bir örnektir:
- Bağlı listeler (Linked Lists)
- İşaretçiler (Pointers)
- Dinamik bellek yönetimi (Dynamic Memory Management)
- Konsol uygulaması geliştirme (Console Application Development)

This project is a good example for learning:
- Linked Lists
- Pointers
- Dynamic Memory Management
- Console Application Development

---

**İyi Oyunlar! / Have Fun! 🎮**
