# Android SDK Environment Setup Script
# Bu script Android SDK için gerekli environment variable'ları ayarlar

Write-Host "================================================" -ForegroundColor Cyan
Write-Host "Android SDK Environment Setup" -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""

# Olası Android SDK konumlarını kontrol et
$possiblePaths = @(
    "$env:LOCALAPPDATA\Android\Sdk",
    "$env:USERPROFILE\AppData\Local\Android\Sdk",
    "C:\Android\Sdk",
    "$env:ProgramFiles\Android\Android Studio\sdk"
)

$androidSdkPath = $null

Write-Host "Android SDK araniyor..." -ForegroundColor Yellow
foreach ($path in $possiblePaths) {
    if (Test-Path $path) {
        $platformToolsPath = Join-Path $path "platform-tools"
        if (Test-Path $platformToolsPath) {
            $androidSdkPath = $path
            Write-Host "✓ Android SDK bulundu: $path" -ForegroundColor Green
            break
        }
    }
}

if (-not $androidSdkPath) {
    Write-Host ""
    Write-Host "✗ Android SDK bulunamadi!" -ForegroundColor Red
    Write-Host ""
    Write-Host "Lutfen asagidaki adimlari takip edin:" -ForegroundColor Yellow
    Write-Host "1. Android Studio'yu kurun: https://developer.android.com/studio" -ForegroundColor White
    Write-Host "2. Android Studio'yu acin ve SDK Manager'dan SDK'yi kurun" -ForegroundColor White
    Write-Host "3. Bu script'i tekrar calistirin" -ForegroundColor White
    Write-Host ""
    Write-Host "Veya manuel olarak Android SDK'yi indirip kurun:" -ForegroundColor Yellow
    Write-Host "https://developer.android.com/studio#command-tools" -ForegroundColor Cyan
    Write-Host ""
    
    $manualPath = Read-Host "Eger Android SDK farkli bir konumdaysa, yolunu girin (Enter'a basin) "
    if ($manualPath -and (Test-Path $manualPath)) {
        $androidSdkPath = $manualPath
        Write-Host "✓ Girilen yol dogrulandi: $androidSdkPath" -ForegroundColor Green
    } else {
        Write-Host "Script sonlandiriliyor..." -ForegroundColor Red
        exit 1
    }
}

# Environment variable'ları ayarla
$platformToolsPath = Join-Path $androidSdkPath "platform-tools"
$toolsPath = Join-Path $androidSdkPath "tools"

Write-Host ""
Write-Host "Environment variable'lar ayarlaniyor..." -ForegroundColor Yellow

# Mevcut PATH'i al
$currentPath = [Environment]::GetEnvironmentVariable("Path", "User")

# ANDROID_HOME ve ANDROID_SDK_ROOT ayarla
[Environment]::SetEnvironmentVariable("ANDROID_HOME", $androidSdkPath, "User")
[Environment]::SetEnvironmentVariable("ANDROID_SDK_ROOT", $androidSdkPath, "User")

# PATH'e platform-tools ve tools ekle (henüz eklenmemişse)
$pathsToAdd = @($platformToolsPath, $toolsPath)
foreach ($pathToAdd in $pathsToAdd) {
    if ($currentPath -notlike "*$pathToAdd*") {
        [Environment]::SetEnvironmentVariable("Path", "$currentPath;$pathToAdd", "User")
        Write-Host "✓ PATH'e eklendi: $pathToAdd" -ForegroundColor Green
    } else {
        Write-Host "→ Zaten PATH'te var: $pathToAdd" -ForegroundColor Gray
    }
}

# Mevcut oturum için de ayarla
$env:ANDROID_HOME = $androidSdkPath
$env:ANDROID_SDK_ROOT = $androidSdkPath
$env:Path += ";$platformToolsPath;$toolsPath"

Write-Host ""
Write-Host "================================================" -ForegroundColor Cyan
Write-Host "Kurulum tamamlandi!" -ForegroundColor Green
Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Ayarlandi degerler:" -ForegroundColor Yellow
Write-Host "  ANDROID_HOME: $androidSdkPath" -ForegroundColor White
Write-Host "  ANDROID_SDK_ROOT: $androidSdkPath" -ForegroundColor White
Write-Host ""
Write-Host "NOT: Yeni bir terminal penceresi acmaniz gerekebilir." -ForegroundColor Yellow
Write-Host "     Veya mevcut terminal'i yeniden baslatin." -ForegroundColor Yellow
Write-Host ""

# Test et
Write-Host "Test ediliyor..." -ForegroundColor Yellow
try {
    $adbVersion = & adb version 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ adb komutu calisiyor!" -ForegroundColor Green
        Write-Host $adbVersion -ForegroundColor Gray
    } else {
        Write-Host "⚠ adb komutu henuz calismiyor. Lutfen terminal'i yeniden baslatin." -ForegroundColor Yellow
    }
} catch {
    Write-Host "⚠ adb komutu henuz calismiyor. Lutfen terminal'i yeniden baslatin." -ForegroundColor Yellow
}

Write-Host ""
Write-Host "Devam etmek icin 'npm run android' komutunu calistirabilirsiniz." -ForegroundColor Cyan
