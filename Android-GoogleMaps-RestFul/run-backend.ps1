# Backend ASP.NET Web API Çalıştırma Scripti
# Bu script backend'i Visual Studio ile açar

$solutionPath = Join-Path $PSScriptRoot "YazLab23.sln"

Write-Host "Backend projesi başlatılıyor..." -ForegroundColor Green
Write-Host "Solution dosyası: $solutionPath" -ForegroundColor Cyan

# Visual Studio'yu bul
$vsPath = Get-ChildItem "C:\Program Files\Microsoft Visual Studio\*\*\Common7\IDE\devenv.exe" -ErrorAction SilentlyContinue | Select-Object -First 1

if ($vsPath) {
    Write-Host "Visual Studio bulundu: $($vsPath.FullName)" -ForegroundColor Green
    Start-Process $vsPath.FullName -ArgumentList $solutionPath
    Write-Host "Visual Studio açıldı. Projeyi F5 ile çalıştırabilirsiniz." -ForegroundColor Yellow
} else {
    $vsPath = Get-ChildItem "C:\Program Files (x86)\Microsoft Visual Studio\*\*\Common7\IDE\devenv.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($vsPath) {
        Write-Host "Visual Studio bulundu: $($vsPath.FullName)" -ForegroundColor Green
        Start-Process $vsPath.FullName -ArgumentList $solutionPath
        Write-Host "Visual Studio açıldı. Projeyi F5 ile çalıştırabilirsiniz." -ForegroundColor Yellow
    } else {
        Write-Host "Visual Studio bulunamadı. Lütfen manuel olarak $solutionPath dosyasını Visual Studio ile açın." -ForegroundColor Red
    }
}

Write-Host "`nNot: NuGet paketlerini restore etmek için Visual Studio'da Solution'a sağ tıklayıp 'Restore NuGet Packages' seçeneğini kullanın." -ForegroundColor Yellow

