#!/bin/bash

# Android ortamını kontrol et ve gerekirse kurulum yap

echo "Android ortamı kontrol ediliyor..."

# Java kontrolü
if ! command -v java &> /dev/null; then
    echo "Java bulunamadı. Lütfen JDK 8 veya üzeri yükleyin."
    exit 1
fi

echo "Java bulundu: $(java -version 2>&1 | head -n 1)"

# Android SDK kontrolü
if [ -z "$ANDROID_HOME" ]; then
    echo "ANDROID_HOME ortam değişkeni ayarlanmamış."
    echo "Lütfen Android Studio'yu yükleyin ve ANDROID_HOME'u ayarlayın."
    exit 1
fi

echo "ANDROID_HOME: $ANDROID_HOME"

# ADB kontrolü
if ! command -v adb &> /dev/null; then
    echo "ADB bulunamadı. Android SDK'yı kontrol edin."
    exit 1
fi

echo "ADB bulundu"

# Gradle clean
echo "Gradle clean yapılıyor..."
cd android
./gradlew clean
cd ..

echo "Kurulum tamamlandı! Şimdi 'npm start' ve 'npm run android' komutlarını çalıştırabilirsiniz."

