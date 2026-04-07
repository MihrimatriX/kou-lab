# Apache Maven 3.9.6 zip indirip .tools altina acar (bir kez)
$ErrorActionPreference = "Stop"
$repoRoot = Split-Path -Parent $PSScriptRoot
$tools = Join-Path $repoRoot ".tools"
$mvnHome = Join-Path $tools "apache-maven-3.9.6"
if (Test-Path (Join-Path $mvnHome "bin\mvn.cmd")) {
    Write-Host "Maven zaten var: $mvnHome"
    exit 0
}
New-Item -ItemType Directory -Force -Path $tools | Out-Null
$zip = Join-Path $tools "apache-maven-3.9.6-bin.zip"
Invoke-WebRequest -Uri "https://archive.apache.org/dist/maven/maven-3/3.9.6/binaries/apache-maven-3.9.6-bin.zip" -OutFile $zip -UseBasicParsing
Expand-Archive -Path $zip -DestinationPath $tools -Force
Remove-Item $zip -Force
Write-Host "Tamam: $mvnHome"
