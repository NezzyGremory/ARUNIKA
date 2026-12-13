# Exports the station .aseprite files to the PNG/JSON the game reads.
param([string]$Aseprite = $env:ASEPRITE_BIN)
if (-not $Aseprite) { $Aseprite = 'C:\Aseprite\Aseprite.exe' }
if (-not (Test-Path $Aseprite)) { Write-Output "Not found: $Aseprite"; exit 2 }
$out = Join-Path (Split-Path $PSScriptRoot -Parent) 'exports'

foreach ($name in 'station_buildings', 'station_props', 'station_signage', 'station_tileset', 'station_background', 'station_npcs', 'station_city', 'station_extras', 'station_trees', 'tree_shade', 'station_front') {
    # Aseprite exits 0 even when the input is missing, so check first.
    if (-not (Test-Path "$PSScriptRoot\$name.aseprite")) { Write-Output "Missing source: $name.aseprite"; exit 1 }
}

function Invoke-Aseprite {
    # Piping makes PowerShell wait for the windowed executable.
    & $Aseprite -b @args | Out-String | Out-Null
    if ($LASTEXITCODE -ne 0) { Write-Output "Aseprite failed: $args"; exit 1 }
}

foreach ($name in 'station_buildings', 'station_props', 'station_signage', 'station_extras', 'station_trees') {
    Invoke-Aseprite "$PSScriptRoot\$name.aseprite" --sheet "$out\$name.png" --data "$out\$name.json" --format json-array --list-slices
}
Invoke-Aseprite "$PSScriptRoot\station_tileset.aseprite" --sheet "$out\station_tileset.png"
foreach ($layer in 'far', 'mid') {
    Invoke-Aseprite --layer $layer "$PSScriptRoot\station_city.aseprite" --sheet "$out\station_city_$layer.png"
}
foreach ($layer in 'sky', 'clouds') {
    Invoke-Aseprite --layer $layer "$PSScriptRoot\station_background.aseprite" --sheet "$out\station_background_$layer.png"
}
Invoke-Aseprite "$PSScriptRoot\station_npcs.aseprite" --sheet "$out\station_npcs.png" --sheet-type rows --sheet-columns 16
foreach ($name in 'tree_shade', 'station_front') {
    Invoke-Aseprite "$PSScriptRoot\$name.aseprite" --sheet "$out\$name.png"
}
foreach ($name in 'megono_stall', 'megono_counter', 'banyan', 'umbul_a', 'umbul_b') {
    Invoke-Aseprite "$PSScriptRoot\$name.aseprite" --sheet "$out\$name.png"
}
Write-Output 'STATION_ART=OK'
