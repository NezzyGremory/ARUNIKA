# Exports the market's .aseprite files to the PNG and JSON the game reads.
param([string]$Aseprite = $env:ASEPRITE_BIN)
if (-not $Aseprite) { $Aseprite = 'C:\Aseprite\Aseprite.exe' }
if (-not (Test-Path $Aseprite)) { Write-Output "Not found: $Aseprite"; exit 2 }
$out = Join-Path (Split-Path $PSScriptRoot -Parent) 'exports'
foreach ($name in 'pasar') {
    if (-not (Test-Path "$PSScriptRoot\$name.aseprite")) { Write-Output "Missing source: $name.aseprite"; exit 1 }
    & $Aseprite -b "$PSScriptRoot\$name.aseprite" --sheet "$out\$name.png" --data "$out\$name.json" --format json-array --list-slices | Out-String | Out-Null
    if ($LASTEXITCODE -ne 0) { Write-Output "Aseprite failed: $name"; exit 1 }
}
if (Test-Path "$PSScriptRoot\pasar_warga.aseprite") {
    & $Aseprite -b "$PSScriptRoot\pasar_warga.aseprite" --sheet "$out\pasar_warga.png" --sheet-type rows --sheet-columns 16 | Out-String | Out-Null
    if ($LASTEXITCODE -ne 0) { Write-Output "Aseprite failed: pasar_warga"; exit 1 }
}
Write-Output 'PASAR_ART=OK'
