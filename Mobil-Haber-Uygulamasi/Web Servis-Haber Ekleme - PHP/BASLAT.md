# PHP Backend Başlatma Rehberi

## 🚀 PHP Sunucusunu Başlatma

### Yöntem 1: Docker (Önerilen)

`Mobil-Haber-Uygulamasi` klasöründe `docker compose up -d --build`; veritabanı da birlikte kurulur, adres `http://127.0.0.1:8000`.

### Yöntem 2: PHP Built-in Server

Terminalde PHP klasörüne gidin ve şu komutu çalıştırın:

```bash
cd "Web Servis-Haber Ekleme - PHP"
php -S 127.0.0.1:8000
```

Android emülatörü bu adrese `10.0.2.2` ile ulaşır. Aynı ağdaki gerçek telefon da erişecekse (önce admin parolasını değiştirin):

```bash
php -S 0.0.0.0:8000
```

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

Mobil uygulama adresi derlemede `EXPO_PUBLIC_API_URL` ortam değişkeninden (ya da `.env` dosyasından) alır, kodda IP yazılı değildir:

- Emülatör: `http://10.0.2.2:8000` (varsayılan)
- USB ile bağlı telefon: `http://localhost:8000` + `adb reverse tcp:8000 tcp:8000`
- Aynı Wi-Fi'daki telefon: `http://BILGISAYAR_IP:8000` + sunucuyu `.\baslat.ps1 -Ag` ile açın

Adres değişince APK'yı yeniden üretin (`scripts\build-mobile.ps1 -Project Mobil-Haber-Uygulamasi`).

### Yöntem 3: XAMPP/WAMP/MAMP Kullanma

1. XAMPP/WAMP/MAMP yükleyin
2. PHP dosyalarını `htdocs` (XAMPP) veya `www` (WAMP) klasörüne kopyalayın
3. Klasör adını `haber` olarak değiştirin
4. Apache'yi başlatın
5. Tarayıcıda `http://localhost/haber` adresine gidin

### Veritabanı Yapılandırması

Ayarlar koda yazılmaz, ortam değişkenlerinden okunur:

| Değişken | Varsayılan |
|----------|------------|
| `DB_HOST` | `127.0.0.1` |
| `DB_PORT` | `3306` |
| `DB_USER` | `kou` |
| `DB_PASSWORD` | `kou_lab` |
| `DB_NAME` | `admin paneli` |

`admin_paneli.sql` bu veritabanını ve `kou` kullanıcısını oluşturur (root ile import edin). Örnek: `$env:DB_PASSWORD = "..."; .\baslat.ps1`

### Veritabanını Oluşturma

1. phpMyAdmin'e gidin (http://localhost/phpmyadmin)
2. `admin_paneli.sql` dosyasını root ile import edin
3. Veritabanı ve `kou` kullanıcısı otomatik oluşturulacak

### Admin Paneli Giriş Bilgileri

- **Kullanıcı Adı:** `admin`
- **İlk parola:** `123456` (değiştirmek için: `php parola-ayarla.php admin`)

### Test Etme

1. **JSON API Test:**
   - Tarayıcıda: `http://localhost:8000/json.php?json`
   - Haber listesini görmelisiniz

2. **Admin Panel:**
   - `http://localhost:8000/giris.php`
   - Giriş yapın ve haber ekleyin

3. **Mobil Uygulama:**
   - API URL'ini değiştirdiyseniz APK'yı yeniden üretin
   - Haberler görünmeli

### Sorun Giderme

#### "Connection refused" Hatası
- ✅ PHP sunucusu çalışıyor mu? (`php -S localhost:8000`)
- ✅ Port 8000 kullanılabilir mi?
- ✅ Firewall port 8000'e izin veriyor mu?

#### "Database connection failed" Hatası
- ✅ MySQL/MariaDB çalışıyor mu?
- ✅ `DB_*` ortam değişkenleri doğru mu?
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
php -S 127.0.0.1:8000

# Terminal 2: Mobil Uygulama (başka bir terminal)
cd "Mobil - React Native"
npx expo start --go
```

### Port Değiştirme

Farklı bir port kullanmak isterseniz:

```bash
php -S 127.0.0.1:8080  # Port 8080 kullan
```

`EXPO_PUBLIC_API_URL` değerinde de portu güncelleyip APK'yı yeniden üretin.

## ✅ Başarılı!

PHP backend artık çalışıyor! Mobil uygulamayı güncelleyip test edebilirsiniz.

