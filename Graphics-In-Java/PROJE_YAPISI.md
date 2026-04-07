# Proje Yapısı

```
Graphics-In-Java/
├── src/
│   └── prolab1/
│       └── pkg3/
│           ├── ProLab13.java          # Ana sınıf
│           ├── KullaniciGiris.java    # GUI ve ana mantık
│           ├── Robot.java             # Robot interface
│           ├── GezginRobotlar.java    # Gezgin robot abstract sınıfı
│           ├── ManipulatorRobotlar.java # Manipülatör robot interface
│           ├── Spider.java            # Örümcek robot
│           ├── Tekerlekli.java        # Tekerlekli robot
│           ├── Paletli.java           # Paletli robot
│           ├── Seri.java              # Seri manipülatör
│           ├── Paralel.java           # Paralel manipülatör
│           ├── Hibrit.java            # Hibrit robot
│           └── KullaniciGiris.form    # NetBeans form dosyası
├── build/
│   └── classes/                       # Derlenmiş .class dosyaları
├── run.bat                            # Windows basit script
├── start.bat                          # Windows gelişmiş script
├── run.ps1                            # PowerShell script
├── run.sh                             # Linux/Mac bash script
├── Makefile                           # Makefile
├── README.md                          # Proje açıklaması
└── PROJE_YAPISI.md                    # Bu dosya
```

## Sınıf Hiyerarşisi

```
Robot (interface)
├── GezginRobotlar (abstract)
│   ├── Spider
│   ├── Tekerlekli
│   ├── Paletli
│   └── Hibrit
└── ManipulatorRobotlar (interface)
    ├── Seri
    ├── Paralel
    └── Hibrit (multiple inheritance)
```

## Çalıştırma Scriptleri

| Script | Platform | Açıklama |
|--------|----------|----------|
| `run.bat` | Windows | Basit batch script |
| `start.bat` | Windows | ASCII art ile gelişmiş script |
| `run.ps1` | Windows | PowerShell script |
| `run.sh` | Linux/Mac | Bash script |
| `Makefile` | Linux/Mac | Make komutları |

## Özellikler

- ✅ 6 farklı robot tipi
- ✅ Grafik arayüz (Swing)
- ✅ Robot hareket simülasyonu
- ✅ Engel geçme hesaplamaları
- ✅ Otomatik derleme ve çalıştırma
- ✅ Cross-platform script desteği

