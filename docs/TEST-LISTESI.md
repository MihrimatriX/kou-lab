# Elle deneme listesi

Projeler derlendi ve paketlendi, ama uygulamalar açılıp denenmedi. Her proje için önce exe'nin açıldığına, sonra yanındaki adıma bakın. Bir şey ters giderse projenin adını ve ekrandaki mesajı not edin.

`RUN.bat` ya da `dist\<Proje>\` içindeki exe ile başlatabilirsiniz.

## 1. Hazırlık gerektirmeyenler

**Oyunlar**
- [ ] **Altın-Toplama-Oyunu:** Varsayılan ayarla ve çok küçük bir tahtayla birer oyun bitirin.
- [ ] **Pokemon-Kart-Oyunu:** Bir oyunu sonuna kadar oynayın.
- [ ] **Puzzle-Game:** JPG/PNG seçin, karıştırın, bitirin; skor kaydedilmeli.
- [ ] **Puzzle-Game-RGB:** İsim girin, dosya açın, karıştırın, parça değiştirin; `score.txt` oluşmalı.
- [ ] **Shortest-Path-Star-Wars-Game:** Konsola S veya M yazın, pencerede oynayın, kenardaki kapılardan geçin.
- [ ] **Smurf-Maze:** Karakter seçip bir tur oynayın (OpenGL sürücüsü gerekir).
- [ ] **Snake-C:** WASD ile en az iki yem yiyin.
- [ ] **Sporcu-Kart-Oyunu:** Bir oyun bitirin; kart seçmeden karşılaştırmaya basın.
- [ ] **Star-Wars-Maze:** Ok tuşlarıyla hareket edin.
- [ ] **Swipe-Correct-Word-Game:** Harfleri fareyle sürükleyerek İngilizce bir kelime yazın; puan artmalı.
- [ ] **Tic-Tac-Toe:** Oyunu kaydedin, kapatıp açın, kaydı yükleyin.

**Algoritma ve simülasyon**
- [ ] **Asansor-Thread:** 10 saniye bekleyin, Enter ile kapatın. Sonra `web-ui\index.html` sayfasını açıp *Başlat* deyin.
- [ ] **AStar-Maze-Solver:** Duvar çizin, rastgele harita üretin, aramayı başlatın.
- [ ] **Dijkstra-Algorithm-Prolab:** İki şehir seçin, menüden çıkın.
- [ ] **En-Kisa-Yol-Algoritmasi:** `en_kisa_yol.exe` ile 3-5 düğüm girin, pencere açılmalı. `matris.exe` sonucu ekrana değil txt dosyalarına yazar.
- [ ] **Fuzzy-Logic-Chip-Quality-Control:** İlk grafiği kapatın, 0-99 arası bir sıra numarası girin.
- [ ] **Gezgin-Kargo-Problemi:** 5-6 şehir seçin, *ROTA BUL*, sonra *DUR*.
- [ ] **Gezgin-Zeplin:** 34 → 6, 20 yolcu, *Max. Hesapla*. Plakaya harf yazınca uyarı vermeli.
- [ ] **Gezgin-Zeplin-Projesi:** İki şehir seçip hesaplayın; rota çizilmeli, `ek\` dosyaları yenilenmeli.
- [ ] **Graphics-In-Java:** Bir örümcek, bir hibrit robot deneyin. Hibritin kolu artık girdiğiniz hareketi yapıyor, önceden yok sayılıyordu.
- [ ] **GUI-Dijkstra:** Düğüm ve kenar ekleyip yol bulun; bağlantısız düğümde mesaj çıkmalı.
- [ ] **Hashing:** İki exe'yi de çalıştırın; `hashing_grafik.exe` sonda grafik gösterir.
- [ ] **Havuz-Problemi:** Musluk sayısı girin, grafı kurun, başlangıç ve bitiş seçip maksimum akışa bakın.
- [ ] **Huffman-Deflate:** Çalıştırın, `output.txt` dosyasını açın.
- [ ] **Java-Rmi-Color-Quantization:** Önce `OctreeSunucu.exe` ve `MedianCutSunucu.exe`, sonra `RenkIndirgeme.exe`; bir JPG ve bir PNG deneyin.
- [ ] **LZ77-QT:** Metin sıkıştırıp açın, aynı metin dönmeli.
- [ ] **Matematik-Carki:** Çarkı çevirin, 2x2 veya 3x3 matris girin.
- [ ] **Maze-Q-Learning:** 13x13 labirent, eğitim, *Eğitimi Bitir*; grafik çıkmalı.
- [ ] **Nokta-Dosyaları:** Bütün menü seçeneklerini deneyin; 2 ve 5 büyük dosyalarda sürer.
- [ ] **Prolab1-Kavsak:** Konsol ve grafik penceresini birlikte açık tutun, soruları konsolda yanıtlayın.
- [ ] **YazLab-Asansor-Thread:** Birkaç dakika açık bırakın, donmamalı.

**Görüntü ve veri**
- [ ] **OpenCV-Image-Processing:** JPG açın, 20'den fazla işlem yapın, geri alın, kaydedin.
- [ ] **Paint-Demo:** Araçlara çift tıklayın, çizgi kalınlığını değiştirin, kaydedip yükleyin.
- [ ] **Yuv-Rgb:** `.yuv` dosyanız varsa exe'nin üzerine sürükleyin (depoda örnek yok).
- [ ] **Prolab-Netflix-Clone:** Kayıt olun, bir program izleyip puan verin, kapatıp açınca kayıt durmalı.
- [ ] **Yemek-Kitabi:** Malzemeli ve malzemesiz tarif ekleyin; yeni *Tarifi Düzenle* ve *Tarifi Sil* düğmelerini deneyin.

**Tarayıcıda açılanlar** (siyah konsol penceresini kapatınca durur)
- [ ] **Kutuphane-Otomasyon:** `admin`/`123` ile resimli kitap ekleyin, düzenleyin, silin. `uye`/`123` ile kitap alıp verin. Editör ve tabloların görünümüne bakın, ikisi de yeni ana sürüme geçti.
- [ ] **Muggle-Analyzer-Engine:** Bir site analiz edin, iki site karşılaştırın. `http://localhost` reddedilmeli.
- [ ] **Android-GoogleMaps-RestFul (API):** Kampanyalar, Kullanıcılar ve Help sayfalarını açın.

