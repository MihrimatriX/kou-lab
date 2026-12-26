# Mobil Haber Uygulaması - Kurulum Rehberi

## 🚀 Hızlı Başlangıç

### Adım 1: Node.js ve npm Yükleyin
- Node.js (22.13 veya üzeri) ve npm yüklü olmalı
- Kontrol için: `node --version` ve `npm --version`

### Adım 2: Expo CLI
Ayrıca kurmanız gerekmez; `npx expo` proje içindeki sürümü (SDK 58) kullanır.

### Adım 3: Projeyi Yükleyin
```bash
cd "Mobil - React Native"
npm install
```

### Adım 4: PHP Backend'i Hazırlayın

En kolayı Docker Desktop ile (`Mobil-Haber-Uygulamasi` klasöründe):
```powershell
docker compose up -d --build
```
Sunucu `http://127.0.0.1:8000` adresinde açılır, veritabanı ilk çalıştırmada kendiliğinden kurulur.

XAMPP/WAMP ile:
1. MySQL/MariaDB'de `admin_paneli.sql` dosyasını root ile import edin (veritabanını ve `kou` / `kou_lab` kullanıcısını oluşturur)
2. `Web Servis-Haber Ekleme - PHP` klasöründe `.\baslat.ps1` çalıştırın
3. Farklı bir veritabanı hesabı için `DB_HOST`, `DB_PORT`, `DB_USER`, `DB_PASSWORD`, `DB_NAME` ortam değişkenlerini kullanın

### Adım 5: API URL'ini Yapılandırın

Adres koda yazılmaz; `EXPO_PUBLIC_API_URL` ortam değişkeninden ya da `Mobil - React Native/.env` dosyasından okunur (`.env.example` dosyasını kopyalayın):

| Nerede çalışacak | EXPO_PUBLIC_API_URL |
|---|---|
| Android emülatörü | `http://10.0.2.2:8000` (varsayılan) |
| USB ile bağlı telefon | `http://localhost:8000` ve `adb reverse tcp:8000 tcp:8000` |
| Aynı Wi-Fi'daki telefon | `http://BILGISAYAR_IP:8000` (sunucuyu `.\baslat.ps1 -Ag` ile açın) |

Adres uygulamaya derlemede gömülür; değiştirince APK'yı yeniden üretin. Şifresiz HTTP'ye yalnızca bu adres için izin verilir.

**IP Adresini Bulma:**
- Windows: `ipconfig` komutunu çalıştırın, "IPv4 Address" değerini kullanın
- Mac/Linux: `ifconfig` veya `ip addr` komutunu çalıştırın

**Önemli:** Telefonunuz ve bilgisayarınız aynı Wi-Fi ağında olmalı!

### Adım 6: Uygulamayı Çalıştırın

#### Yöntem 1: Hazır APK (Önerilen)

Depo kökünden:
```powershell
$env:EXPO_PUBLIC_API_URL = "http://10.0.2.2:8000"   # yukarıdaki tablodan
powershell -ExecutionPolicy Bypass -File scripts\build-mobile.ps1 -Project Mobil-Haber-Uygulamasi
adb install -r dist\Mobil-Haber-Uygulamasi\HaberUygulamasi.apk
```

#### Yöntem 2: Expo Go

1. Telefonunuza Expo Go uygulamasını indirin (SDK 58 destekleyen güncel sürüm):
   - [Android - Google Play](https://play.google.com/store/apps/details?id=host.exp.exponent)
   - [iOS - App Store](https://apps.apple.com/app/expo-go/id982107779)
2. Proje klasöründe `npx expo start --go` çalıştırıp QR kodu tarayın

**Not:** Depodaki `android` klasörü Expo öncesinden kalmadır, kullanılmaz; `npx expo run:android` komutunu bu klasör dururken çalıştırmayın. Derleme betiği doğru Android projesini `.tools` altında kendisi üretir.

### Adım 7: Test Edin

Uygulama açıldığında:
- ✅ Haberler listelenmeli
- ✅ Kategori butonları çalışmalı
- ✅ Haber detayına tıklayınca detay sayfası açılmalı
- ✅ Beğeni/Beğenmeme butonları çalışmalı

## 🔧 Sorun Giderme

### "Network request failed" Hatası
- ✅ Telefon ve bilgisayar aynı Wi-Fi ağında mı?
- ✅ API URL'indeki IP adresi doğru mu?
- ✅ PHP sunucusu çalışıyor mu?
- ✅ Windows Firewall PHP sunucusuna erişime izin veriyor mu?

### "Cannot connect to Metro bundler" Hatası
- ✅ `npm start` komutu çalışıyor mu?
- ✅ Port 8081 kullanılabilir mi?
- ✅ Antivirus/firewall Metro bundler'a engel oluyor mu?

### "Module not found" Hatası
- ✅ `npm install` komutunu çalıştırdınız mı?
- ✅ `node_modules` klasörü var mı?

### Bildirimler Çalışmıyor
- ✅ Bildirim iznini verdiniz mi? (Android 13+)
- ✅ Expo Go bildirimleri desteklemeyebilir, APK ile deneyin
- ✅ `expo-notifications` paketi yüklü mü?

## 📱 Geliştirme İpuçları

### Hot Reload
- Kod değişikliklerinde otomatik yenilenir
- Manuel yenileme için: Android'de `R` tuşuna basın veya iki parmakla ekrana dokunun

### Debugging
- Chrome DevTools: Metro bundler açıkken `j` tuşuna basın
- React Native Debugger kullanabilirsiniz

### Build Alma
Android için `scripts\build-mobile.ps1` (Adım 6). APK debug anahtarıyla imzalanır; mağazaya yüklemek için kendi imza anahtarınız gerekir. iOS derlemesi macOS ister.

## 📚 Daha Fazla Bilgi

- [Expo Dokümantasyonu](https://docs.expo.dev/)
- [React Navigation](https://reactnavigation.org/)
- [React Native Dokümantasyonu](https://reactnative.dev/)

## 🎉 Başarılı Kurulum!

Artık uygulamanız çalışıyor olmalı! Herhangi bir sorunla karşılaşırsanız, yukarıdaki "Sorun Giderme" bölümüne bakın.