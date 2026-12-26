# Mobil Haber Uygulaması

Modern React Native (Expo) ve TypeScript ile geliştirilmiş haber uygulaması.

## Özellikler

- ✅ Expo SDK 58
- ✅ TypeScript desteği
- ✅ React Navigation v7
- ✅ Kategori filtreleme (Gündem, Spor, Eğitim, Ekonomi)
- ✅ Haber detay görüntüleme
- ✅ Beğeni/Beğenmeme özelliği
- ✅ Görüntülenme sayacı
- ✅ Push notification desteği
- ✅ Pull-to-refresh
- ✅ SafeAreaView desteği

## Kurulum

### 0. APK Üretmek İçin

Depo kökünden `scripts\build-mobile.ps1 -Project Mobil-Haber-Uygulamasi` çalıştırın; Android SDK ve Node.js 22.13+ gerekir. Çıktı: `dist\Mobil-Haber-Uygulamasi\HaberUygulamasi.apk`

### 1. Bağımlılıkları Yükleyin

```bash
cd "Mobil - React Native"
npm install
```

### 2. API URL'ini Yapılandırın

`.env.example` dosyasını `.env` adıyla kopyalayıp `EXPO_PUBLIC_API_URL` değerini kendi sunucu adresinizle değiştirin (emülatör için varsayılan `http://10.0.2.2:8000`). Adres derlemede uygulamaya gömülür.

### 3. PHP Backend'i Çalıştırın

Üst klasörde `docker compose up -d --build` ya da `Web Servis-Haber Ekleme - PHP` klasöründe `.\baslat.ps1`. Ayrıntı: `../KURULUM.md`

### 4. Uygulamayı Çalıştırın

#### Expo Go ile

```bash
npx expo start --go
```

Expo Go uygulamasıyla QR kodu tarayın.

**Not:** Buradaki `android` klasörü Expo öncesinden kalmadır ve kullanılmaz. APK için derleme betiğini kullanın.

## Proje Yapısı

```
Mobil - React Native/
├── src/
│   ├── config/          # API yapılandırması
│   ├── navigation/      # React Navigation yapılandırması
│   ├── screens/         # Ekran bileşenleri
│   ├── services/        # API servis katmanı
│   └── types/           # TypeScript tip tanımlamaları
├── App.tsx              # Ana uygulama bileşeni
├── app.json             # Expo yapılandırması
├── app.config.js        # Ağ güvenliği (izin verilen HTTP sunucusu) ve NDK ayarı
├── .env.example         # Sunucu adresi örneği
├── package.json         # Bağımlılıklar
└── tsconfig.json        # TypeScript yapılandırması
```

## Ekranlar

### HomeScreen
- Tüm haberleri listeler
- Kategori filtreleme butonları
- Pull-to-refresh özelliği

### NewsScreen
- Haber detayını gösterir
- Beğeni/Beğenmeme butonları
- Görüntülenme, beğeni istatistikleri

### CategoryScreen
- Seçilen kategoriye göre haberleri filtreler

## API Endpoint'leri

Uygulama şu PHP endpoint'lerini kullanır:

- `GET /json.php?json` - Tüm haberleri getir
- `POST /json.php?notification` - Yeni haber bildirimi kontrolü
- `POST /json.php?view&id={id}` - Görüntülenme sayısını artır
- `POST /json.php?like&id={id}` - Beğeni sayısını artır
- `POST /json.php?dislike&id={id}` - Beğenmeme sayısını artır

## Sorun Giderme

### Network Error
- Telefonunuz ve bilgisayarınız aynı Wi-Fi ağında olmalı
- API URL'indeki IP adresinin doğru olduğundan emin olun
- Windows Firewall'un PHP sunucusuna erişime izin verdiğinden emin olun

### Bildirimler Çalışmıyor
- Bildirim iznini verin (Android 13+); Expo Go desteklemeyebilir, APK ile deneyin
- `expo-notifications` paketinin yüklü olduğundan emin olun

### Android SDK Hataları
- **"Failed to resolve Android SDK path"** hatası alıyorsanız:
  1. `setup-android-env.ps1` script'ini çalıştırın
  2. Terminal'i yeniden başlatın
  3. `ANDROID_SETUP.md` dosyasındaki detaylı rehberi takip edin
- **"adb is not recognized"** hatası için:
  - Environment variable'ların doğru ayarlandığından emin olun
  - PowerShell'i yönetici olarak çalıştırın
  - Terminal'i yeniden başlatın

## Teknolojiler

- **Expo**: 58.1.5
- **React Native**: 0.88.2
- **React Navigation**: v7
- **TypeScript**: 6.0.3
- **Expo Notifications**: Bildirim desteği
