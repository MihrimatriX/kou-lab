# KOU-Lab: JAVA_HOME + repodaki .tools/apache-maven-3.9.6/bin PATH'e eklenir
$ErrorActionPreference = "Stop"
$repoRoot = Split-Path -Parent $PSScriptRoot
$jdkHome = "${env:ProgramFiles}\Java\jdk-17.0.5"
if (-not (Test-Path $jdkHome)) {
    $out = java -XshowSettings:properties -version 2>&1 | Out-String
    if ($out -match "java\.home = (.+)") {
        $jdkHome = $Matches[1].Trim()
    }
}
$env:JAVA_HOME = $jdkHome
$mvnBin = Join-Path $repoRoot ".tools\apache-maven-3.9.6\bin"
if (Test-Path $mvnBin) {
    $env:PATH = "$mvnBin;$env:JAVA_HOME\bin;$env:PATH"
} else {
    $env:PATH = "$env:JAVA_HOME\bin;$env:PATH"
    Write-Warning "Maven yok: $mvnBin ; once scripts/bootstrap-maven.ps1 calistirin."
}
