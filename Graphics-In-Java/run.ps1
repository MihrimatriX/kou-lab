# Java Robot Simulasyon Projesi - PowerShell Script
$OutputEncoding = [Console]::OutputEncoding = [System.Text.UTF8Encoding]::new()
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   Java Robot Simulasyon Projesi" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Build klasörünü oluştur
if (!(Test-Path "build/classes")) {
    New-Item -ItemType Directory -Path "build/classes" -Force | Out-Null
    Write-Host "Build klasörü oluşturuldu." -ForegroundColor Green
}

Write-Host "Proje derleniyor..." -ForegroundColor Yellow
javac -encoding UTF-8 -d build/classes -cp src src/prolab1/pkg3/*.java

if ($LASTEXITCODE -ne 0) {
    Write-Host "HATA: Derleme başarısız oldu!" -ForegroundColor Red
    Read-Host "Devam etmek için Enter'a basın"
    exit 1
}

Write-Host "Derleme başarılı!" -ForegroundColor Green
Write-Host ""

Write-Host "Proje çalıştırılıyor..." -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Cyan
java -Dfile.encoding=UTF-8 -cp build/classes prolab1.pkg3.ProLab13

if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "HATA: Program çalıştırılamadı!" -ForegroundColor Red
    Read-Host "Devam etmek için Enter'a basın"
    exit 1
}

Write-Host ""
Write-Host "Program tamamlandı." -ForegroundColor Green
Read-Host "Çıkmak için Enter'a basın"

