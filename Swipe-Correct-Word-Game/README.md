# Swipe Correct Word – Unity

Harf matrisinden doğru kelimeyi bulup sürükleyerek seçme temalı mobil oyun.

## Çalıştırma

- **Exe:** `RUN.bat` dosyasına çift tıklayın. `dist\Swipe-Correct-Word-Game\SwipeCorrectWord.exe` yoksa önce üretilir.
- **Editör:** Klasörü Unity **6000.7.0f1** ile açın, `Assets/Gamepaly.unity` sahnesini oynatın.
- **Yeniden üretme:** `powershell -ExecutionPolicy Bypass -File ..\scripts\build-unity.ps1` (Unity CLI gerekir; proje editörde açıkken çalışmaz).

Oyun akış kodları `Assets/Scripts/`, kelime listeleri `Assets/word-lists/`, bulmaca üretici `Assets/Solver/` altındadır.
