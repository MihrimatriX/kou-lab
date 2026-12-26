# A* Labirent Çözücü (Java/Swing)

Java Swing ile A* algoritmasını kullanarak labirent üzerinde en kısa yolu görselleştirir. `PathFinding.java` tek dosyalık örnek akış içerir.

## Özellikler
- Dinamik başlangıç/bitiş noktası seçimi
- Duvar çizme/silme, rastgele harita üretimi
- Boyut, yoğunluk ve animasyon hızı ayarları
- Adım adım arama görselleştirmesi

## Gereksinimler

- JDK 17+
- Maven 3.9+ (exe üretirken kök betik kendisi indirir)

## Çalıştırma

Sınıf paketi `com.alumation.maze` altındadır; giriş noktası **`com.alumation.maze.PathFinding`**.

```bash
mvn compile exec:java
```

Maven olmadan:

```bash
javac -encoding UTF-8 -d out PathFinding.java
java -cp out com.alumation.maze.PathFinding
```

## Windows exe

`RUN.bat` hazır `dist\AStar-Maze-Solver\AStarMazeSolver.exe` dosyasını açar, yoksa önce üretir. Elle üretmek için depo kökünde:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\build-java.ps1 -Project AStar-Maze-Solver
```

Java çalışma ortamı pakete dahildir; başka bilgisayara taşırken `dist\AStar-Maze-Solver` klasörünün tamamını kopyalayın.

## A* Kısa Özet

f(n) = g(n) + h(n) (g: birikimli maliyet, h: sezgisel/heuristic). Bu örnekte ızgara üzerinde komşuluk ve öncelik kuyruğu ile keşif yapılır.