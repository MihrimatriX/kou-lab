# Android + ASP.NET Web API (Google Maps / REST)

Yapı:

- **`YazLab23/`** — ASP.NET MVC + Web API (.NET Framework 4.7.1), Entity Framework, `api/Kullanici`, `api/Kampanya`
- **`Android/YazLab23/`** — Eski support library + Google Maps + HTTP istemci

## Hızlı çalıştırma (yerel)

### 1) Veritabanı (bir kez)

SQL Server **LocalDB** varsayılandır:

```powershell
sqlcmd -S "(localdb)\MSSQLLocalDB" -i "Database\Schema.sql"
```

`Web.config` içindeki connection string `initial catalog=YazLab23Db` bu şemayı kullanır. Kendi SQL sunucunuz varsa connection string’i ve `Models\YazLabdb.edmx` içindeki `ProviderManifestToken` değerini buna göre güncelleyin.

### 2) Web API sunucusu

```powershell
# Depo kökünden
powershell -ExecutionPolicy Bypass -File scripts\start-yazlab23-api.ps1
```

Varsayılan: **http://localhost:5050/**  
Test: tarayıcıda [http://localhost:5050/api/Kullanici](http://localhost:5050/api/Kullanici) (JSON dizi dönmeli).

Gerekirse port: `$env:YAZLAB23_API_PORT=8080` sonra aynı script.

**Gereksinim:** Visual Studio ile kurulmuş **IIS Express** (`Program Files\IIS Express`).

### 3) Android uygulaması

1. **`Android/YazLab23`** klasörünü Android Studio ile açın.
2. **`app/src/main/res/values/api_config.xml`** içindeki `api_base_url`:
   - **Emülatör:** `http://10.0.2.2:5050` (PC’nin localhost’una gider)
   - **Fiziksel cihaz:** `http://SIZIN_LAN_IP:5050` (PC ile aynı Wi‑Fi; Windows Güvenlik Duvarı’nda 5050’ye izin verin)
3. **Google Maps:** `app/src/debug/res/values/google_maps_api.xml` ve `release` altında kendi API anahtarınızı yazın.

Giriş için örnek kullanıcı: **`demo` / `demo123`** (`Schema.sql` ile gelir).

## Repo `RUN.bat`

`Android-GoogleMaps-RestFul\RUN.bat` yalnızca **Web API’yi IIS Express ile ayrı bir pencerede** başlatır. Android’i Android Studio’dan çalıştırmanız gerekir.

## Düzeltilen sorunlar (özet)

| Sorun | Çözüm |
|--------|--------|
| Sabit `yazlab23.azurewebsites.net` (genelde kapalı) | `api_config.xml` ile yapılandırılabilir taban URL |
| `HttpsURLConnection` ile yalnızca HTTPS | `HttpURLConnection` — yerel `http://` IIS Express çalışır |
| Kayıt POST form-encoded, API JSON bekliyor | `HttpHandler.postKullaniciJson` |
| `postUsers` içinde `EditText` ile `equals` hatası | Düzeltildi; kullanıcı adı `String` olarak işleniyor |
| Azure SQL + repoda parola | Yerel **LocalDB** + `Schema.sql`; Azure için `Web.config` connection string’i kendiniz doldurun |
| EF `ProviderManifestToken` Azure | `YazLabdb.edmx` → `2012` (yerel SQL uyumu) |

## Eski Azure dağıtımı

Canlı Azure SQL / App Service kullanacaksanız `Web.config` içindeki `connectionStrings` ve Android `api_base_url` değerlerini kendi ortamınıza göre değiştirmeniz yeterlidir.
