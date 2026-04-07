# 📰 Mobil Haber Uygulaması - PHP Backend

PHP tabanlı haber yönetim sistemi ve REST API servisi.

## 🚀 Hızlı Başlangıç

### 1️⃣ PHP Sunucusunu Başlat

**Seçenek A: PowerShell Script (Önerilen)**
```powershell
.\baslat.ps1
```

**Seçenek B: Batch Dosyası**
```cmd
baslat.bat
```

**Seçenek C: Manuel Başlatma**
```powershell
cd "Web Servis-Haber Ekleme - PHP"
php -S 0.0.0.0:8000
```

### 2️⃣ Veritabanı Kurulumu

1. phpMyAdmin'e gidin (`http://localhost/phpmyadmin`)
2. `admin_paneli.sql` dosyasını import edin
3. Veritabanı adı: `admin paneli`

### 3️⃣ Yapılandırma

`dbConfig.php` dosyasını düzenleyin (gerekirse):
```php
$servername = "localhost";
$username = "root";
$password = "";          // XAMPP/WAMP varsayılan boş
$dbname = "admin paneli";
```

### 4️⃣ Test

- **Giriş Sayfası:** `http://localhost:8000/giris.php`
  - Kullanıcı: `admin`
  - Şifre: `123456`
- **JSON API:** `http://localhost:8000/json.php?json`
- **Admin Panel:** `http://localhost:8000/admin.php`

## 📱 Mobil Uygulama Entegrasyonu

Wi-Fi IP adresiniz: **192.168.1.107**

Mobil uygulamanızda (`src/config/api.ts`):
```typescript
export const API_BASE_URL = 'http://192.168.1.107:8000';
```

⚠️ **ÖNEMLİ:** Mobil cihazınız bilgisayarınızla aynı Wi-Fi ağında olmalı!

## 📋 API Endpoint'leri

| Endpoint | Açıklama |
|----------|----------|
| `GET /json.php?json` | Tüm haberleri getir |
| `GET /json.php?view&id=1` | Haber görüntülenme sayısını artır |
| `GET /json.php?like&id=1` | Haberi beğen |
| `GET /json.php?dislike&id=1` | Haberi beğenme |
| `GET /json.php?notification` | Yeni haber bildirimi kontrolü |

## 📂 Dosya Yapısı

```
Web Servis-Haber Ekleme - PHP/
├── admin.php          # Admin paneli (haber ekleme)
├── giris.php          # Kullanıcı giriş sayfası
├── json.php           # JSON API endpoint
├── dbConfig.php       # Veritabanı yapılandırması
├── index.php          # Ana sayfa (yönlendirme)
├── baslat.ps1         # PowerShell başlatma scripti
├── baslat.bat         # Batch başlatma scripti
└── admin_paneli.sql   # Veritabanı şeması
```

## 🔧 Sorun Giderme

### PHP Bulunamadı Hatası
XAMPP veya WAMP kurmanız gerekiyor:
- **XAMPP:** https://www.apachefriends.org/download.html
- **WAMP:** https://www.wampserver.com/

XAMPP kurduktan sonra:
```powershell
C:\xampp\php\php.exe -S 0.0.0.0:8000
```

### Veritabanı Bağlantı Hatası
1. MySQL servisi çalışıyor mu? (XAMPP/WAMP Control Panel)
2. `dbConfig.php` ayarları doğru mu?
3. Veritabanı import edildi mi?

### Mobil Uygulama Bağlanamıyor
1. ✅ PHP sunucusu çalışıyor mu?
2. ✅ Firewall port 8000'e izin veriyor mu?
3. ✅ Telefon ve bilgisayar aynı Wi-Fi ağında mı?
4. ✅ IP adresi doğru mu? (`192.168.1.107`)

## 📝 Admin Panel Kullanımı

1. `giris.php` sayfasından giriş yapın
2. `admin.php` sayfasında haber ekleyin:
   - **Resim:** Haber görsel URL'si
   - **Başlık:** Haber başlığı
   - **Tarih:** Yayınlanma tarihi
   - **Tür:** Gundem, Spor, Egitim, Ekonomi
   - **İçerik:** Haber metni

## ⚠️ Güvenlik Uyarısı

Bu kod **sadece geliştirme/test ortamı** için tasarlanmıştır!
- SQL Injection riski var
- Şifreler düz metin saklanıyor
- Production ortamında kullanmayın!

## 📞 Destek

Sorun yaşarsanız:
1. `BASLAT_DETAYLI.md` dosyasını okuyun
2. PHP ve MySQL loglarını kontrol edin
3. Tarayıcı konsolunu kontrol edin

---

**Başarılar!** 🎉

