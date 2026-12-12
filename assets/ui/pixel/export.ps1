# Exports the UI .aseprite files to the PNGs the game reads.
param([string]$Aseprite = $env:ASEPRITE_BIN)
if (-not $Aseprite) { $Aseprite = 'C:\Aseprite\Aseprite.exe' }
if (-not (Test-Path $Aseprite)) { Write-Output "Not found: $Aseprite"; exit 2 }
foreach ($name in 'pixel_font', 'panel', 'plate', 'portrait_frame', 'key', 'arrow', 'bell', 'wheel', 'door_leaf', 'balloon', 'bubble') {
    if (-not (Test-Path "$PSScriptRoot\$name.aseprite")) { Write-Output "Missing source: $name.aseprite"; exit 1 }
    & $Aseprite -b "$PSScriptRoot\$name.aseprite" --sheet "$PSScriptRoot\$name.png" --sheet-type horizontal | Out-String | Out-Null
    if ($LASTEXITCODE -ne 0) { exit 1 }
}
Write-Output 'UI_ART=OK'
