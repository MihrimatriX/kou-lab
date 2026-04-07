# Havuz Problemi - Çalıştırma Talimatları

## Gereksinimler

1. **Java 17 veya üzeri** (Zaten yüklü: ✓)
2. **JavaFX SDK 17** (İndirilmesi gerekiyor)

## JavaFX SDK Kurulumu

### Adım 1: JavaFX SDK İndirin

1. https://openjfx.io/ adresine gidin
2. "Download" sekmesine tıklayın
3. "JavaFX 17" sürümünü seçin
4. İşletim sisteminize uygun dosyayı indirin (Windows için `.zip`)

### Adım 2: JavaFX SDK'yı Projeye Ekleyin

1. İndirdiğiniz `.zip` dosyasını açın
2. İçindeki `javafx-sdk-17.x.x` klasörünü `Havuz-Problemi/lib/` klasörüne kopyalayın
3. Klasör adını `javafx-sdk` olarak değiştirin

Klasör yapısı şu şekilde olmalı:
```
Havuz-Problemi/
  lib/
    javafx-sdk/
      lib/
        javafx.base.jar
        javafx.controls.jar
        javafx.fxml.jar
        javafx.graphics.jar
        javafx.swing.jar
        javafx.web.jar
    gs-algo-1.3-SNAPSHOT-last.jar
    gs-core-1.3-SNAPSHOT-last.jar
    gs-ui-1.3-SNAPSHOT-last.jar
```

### Adım 3: Projeyi Çalıştırın

**Windows için:**
```cmd
run.bat
```

**Manuel olarak (PowerShell):**
```powershell
# 1. Derleme
javac -d bin --module-path lib\javafx-sdk\lib --add-modules javafx.controls,javafx.fxml -cp "lib\*;src" src\*.java

# 2. Çalıştırma
java --module-path lib\javafx-sdk\lib --add-modules javafx.controls,javafx.fxml -cp "lib\*;bin" application.Main
```

## Alternatif: Maven/Gradle Kullanımı

Eğer daha kolay bir yol istiyorsanız, projeyi Maven veya Gradle ile yapılandırabilirsiniz. Bu durumda bağımlılıklar otomatik olarak indirilir.

## Sorun Giderme

### "JavaFX SDK bulunamadı" hatası
- `lib/javafx-sdk/lib` klasörünün var olduğundan emin olun
- JavaFX JAR dosyalarının bu klasörde olduğunu kontrol edin

### "Module not found" hatası
- JavaFX SDK sürümünün Java sürümünüzle uyumlu olduğundan emin olun (Java 17 için JavaFX 17)
- `--add-modules` parametrelerinin doğru olduğundan emin olun

