# Mobil Haber Uygulaması (React Native + PHP)

PHP ile haber servisleri ve React Native ile istemci uygulaması.

## Sunucu (PHP)
`Web Servis-Haber Ekleme - PHP/` klasöründe. Docker Desktop açıkken:
```powershell
docker compose up -d --build
```
Panel: `http://127.0.0.1:8000/giris.php` (kullanıcı `admin`, ilk parola `123456`). Parolayı değiştirmek için: `docker compose exec web php parola-ayarla.php admin`

XAMPP/WAMP ile çalıştırma ve ayrıntılar: `Web Servis-Haber Ekleme - PHP/README.md`

## İstemci (Expo / React Native)
Hazır APK: `dist\Mobil-Haber-Uygulamasi\HaberUygulamasi.apk` (debug anahtarıyla imzalı). Yeniden üretmek için depo kökünden:
```powershell
powershell -ExecutionPolicy Bypass -File scripts\build-mobile.ps1 -Project Mobil-Haber-Uygulamasi
adb install -r dist\Mobil-Haber-Uygulamasi\HaberUygulamasi.apk
```
Hazır APK sunucuyu `http://10.0.2.2:8000` adresinde (emülatörden bilgisayar) arar. Gerçek telefon için derlemeden önce `EXPO_PUBLIC_API_URL` ortam değişkenini verin; ayrıntı `KURULUM.md` içinde.
