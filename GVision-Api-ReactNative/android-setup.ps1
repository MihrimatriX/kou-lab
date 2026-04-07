# PowerShell script for Android setup on Windows

Write-Host "Android ortamı kontrol ediliyor..." -ForegroundColor Green

# Java kontrolü
try {
    $javaVersion = java -version 2>&1 | Select-Object -First 1
    Write-Host "Java bulundu: $javaVersion" -ForegroundColor Green
} catch {
    Write-Host "Java bulunamadı. Lütfen JDK 8 veya üzeri yükleyin." -ForegroundColor Red
    exit 1
}

# Android SDK kontrolü
if (-not $env:ANDROID_HOME) {
    Write-Host "ANDROID_HOME ortam değişkeni ayarlanmamış." -ForegroundColor Yellow
    Write-Host "Lütfen Android Studio'yu yükleyin ve ANDROID_HOME'u ayarlayın." -ForegroundColor Yellow
    exit 1
}

Write-Host "ANDROID_HOME: $env:ANDROID_HOME" -ForegroundColor Green

# ADB kontrolü
if (-not (Get-Command adb -ErrorAction SilentlyContinue)) {
    Write-Host "ADB bulunamadı. Android SDK'yı kontrol edin." -ForegroundColor Red
    exit 1
}

Write-Host "ADB bulundu" -ForegroundColor Green

# Gradle clean
Write-Host "Gradle clean yapılıyor..." -ForegroundColor Yellow
Set-Location android
.\gradlew clean
Set-Location ..

Write-Host "Kurulum tamamlandı! Şimdi 'npm start' ve 'npm run android' komutlarını çalıştırabilirsiniz." -ForegroundColor Green

