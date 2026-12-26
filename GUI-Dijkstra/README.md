# Dijkstra – GUI (Swing)

Şehir grafında Dijkstra ile en kısa yolun Swing arayüzü üzerinden görselleştirilmesi.

## Çalıştırma
JDK 17+ ve Maven ile:

```bash
mvn compile exec:java
```

IDE ile `Main` sınıfını çalıştırabilirsiniz.

## Windows exe

`RUN.bat` hazır `dist\GUI-Dijkstra\GuiDijkstra.exe` dosyasını açar, yoksa önce üretir. Elle üretmek için depo kökünde:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\build-java.ps1 -Project GUI-Dijkstra
```

Java çalışma ortamı pakete dahildir; başka bilgisayara taşırken `dist\GUI-Dijkstra` klasörünün tamamını kopyalayın.
