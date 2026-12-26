# Projeleri çalıştırma rehberi

Her proje kendi klasöründe tek başına çalışan bir exe olarak üretilir. Exe'nin çalışacağı bilgisayarda Java, .NET, Python veya Qt kurulu olması gerekmez. Telefon uygulamaları apk olarak üretilir.

## Hızlı başlangıç

- **Tek proje:** Proje klasöründeki `RUN.bat` dosyasına çift tıklayın. Exe hazırsa açılır, değilse önce üretilir.
- **Hepsi:**
  ```powershell
  powershell -ExecutionPolicy Bypass -File scripts\build-all.ps1
  ```
- **Tek grup:** `scripts\build-all.ps1 -Only java,native` (gruplar: `java`, `native`, `dotnet`, `mobile`, `unity`)
- **Tek projeyi yeniden üretmek:** `scripts\build-java.ps1 -Project Tic-Tac-Toe`

Çıktılar `dist\<Proje>\` altına, derleme kayıtları `dist\_logs\` altına yazılır. Exe'yi başka bilgisayara taşırken yalnızca exe'yi değil, `dist\<Proje>` klasörünün tamamını kopyalayın.

> Yeniden üretim `dist\<Proje>` klasörünü baştan oluşturur. .NET projeleri veritabanını, yüklenen dosyaları ve skorları korur; diğerlerinde o klasöre kaydettiğiniz dosyalar silinir.

## Gereken araçlar

`scripts\bootstrap-tools.ps1` ve `scripts\bootstrap-native.ps1` gerekli araçları `.tools\` altına indirir ve özetlerini doğrular. Sisteme bir şey kurmaz.

| Grup | Otomatik indirilen | Bilgisayarda kurulu olması gereken |
|------|--------------------|------------------------------------|
| `java` | JDK 25, Maven 3.9 | – |
| `native` | llvm-mingw, Qt 6, SFML, OpenCV, Python 3.15 | OpenCV projesi için Visual Studio (C++) |
| `dotnet` | yoksa .NET SDK 10 | – |
| `mobile` | – | Node.js, Android SDK, Flutter |
| `unity` | – | Unity CLI ve Unity 6000.7.0f1 |

## MySQL isteyen projeler

E-Library, Kitap-Okuma-Oneri, OCR-Fis-Okuma ve Pek-Flix `127.0.0.1:3306` adresinde MySQL bekler. Docker Desktop açıkken hepsinin veritabanını tek komut hazırlar:

```powershell
docker compose -f scripts\mysql\docker-compose.yml up -d
```

Kendi MySQL sunucunuzu kullanacaksanız projenin `database\schema.sql` dosyasını bir kez yönetici hesabıyla çalıştırın (cmd: `mysql -u root -p < database\schema.sql`). Bağlantı ayarı exe'nin yanındaki `db.properties` (Java) veya `appsettings.json` (E-Library) dosyasındadır.

## Projeler

| Klasör | Çıktı (`dist\<Klasör>\`) | Not |
|--------|--------------------------|-----|
| Altın-Toplama-Oyunu | `AltinToplamaOyunu.exe` | |
| Android-GoogleMaps-RestFul | `api\YazLab23.exe` + `android\YazLab23.apk` | API: http://127.0.0.1:5050. Harita için Google Maps anahtarı gerekir |
| Asansor-Thread | `AsansorThread.exe` | Konsol; ayrıca `web-ui\index.html` |
| AStar-Maze-Solver | `AStarMazeSolver.exe` | |
| Dijkstra-Algorithm-Prolab | `dijkstra.exe` | Konsol |
| E-Library | `ELibrary.exe` | MySQL |
| En-Kisa-Yol-Algoritmasi | `en_kisa_yol.exe`, `matris.exe`, `kruskal_ascii.exe`, `kruskal_konsol.exe` | |
| Fuzzy-Logic-Chip-Quality-Control | `chip_kalite.exe` | |
| Gezgin-Kargo-Problemi | `GezginKargo.exe` | |
| Gezgin-Zeplin | `GezginZeplin.exe` | |
| Gezgin-Zeplin-Projesi | `GezginZeplin.exe` | |
| Graphics-In-Java | `RobotSimulasyonu.exe` | |
| GUI-Dijkstra | `GuiDijkstra.exe` | |
| GVision-Api-ReactNative | `NesneFind.apk` | Kamera; sonuç için `GOOGLE_VISION_API_KEY` ile yeniden derleme |
| Hashing | `hashing.exe`, `hashing_grafik.exe` | |
| Havuz-Problemi | `HavuzProblemi.exe` | |
| Huffman-Deflate | `huffman-deflate.exe` | Konsol: `huffman-deflate.exe girdi çıktı` |
| Java-Rmi-Color-Quantization | `RenkIndirgeme.exe` | Önce `OctreeSunucu.exe` ve `MedianCutSunucu.exe` |
| Kitap-Okuma-Oneri | `KitapOneri.exe` | MySQL |
| Kutuphane-Otomasyon | `SahaneKutuphane.exe` | http://127.0.0.1:5052 |
| LZ77-QT | `lz77_qt.exe` | |
| Matematik-Carki | `carki.exe` | Konsol |
| Maze-Q-Learning | `labirent.exe` | |
| Mobil-Haber-Uygulamasi | `HaberUygulamasi.apk` | PHP servisi: klasördeki `docker-compose.yml` (http://127.0.0.1:8000) |
| Muggle-Analyzer-Engine | `MuggleAnalyzerEngine.exe` | http://127.0.0.1:5051, internet |
| Nokta-Dosyaları | `nokta.exe` | Konsol |
| OCR-Fis-Okuma | `OcrFisOkuma.exe` | MySQL |
| OpenCV-Image-Processing | `yazLabProject1.exe` | |
| Paint-Demo | `paint.exe` | |
| Pek-Flix | `PekFlix.exe` | MySQL |
| Pokemon-Kart-Oyunu | `PokemonKartOyunu.exe` | |
| Prolab1-Kavsak | `kavsak.exe` | Konsol ve grafik penceresi birlikte |
| Prolab-Netflix-Clone | `NetflixClone.exe` | |
| Puzzle-Game | `PuzzleOyunu.exe` | |
| Puzzle-Game-RGB | `YazLab21.exe` | |
| Shortest-Path-Star-Wars-Game | `StarWarsEnKisaYol.exe` | |
| Smurf-Maze | `SmurfMaze.exe` | OpenGL |
| Snake-C | `snake.exe` | Konsol, WASD |
| Sporcu-Kart-Oyunu | `SporcuKartOyunu.exe` | |
| Star-Wars-Maze | `StarWarsMaze.exe` | |
| Swipe-Correct-Word-Game | `SwipeCorrectWord.exe` | |
| Tic-Tac-Toe | `TicTacToe.exe` | Konsol |
| YazLab-Asansor-Thread | `YazLabAsansor.exe` | |
| Yazlab-Haritali | `YazlabHaritali.apk` | Kendi `google-services.json` dosyanızla yeniden derleme |
| Yemek-Kitabi | `YemekKitabi.exe` | |
| Yuv-Rgb | `yuv_rgb_cli.exe` | `.yuv` dosyasını exe'nin üzerine sürükleyin |

## Sorun giderme

- **Exe üretilemedi:** `dist\_logs\<Proje>.log` dosyasının sonuna bakın.
- **Windows SmartScreen uyarısı:** Exe'ler imzasızdır. *Ek bilgi → Yine de çalıştır* seçin.
- **"MySQL sunucusuna ulaşılamadı":** Sunucu çalışmıyordur ya da `db.properties` / `appsettings.json` ayarı yanlıştır.
- **Web projesi kapanmıyor:** Siyah konsol penceresini kapatın.
- **Yeni proje klasörüne `RUN.bat`:** `scripts\generate-project-run-bats.ps1`