## 2. MySQL isteyenler

Docker Desktop açıkken bir kez: `docker compose -f scripts\mysql\docker-compose.yml up -d`

- [ ] **E-Library:** Kayıt olun, giriş yapın; yanlış şifre artık reddedilmeli.
- [ ] **Kitap-Okuma-Oneri:** `testuser1`/`test123` ile 10 kitap oylayın, önerileri açın. Yönetici: `admin`/`admin123`.
- [ ] **OCR-Fis-Okuma:** `admin`/`admin123` ile `fis2.jpg` okutun, kaydı firma adının bir parçasıyla arayın, silin.
- [ ] **Pek-Flix:** `demo@pekflix.local`/`demo123` ile bir program seçip *İZLE*; son iki sütun değişmeli.
- [ ] Sunucuyu durdurup (`docker compose -f scripts\mysql\docker-compose.yml down`) birini açın; Türkçe hata mesajı çıkmalı.

## 3. Telefon uygulamaları

Bunlar exe değil APK'dır. Emülatör açıkken ya da telefon USB hata ayıklamayla bağlıyken `adb install -r <apk yolu>` ile kurulur. Hazır APK'lar anahtarsız derlendi: açılırlar, ama Google ve Firebase isteyen bölümler kendi anahtarınızı ekleyip yeniden derleyene kadar çalışmaz.

- [ ] **Android-GoogleMaps-RestFul (uygulama):** Önce `api\YazLab23.exe` açık olsun. Emülatörde kayıt olun, giriş yapın; aynı adla ikinci kayıt ve yanlış şifre reddedilmeli. X, Y ve eşik girip menüden kampanya türü seçin. Harita `MAPS_API_KEY` ister.
- [ ] **Mobil-Haber-Uygulamasi:** Önce uygulamanın açıldığına bakın: APK küçültülerek derlendi, olası bir hata ancak açılışta görünür. Klasöründe `docker compose up -d --build`. `http://127.0.0.1:8000/giris.php` adresinde `admin`/`123456` ile haber ekleyin. Emülatörde haberi açın, beğenin; sayaç artmalı.
- [ ] **GVision-Api-ReactNative:** Kamera iznini verip fotoğraf çekin. Sonuç için `GOOGLE_VISION_API_KEY` gerekir, yoksa hata mesajı çıkmalı.
- [ ] **Yazlab-Haritali:** Kendi `google-services.json` dosyanızla derleyin. *En uzun mesafe* listesini ve iki tarih arası *en az mesafe* sorgusunu deneyin. Diğer düğmeler ilk sürümde de tamamlanmamıştı, sonuç göstermezler.

Anahtarla yeniden derleme örneği:

```powershell
$env:MAPS_API_KEY = "anahtarınız"
powershell -ExecutionPolicy Bypass -File scripts\build-mobile.ps1 -Project Android-GoogleMaps-RestFul
```
