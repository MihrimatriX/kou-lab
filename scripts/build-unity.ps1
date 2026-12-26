# KOU-Lab: Swipe-Correct-Word-Game (Unity) -> dist\Swipe-Correct-Word-Game\SwipeCorrectWord.exe
# Gerekli: Unity CLI ve ProjectVersion.txt icindeki editor surumu. Proje editorde acikken calismaz.
param([string[]]$Project)
$ErrorActionPreference = "Stop"
$repoRoot = Split-Path -Parent $PSScriptRoot
$name = "Swipe-Correct-Word-Game"
$Project = @((@($Project) + $args) -split "," | ForEach-Object { "$_".Trim() } | Where-Object { $_ })
if ($Project.Count -and $Project -notcontains $name) { Write-Error "Unity projesi degil: $($Project -join ', ')" }
if (-not (Get-Command unity -ErrorAction SilentlyContinue)) { Write-Error "Unity CLI yok: https://unity.com adresinden kurun." }

$dir = Join-Path $repoRoot $name
$out = Join-Path $repoRoot "dist\$name"
$log = Join-Path $repoRoot "dist\_logs\$name.log"
New-Item -ItemType Directory -Force -Path (Split-Path $log -Parent) | Out-Null
if (Test-Path -LiteralPath $out) { Remove-Item -LiteralPath $out -Recurse -Force }

unity build $dir --target StandaloneWindows64 --execute-method ExeBuilder.BuildWindows `
  --output (Join-Path $out "SwipeCorrectWord.exe") --log-file $log --no-tail --non-interactive --quiet
if ($LASTEXITCODE -ne 0) { Write-Host "HATA   $name (dist\_logs\$name.log)" -ForegroundColor Red; exit 1 }
# Hata ayiklama sembolleri dagitima girmez.
Get-ChildItem -LiteralPath $out -Directory -Filter "*DoNotShip*" | Remove-Item -Recurse -Force
Write-Host "TAMAM  dist\$name\SwipeCorrectWord.exe" -ForegroundColor Green
