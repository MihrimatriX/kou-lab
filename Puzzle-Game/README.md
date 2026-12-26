# Puzzle Oyunu (C# Windows Forms)

Resim parçalarını doğru şekilde birleştirme oyunu. Seçtiğiniz resim 4x4 (16 parça) olarak bölünür ve karıştırılır. Parçaları tıklayarak yerlerini değiştirebilir ve puzzle'ı tamamlayabilirsiniz.

## 📋 Özellikler

- **Resim Seçimi**: JPG, JPEG veya PNG formatında resim seçebilirsiniz
- **4x4 Puzzle**: Seçilen resim 16 parçaya bölünür
- **Puan Sistemi**: 
  - Doğru yerleştirme: +4 puan
  - Yanlış yerleştirme: -8 puan
  - Başlangıç puanı: 60
  - Minimum puan: 0, Maksimum puan: 100
- **Skor Takibi**: En yüksek skorlar `enyuksekskor.txt` dosyasında saklanır
- **İnteraktif Oynanış**: İki parça seçerek yerlerini değiştirebilirsiniz

## 🚀 Kurulum ve Çalıştırma

### Hazır exe

`dist\Puzzle-Game\PuzzleOyunu.exe` dosyasına çift tıklayın; bilgisayarda .NET kurulu olması gerekmez. Exe yoksa `RUN.bat` onu üretip açar.

### Derleme

.NET SDK 10 veya üzeri ile, depo kökünden:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\build-dotnet.ps1 -Project Puzzle-Game
```

`Puzzle Oyunu.sln` Visual Studio 2026 ile de açılabilir.

## 🎮 Nasıl Oynanır?

1. **Resim Seç**: "Resim Seç" butonuna tıklayarak bir resim seçin
2. **Karıştır**: "Karıştır" butonuna tıklayarak puzzle'ı başlatın
3. **Oyna**: 
   - İki parça tıklayarak yerlerini değiştirin
   - Yerinde olan parça sayısını takip edin
   - Tüm parçaları doğru yerleştirdiğinizde oyun biter ve skorunuz kaydedilir

## 📁 Dosya Yapısı

```
Puzzle-Game/
├── Form1.cs              # Ana oyun mantığı
├── Form1.Designer.cs     # UI tasarımı
├── Program.cs            # Uygulama giriş noktası
├── Puzzle Oyunu.csproj   # Proje dosyası
├── Puzzle Oyunu.sln      # Visual Studio solution dosyası
└── enyuksekskor.txt      # Skor kayıt dosyası (otomatik oluşturulur)
```

## 🔧 Teknik Detaylar

- **Framework**: .NET 10 (LTS)
- **UI Framework**: Windows Forms
- **Dil**: C#
- **Görsel İşleme**: System.Drawing namespace'i kullanılarak bitmap işlemleri

## 📝 Notlar

- Skor dosyası (`enyuksekskor.txt`) exe'nin bulunduğu klasörde tutulur
- Puzzle başlatıldığında en az bir parça doğru yerde olmalıdır (oyun garantisi)
- Tüm parçalar doğru yerleştirildiğinde oyun otomatik olarak kapanır

## 🐛 Bilinen Sorunlar

- Oyun sadece Windows platformunda çalışmaktadır
- Büyük resimler yüklenirken performans sorunları yaşanabilir