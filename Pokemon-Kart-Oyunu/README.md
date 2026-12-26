# Pokemon Kart Oyunu

Swing arayüzlü Pokemon temalı kart oyunu (Java). Maven ile derlenir.

## Gereksinimler

- JDK 17+
- Apache Maven 3.6+

## Derleme ve çalıştırma

```bash
cd Pokemon-Kart-Oyunu
mvn -q compile exec:java
```

Ana sınıf: `Main` (`src/main/java/Main.java`).

## Windows exe

`RUN.bat` hazır `dist\Pokemon-Kart-Oyunu\PokemonKartOyunu.exe` dosyasını açar, yoksa önce üretir. Elle üretmek için depo kökünde:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\build-java.ps1 -Project Pokemon-Kart-Oyunu
```

Java çalışma ortamı pakete dahildir; başka bilgisayara taşırken `dist\Pokemon-Kart-Oyunu` klasörünün tamamını kopyalayın.

## Yapı

- `Pokemonlar/` — Pokemon sınıfları
- `Oyuncular/` — İnsan ve bilgisayar oyuncuları
- `Masa.java` — Oyun masası mantığı
