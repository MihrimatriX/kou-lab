# Mobil Haber Uygulaması - Kurulum Rehberi

## 🚀 Hızlı Başlangıç

### Adım 1: Node.js ve npm Yükleyin
- Node.js (v18 veya üzeri) ve npm yüklü olmalı
- Kontrol için: `node --version` ve `npm --version`

### Adım 2: Expo CLI Yükleyin (Global)
```bash
npm install -g expo-cli
```

veya Expo Go kullanacaksanız (önerilen):
```bash
npm install -g @expo/cli
```

### Adım 3: Projeyi Yükleyin
```bash
cd "Mobil - React Native"
npm install
```

### Adım 4: PHP Backend'i Hazırlayın

1. `Web Servis-Haber Ekleme - PHP` klasöründeki dosyaları bir web sunucusuna (Apache/Nginx) yükleyin
2. Veritabanını oluşturun:
   - MySQL/MariaDB'de `admin_paneli.sql` dosyasını import edin
   - `dbConfig.php` dosyasında veritabanı bilgilerini güncelleyin:
     ```php
     $servername = "localhost";
     $username = "root";
     $password = "";
     $dbname = "admin paneli";
     ```

### Adım 5: API URL'ini Yapılandırın

`Mobil - React Native/src/config/api.ts` dosyasını açın ve IP adresinizi güncelleyin:

```typescript
export const API_BASE_URL =
  typeof __DEV__ !== 'undefined' && __DEV__
    ? 'http://192.168.1.XXX/haber' // Kendi IP adresinizi yazın
    : 'https://your-server.com/haber';
```

**IP Adresini Bulma:**
- Windows: `ipconfig` komutunu çalıştırın, "IPv4 Address" değerini kullanın
- Mac/Linux: `ifconfig` veya `ip addr` komutunu çalıştırın

**Önemli:** Telefonunuz ve bilgisayarınız aynı Wi-Fi ağında olmalı!

### Adım 6: Uygulamayı Çalıştırın

#### Yöntem 1: Expo Go (Önerilen - En Kolay)

1. Telefonunuza Expo Go uygulamasını indirin:
   - [Android - Google Play](https://play.google.com/store/apps/details?id=host.exp.exponent)
   - [iOS - App Store](https://apps.apple.com/app/expo-go/id982107779)

2. Proje klasöründe terminali açın:
   ```bash
   npm start
   ```

3. QR kodu tarayın:
   - Android: Expo Go uygulaması ile QR kodu tarayın
   - iOS: Camera uygulaması ile QR kodu tarayın (Expo Go otomatik açılır)

#### Yöntem 2: Development Build (Android Emulator/Simulator)

**Android için:**
```bash
npm run android
```

**iOS için (sadece macOS):**
```bash
npm run ios
```

**Not:** Android Studio veya Xcode yüklü olmalı.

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
- ✅ Port 19000, 19001, 19002 kullanılabilir mi?
- ✅ Antivirus/firewall Metro bundler'a engel oluyor mu?

### "Module not found" Hatası
- ✅ `npm install` komutunu çalıştırdınız mı?
- ✅ `node_modules` klasörü var mı?

### Bildirimler Çalışmıyor
- ✅ Expo Go kullanıyorsanız, bildirimler için development build gerekebilir
- ✅ `expo-notifications` paketi yüklü mü?

## 📱 Geliştirme İpuçları

### Hot Reload
- Kod değişikliklerinde otomatik yenilenir
- Manuel yenileme için: Android'de `R` tuşuna basın veya iki parmakla ekrana dokunun

### Debugging
- Chrome DevTools: Metro bundler açıkken `j` tuşuna basın
- React Native Debugger kullanabilirsiniz

### Build Alma
Production build için:
```bash
expo build:android
expo build:ios
```

## 📚 Daha Fazla Bilgi

- [Expo Dokümantasyonu](https://docs.expo.dev/)
- [React Navigation](https://reactnavigation.org/)
- [React Native Dokümantasyonu](https://reactnative.dev/)

## 🎉 Başarılı Kurulum!

Artık uygulamanız çalışıyor olmalı! Herhangi bir sorunla karşılaşırsanız, yukarıdaki "Sorun Giderme" bölümüne bakın.