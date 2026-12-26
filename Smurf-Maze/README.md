# Smurf Maze (Java/LWJGL)

Şirinler temalı labirent oyunu. LWJGL ve Slick util bağımlılıkları ile çalışır.

## Gereksinimler

- Exe için ek kurulum gerekmez (Java ve LWJGL DLL'leri pakettedir); OpenGL destekli ekran kartı yeterlidir
- Kaynaktan derlemek için JDK 17 veya üzeri ve Maven 3.6 veya üzeri

## Kurulum ve Çalıştırma

### Exe

```powershell
# depo kökünde; çıktı: dist\Smurf-Maze\SmurfMaze.exe
.\scripts\build-java.ps1 -Project Smurf-Maze
```

### Maven ile Derleme ve Çalıştırma

#### Windows:
```bash
# Projeyi derle
mvn clean package

# Oyunu çalıştır
run.bat
```

#### Linux/Mac:
```bash
# Projeyi derle
mvn clean package

# Çalıştırma izni ver
chmod +x run.sh

# Oyunu çalıştır
./run.sh
```

### Manuel Çalıştırma

JAR dosyasını manuel olarak çalıştırmak için:

```bash
# Windows
java -Djava.library.path=target/natives -cp target/smurf-maze-1.0-SNAPSHOT-jar-with-dependencies.jar data.Boot

# Linux/Mac
java -Djava.library.path=target/natives -cp target/smurf-maze-1.0-SNAPSHOT-jar-with-dependencies.jar data.Boot
```

## Notlar

- Native kütüphaneler (LWJGL 2.9.3) derlemede `target/natives/` klasörüne açılır
- Kaynak dosyalar (resimler, harita) `src/res/` klasöründe bulunmaktadır
- Oyun penceresi 832x704 piksel boyutundadır

## Proje Yapısı

```
Smurf-Maze/
├── src/
│   ├── data/          # Oyun verileri (Tile, TileGrid, Boot)
│   ├── helpers/       # Yardımcı sınıflar (Artist, Clock, Node)
│   ├── okulister/     # Karakter sınıfları
│   └── res/           # Kaynak dosyalar (resimler, harita)
├── exe.psd1           # Exe paketleme ayarları
├── pom.xml            # Maven yapılandırması
├── run.bat            # Windows çalıştırma scripti
└── run.sh             # Linux/Mac çalıştırma scripti
```
