# Havuz Problemi – Max-Flow/Min-Cut (JavaFX)

Ağ üzerinde maksimum akış / minimum kesit hesaplayan ve JavaFX ile görselleştiren uygulama.

## Gereksinimler

- Exe için ek kurulum gerekmez (Java ve JavaFX pakete gömülüdür)
- Kaynaktan derlemek için JDK 25 ve Maven

## Exe

```powershell
# kök: kou-lab; çıktı: dist\Havuz-Problemi\HavuzProblemi.exe
.\scripts\build-java.ps1 -Project Havuz-Problemi
```

## Maven ile

Repoda `pom.xml` vardır; JavaFX 27 ve GraphStream 2.0 bağımlılıkları Maven ile gelir.

```powershell
# kök: kou-lab
.\scripts\set-java-maven-env.ps1   # veya JAVA_HOME + mvn PATH’te
cd Havuz-Problemi
mvn -q compile
mvn javafx:run
```

Kaynak yapısı: `src/main/java/application`, FXML/CSS: `src/main/resources/application`.

## Özellikler

- ✅ Maksimum akış (Max Flow) hesaplama
- ✅ Minimum kesit (Min Cut) hesaplama
- ✅ Graf görselleştirme (ayrı pencerede; sonuçlar ana pencerenin altında yazılır)
- ✅ Ford-Fulkerson algoritması
- ✅ JavaFX ile modern kullanıcı arayüzü
