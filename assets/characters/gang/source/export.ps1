# Exports the five young men to the PNG/JSON the game reads. Rows of 16 keep the sheet
# inside the texture size every GPU takes.
param([string]$Aseprite = $env:ASEPRITE_BIN)
if (-not $Aseprite) { $Aseprite = 'C:\Aseprite\Aseprite.exe' }
if (-not (Test-Path $Aseprite)) { Write-Output "Not found: $Aseprite"; exit 2 }
$out = Join-Path (Split-Path $PSScriptRoot -Parent) 'exports'
& $Aseprite -b "$PSScriptRoot\gang.aseprite" --sheet "$out\gang.png" --sheet-type rows --sheet-columns 16 `
    --data "$out\gang.json" --format json-array --list-tags | Out-String | Out-Null
if ($LASTEXITCODE -ne 0) { exit 1 }
Write-Output 'GANG_ART=OK'
