# Android + ASP.NET Web API (Google Maps / REST)

Yapı:

- **`YazLab23/`** — ASP.NET Core MVC + Web API (.NET 10), EF Core + SQLite, `api/Kullanici`, `api/Kampanya`
- **`Android/YazLab23/`** — Android uygulaması (Google Maps + HTTP istemci)

## Hızlı çalıştırma (yerel)

### 1) Web API sunucusu

`dist\Android-GoogleMaps-RestFul\api\YazLab23.exe` dosyasına çift tıklayın (exe yoksa `RUN.bat` üretip açar). IIS Express, SQL Server veya .NET kurulumu gerekmez. Yönetim sayfası tarayıcıda açılır: **http://127.0.0.1:5050/**

Veritabanı ilk açılışta exe'nin yanındaki `App_Data\YazLab23.db` dosyasında örnek kayıtlarla oluşturulur. Sıfırlamak için programı kapatıp dosyayı silin. Tabloların SQL Server karşılığı `Database\Schema.sql` içindedir.

Derleme (.NET SDK 10 veya üzeri, depo kökünden):

```powershell
powershell -ExecutionPolicy Bypass -File scripts\build-dotnet.ps1 -Project Android-GoogleMaps-RestFul
```

### 2) Bağlanma adresi

Sunucu varsayılan olarak yalnızca bu bilgisayarı dinler (`appsettings.json` → `Sunucu`: `Adres`, `Port`).

- **Emülatör:** ek ayar gerekmez, uygulama `http://10.0.2.2:5050` adresini kullanır.
- **Gerçek telefon (aynı Wi‑Fi):** `Adres` değerini `0.0.0.0` yapın veya `.\run-backend.ps1 -Ag` ile başlatın, Windows Güvenlik Duvarı'nda 5050'ye izin verin; uygulamadaki adres `http://BILGISAYAR_LAN_IP:5050` olmalı. Bağlantı şifresiz HTTP'dir, yalnızca güvendiğiniz ağda açın.
- **Port:** `$env:YAZLAB23_API_PORT=8080` sonra `scripts\start-yazlab23-api.ps1`.

### 3) Android uygulaması

Hazır APK: `dist\Android-GoogleMaps-RestFul\android\YazLab23.apk` (debug anahtarıyla imzalı). Yeniden üretmek için depo kökünden:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\build-mobile.ps1 -Project Android-GoogleMaps-RestFul
adb install -r dist\Android-GoogleMaps-RestFul\android\YazLab23.apk
```

Kaynaktan çalıştırmak için **`Android/YazLab23`** klasörünü Android Studio ile açın (Gradle 9.9.4, AGP 9.5.3, JDK 17+, Android SDK 37).

- Sunucu adresi: **`app/src/main/res/values/api_config.xml`** içindeki `api_base_url`. Şifresiz HTTP yalnızca bu dosyada yazan sunucuya açıktır; ağ güvenliği ayarı derlemede buradan üretilir, adres değişince yeniden derleyin.
- **Google Maps** anahtarı: `Android/YazLab23/local.properties` dosyasına `MAPS_API_KEY=...` satırını ekleyin veya `MAPS_API_KEY` ortam değişkenini tanımlayın, sonra yeniden derleyin. Anahtar yoksa harita boş görünür.
- Uygulama açılışta konum izni ister; izin verilmezse yalnızca "konumuma göre eşik" filtresi çalışmaz.

Giriş için örnek kullanıcı: **`demo` / `demo123`**.

## API

Gövdeler ve yanıtlar JSON'dur; alan adları aşağıdaki yazımla kullanılır.

| İstek | Gövde | Yanıt |
|-------|-------|-------|
| `POST api/Kullanici/giris` | `KullaniciAdi`, `Kullanicisifre` | `200` `{"KullaniciID":1,"KullaniciAdi":"demo"}` veya `401` |
| `POST api/Kullanici` | `KullaniciAdi`, `Kullanicisifre` | `201`, ad alınmışsa `409` |
| `GET api/Kullanici`, `GET api/Kullanici/{KullaniciAdi}` | — | `KullaniciID`, `KullaniciAdi` |
| `GET api/Kampanya`, `GET api/Kampanya/{FirmaID}` | — | `FirmaID`, `FirmaAdi`, `FirmaLokasyonX`, `FirmaLokasyonY`, `KampanyaIcerik`, `KampanyaSuresi`, `KampanyaTarih`, `Tur` |
| `PUT`/`DELETE api/Kullanici/{KullaniciAdi}`, `POST api/Kampanya`, `PUT`/`DELETE api/Kampanya/{FirmaID}` | kayıt | yalnızca sunucunun çalıştığı bilgisayardan; ağdan `403` |

Eksik veya hatalı alan `400` döner. Giriş ve kayıt aynı adresten dakikada 10 denemeyle sınırlıdır (`429`).

**Eski sürümden farkı:** kullanıcı listesi artık `Kullanicisifre` döndürmez; giriş, liste indirilip karşılaştırılarak değil `api/Kullanici/giris` ile yapılır. Şifreler PBKDF2 özeti olarak saklanır. CORS kapalıdır (Android uygulamasının ihtiyacı yok). Yönetim sayfaları (`KampanyaG`, `KullaniciG`) yalnızca `localhost`'tan açılır.

## Eski dosyalar

`App_Start`, `Areas\HelpPage`, `Content`, `Scripts`, `fonts`, `Models\YazLabdb.*`, `Properties`, `Global.asax`, `Web*.config` ve `packages.config` .NET Framework sürümünden kalmıştır, derlemeye girmez. Sayfaların kullandığı dosyalar `YazLab23\wwwroot` altındadır.
