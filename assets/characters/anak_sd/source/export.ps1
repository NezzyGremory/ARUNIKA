# Exports the pupils to the PNG/JSON the game reads, in rows of 32.
param([string]$Aseprite = $env:ASEPRITE_BIN)
if (-not $Aseprite) { $Aseprite = 'C:\Aseprite\Aseprite.exe' }
if (-not (Test-Path $Aseprite)) { Write-Output "Not found: $Aseprite"; exit 2 }
$out = Join-Path (Split-Path $PSScriptRoot -Parent) 'exports'
& $Aseprite -b "$PSScriptRoot\anak_sd.aseprite" --sheet "$out\anak_sd.png" --sheet-type rows --sheet-columns 32 `
    --data "$out\anak_sd.json" --format json-array --list-tags | Out-String | Out-Null
if ($LASTEXITCODE -ne 0) { exit 1 }
Write-Output 'PUPILS_ART=OK'
