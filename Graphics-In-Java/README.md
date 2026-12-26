# Java ile Grafik – Robot Simülasyonları

Çeşitli robot tipleri (tekerlekli, paletli, örümcek vb.) için basit hareket/grafik simülasyonları. NetBeans projesidir.

## Proje Açıklaması

Bu proje, farklı robot tiplerinin hareket simülasyonlarını gösteren bir Java uygulamasıdır. Proje şu robot tiplerini destekler:

### Gezgin Robotlar
- **Spider (Örümcek)**: Bacak sayısı ile tanımlanan, engelleri geçemeyen robot
- **Tekerlekli**: Tekerlek sayısı ile tanımlanan, engelleri geçebilen robot
- **Paletli**: Palet sayısı ile tanımlanan, engelleri geçebilen robot

### Manipülatör Robotlar
- **Seri**: Seri manipülatör robot
- **Paralel**: Paralel manipülatör robot

### Hibrit Robotlar
- **Hibrit**: Gezgin ve manipülatör özelliklerini birleştiren robot

## Çalıştırma

JDK 17+ gerekir (exe için gerekmez).

### Windows exe

`RUN.bat` hazır `dist\Graphics-In-Java\RobotSimulasyonu.exe` dosyasını açar, yoksa önce üretir. Elle üretmek için depo kökünde:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\build-java.ps1 -Project Graphics-In-Java
```

Java çalışma ortamı pakete dahildir; başka bilgisayara taşırken `dist\Graphics-In-Java` klasörünün tamamını kopyalayın.

### 🚀 Otomatik Scriptler (Önerilen)

#### Windows
```cmd
# Hazır exe'yi açar, yoksa üretir
run.bat

# Gelişmiş çalıştırma (ASCII art ile)
start.bat

# PowerShell ile
powershell -ExecutionPolicy Bypass -File run.ps1
```

#### Linux/Mac
```bash
# Bash script ile
./run.sh

# Makefile ile
make
# veya
make run
```

### NetBeans ile
NetBeans ile açıp `ProLab13` ana sınıfını çalıştırın.

### Manuel Komut Satırından
```bash
# Projeyi derle
javac -encoding UTF-8 -d build/classes -cp src src/prolab1/pkg3/*.java

# Projeyi çalıştır
java -cp build/classes prolab1.pkg3.ProLab13
```

### Makefile Komutları
```bash
make          # Derle ve çalıştır
make compile  # Sadece derle
make run      # Sadece çalıştır (önce derleme gerekli)
make clean    # Build dosyalarını temizle
make help     # Yardım mesajını göster
```

## Kullanım

1. Program başladığında kaç robot tanımlamak istediğinizi girin
2. Her robot için tipini seçin (spider, tekerlekli, paletli, seri, paralel, hibrit)
3. Robot özelliklerini girin (motor sayısı, yük miktarı, hız vb.)
4. "Göster" butonuna tıklayarak robot simülasyonunu görüntüleyin
5. Robot konumunu, hareket miktarlarını ve engel sayısını belirleyin
6. Grafik arayüzde robotun hareketini izleyin

## Özellikler

- Grafik arayüz ile robot hareket simülasyonu
- Engelleri geçme hesaplamaları
- Farklı robot tiplerinin özelliklerine göre hareket kısıtlamaları
- Gerçek zamanlı hareket görselleştirmesi
- Süre hesaplamaları
