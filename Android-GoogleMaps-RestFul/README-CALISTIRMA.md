# Projeyi Çalıştırma Rehberi

Bu proje iki ana bileşenden oluşur:
1. **Backend**: ASP.NET Core Web API (.NET 10, SQLite)
2. **Frontend**: Android Uygulaması

## Backend'i Çalıştırma

### Yöntem 1: Hazır exe
`dist\Android-GoogleMaps-RestFul\api\YazLab23.exe` dosyasına çift tıklayın.

### Yöntem 2: PowerShell Scripti ile
```powershell
cd Android-GoogleMaps-RestFul
.\run-backend.ps1        # bu bilgisayar ve emülatör
.\run-backend.ps1 -Ag    # aynı ağdaki gerçek telefon da bağlanabilir
```

Backend `http://127.0.0.1:5050` adresinde çalışır; API özeti `http://127.0.0.1:5050/Help` sayfasındadır. Uç noktalar `README.md` içinde listelenmiştir.

## Android Uygulamasını Çalıştırma

Hazır APK `dist\Android-GoogleMaps-RestFul\android\YazLab23.apk` dosyasıdır; `adb install -r` ile veya telefona kopyalayarak kurabilirsiniz. Yeniden üretmek için: `scripts\build-mobile.ps1 -Project Android-GoogleMaps-RestFul`. Aşağısı kaynaktan çalıştırmak içindir.

### Gereksinimler
- Android Studio
- Android SDK (platform 37)
- Google Maps API Key

### Adımlar
1. Android Studio'yu açın
2. `Android-GoogleMaps-RestFul/Android/YazLab23` klasörünü açın
3. Gradle sync işleminin tamamlanmasını bekleyin
4. `local.properties` dosyasına `MAPS_API_KEY=...` satırını ekleyin (ya da aynı adlı ortam değişkenini tanımlayın)
5. Sunucu adresini `app/src/main/res/values/api_config.xml` içinde ayarlayın (emülatör için `http://10.0.2.2:5050` hazır gelir; değiştirince yeniden derleyin)
6. Bir Android cihaz veya emülatör bağlayın
7. **Run** butonuna tıklayın veya **Shift+F10**

## Sorun Giderme

### Backend çalışmıyor
- Pencerede "adresi kullanılamıyor" yazıyorsa program zaten açıktır veya port doludur; `appsettings.json` içindeki `Sunucu:Port` değerini değiştirin
- Veritabanını sıfırlamak için programı kapatıp `App_Data\YazLab23.db` dosyasını silin

### Android uygulaması API'ye bağlanamıyor
- Backend penceresinin açık olduğundan emin olun
- Adresi kontrol edin (emülatör için 10.0.2.2, gerçek cihaz için bilgisayarın IP'si)
- Gerçek cihazda sunucuyu `-Ag` ile başlatın ve Windows Güvenlik Duvarı'nda 5050'ye izin verin

### Google Maps görünmüyor
- Google Maps API anahtarınızın geçerli olduğundan emin olun
- API anahtarının Android uygulaması için etkinleştirildiğini kontrol edin
- Google Cloud Console'da billing'in aktif olduğunu kontrol edin
