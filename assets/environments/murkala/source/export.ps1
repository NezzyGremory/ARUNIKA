# Exports the .aseprite files here to the PNG and JSON the game reads.
param([string]$Aseprite = $env:ASEPRITE_BIN)
if (-not $Aseprite) { $Aseprite = 'C:\Aseprite\Aseprite.exe' }
if (-not (Test-Path $Aseprite)) { Write-Output "Not found: $Aseprite"; exit 2 }
$out = Join-Path (Split-Path $PSScriptRoot -Parent) 'exports'
foreach ($name in 'murkala', 'buku_tua', 'badai') {
    & $Aseprite -b "$PSScriptRoot\$name.aseprite" --sheet "$out\$name.png" --data "$out\$name.json" --format json-array --list-slices | Out-String | Out-Null
    if ($LASTEXITCODE -ne 0) { Write-Output "Aseprite failed: $name"; exit 1 }
}
Write-Output 'MURKALA_ART=OK'
