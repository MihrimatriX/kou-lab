# KOU-Lab: bu PowerShell oturumunda JAVA_HOME ve PATH'i .tools altindaki JDK 25 + Maven'e ayarlar.
#   . .\scripts\set-java-maven-env.ps1
$ErrorActionPreference = "Stop"
$repoRoot = Split-Path -Parent $PSScriptRoot
$jdkHome = Join-Path $repoRoot ".tools\jdk-25"
$mvnBin = Join-Path $repoRoot ".tools\maven\bin"
if (-not (Test-Path (Join-Path $jdkHome "bin\java.exe")) -or -not (Test-Path (Join-Path $mvnBin "mvn.cmd"))) {
    & (Join-Path $PSScriptRoot "bootstrap-tools.ps1") -Only jdk,maven
}
$env:JAVA_HOME = $jdkHome
$env:PATH = "$mvnBin;$jdkHome\bin;$env:PATH"
