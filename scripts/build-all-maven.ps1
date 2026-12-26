# Tum pom.xml dosyalari icin: mvn -q -DskipTests compile
$ErrorActionPreference = "Stop"
. "$PSScriptRoot\set-java-maven-env.ps1"
$repoRoot = Split-Path -Parent $PSScriptRoot
if (-not (Get-Command mvn -ErrorAction SilentlyContinue)) {
    throw "mvn bulunamadi. Calistirin: powershell -File scripts/bootstrap-tools.ps1"
}
$fail = @()
Get-ChildItem -Path $repoRoot -Recurse -Filter pom.xml -File | ForEach-Object {
    $pom = $_.FullName
    if ($pom -match "\\target\\") { return }
    if ($pom -match "\\.tools\\") { return }
    if ($pom -match "\\maven\\bin\\pom\.xml$") { return }
    $dir = $_.DirectoryName
    Write-Host "`n>>> $pom" -ForegroundColor Cyan
    Push-Location $dir
    try {
        mvn -q -DskipTests compile
        if ($LASTEXITCODE -ne 0) { $fail += $pom }
    } catch {
        $fail += $pom
    } finally {
        Pop-Location
    }
}
if ($fail.Count -gt 0) {
    Write-Host "`nBasarisiz:" -ForegroundColor Red
    $fail | ForEach-Object { Write-Host $_ }
    exit 1
}
Write-Host "`nTum Maven projeleri derlendi." -ForegroundColor Green
