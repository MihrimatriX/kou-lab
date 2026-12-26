# Puzzle Game RGB (C# WinForms)

RGB kanal bazlı varyasyonlu puzzle oyunu. Resminizi yükleyin, karıştırın ve puzzle parçalarını doğru sıraya dizmeye çalışın!

## Özellikler

- 4x4 puzzle (16 parça)
- Resim yükleme ve puzzle oluşturma
- Skor sistemi (her yanlış hamlede -5 puan)
- En yüksek skor kaydı
- Dinamik dosya yolu (uygulama dizininde score.txt)

## Çalıştırma

`dist\Puzzle-Game-RGB\YazLab21.exe` dosyasına çift tıklayın; bilgisayarda .NET kurulu olması gerekmez. Exe yoksa `RUN.bat` onu üretip açar.

Derleme (.NET SDK 10 veya üzeri, depo kökünden):

```powershell
powershell -ExecutionPolicy Bypass -File scripts\build-dotnet.ps1 -Project Puzzle-Game-RGB
```

## Kullanım

1. Uygulama başladığında isminizi girin
2. "Dosya Aç" butonuna tıklayarak bir resim seçin
3. "Karıştır" butonuna tıklayarak puzzle'ı başlatın
4. İki parça tıklayarak yerlerini değiştirin
5. Puzzle'ı doğru şekilde tamamlayın!

## Notlar

- Skorlar `score.txt` dosyasına uygulama dizininde kaydedilir
- Her yanlış hamlede 5 puan düşer
- Başlangıç skoru 100'dür
