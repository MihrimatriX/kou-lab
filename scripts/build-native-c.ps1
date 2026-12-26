# Eski ad; artik scripts\build-native.ps1 calisir (cikti dist\ altinda, exe'ler statik baglanir).
$list = "Dijkstra-Algorithm-Prolab", "Snake-C", "Matematik-Carki", "Huffman-Deflate", "Prolab1-Kavsak"
$nokta = Get-Item -Path (Join-Path (Split-Path -Parent $PSScriptRoot) "Nokta-Dosyalar*") | Select-Object -First 1
if ($nokta) { $list += $nokta.Name }
& (Join-Path $PSScriptRoot "build-native.ps1") -Project $list
exit $LASTEXITCODE
