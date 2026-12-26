# Altın Toplama Oyunu (Java)

Grid üzerinde farklı stratejilere sahip oyuncuların altın topladığı masaüstü oyun.

## Özellikler

- 4 farklı stratejiye sahip oyuncu (Player A, B, C, D)
- Ayarlanabilir grid boyutları
- Gizli ve görünür altınlar
- A* pathfinding algoritması ile optimal yol bulma
- Gerçek zamanlı oyun görselleştirmesi
- Oyuncu hareketleri için log dosyaları

## Arayüz ve konsol çıktısı

Oyun **Swing penceresi** ile çalışır (`GameSettingsDrawer` → **Başla** → `GameDrawer`). `RUN.bat` / `mvn exec:java` açtığı **siyah CMD penceresi** normaldir; aynı zamanda `Logger` sınıfı her hamleyi **`System.out.println`** ile bu konsola da yazdığı için satır satır metin görürsünüz. Bu, konsol tabanlı bir oyun değildir; metinler ayrıca `*_oyuncusu_hareketleri.txt` dosyalarına yazılır.

- Pencere görünmüyorsa görev çubuğunda **“Yazlab 1 - 1”** veya Java simgesine bakın; CMD penceresinin arkasında kalmış olabilir.
- Türkçe harfler konsolda **bozuksa** (ör. `Ä`, `ÅŸ`): Windows’ta önce `chcp 65001` çalıştırın veya Windows Terminal kullanın; oyun arayüzündeki metinler etkilenmez.
- Konsol spam’ini kapatmak için: `mvn exec:java -Dyazlab11.consoleLog=false` veya `java -Dyazlab11.consoleLog=false -jar target/yazlab11-1.0-SNAPSHOT.jar`.

## Gereksinimler

- JDK 17 veya üzeri
- Maven 3.x (opsiyonel, manuel derleme için)

## Kurulum ve Çalıştırma

### Windows exe

`RUN.bat` hazır `dist\Altın-Toplama-Oyunu\AltinToplamaOyunu.exe` dosyasını açar, yoksa önce üretir. Elle üretmek için depo kökünde:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\build-java.ps1 -Project Altın-Toplama-Oyunu
```

Java çalışma ortamı pakete dahildir; başka bilgisayara taşırken `dist\Altın-Toplama-Oyunu` klasörünün tamamını kopyalayın. Hareket logları exe'nin çalıştığı klasöre yazılır.

### Maven ile (Önerilen)

```bash
# Projeyi derle
mvn clean compile

# Çalıştır
mvn exec:java -Dexec.mainClass="yazlab11.Main"

# Veya JAR dosyası oluştur
mvn package
java -jar target/yazlab11-1.0-SNAPSHOT.jar
```

### Maven Olmadan (Manuel Derleme)

```bash
# Projeyi derle
javac -d target/classes -sourcepath src/main/java src/main/java/yazlab11/*.java src/main/java/yazlab11/game/*.java src/main/java/yazlab11/game/players/*.java

# Çalıştır
java -cp target/classes yazlab11.Main
```

## Proje Yapısı

```
src/
└── main/
    └── java/
        └── yazlab11/
            ├── Main.java                    # Ana giriş noktası
            ├── GameSettingsDrawer.java     # Oyun ayarları penceresi
            ├── GameDrawer.java              # Oyun görselleştirmesi
            ├── GameStatsDrawer.java         # İstatistik penceresi
            ├── PathFinder.java              # A* pathfinding algoritması
            ├── Path.java                    # Yol temsil sınıfı
            ├── PathGrid.java               # A* düğüm sınıfı
            ├── Point.java                   # 2D nokta sınıfı
            ├── Logger.java                  # Loglama sınıfı
            └── game/
                ├── Grid.java               # Grid hücresi
                ├── Gold.java               # Altın nesnesi
                ├── RandomGoldPositionGenerator.java
                └── players/
                    ├── Player.java         # Oyuncu temel sınıfı
                    ├── PlayerA.java        # En yakın altını seçen oyuncu
                    ├── PlayerB.java        # En karlı altını seçen oyuncu
                    ├── PlayerC.java        # Gizli altınları keşfeden oyuncu
                    └── PlayerD.java        # Diğer oyuncuların hedeflerini çalan oyuncu
```

## Oyuncu Stratejileri

- **Player A**: En yakın görünür altını seçer
- **Player B**: En karlı (maliyet/kar) altını seçer
- **Player C**: Gizli altınları keşfedip en karlı altını seçer
- **Player D**: Diğer oyuncuların hedeflerini öncelemeye çalışır

## Oyun Ayarları

Oyun başlangıcında ayarlanabilir parametreler:
- Grid boyutları (yatay/dikey)
- Altın yüzdesi
- Gizli altın yüzdesi
- Başlangıç altını
- Hamle başına maksimum adım sayısı
- Her oyuncu için hedef seçme ve hareket maliyetleri

## Çıktılar

Oyun sırasında her oyuncu için `[OyuncuAdı]_oyuncusu_hareketleri.txt` adında log dosyaları oluşturulur.

## Lisans

Bu proje eğitim amaçlı geliştirilmiştir.
