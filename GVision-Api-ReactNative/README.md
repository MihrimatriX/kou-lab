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

- Node.js 22.13+
- Android SDK (platform 37, build-tools 36.0.0, NDK 28.2.13676358, CMake 3.22.1)
- JDK 17 veya üzeri
- Google Vision API anahtarı

Sürümler: React Native 0.89.1, React 19.3.0, react-native-vision-camera 5.2.5 (bakımı bırakılan react-native-camera yerine), TypeScript 6.0.3.

## Hazır APK

`dist\GVision-Api-ReactNative\NesneFind.apk` (debug anahtarıyla imzalı). Anahtarınızı 2. adımdaki gibi verdikten sonra depo kökünden yeniden üretin:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\build-mobile.ps1 -Project GVision-Api-ReactNative
adb install -r dist\GVision-Api-ReactNative\NesneFind.apk
```

## Kurulum

### 1. Bağımlılıkları Yükleyin

```bash
cd GVision-Api-ReactNative
npm install
```

### 2. Google Vision API Anahtarını Yapılandırın

Anahtar kaynak koda yazılmaz. `android/local.properties` dosyasına (git'e girmez) şu satırı ekleyin ya da aynı adla ortam değişkeni tanımlayın:

```properties
GOOGLE_VISION_API_KEY=anahtariniz
```

Derlemede okunur; değiştirince yeniden derleyin.

> ⚠️ Anahtar APK'nın içine girer ve APK'dan çıkarılabilir. Google Cloud Console'da anahtarı yalnızca **Cloud Vision API** ile kısıtlayın, kota sınırı koyun ve APK'yı başkalarıyla paylaşmayın.

Google Cloud Console'dan API anahtarı almak için:
1. [Google Cloud Console](https://console.cloud.google.com/) → Proje oluşturun
2. Cloud Vision API'yi etkinleştirin
3. Credentials → Create Credentials → API Key
4. Anahtarı **API restrictions** bölümünden Cloud Vision API ile sınırlayın
5. Yukarıdaki `GOOGLE_VISION_API_KEY` satırına ekleyin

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
├── config.ts                  # API adresi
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

### "Google Vision API anahtarı bulunamadı" hatası

Uygulama anahtarsız derlenmiş. `GOOGLE_VISION_API_KEY` değerini ekleyip yeniden derleyin.

### Kamera izni hatası

AndroidManifest.xml dosyasında kamera izinleri ekli olmalıdır. Proje güncel halinde bu izinler eklenmiştir.

### Metro bundler hatası

```bash
npm start -- --reset-cache
```

### Android build hatası

```bash
cd android
./gradlew clean
cd ..
npx react-native run-android
```

Windows'ta `ninja: ... still dirty` veya `Filename longer than 260 characters` hatası, klasör yolunun uzunluğundandır; `scripts\build-mobile.ps1` bu yüzden kısa bir kopyada (`.tools\g`) derler.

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
