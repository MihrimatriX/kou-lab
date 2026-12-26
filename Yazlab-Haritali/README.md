# YazLab II – 2. Ödev (Flutter)

Harita ve soru ekranları içeren Flutter uygulaması. Firebase kullanımı için kendi projenizin yapılandırmasını eklemeniz gerekir.

## Firebase / google-services.json

Repodaki `android/app/google-services.json` dosyası **yalnızca şablon**dur; gerçek proje numarası ve API anahtarı içermez.

1. [Firebase Console](https://console.firebase.google.com/) üzerinde proje oluşturun.
2. Android uygulaması ekleyin; paket adı `AndroidManifest` ile aynı olsun (`com.example.flutter_app` veya kendi paketiniz).
3. İndirdiğiniz `google-services.json` dosyasını `android/app/` altına koyun (şablonun üzerine yazın) ve APK'yı yeniden üretin. Gerçek dosyayı commit etmeyin.
4. Firestore'da verileri `Trip_Data` koleksiyonuna yükleyin; ilk sorguda Firestore bileşik dizin isterse hata mesajındaki bağlantıyla oluşturun.

## Hazır APK

`dist\Yazlab-Haritali\YazlabHaritali.apk` (debug anahtarıyla imzalı). Depo kökünden yeniden üretmek için:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\build-mobile.ps1 -Project Yazlab-Haritali
adb install -r dist\Yazlab-Haritali\YazlabHaritali.apk
```

## Windows sürümü

Aynı betik, şu ikisi varsa `dist\Yazlab-Haritali\windows\flutter_app.exe` dosyasını da üretir:

- Visual Studio Installer → C++ ile masaüstü geliştirme → **C++ CMake tools for Windows**
- Windows Ayarlar → Geliştiriciler için → **Geliştirici Modu**

Windows'ta `google-services.json` okunmaz: `firebase.windows.example.json` dosyasını `firebase.windows.json` adıyla kopyalayıp Firebase web uygulamanızın değerlerini yazın.

## Çalıştırma

Flutter 3.50.3 / Dart 3.14.3 ile hazırlandı.

```bash
flutter pub get
flutter run
```
