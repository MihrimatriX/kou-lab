# Havuz Problemi - Max-Flow/Min-Cut Uygulaması
Write-Host "Havuz Problemi - Max-Flow/Min-Cut Uygulamasi" -ForegroundColor Cyan
Write-Host ""

# JavaFX SDK kontrolü
$javafxPath = "lib\javafx-sdk\lib"
$hasJavaFX = Test-Path $javafxPath

if (-not $hasJavaFX) {
    Write-Host "HATA: JavaFX SDK bulunamadi!" -ForegroundColor Red
    Write-Host ""
    Write-Host "Lutfen su adimlari takip edin:" -ForegroundColor Yellow
    Write-Host "1. https://openjfx.io/ adresinden JavaFX 17 SDK'yi indirin"
    Write-Host "2. lib klasorune cikartin (lib\javafx-sdk\lib altinda javafx-*.jar dosyalari olmali)"
    Write-Host "3. Bu scripti tekrar calistirin"
    Write-Host ""
    Write-Host "Detayli talimatlar icin README_RUN.md dosyasina bakin." -ForegroundColor Yellow
    Read-Host "Devam etmek icin Enter'a basin"
    exit 1
}

# Classpath oluştur
$classpath = "bin;lib\gs-algo-1.3-SNAPSHOT-last.jar;lib\gs-core-1.3-SNAPSHOT-last.jar;lib\gs-ui-1.3-SNAPSHOT-last.jar"

# JavaFX JAR dosyalarını classpath'e ekle
$javafxJars = Get-ChildItem -Path $javafxPath -Filter "*.jar" | ForEach-Object { $_.FullName }
$classpath += ";" + ($javafxJars -join ";")

# Bin klasörü oluştur
if (-not (Test-Path "bin")) {
    New-Item -ItemType Directory -Path "bin" | Out-Null
}

# Derleme
Write-Host "Derleniyor..." -ForegroundColor Yellow
$javacArgs = @(
    "-d", "bin",
    "--module-path", $javafxPath,
    "--add-modules", "javafx.controls,javafx.fxml",
    "-cp", "$classpath;src",
    "src\*.java"
)

& javac $javacArgs 2>&1 | Out-Null

if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "Derleme hatasi! Lutfen hatalari kontrol edin." -ForegroundColor Red
    Read-Host "Devam etmek icin Enter'a basin"
    exit 1
}

Write-Host "Derleme basarili!" -ForegroundColor Green
Write-Host ""

# Çalıştırma
Write-Host "Calistiriliyor..." -ForegroundColor Yellow
Write-Host ""

$javaArgs = @(
    "--module-path", $javafxPath,
    "--add-modules", "javafx.controls,javafx.fxml",
    "-cp", "$classpath;bin",
    "application.Main"
)

& java $javaArgs

if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "Calistirma hatasi!" -ForegroundColor Red
    Read-Host "Devam etmek icin Enter'a basin"
    exit 1
}

