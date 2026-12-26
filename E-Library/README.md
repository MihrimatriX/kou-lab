# E-Library

Windows Forms ve MySQL kullanan basit e-kütüphane / kullanıcı kayıt arayüzü örneği.

## Gereksinimler

- MySQL 8+ veya MariaDB sunucusu
- Derlemek için .NET SDK 10 veya üzeri (hazır exe için gerekmez)

## Veritabanı (bir kez)

`Database\schema.sql` veritabanını (`yaz_lab`), `kullanicilar` tablosunu ve uygulamanın bağlandığı `kou` hesabını oluşturur:

```powershell
cmd /c "mysql -u root -p < Database\schema.sql"
```

Bağlantı ayarları exe'nin yanındaki `appsettings.json` dosyasındadır (varsayılan `127.0.0.1:3306`, kullanıcı `kou`, şifre `kou_lab`). Ortam değişkenleri önceliklidir: `ELIBRARY_DB_HOST`, `ELIBRARY_DB_PORT`, `ELIBRARY_DB_NAME`, `ELIBRARY_DB_USER`, `ELIBRARY_DB_PASSWORD`.

Hazır kullanıcı yoktur; ilk hesabı uygulamadaki kayıt ekranından açın. Şifreler PBKDF2 özeti olarak saklanır.

## Çalıştırma

`dist\E-Library\ELibrary.exe` dosyasına çift tıklayın. Exe yoksa `RUN.bat` onu üretip açar.

Derleme (depo kökünden):

```powershell
powershell -ExecutionPolicy Bypass -File scripts\build-dotnet.ps1 -Project E-Library
```
