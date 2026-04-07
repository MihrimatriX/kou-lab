# Projeyi Çalıştırma Rehberi

Bu proje iki ana bileşenden oluşur:
1. **Backend**: ASP.NET Web API (.NET Framework 4.7.1)
2. **Frontend**: Android Uygulaması

## Backend'i Çalıştırma

### Yöntem 1: PowerShell Scripti ile
```powershell
cd Android-GoogleMaps-RestFul
.\run-backend.ps1
```

### Yöntem 2: Manuel Olarak
1. `YazLab23.sln` dosyasını Visual Studio ile açın
2. Solution'a sağ tıklayıp **"Restore NuGet Packages"** seçin
3. **F5** tuşuna basın veya **Start** butonuna tıklayın
4. Backend genellikle `http://localhost:XXXXX` adresinde çalışır (port numarası Visual Studio'da gösterilir)

### API Endpoints
- `GET /api/Kullanici` - Tüm kullanıcıları listele
- `POST /api/Kullanici` - Yeni kullanıcı ekle
- `GET /api/Kampanya` - Tüm kampanyaları listele
- API yardım sayfası: `http://localhost:XXXXX/Help`

### Notlar
- Backend Azure SQL veritabanına bağlanır (Web.config'de connection string mevcut)
- CORS ayarları eklendi (Android uygulaması için)
- Localhost'ta çalıştırıyorsanız, Android uygulamasındaki URL'leri güncellemeyi unutmayın

## Android Uygulamasını Çalıştırma

### Gereksinimler
- Android Studio
- Android SDK
- Google Maps API Key

### Adımlar
1. Android Studio'yu açın
2. `Android-GoogleMaps-RestFul/Android/YazLab23` klasörünü açın
3. Gradle sync işleminin tamamlanmasını bekleyin
4. Google Maps API anahtarını ayarlayın:
   - `app/src/debug/res/values/google_maps_api.xml` dosyasını açın
   - API key'inizi ekleyin
5. Bir Android cihaz veya emülatör bağlayın
6. **Run** butonuna tıklayın veya **Shift+F10**

### API URL Yapılandırması

Android uygulaması şu anda Azure URL'ini kullanıyor:
- `https://yazlab23.azurewebsites.net/api/`

Localhost'ta çalıştırıyorsanız, şu dosyalardaki URL'leri güncelleyin:
- `LoginActivity.java` (satır 84, 142)
- `MapsActivity.java` (satır 95)

Örnek:
```java
// Eski
"https://yazlab23.azurewebsites.net/api/Kullanici"

// Yeni (localhost için - emülatör kullanıyorsanız 10.0.2.2)
"http://10.0.2.2:XXXXX/api/Kullanici"

// Yeni (gerçek cihaz için - bilgisayarınızın IP adresini kullanın)
"http://192.168.1.XXX:XXXXX/api/Kullanici"
```

## Sorun Giderme

### Backend çalışmıyor
- NuGet paketlerini restore edin
- Connection string'i kontrol edin (Web.config)
- IIS Express'in çalıştığından emin olun

### Android uygulaması API'ye bağlanamıyor
- Backend'in çalıştığından emin olun
- URL'lerin doğru olduğunu kontrol edin
- CORS ayarlarını kontrol edin
- Ağ bağlantınızı kontrol edin (emülatör için 10.0.2.2, gerçek cihaz için bilgisayarın IP'si)

### Google Maps görünmüyor
- Google Maps API anahtarınızın geçerli olduğundan emin olun
- API anahtarının Android uygulaması için etkinleştirildiğini kontrol edin
- Google Cloud Console'da billing'in aktif olduğunu kontrol edin

