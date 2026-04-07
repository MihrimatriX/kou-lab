# Havuz Problemi – Max-Flow/Min-Cut (JavaFX)

Ağ üzerinde maksimum akış / minimum kesit hesaplayan ve JavaFX ile görselleştiren uygulama.

## Gereksinimler

- Java 17+
- Maven (kök dizindeki `scripts/bootstrap-maven.ps1` ile indirilebilir)

## Maven ile (önerilen)

Repoda `pom.xml` vardır; JavaFX ve GraphStream bağımlılıkları Maven ile gelir.

```powershell
# kök: kou-lab
.\scripts\set-java-maven-env.ps1   # veya JAVA_HOME + mvn PATH’te
cd Havuz-Problemi
mvn -q compile
mvn javafx:run
```

Kaynak yapısı: `src/main/java/application`, FXML/CSS: `src/main/resources/application`.

## Eski: Manuel JavaFX SDK

### 1. JavaFX SDK Kurulumu

1. https://openjfx.io/ adresinden JavaFX 17 SDK'yı indirin
2. ZIP dosyasını açın ve `javafx-sdk-17.x.x` klasörünü `lib/` klasörüne kopyalayın
3. Klasör adını `javafx-sdk` olarak değiştirin

Klasör yapısı:
```
lib/
  javafx-sdk/
    lib/
      javafx.base.jar
      javafx.controls.jar
      javafx.fxml.jar
      ...
  gs-*.jar (GraphStream kütüphaneleri)
```

### 2. Projeyi Çalıştırma

**Windows (PowerShell):**
```powershell
.\run.ps1
```

**Windows (CMD):**
```cmd
run.bat
```

**Manuel:**
```bash
# Derleme
javac -d bin --module-path lib\javafx-sdk\lib --add-modules javafx.controls,javafx.fxml -cp "lib\*;src" src\*.java

# Çalıştırma
java --module-path lib\javafx-sdk\lib --add-modules javafx.controls,javafx.fxml -cp "lib\*;bin" application.Main
```

## Detaylı Talimatlar

Daha detaylı kurulum ve sorun giderme talimatları için `README_RUN.md` dosyasına bakın.

## Özellikler

- ✅ Maksimum akış (Max Flow) hesaplama
- ✅ Minimum kesit (Min Cut) hesaplama
- ✅ Graf görselleştirme
- ✅ Ford-Fulkerson algoritması
- ✅ JavaFX ile modern kullanıcı arayüzü
