# Exports the .aseprite files here to the PNGs (and slice tables) the game reads.
param([string]$Aseprite = $env:ASEPRITE_BIN)
if (-not $Aseprite) { $Aseprite = 'C:\Aseprite\Aseprite.exe' }
if (-not (Test-Path $Aseprite)) { Write-Output "Not found: $Aseprite"; exit 2 }
$out = Join-Path (Split-Path $PSScriptRoot -Parent) 'exports'
foreach ($file in Get-ChildItem $PSScriptRoot -Filter *.aseprite) {
    $name = $file.BaseName
    if ($name -in @('fantasi_tumbuhan', 'fantasi_pixel_tumbuhan', 'fantasi_pixel_batu', 'fantasi_pixel2_tumbuhan', 'fantasi_pixel2_batu')) {
        & $Aseprite -b $file.FullName --sheet "$out\$name.png" --data "$out\$name.json" --format json-array --list-slices | Out-String | Out-Null
    } else {
        & $Aseprite -b $file.FullName --sheet "$out\$name.png" | Out-String | Out-Null
    }
    if ($LASTEXITCODE -ne 0) { Write-Output "Aseprite failed: $name"; exit 1 }
}
Write-Output 'FANTASI_EXPORT=OK'
