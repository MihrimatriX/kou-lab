# Puzzle Game RGB (C# WinForms)

RGB kanal bazlı varyasyonlu puzzle oyunu. Resminizi yükleyin, karıştırın ve puzzle parçalarını doğru sıraya dizmeye çalışın!

## Özellikler

- 4x4 puzzle (16 parça)
- Resim yükleme ve puzzle oluşturma
- Skor sistemi (her yanlış hamlede -5 puan)
- En yüksek skor kaydı
- Dinamik dosya yolu (uygulama dizininde score.txt)

## Gereksinimler

- .NET Framework 4.7.1 veya üzeri
- Windows Forms uygulaması

## Çalıştırma

1. Visual Studio ile `YazLab21.sln` dosyasını açın
2. Projeyi derleyin (Build > Build Solution veya F6)
3. Çalıştırın (Debug > Start Debugging veya F5)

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
