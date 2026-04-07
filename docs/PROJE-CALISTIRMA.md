# Projeleri çalıştırma rehberi

Bu dosya, depo kökündeki her bir proje klasörü için **nasıl çalıştırılacağını** özetler. Otomasyon `scripts\run-project.ps1` ile yapılır; çoğu klasörde **`RUN.bat`** bu betiği çağırır.

---

## Hızlı başlangıç

1. Projeyi **depo kökünün altında** tutun (klasörü başka yere taşırsanız `RUN.bat` kökü bulamayabilir).
2. İlgili proje klasöründe **`RUN.bat`** dosyasına çift tıklayın veya:
   ```powershell
   cd "C:\yol\kou-lab\Ornek-Proje"
   powershell -NoProfile -ExecutionPolicy Bypass -File "..\scripts\run-project.ps1" -ProjectDir (Get-Location).Path
   ```
3. Yeni proje eklendiğinde tüm klasörlere `RUN.bat` yazdırmak için:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "scripts\generate-project-run-bats.ps1"
   ```

### Ortak araçlar (`.tools`)

Birçok betik, repoda **`.tools`** altına kurulan araçları kullanır (`.gitignore` içindedir):

| Araç | Kullanıldığı yerler |
|------|---------------------|
| **llvm-mingw** (`llvm-mingw-20241119-ucrt-x86_64`) | C/C++: Snake, Dijkstra, Matematik-Çarkı, Huffman, Prolab1-Kavsak, Hashing yedek derleme |
| **OpenCV** (VC16 build) | OpenCV-Image-Processing |
| **Maven / JDK** | `scripts\set-java-maven-env.ps1`, `scripts\bootstrap-maven.ps1` — Java projeleri |
| **.NET SDK** (opsiyonel taşınır) | `\.tools\dotnet-sdk\dotnet.exe` — tek `csproj`, bazı `sln` |

Kurulum özetleri için kök `README.md` içindeki **Kullanım Notları** bölümüne bakın.

---

## `run-project.ps1` karar sırası (özet)

Betik önce **klasör adına ve dosyalara** göre özel kurallar uygular, sonra genel kurallara geçer:

1. **OpenCV-Image-Processing** → MSBuild + `x64\Release\yazLabProject1.exe`
2. **Yuv-Rgb** → `RUN.bat` (MSVC ile derler, etkileşimli çalıştırır)
3. **Prolab1-Kavsak** → `build-prolab1-mingw.ps1` + `prolab1-build.exe`
4. **Huffman-Deflate** → g++ ile `huffman-deflate.exe`
5. **Hashing** → `compile.bat` veya hazır exe / g++
6. **Snake-C**, **Dijkstra-Algorithm-Prolab**, **Matematik-Carki** → `main.c` + gcc → `snake.exe` / `dijkstra.exe` / `carki.exe`
7. **Paint-Demo** → `paint.exe` varsa çalıştır
8. **Gezgin-Kargo-Problemi** → `maven\` altında `mvn package` + JAR
9. Kökte **pom.xml** → `mvn exec:java` veya `mvn package` + JAR
10. Kökte **tek** `*.csproj` → `dotnet run -c Release`
11. Kökte **\*.sln** → `dotnet build -c Release` + Release altında bulunan ilk uygun `.exe`
12. **package.json** (4 seviye derinliğe kadar ilk bulunan) → `npm install` + `npm run start`
13. **main.py** → `requirements.txt` varsa `pip install`, sonra `python -O main.py` veya `py -3 -O`
14. **En-Kisa-Yol-Algoritmasi** → `Matris\main.exe` (önceden derlenmiş)
15. **LZ77-QT** → `build\Release\lz77_qt.exe` varsa çalıştırır; yoksa Qt/CMake ile derleme mesajı
16. Uygun kural yoksa mesaj + `README.md` okuma önerisi, çıkış kodu `1`

---

## Proje bazlı tablo

Aşağıdaki sütunlar **`RUN.bat` / `run-project.ps1`** davranışını yansıtır. “Manuel” sütunu, betiğin yetmediği veya ek adım gerektiren durumlardır.

| Klasör | RUN ile ne olur? | Ön koşullar | Manuel / not |
|--------|------------------|-------------|--------------|
| **Altin-Toplama-Oyunu** | Maven (`exec:java` veya JAR) | JDK, Maven | `scripts\set-java-maven-env.ps1` |
| **Android-GoogleMaps-RestFul** | `RUN.bat` → `scripts\start-yazlab23-api.ps1` (IIS Express :5050) | IIS Express, LocalDB, Android Studio | `Database\Schema.sql`, `api_config.xml`; tam akis: `README.md` |
| **Asansor-Thread** | Maven | JDK, Maven | `YazLab-Asansor-Thread` ile benzer; Web UI için README |
| **AStar-Maze-Solver** | Maven `exec:java` | JDK, Maven | |
| **Dijkstra-Algorithm-Prolab** | gcc → `dijkstra.exe` | llvm-mingw `.tools` | Veri dosyaları proje README |
| **E-Library** | `E-Library.sln` (2 csproj olduğu için sln dalı) | .NET SDK, MySQL | Veritabanı bağlantısı |
| **En-Kisa-Yol-Algoritmasi** | `Matris\main.exe` | Önceden derlenmiş exe | Yoksa CMake: `En-Kisa-Yol-Algoritmasi\CMakeLists.txt` |
| **Fuzzy-Logic-Chip-Quality-Control** | `main.py` | Python 3, pip | `requirements.txt` |
| **Gezgin-Kargo-Problemi** | `maven\pom.xml` → JAR | JDK, Maven | |
| **Gezgin-Zeplin** | Maven | JDK, Maven | JavaFX gerekebilir: README |
| **Gezgin-Zeplin-Projesi** | Maven | JDK, Maven | |
| **Graphics-In-Java** | Maven | JDK, Maven | Makefile/Linux veya IDE |
| **GUI-Dijkstra** | Maven | JDK, Maven | JavaFX |
| **GVision-Api-ReactNative** | İlk `package.json` (genelde 4 derinlik içi) | Node, Android SDK | `npm run android` vb.; API anahtarları |
| **Hashing** | `compile.bat` veya g++ | MinGW veya `.tools` | |
| **Havuz-Problemi** | Maven | JDK, Maven | Çoğu zaman `mvn javafx:run` — README |
| **Huffman-Deflate** | g++ → `huffman-deflate.exe` | llvm-mingw | Konsol: `huffman-deflate.exe girdi çıktı` |
| **Java-Rmi-Color-Quantization** | Maven | JDK, Maven | RMI: `rmiregistry`, sıra README |
| **Kitap-Okuma-Oneri** | Maven | JDK, Maven, MySQL | JavaFX / `javafx:run` — README |
| **LZ77-QT** | `build\Release\lz77_qt.exe` | Qt 5/6 (MSVC), CMake veya Qt Creator `MetinAzalt.pro` | `build-vs.ps1`, `README.md` |
| **Matematik-Carki** | gcc → `carki.exe` | llvm-mingw | |
| **Maze-Q-Learning** | `main.py` | Python | |
| **Mobil-Haber-Uygulamasi** | Bulunan `package.json`’a göre npm | Node; PHP için alt klasör | RN: `Mobil - React Native\`; PHP: `Web Servis-*\` |
| **Muggle-Analyzer-Engine** | Kökte tek `MuggleAnalyzerEngine.csproj` → `dotnet run -c Release` | .NET SDK | ASP.NET MVC: tarayıcıda test için genelde **Visual Studio** ile `.sln` açmak daha uygun |
| **Nokta-Dosyaları** | makefile ile **otomatik değil** (betikte kural yok) | gcc, make | `make` veya `gcc ... main.c` — klasörde `makefile` |
| **Nokta-Dosyalari** | Sadece README | — | Kaynak `Nokta-Dosyaları` ile aynı değil; açıklama için README |
| **OCR-Fis-Okuma** | Maven | JDK, Maven, Tesseract, MySQL | README |
| **OpenCV-Image-Processing** | MSBuild + exe | Visual Studio C++, OpenCV `.tools` veya `OPENCV_DIR` | `README.md`, PATH |
| **Paint-Demo** | `paint.exe` | Önceden derlenmiş exe | |
| **Pek-Flix** | Maven | JDK, Maven | JavaFX — README |
| **Pokemon-Kart-Oyunu** | Maven | JDK, Maven | |
| **Prolab1-Kavsak** | MinGW script → `prolab1-build.exe` | llvm-mingw | MSVC `bgi.vcxproj` alternatif |
| **Prolab-Netflix-Clone** | Maven | JDK, Maven, Access/ODBC | README |
| **Puzzle-Game** | `dotnet run` → `Puzzle Oyunu.csproj` | .NET SDK | |
| **Puzzle-Game-RGB** | `dotnet run` → `YazLab21.csproj` | .NET SDK | |
| **Shortest-Path-Star-Wars-Game** | Maven | JDK, Maven | |
| **Smurf-Maze** | Maven (LWJGL) | JDK, Maven, native kütüphaneler | README |
| **Snake-C** | gcc → `snake.exe` | llvm-mingw | Windows konsol |
| **Sporcu-Kart-Oyunu** | Maven | JDK, Maven | JavaFX |
| **Star-Wars-Maze** | Maven | JDK, Maven | |
| **Swipe-Correct-Word-Game** | **Otomatik yok** (Unity) | Unity Editor | Projeyi Unity ile aç |
| **Tic-Tac-Toe** | Maven | JDK, Maven | |
| **YazLab-Asansor-Thread** | `pom.xml` çok minimal; build plugin yoksa Maven sınırlı | JDK | `Asansor-Thread` README’sine bakın; IDE ile çalıştırma |
| **Yazlab-Haritali** | **Otomatik yok** (Flutter) | Flutter SDK | `flutter pub get` → `flutter run` |
| **Yemek-Kitabi** | Maven | JDK, Maven | SQLite; JavaFX — README |
| **Yuv-Rgb** | `RUN.bat` / `compile-cli-msvc.bat` | MSVC C++17 | `Yuv-Rgb\README.md`, `BUILD.md` |

### `YazLab-Asansor-Thread`

`pom.xml` yalnızca derleyici sürümü içeriyorsa `mvn` hedefi tanımsız kalabilir. Çalıştırma için **Asansor-Thread** veya ilgili README / IDE kullanın.

---

## Betik dışı yaygın komutlar

| Tür | Örnek |
|-----|--------|
| Maven (tek proje) | `mvn -q exec:java` veya `mvn -q package -DskipTests` sonra `java -jar target\....jar` |
| JavaFX | `mvn javafx:run` (pom’da plugin varsa) |
| Flutter | `cd Yazlab-Haritali` → `flutter pub get` → `flutter run` |
| Unity | Unity Hub → Add → `Swipe-Correct-Word-Game` → Play |
| CMake (En-Kısa yol vb.) | `cmake -S . -B build -DCMAKE_BUILD_TYPE=Release` → `cmake --build build` |

---

## Sorun giderme

- **`RUN.bat` “kok bulunamadı”** → `RUN.bat` proje klasöründe olmalı; `scripts\run-project.ps1` üst dizinlerde aranır.
- **gcc / g++ bulunamadı** → `\.tools\llvm-mingw-...\bin` kurulu mu kontrol edin.
- **OpenCV DLL** → `scripts\add-opencv-bin-to-user-path.ps1` veya `OpenCV-Image-Processing\README.md`.
- **Maven / Java** → `scripts\bootstrap-maven.ps1` ve `JAVA_HOME`.

Detaylı doğrulama için (ortamınıza göre): `scripts\verify-runnable-outputs.ps1`.
