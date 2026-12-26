# Kütüphane Otomasyon Sistemi (ASP.NET Core MVC)

Üye, kitap ve yönetim panelli kütüphane otomasyon sistemi.

## Çalıştırma

`dist\Kutuphane-Otomasyon\SahaneKutuphane.exe` dosyasına çift tıklayın. Program kendi web sunucusunu başlatır ve tarayıcıda <http://127.0.0.1:5052/> adresini açar; IIS veya .NET kurulumu gerekmez. Kapatmak için açılan siyah pencereyi kapatın.

Exe yoksa `RUN.bat` onu üretip açar. Derleme (.NET SDK 10 veya üzeri, depo kökünden):

```powershell
powershell -ExecutionPolicy Bypass -File scripts\build-dotnet.ps1 -Project Kutuphane-Otomasyon
```

## Giriş

İlk çalıştırmada veritabanı oluşturulur ve örnek kayıtlar eklenir:

| Rol   | Kullanıcı | Şifre |
|-------|-----------|-------|
| Admin | `admin`   | `123` |
| Üye   | `uye` (veya üye numarası `1`) | `123` |

İlk şifreleri değiştirmek için veritabanı oluşmadan önce `appsettings.json` içindeki `IlkHesaplar` bölümünü düzenleyin. Şifreler PBKDF2 özeti olarak saklanır.

## Veritabanı ve ayarlar

- Veritabanı **SQLite**: exe'nin yanındaki `App_Data\Kutuphane.db`. Sıfırlamak için programı kapatıp dosyayı silin.
- Yüklenen kitap resimleri: `Uploads\Kitaplar` (JPG/PNG, en fazla 5 MB; 250x375'e sığdırılır).
- Adres, port ve tarayıcının açılması: `appsettings.json` → `Sunucu`. Ortam değişkeni önceliklidir (ör. `Sunucu__Port=8080`).

## Teknolojiler

.NET 10, ASP.NET Core MVC, EF Core 10 + SQLite, HtmlSanitizer, Bootstrap 3.4.1, jQuery 3.8.0, DataTables 3, CKEditor 5 (GPL).

`App_Start`, `Content`, `Scripts`, `packages` klasörleri ile `Global.asax`, `Web*.config` ve `packages.config` eski .NET Framework sürümünden kalmıştır, derlemeye girmez. Sayfaların kullandığı dosyalar `wwwroot` altındadır.
