# 🚀 PHP Backend Başlatma Rehberi - Detaylı

## 📋 Ön Gereksinimler

> Docker Desktop varsa PHP ve MySQL kurmanız gerekmez: `Mobil-Haber-Uygulamasi` klasöründe `docker compose up -d --build`.

### 1. PHP Kurulumu

#### Seçenek A: XAMPP Kullanımı (Önerilen - Windows için kolay)
1. [XAMPP İndir](https://www.apachefriends.org/download.html) - PHP 8.x sürümünü seçin
2. Kurulum yapın
3. XAMPP Control Panel'i açın
4. Apache ve MySQL servislerini başlatın
5. PHP klasörünü `C:\xampp\htdocs\haber` dizinine kopyalayın
6. Tarayıcıda `http://localhost/haber` adresine gidin

#### Seçenek B: PHP Standalone Kurulumu
1. [PHP Windows İndir](https://windows.php.net/download/) - Thread Safe sürüm
2. ZIP dosyasını açın (örn: `C:\php`)
3. `php.ini-development` dosyasını `php.ini` olarak kopyalayın
4. `php.ini` dosyasında şu satırları aktif edin:
   ```
   extension_dir = "ext"
   extension=mysqli
   ```
5. PATH ortam değişkenine PHP klasörünü ekleyin

#### Seçenek C: WAMP Kullanımı
1. [WAMP İndir](https://www.wampserver.com/)
2. Kurulum yapın ve servisleri başlatın
3. PHP klasörünü `C:\wamp64\www\haber` dizinine kopyalayın

### 2. MySQL/MariaDB Kurulumu

XAMPP/WAMP ile birlikte gelir. Ayrıca kurmanız gerekmiyorsa:
1. [MySQL İndir](https://dev.mysql.com/downloads/mysql/) veya
2. [MariaDB İndir](https://mariadb.org/download/)

### 3. Veritabanı Kurulumu

1. phpMyAdmin'e gidin:
   - XAMPP: `http://localhost/phpmyadmin`
   - WAMP: `http://localhost/phpmyadmin`

2. SQL dosyasını import edin:
   - Sol menüden "İçe Aktar" (Import) sekmesine gidin
   - `admin_paneli.sql` dosyasını seçin
   - "Git" butonuna tıklayın

3. Veritabanı (`admin paneli`) ve `kou` kullanıcısı oluşturulacak

## ⚙️ Yapılandırma

### Veritabanı Ayarları

Ayarlar koda yazılmaz, ortam değişkenlerinden okunur:

| Değişken | Varsayılan |
|----------|------------|
| `DB_HOST` | `127.0.0.1` |
| `DB_PORT` | `3306` |
| `DB_USER` | `kou` |
| `DB_PASSWORD` | `kou_lab` |
| `DB_NAME` | `admin paneli` |

`admin_paneli.sql` bu veritabanını ve `kou` kullanıcısını oluşturur (root ile import edin). Örnek: `$env:DB_PASSWORD = "..."; .\baslat.ps1`

### API URL Yapılandırması (Mobil Uygulama için)

Mobil uygulama adresi derlemede `EXPO_PUBLIC_API_URL` ortam değişkeninden (ya da `.env` dosyasından) alır, kodda IP yazılı değildir:

- Emülatör: `http://10.0.2.2:8000` (varsayılan)
- USB ile bağlı telefon: `http://localhost:8000` + `adb reverse tcp:8000 tcp:8000`
- Aynı Wi-Fi'daki telefon: `http://BILGISAYAR_IP:8000` + sunucuyu `.\baslat.ps1 -Ag` ile açın

Adres değişince APK'yı yeniden üretin (`scripts\build-mobile.ps1 -Project Mobil-Haber-Uygulamasi`).

## 🚀 Sunucuyu Başlatma

### Yöntem 1: PHP Built-in Server (XAMPP/WAMP/Standalone PHP)

Terminalde (PowerShell veya CMD):

```powershell
cd "Mobil-Haber-Uygulamasi\Web Servis-Haber Ekleme - PHP"
.\baslat.ps1        # yalnızca bu bilgisayar
.\baslat.ps1 -Ag    # aynı ağdaki telefon da erişsin
```

**Not**: Port 8000 kullanılamıyorsa farklı bir port kullanın:
```powershell
php -S 127.0.0.1:8080
```

### Yöntem 2: XAMPP/WAMP Apache Kullanımı

1. XAMPP/WAMP Control Panel'de Apache'yi başlatın
2. Tarayıcıda şu adresleri test edin:
   - `http://localhost/haber/giris.php` - Giriş sayfası
   - `http://localhost/haber/json.php?json` - JSON API
   - `http://localhost/haber/admin.php` - Admin paneli (giriş gerekli)

## ✅ Test Etme

### 1. Veritabanı Bağlantısı
Tarayıcıda açın: `http://localhost:8000/json.php?json`

**Beklenen Sonuç**: JSON formatında haber listesi

**Hata Alırsanız**:
- MySQL servisi çalışıyor mu?
- `DB_*` ortam değişkenleri doğru mu?
- Veritabanı import edildi mi?

### 2. Admin Girişi
1. `http://localhost:8000/giris.php` adresine gidin
2. Giriş bilgileri:
   - **Kullanıcı Adı:** `admin`
   - **İlk parola:** `123456` (değiştirmek için: `php parola-ayarla.php admin`)

### 3. Haber Ekleme
1. Admin paneline giriş yaptıktan sonra `admin.php` sayfası açılır
2. Formu doldurup haber ekleyin
3. JSON API'de yeni haberi görün

### 4. Mobil Uygulama Testi
1. APK'yı doğru `EXPO_PUBLIC_API_URL` ile üretip kurun (yukarıdaki "API URL Yapılandırması")
2. Uygulamayı açın, listeyi aşağı çekerek yenileyin

## 🔧 Sorun Giderme

### "php: command not found" Hatası
- PHP PATH'e eklenmemiş olabilir
- XAMPP/WAMP kullanıyorsanız tam path ile çalıştırın:
  ```powershell
  C:\xampp\php\php.exe -S 127.0.0.1:8000
  ```

### "Connection refused" (Mobil Uygulama)
- ✅ PHP sunucusu ağa açık mı? (`.\baslat.ps1 -Ag`)
- ✅ Firewall port 8000'e izin veriyor mu?
  ```powershell
  # Windows Firewall'da port açmak için:
  New-NetFirewallRule -DisplayName "PHP Server" -Direction Inbound -LocalPort 8000 -Protocol TCP -Action Allow
  ```
- ✅ Telefon ve bilgisayar aynı Wi-Fi ağında mı?
- ✅ APK doğru IP adresiyle mi üretildi?

### "Database connection failed" Hatası
- ✅ MySQL/MariaDB servisi çalışıyor mu?
- ✅ `DB_*` ortam değişkenleri doğru mu?
- ✅ Veritabanı oluşturuldu mu? (phpMyAdmin'de kontrol edin)

### Port Kullanımda Hatası
Farklı bir port kullanın:
```powershell
php -S 127.0.0.1:8080
```

`EXPO_PUBLIC_API_URL` değerinde de portu güncelleyip APK'yı yeniden üretin.

## 📱 Mobil Uygulama Entegrasyonu

### API Endpoint'leri

1. **Tüm Haberleri Getir:**
   ```
   GET http://127.0.0.1:8000/json.php?json
   ```

2. **Haber Görüntülenme Artır:**
   ```
   POST http://127.0.0.1:8000/json.php?view&id=1
   ```

3. **Haber Beğeni:**
   ```
   POST http://127.0.0.1:8000/json.php?like&id=1
   ```

4. **Haber Beğenmeme:**
   ```
   POST http://127.0.0.1:8000/json.php?dislike&id=1
   ```

5. **Yeni Haber Bildirimi Kontrolü:**
   ```
   POST http://127.0.0.1:8000/json.php?notification
   ```

## 🔐 Güvenlik Notları

- Sorgular parametrelidir, parolalar `password_hash` ile saklanır, formlar CSRF anahtarı taşır, çıktılar kaçışlanır
- İlk admin parolası (`123456`) herkesçe bilinir; sunucuyu ağa açmadan önce değiştirin
- Beğeni/görüntülenme servisleri kimlik doğrulaması istemez, trafik şifresiz HTTP'dir

**İnternete açmayın; yerel ağda ders/deneme amaçlı kullanın.**

## 📝 Özet

1. ✅ XAMPP/WAMP kurun veya PHP standalone yükleyin
2. ✅ MySQL servisini başlatın
3. ✅ Veritabanını import edin (`admin_paneli.sql`)
4. ✅ Gerekiyorsa `DB_*` ortam değişkenlerini verin
5. ✅ PHP sunucusunu başlatın: `.\baslat.ps1`
6. ✅ Test edin: `http://localhost:8000/json.php?json`
7. ✅ APK'yı doğru `EXPO_PUBLIC_API_URL` ile üretin

## 🎯 Hızlı Başlangıç (XAMPP ile)

```powershell
# 1. XAMPP'ta Apache ve MySQL'i başlatın (Control Panel)

# 2. Dosyaları kopyalayın
Copy-Item -Path ".\Web Servis-Haber Ekleme - PHP\*" -Destination "C:\xampp\htdocs\haber\" -Recurse

# 3. phpMyAdmin'de admin_paneli.sql'i import edin

# 4. Tarayıcıda test edin
Start-Process "http://localhost/haber/giris.php"
```

Başarılar! 🎉

