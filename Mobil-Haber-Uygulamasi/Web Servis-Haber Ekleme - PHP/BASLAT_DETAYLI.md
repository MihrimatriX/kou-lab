# 🚀 PHP Backend Başlatma Rehberi - Detaylı

## 📋 Ön Gereksinimler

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
   extension=mysqli
   extension=pdo_mysql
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

3. Veritabanı oluşturulacak: `admin paneli`

## ⚙️ Yapılandırma

### dbConfig.php Ayarları

```php
$servername = "localhost";
$username = "root";        // MySQL kullanıcı adı (XAMPP/WAMP varsayılan)
$password = "";            // MySQL şifresi (XAMPP/WAMP varsayılan boş)
$dbname = "admin paneli";  // Veritabanı adı
```

### API URL Yapılandırması (Mobil Uygulama için)

Mobil uygulamanızda (`src/config/api.ts`):
```typescript
// Yerel ağdan erişim için (mobil cihazlardan):
export const API_BASE_URL = 'http://192.168.1.107:8000';

// Sadece bilgisayardan test için:
// export const API_BASE_URL = 'http://localhost:8000';
```

**ÖNEMLİ**: IP adresiniz `192.168.1.107` olarak tespit edildi. 
Mobil cihazınız aynı Wi-Fi ağında olmalı!

## 🚀 Sunucuyu Başlatma

### Yöntem 1: PHP Built-in Server (XAMPP/WAMP/Standalone PHP)

Terminalde (PowerShell veya CMD):

```powershell
cd "C:\Users\AFU\Desktop\DEV\GIT\kou-lab\Mobil-Haber-Uygulamasi\Web Servis-Haber Ekleme - PHP"
php -S 0.0.0.0:8000
```

**Not**: Port 8000 kullanılamıyorsa farklı bir port kullanın:
```powershell
php -S 0.0.0.0:8080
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
- `dbConfig.php` ayarları doğru mu?
- Veritabanı import edildi mi?

### 2. Admin Girişi
1. `http://localhost:8000/giris.php` adresine gidin
2. Giriş bilgileri:
   - **Kullanıcı Adı:** `admin`
   - **Parola:** `123456`

### 3. Haber Ekleme
1. Admin paneline giriş yaptıktan sonra `admin.php` sayfası açılır
2. Formu doldurup haber ekleyin
3. JSON API'de yeni haberi görün

### 4. Mobil Uygulama Testi
1. Mobil cihazınızın aynı Wi-Fi ağında olduğundan emin olun
2. API URL'ini `http://192.168.1.107:8000` olarak ayarlayın
3. Uygulamayı yenileyin

## 🔧 Sorun Giderme

### "php: command not found" Hatası
- PHP PATH'e eklenmemiş olabilir
- XAMPP/WAMP kullanıyorsanız tam path ile çalıştırın:
  ```powershell
  C:\xampp\php\php.exe -S 0.0.0.0:8000
  ```

### "Connection refused" (Mobil Uygulama)
- ✅ PHP sunucusu çalışıyor mu? (`php -S 0.0.0.0:8000`)
- ✅ Firewall port 8000'e izin veriyor mu?
  ```powershell
  # Windows Firewall'da port açmak için:
  New-NetFirewallRule -DisplayName "PHP Server" -Direction Inbound -LocalPort 8000 -Protocol TCP -Action Allow
  ```
- ✅ Telefon ve bilgisayar aynı Wi-Fi ağında mı?
- ✅ IP adresi doğru mu? (`192.168.1.107`)

### "Database connection failed" Hatası
- ✅ MySQL/MariaDB servisi çalışıyor mu?
- ✅ `dbConfig.php` dosyasındaki bilgiler doğru mu?
- ✅ Veritabanı oluşturuldu mu? (phpMyAdmin'de kontrol edin)

### Port Kullanımda Hatası
Farklı bir port kullanın:
```powershell
php -S 0.0.0.0:8080
```

Ve mobil uygulamada da portu güncelleyin:
```typescript
export const API_BASE_URL = 'http://192.168.1.107:8080';
```

## 📱 Mobil Uygulama Entegrasyonu

### API Endpoint'leri

1. **Tüm Haberleri Getir:**
   ```
   GET http://192.168.1.107:8000/json.php?json
   ```

2. **Haber Görüntülenme Artır:**
   ```
   GET http://192.168.1.107:8000/json.php?view&id=1
   ```

3. **Haber Beğeni:**
   ```
   GET http://192.168.1.107:8000/json.php?like&id=1
   ```

4. **Haber Beğenmeme:**
   ```
   GET http://192.168.1.107:8000/json.php?dislike&id=1
   ```

5. **Yeni Haber Bildirimi Kontrolü:**
   ```
   GET http://192.168.1.107:8000/json.php?notification
   ```

## 🔐 Güvenlik Notları

⚠️ **ÖNEMLİ**: Bu kod production ortamı için güvenli değildir!

- SQL Injection riski var (prepared statements kullanılmamış)
- Session güvenliği geliştirilebilir
- Şifreler düz metin olarak saklanıyor
- CORS ayarları yapılmamış

**Sadece geliştirme/test ortamında kullanın!**

## 📝 Özet

1. ✅ XAMPP/WAMP kurun veya PHP standalone yükleyin
2. ✅ MySQL servisini başlatın
3. ✅ Veritabanını import edin (`admin_paneli.sql`)
4. ✅ `dbConfig.php` ayarlarını kontrol edin
5. ✅ PHP sunucusunu başlatın: `php -S 0.0.0.0:8000`
6. ✅ Test edin: `http://localhost:8000/json.php?json`
7. ✅ Mobil uygulamada API URL'ini güncelleyin: `http://192.168.1.107:8000`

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

