# PHP Backend Başlatma Rehberi

## 🚀 PHP Sunucusunu Başlatma

### Yöntem 1: PHP Built-in Server (Kolay - Önerilen)

Terminalde PHP klasörüne gidin ve şu komutu çalıştırın:

```bash
cd "Web Servis-Haber Ekleme - PHP"
php -S localhost:8000
```

veya tüm ağdan erişilebilir hale getirmek için:

```bash
php -S 0.0.0.0:8000
```

**Önemli:** Mobil uygulama için yerel IP adresinizi kullanmanız gerekir!

### IP Adresinizi Bulma

#### Windows PowerShell:
```powershell
Get-NetIPAddress -AddressFamily IPv4 | Where-Object {$_.InterfaceAlias -notlike "*Loopback*"}
```

#### Windows CMD:
```cmd
ipconfig
```
"IPv4 Address" değerini bulun (örnek: 192.168.1.100)

### Mobil Uygulamada Kullanım

Mobil uygulamada API URL'ini şu şekilde güncelleyin:

`src/config/api.ts` dosyasında:

```typescript
export const API_BASE_URL = 'http://192.168.1.XXX:8000';
// Kendi IP adresinizi yazın (örnek: 192.168.1.100:8000)
```

### Yöntem 2: XAMPP/WAMP/MAMP Kullanma

1. XAMPP/WAMP/MAMP yükleyin
2. PHP dosyalarını `htdocs` (XAMPP) veya `www` (WAMP) klasörüne kopyalayın
3. Klasör adını `haber` olarak değiştirin
4. Apache'yi başlatın
5. Tarayıcıda `http://localhost/haber` adresine gidin

### Veritabanı Yapılandırması

`dbConfig.php` dosyasını düzenleyin:

```php
$servername = "localhost";
$username = "root";      // MySQL kullanıcı adı
$password = "";          // MySQL şifresi
$dbname = "admin paneli"; // Veritabanı adı
```

### Veritabanını Oluşturma

1. phpMyAdmin'e gidin (http://localhost/phpmyadmin)
2. `admin_paneli.sql` dosyasını import edin
3. Veritabanı otomatik oluşturulacak

### Admin Paneli Giriş Bilgileri

- **Kullanıcı Adı:** `admin`
- **Parola:** `123456`

### Test Etme

1. **JSON API Test:**
   - Tarayıcıda: `http://localhost:8000/json.php?json`
   - Haber listesini görmelisiniz

2. **Admin Panel:**
   - `http://localhost:8000/giris.php`
   - Giriş yapın ve haber ekleyin

3. **Mobil Uygulama:**
   - API URL'ini güncelledikten sonra uygulamayı yenileyin
   - Haberler görünmeli

### Sorun Giderme

#### "Connection refused" Hatası
- ✅ PHP sunucusu çalışıyor mu? (`php -S localhost:8000`)
- ✅ Port 8000 kullanılabilir mi?
- ✅ Firewall port 8000'e izin veriyor mu?

#### "Database connection failed" Hatası
- ✅ MySQL/MariaDB çalışıyor mu?
- ✅ `dbConfig.php` dosyasındaki bilgiler doğru mu?
- ✅ Veritabanı oluşturuldu mu?

#### Mobil Uygulama Haberleri Görmüyor
- ✅ API URL doğru mu? (IP adresi ve port)
- ✅ Telefon ve bilgisayar aynı Wi-Fi ağında mı?
- ✅ PHP sunucusu çalışıyor mu?
- ✅ Tarayıcıda `http://YOUR_IP:8000/json.php?json` çalışıyor mu?

### Örnek Çalıştırma

```bash
# Terminal 1: PHP Sunucusu
cd "Web Servis-Haber Ekleme - PHP"
php -S 0.0.0.0:8000

# Terminal 2: Mobil Uygulama (başka bir terminal)
cd "Mobil - React Native"
npm start
```

### Port Değiştirme

Farklı bir port kullanmak isterseniz:

```bash
php -S 0.0.0.0:8080  # Port 8080 kullan
```

`src/config/api.ts` dosyasında da portu güncelleyin:

```typescript
export const API_BASE_URL = 'http://192.168.1.XXX:8080';
```

## ✅ Başarılı!

PHP backend artık çalışıyor! Mobil uygulamayı güncelleyip test edebilirsiniz.

