# Mobil Haber Uygulaması

Modern React Native (Expo) ve TypeScript ile geliştirilmiş haber uygulaması.

## Özellikler

- ✅ Modern Expo SDK 51
- ✅ TypeScript desteği
- ✅ React Navigation v6
- ✅ Kategori filtreleme (Gündem, Spor, Eğitim, Ekonomi)
- ✅ Haber detay görüntüleme
- ✅ Beğeni/Beğenmeme özelliği
- ✅ Görüntülenme sayacı
- ✅ Push notification desteği
- ✅ Pull-to-refresh
- ✅ SafeAreaView desteği

## Kurulum

### 0. Android SDK Kurulumu (Development Build için)

Eğer `npm run android` komutunu kullanacaksanız, Android SDK kurulumu gereklidir.

#### Hızlı Kurulum (Otomatik)

PowerShell'i **Yönetici olarak** açın ve şu komutu çalıştırın:

```powershell
cd "Mobil - React Native"
.\setup-android-env.ps1
```

Detaylı kurulum rehberi için `ANDROID_SETUP.md` dosyasına bakın.

**Not:** Expo Go kullanıyorsanız Android SDK kurulumuna gerek yoktur. Sadece `npm start` komutu yeterlidir.

### 1. Bağımlılıkları Yükleyin

```bash
cd "Mobil - React Native"
npm install
```

### 2. API URL'ini Yapılandırın

`src/config/api.ts` dosyasındaki `API_BASE_URL` değişkenini kendi sunucu IP adresiniz ile güncelleyin:

```typescript
export const API_BASE_URL = __DEV__
  ? 'http://192.168.1.100/haber' // Kendi IP adresinizi yazın
  : 'https://your-server.com/haber';
```

### 3. PHP Backend'i Çalıştırın

`Web Servis-Haber Ekleme - PHP` klasöründeki PHP dosyalarını bir web sunucusunda (Apache/Nginx) çalıştırın ve veritabanını yapılandırın.

### 4. Uygulamayı Çalıştırın

#### Expo Go ile (Önerilen)

```bash
npm start
```

Ardından:
- Android için: Expo Go uygulamasını telefonunuza indirin ve QR kodu tarayın
- iOS için: Camera uygulaması ile QR kodu tarayın

#### Development Build ile

```bash
# Android
npm run android

# iOS (sadece macOS)
npm run ios
```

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
- `GET /json.php?notification` - Yeni haber bildirimi kontrolü
- `GET /json.php?view&id={id}` - Görüntülenme sayısını artır
- `GET /json.php?like&id={id}` - Beğeni sayısını artır
- `GET /json.php?dislike&id={id}` - Beğenmeme sayısını artır

## Sorun Giderme

### Network Error
- Telefonunuz ve bilgisayarınız aynı Wi-Fi ağında olmalı
- API URL'indeki IP adresinin doğru olduğundan emin olun
- Windows Firewall'un PHP sunucusuna erişime izin verdiğinden emin olun

### Bildirimler Çalışmıyor
- Expo Go kullanıyorsanız, bildirimler için development build gerekebilir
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

- **Expo**: ~51.0.0
- **React Native**: 0.74.5
- **React Navigation**: v6
- **TypeScript**: 5.3.3
- **Expo Notifications**: Bildirim desteği
