# Android SDK Kurulum Rehberi

Bu rehber, React Native/Expo projeleri için Android SDK kurulumunu ve yapılandırmasını açıklar.

## Hızlı Kurulum (Otomatik)

### PowerShell ile Otomatik Kurulum

1. PowerShell'i **Yönetici olarak** açın
2. Proje dizinine gidin:
   ```powershell
   cd "Mobil-Haber-Uygulamasi\Mobil - React Native"
   ```
3. Setup script'ini çalıştırın:
   ```powershell
   .\setup-android-env.ps1
   ```
4. Script Android SDK'yı bulamazsa, manuel yol girebilir veya aşağıdaki manuel kurulum adımlarını takip edebilirsiniz.

## Manuel Kurulum

### Adım 1: Android Studio Kurulumu

1. [Android Studio](https://developer.android.com/studio) indirin ve kurun
2. İlk açılışta SDK'yı kurun (varsayılan konum: `C:\Users\[KullanıcıAdı]\AppData\Local\Android\Sdk`)

### Adım 2: Android SDK Bileşenleri

Android Studio'da:

1. **Tools** > **SDK Manager**'ı açın
2. **SDK Platforms** sekmesinde şunları kurun:
   - ✅ Android 13.0 (Tiramisu) - API Level 33
   - ✅ Android 12.0 (S) - API Level 31
   - ✅ Android 11.0 (R) - API Level 30

3. **SDK Tools** sekmesinde şunları kurun:
   - ✅ Android SDK Build-Tools
   - ✅ Android SDK Command-line Tools
   - ✅ Android SDK Platform-Tools
   - ✅ Android Emulator
   - ✅ Google Play services
   - ✅ Intel x86 Emulator Accelerator (HAXM installer)

### Adım 3: Environment Variable'ları Ayarlama

#### PowerShell ile (Geçici - Sadece Mevcut Oturum)

```powershell
$env:ANDROID_HOME = "C:\Users\AFU\AppData\Local\Android\Sdk"
$env:ANDROID_SDK_ROOT = "C:\Users\AFU\AppData\Local\Android\Sdk"
$env:Path += ";$env:ANDROID_HOME\platform-tools;$env:ANDROID_HOME\tools"
```

#### Kalıcı Ayar (System Properties)

1. **Windows Tuşu + R** → `sysdm.cpl` yazın → Enter
2. **Advanced** sekmesi → **Environment Variables** butonuna tıklayın
3. **User variables** bölümünde **New** butonuna tıklayın:

   **Variable name:** `ANDROID_HOME`  
   **Variable value:** `C:\Users\AFU\AppData\Local\Android\Sdk`

4. Tekrar **New** butonuna tıklayın:

   **Variable name:** `ANDROID_SDK_ROOT`  
   **Variable value:** `C:\Users\AFU\AppData\Local\Android\Sdk`

5. **Path** değişkenini seçin → **Edit** → **New** butonlarıyla şunları ekleyin:
   - `%ANDROID_HOME%\platform-tools`
   - `%ANDROID_HOME%\tools`
   - `%ANDROID_HOME%\tools\bin`

6. **OK** ile tüm pencereleri kapatın

### Adım 4: Doğrulama

Yeni bir terminal penceresi açın ve şu komutları çalıştırın:

```powershell
# Android SDK path'i kontrol et
echo $env:ANDROID_HOME

# ADB versiyonunu kontrol et
adb version

# Android SDK bileşenlerini listelemek için
sdkmanager --list
```

Başarılı çıktı şu şekilde olmalıdır:

```
Android Debug Bridge version 1.0.41
```

## Expo ile Android Geliştirme

### Expo Go ile Test (Önerilen - Kolay)

Expo Go ile Android cihazınızda test edebilirsiniz. Bu durumda Android SDK kurulumuna gerek yoktur:

```bash
npm start
```

QR kodu tarayarak cihazınızda test edin.

### Development Build (Gelişmiş)

Native modüller için development build gerekiyorsa:

```bash
# Android emülatör için
npm run android

# Fiziksel cihaz için
npm run android -- --device
```

## Sorun Giderme

### "adb is not recognized" Hatası

- Terminal'i yeniden başlatın
- Environment variable'ların doğru ayarlandığından emin olun
- `setup-android-env.ps1` script'ini çalıştırın

### "Failed to resolve Android SDK path" Hatası

- `ANDROID_HOME` ve `ANDROID_SDK_ROOT` değişkenlerinin doğru ayarlandığını kontrol edin
- Android SDK'nın gerçekten kurulu olduğundan emin olun
- Path'lerin doğru olduğunu kontrol edin (backslash `\` yerine forward slash `/` kullanabilirsiniz)

### Android Emulator Açılmıyor

- Android Studio'da AVD Manager'dan emulator oluşturun
- Intel HAXM veya Hyper-V'nin kurulu olduğundan emin olun
- BIOS'ta Virtualization özelliğinin aktif olduğundan emin olun

### Port Zaten Kullanımda

```powershell
# 8081 portunu kullanan işlemi bul
netstat -ano | findstr :8081

# İşlemi sonlandır (PID yerine gerçek ID'yi yazın)
taskkill /PID [PID] /F
```

## Yararlı Komutlar

```powershell
# Bağlı cihazları listele
adb devices

# Emulator'ı başlat
emulator -avd [AVD_NAME]

# Logcat'i görüntüle
adb logcat

# Uygulamayı cihaza yükle
adb install app.apk
```

## İlgili Linkler

- [Android Studio İndirme](https://developer.android.com/studio)
- [Expo Android Dokümantasyonu](https://docs.expo.dev/workflow/android-studio-emulator/)
- [React Native Android Kurulumu](https://reactnative.dev/docs/environment-setup)

## Notlar

- Android SDK büyük bir indirme olabilir (yaklaşık 5-10 GB)
- İnternet bağlantınızın stabil olduğundan emin olun
- İlk kurulum biraz zaman alabilir
- Android Studio'yu kurmak zorunlu değildir, sadece SDK Command-line Tools yeterlidir
