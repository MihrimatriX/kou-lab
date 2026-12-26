# Star Wars – En Kısa Yol Oyunu (Java)

Harita üzerinde karakter seçimli, engellerle en kısa yolu bulma temalı oyun.

## Çalıştırma
JDK 17+ ve Maven ile:

```bash
mvn compile exec:java
```

IDE ile `src/starWarsProject.java` ana sınıfını çalıştırabilirsiniz. Karakter seçimi konsoldan yapılır, oyun penceresi sonra açılır.

## Windows exe

`RUN.bat` hazır `dist\Shortest-Path-Star-Wars-Game\StarWarsEnKisaYol.exe` dosyasını açar, yoksa önce üretir. Elle üretmek için depo kökünde:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\build-java.ps1 -Project Shortest-Path-Star-Wars-Game
```

Java çalışma ortamı pakete dahildir; başka bilgisayara taşırken `dist\Shortest-Path-Star-Wars-Game` klasörünün tamamını kopyalayın.
