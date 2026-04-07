# React Native – Google Vision Nesne Bulucu

Kamera ile görüntü alıp Google Vision API üzerinden nesne tespiti yapan mobil uygulama. TypeScript ile optimize edilmiş modern React Native implementasyonu.

## Özellikler

- ✅ TypeScript desteği
- ✅ Functional components ve React Hooks
- ✅ Performance optimizasyonları (useCallback, useMemo, React.memo)
- ✅ Gelişmiş error handling
- ✅ Safe Area desteği
- ✅ Accessibility (a11y) özellikleri
- ✅ Modern kod yapısı ve best practices

## Gereksinimler

- Node.js 16+
- React Native CLI
- Android Studio (Android geliştirme için)
- Java Development Kit (JDK) 8 veya üzeri
- Google Vision API anahtarı

## Kurulum

### 1. Bağımlılıkları Yükleyin

```bash
cd GVision-Api-ReactNative
npm install
```

### 2. Google Vision API Anahtarını Yapılandırın

`config.ts` dosyasını açın ve Google Vision API anahtarınızı ekleyin:

```typescript
const config: Config = {
  googleCloud: {
    api: 'https://vision.googleapis.com/v1/images:annotate?key=',
    apiKey: 'BURAYA_API_ANAHTARINIZI_EKLEYIN',
  },
};
```

Google Cloud Console'dan API anahtarı almak için:
1. [Google Cloud Console](https://console.cloud.google.com/) → Proje oluşturun
2. Cloud Vision API'yi etkinleştirin
3. Credentials → Create Credentials → API Key
4. API anahtarını kopyalayıp `config.ts` dosyasına ekleyin

### 3. Android İçin Çalıştırma

#### Metro Bundler'ı Başlatın

```bash
npm start
```

#### Android Emulator veya Cihazda Çalıştırın

Yeni bir terminal penceresinde:

```bash
npm run android
```

Veya doğrudan:

```bash
npx react-native run-android
```

## Proje Yapısı

```
GVision-Api-ReactNative/
├── screens/
│   ├── CameraContainer.tsx    # Ana kamera ve API yönetimi
│   ├── scan.tsx               # Tarama ve sonuç ekranı
│   └── scanStyle.ts           # Stil tanımları
├── config.ts                  # API yapılandırması
├── App.tsx                    # Ana uygulama bileşeni
├── index.js                   # Giriş noktası
└── android/                   # Android native kodları
```

## Kod Optimizasyonları

### Performance İyileştirmeleri

- **React.memo**: Scan component'i memoize edildi
- **useCallback**: Event handler'lar optimize edildi
- **useMemo**: Render edilen listeler memoize edildi
- **useRef**: Kamera referansı için ref kullanıldı

### TypeScript Faydaları

- Tip güvenliği
- Daha iyi IDE desteği ve autocomplete
- Runtime hatalarının önlenmesi
- Daha iyi kod dokümantasyonu

### Error Handling

- API çağrıları için try-catch blokları
- Kullanıcı dostu hata mesajları
- Loading state yönetimi
- Network hatalarının yakalanması

## Sorun Giderme

### "API Key not found" hatası

`config.ts` dosyasındaki API anahtarını kontrol edin. API anahtarı boş veya placeholder değilse hata oluşur.

### Kamera izni hatası

AndroidManifest.xml dosyasında kamera izinleri ekli olmalıdır. Proje güncel halinde bu izinler eklenmiştir.

### Metro bundler hatası

```bash
npm start --reset-cache
```

### Android build hatası

```bash
cd android
./gradlew clean
cd ..
npx react-native run-android
```

## Geliştirme

### TypeScript Kontrolleri

```bash
npx tsc --noEmit
```

### Linting

```bash
npm run lint
```

## Lisans

Bu proje eğitim amaçlıdır.
