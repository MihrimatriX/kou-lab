# PHP Backend Başlatma Scripti
# Bu script PHP sunucusunu başlatır
#   .\baslat.ps1        yalnızca bu bilgisayar (Android emülatörü de 10.0.2.2 ile erişir)
#   .\baslat.ps1 -Ag    aynı ağdaki gerçek telefon da erişebilir (0.0.0.0)
param([switch]$Ag)
$adres = if ($Ag) { "0.0.0.0" } else { "127.0.0.1" }

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  PHP Backend Başlatılıyor..." -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Mevcut dizine geç
$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $scriptPath

# IP adreslerini bul
Write-Host "📡 Ağ IP adresleri tespit ediliyor..." -ForegroundColor Yellow
$ipAddresses = Get-NetIPAddress -AddressFamily IPv4 | Where-Object {$_.InterfaceAlias -notlike "*Loopback*"} | Select-Object IPAddress, InterfaceAlias
$wifiIP = ($ipAddresses | Where-Object {$_.InterfaceAlias -like "*Wi-Fi*"}).IPAddress

if ($wifiIP) {
    Write-Host "✅ Wi-Fi IP Adresi: $wifiIP" -ForegroundColor Green
} else {
    Write-Host "⚠️  Wi-Fi IP adresi bulunamadı" -ForegroundColor Yellow
    Write-Host "Mevcut IP adresleri:" -ForegroundColor Yellow
    $ipAddresses | Format-Table -AutoSize
}

# PHP yollarını kontrol et
$phpPaths = @(
    "C:\xampp\php\php.exe",
    "C:\wamp64\bin\php\php8.3.0\php.exe",
    "C:\wamp64\bin\php\php8.2.0\php.exe",
    "C:\wamp64\bin\php\php8.1.0\php.exe",
    "php.exe"
)

$phpExecutable = $null
foreach ($path in $phpPaths) {
    if (Test-Path $path) {
        $phpExecutable = $path
        Write-Host "✅ PHP bulundu: $phpExecutable" -ForegroundColor Green
        break
    }
    # PATH'de kontrol et
    try {
        $result = Get-Command "php" -ErrorAction Stop
        $phpExecutable = "php"
        Write-Host "✅ PHP PATH'de bulundu" -ForegroundColor Green
        break
    } catch {
        continue
    }
}

if (-not $phpExecutable) {
    Write-Host ""
    Write-Host "❌ PHP bulunamadı!" -ForegroundColor Red
    Write-Host ""
    Write-Host "Lütfen şunlardan birini yükleyin:" -ForegroundColor Yellow
    Write-Host "  1. XAMPP: https://www.apachefriends.org/download.html" -ForegroundColor Cyan
    Write-Host "  2. WAMP: https://www.wampserver.com/" -ForegroundColor Cyan
    Write-Host "  3. PHP Standalone: https://windows.php.net/download/" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "XAMPP kurduysanız, şu komutu kullanın:" -ForegroundColor Yellow
    Write-Host "  C:\xampp\php\php.exe -S 127.0.0.1:8000" -ForegroundColor Cyan
    Write-Host ""
    pause
    exit 1
}

if ((& $phpExecutable -m) -notcontains "mysqli") {
    Write-Host "⚠️  PHP'de mysqli eklentisi kapalı: php.ini içinde extension=mysqli satırını açın" -ForegroundColor Yellow
}

# Port kontrolü
$port = 8000
Write-Host ""
Write-Host "🔍 Port $port kontrol ediliyor..." -ForegroundColor Yellow

$portInUse = Get-NetTCPConnection -LocalPort $port -ErrorAction SilentlyContinue
if ($portInUse) {
    Write-Host "⚠️  Port $port kullanımda!" -ForegroundColor Yellow
    Write-Host "Alternatif port kullanmak ister misiniz? (Y/N)" -ForegroundColor Yellow
    $response = Read-Host
    if ($response -eq "Y" -or $response -eq "y") {
        $port = Read-Host "Port numarası girin (örn: 8080)"
    } else {
        Write-Host "❌ Çıkılıyor..." -ForegroundColor Red
        pause
        exit 1
    }
}

# Sunucu bilgileri
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Sunucu Başlatılıyor" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "📍 Yerel Erişim:" -ForegroundColor Green
Write-Host "   http://localhost:$port" -ForegroundColor White
Write-Host ""
if ($Ag -and $wifiIP) {
    Write-Host "📱 Mobil Erişim:" -ForegroundColor Green
    Write-Host "   http://$wifiIP`:$port" -ForegroundColor White
    Write-Host ""
    Write-Host "💡 Mobil uygulamayı bu adresle derleyin (depo kökünde):" -ForegroundColor Yellow
    Write-Host "   `$env:EXPO_PUBLIC_API_URL = 'http://$wifiIP`:$port'" -ForegroundColor Cyan
    Write-Host "   scripts\build-mobile.ps1 -Project Mobil-Haber-Uygulamasi" -ForegroundColor Cyan
    Write-Host ""
}
Write-Host "🔗 Önemli Linkler:" -ForegroundColor Green
Write-Host "   Giriş:     http://localhost:$port/giris.php" -ForegroundColor White
Write-Host "   Admin:     http://localhost:$port/admin.php" -ForegroundColor White
Write-Host "   JSON API:  http://localhost:$port/json.php?json" -ForegroundColor White
Write-Host ""
Write-Host "⏹️  Durdurmak için Ctrl+C tuşlarına basın" -ForegroundColor Yellow
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Sunucuyu başlat
if ($phpExecutable -eq "php") {
    & php -S "${adres}:$port"
} else {
    & $phpExecutable -S "${adres}:$port"
}

