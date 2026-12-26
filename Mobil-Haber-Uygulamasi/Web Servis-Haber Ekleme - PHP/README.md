# 📰 Mobil Haber Uygulaması - PHP Backend

PHP tabanlı haber yönetim sistemi ve REST API servisi.

## 🚀 Hızlı Başlangıç

### 1️⃣ PHP Sunucusunu Başlat

**Seçenek A: Docker (Önerilen, PHP ve MySQL kurmak gerekmez)**

Bir üst klasörde (`Mobil-Haber-Uygulamasi`):
```powershell
docker compose up -d --build
```
Veritabanı ilk açılışta kendiliğinden kurulur; 2. ve 3. adım gerekmez.

**Seçenek B: PowerShell Script**
```powershell
.\baslat.ps1        # yalnızca bu bilgisayar
.\baslat.ps1 -Ag    # aynı ağdaki telefon da erişsin
```

**Seçenek C: Batch Dosyası**
```cmd
baslat.bat
baslat.bat ag
```

**Seçenek D: Manuel Başlatma**
```powershell
cd "Web Servis-Haber Ekleme - PHP"
php -S 127.0.0.1:8000
```

### 2️⃣ Veritabanı Kurulumu

1. phpMyAdmin'e gidin (`http://localhost/phpmyadmin`)
2. `admin_paneli.sql` dosyasını root ile import edin (`admin paneli` veritabanını ve `kou` kullanıcısını oluşturur)

Eski sürümden kalan veritabanında parola düz metindir ve artık kabul edilmez; bir kez `php parola-ayarla.php admin` çalıştırın.

### 3️⃣ Yapılandırma

Ayarlar koda yazılmaz, ortam değişkenlerinden okunur:

| Değişken | Varsayılan |
|----------|------------|
| `DB_HOST` | `127.0.0.1` |
| `DB_PORT` | `3306` |
| `DB_USER` | `kou` |
| `DB_PASSWORD` | `kou_lab` |
| `DB_NAME` | `admin paneli` |

`admin_paneli.sql` bu veritabanını ve `kou` kullanıcısını oluşturur (root ile import edin). Örnek: `$env:DB_PASSWORD = "..."; .\baslat.ps1`

### 4️⃣ Test

- **Giriş Sayfası:** `http://localhost:8000/giris.php`
  - Kullanıcı: `admin`
  - İlk şifre: `123456` (değiştirmek için: `php parola-ayarla.php admin`, Docker'da `docker compose exec web php parola-ayarla.php admin`)
- **JSON API:** `http://localhost:8000/json.php?json`
- **Admin Panel:** `http://localhost:8000/admin.php`

## 📱 Mobil Uygulama Entegrasyonu

Mobil uygulama adresi derlemede `EXPO_PUBLIC_API_URL` ortam değişkeninden (ya da `.env` dosyasından) alır, kodda IP yazılı değildir:

- Emülatör: `http://10.0.2.2:8000` (varsayılan)
- USB ile bağlı telefon: `http://localhost:8000` + `adb reverse tcp:8000 tcp:8000`
- Aynı Wi-Fi'daki telefon: `http://BILGISAYAR_IP:8000` + sunucuyu `.\baslat.ps1 -Ag` ile açın

Adres değişince APK'yı yeniden üretin (`scripts\build-mobile.ps1 -Project Mobil-Haber-Uygulamasi`).

## 📋 API Endpoint'leri

| Endpoint | Açıklama |
|----------|----------|
| `GET /json.php?json` | Tüm haberleri getir |
| `POST /json.php?view&id=1` | Haber görüntülenme sayısını artır |
| `POST /json.php?like&id=1` | Haberi beğen |
| `POST /json.php?dislike&id=1` | Haberi beğenme |
| `POST /json.php?notification` | Yeni haber bildirimi kontrolü |

## 📂 Dosya Yapısı

```
Web Servis-Haber Ekleme - PHP/
├── admin.php          # Admin paneli (haber ekleme)
├── giris.php          # Kullanıcı giriş sayfası
├── json.php           # JSON API endpoint
├── dbConfig.php       # Veritabanı bağlantısı, oturum ve CSRF yardımcıları
├── parola-ayarla.php  # Admin parolasını değiştirir (komut satırı)
├── .htaccess          # Betik ve notları tarayıcıya kapatır (Apache)
├── index.php          # Ana sayfa (yönlendirme)
├── baslat.ps1         # PowerShell başlatma scripti
├── baslat.bat         # Batch başlatma scripti

../admin_paneli.sql    # Veritabanı şeması
../docker-compose.yml  # Apache + PHP + MySQL
```

## 🔧 Sorun Giderme

### PHP Bulunamadı Hatası
XAMPP veya WAMP kurmanız gerekiyor:
- **XAMPP:** https://www.apachefriends.org/download.html
- **WAMP:** https://www.wampserver.com/

XAMPP kurduktan sonra:
```powershell
C:\xampp\php\php.exe -S 127.0.0.1:8000
```

### Veritabanı Bağlantı Hatası
1. MySQL servisi çalışıyor mu? (XAMPP/WAMP Control Panel)
2. `DB_*` ortam değişkenleri doğru mu?
3. Veritabanı import edildi mi?

### Mobil Uygulama Bağlanamıyor
1. ✅ PHP sunucusu çalışıyor mu? (gerçek telefon için `-Ag` ile)
2. ✅ Firewall port 8000'e izin veriyor mu?
3. ✅ Telefon ve bilgisayar aynı Wi-Fi ağında mı?
4. ✅ APK doğru `EXPO_PUBLIC_API_URL` ile mi üretildi?

## 📝 Admin Panel Kullanımı

1. `giris.php` sayfasından giriş yapın
2. `admin.php` sayfasında haber ekleyin:
   - **Resim:** Haber görsel URL'si (http/https)
   - **Başlık:** Haber başlığı
   - **Tarih:** Yayınlanma tarihi
   - **Tür:** Gundem, Spor, Egitim, Ekonomi
   - **İçerik:** Haber metni

## ⚠️ Güvenlik Uyarısı

- Sorgular parametrelidir, parolalar `password_hash` ile saklanır, formlar CSRF anahtarı taşır, çıktılar kaçışlanır.
- İlk admin parolası (`123456`) herkesçe bilinir: sunucuyu ağa açmadan (`-Ag`) önce değiştirin.
- Beğeni/görüntülenme servisleri kimlik doğrulaması istemez ve trafik şifresiz HTTP'dir; internete açmayın.

## 📞 Destek

Sorun yaşarsanız:
1. `BASLAT_DETAYLI.md` dosyasını okuyun
2. PHP ve MySQL loglarını kontrol edin
3. Tarayıcı konsolunu kontrol edin

---

**Başarılar!** 🎉

