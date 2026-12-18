# Exports the house's .aseprite files to the PNGs the game reads.
param([string]$Aseprite = $env:ASEPRITE_BIN)
if (-not $Aseprite) { $Aseprite = 'C:\Aseprite\Aseprite.exe' }
if (-not (Test-Path $Aseprite)) { Write-Output "Not found: $Aseprite"; exit 2 }
$out = Join-Path (Split-Path $PSScriptRoot -Parent) 'exports'
foreach ($name in 'rumah_bawah', 'rumah_atas', 'meja_makan', 'sarapan', 'makan_siang', 'pagi_bawah', 'pagi_atas') {
    if (-not (Test-Path "$PSScriptRoot\$name.aseprite")) { Write-Output "Missing source: $name.aseprite"; exit 1 }
    & $Aseprite -b "$PSScriptRoot\$name.aseprite" --sheet "$out\$name.png" | Out-String | Out-Null
    if ($LASTEXITCODE -ne 0) { Write-Output "Aseprite failed: $name"; exit 1 }
}
Write-Output 'HOUSE_ART=OK'
