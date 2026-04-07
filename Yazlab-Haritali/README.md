# YazLab II – 2. Ödev (Flutter)

Harita ve soru ekranları içeren Flutter uygulaması. Firebase kullanımı için kendi projenizin yapılandırmasını eklemeniz gerekir.

## Firebase / google-services.json

Repodaki `android/app/google-services.json` dosyası **yalnızca şablon**dur; gerçek proje numarası ve API anahtarı içermez.

1. [Firebase Console](https://console.firebase.google.com/) üzerinde proje oluşturun.
2. Android uygulaması ekleyin; paket adı `AndroidManifest` ile aynı olsun (`com.example.flutter_app` veya kendi paketiniz).
3. İndirdiğiniz `google-services.json` dosyasını `android/app/` altına koyun (şablonun üzerine yazın).

## Çalıştırma

```bash
flutter pub get
flutter run
```
