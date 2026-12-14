# Exports Fillya's .aseprite files to the PNG/JSON the game reads.
param([string]$Aseprite = $env:ASEPRITE_BIN)
if (-not $Aseprite) { $Aseprite = 'C:\Aseprite\Aseprite.exe' }
if (-not (Test-Path $Aseprite)) { Write-Output "Not found: $Aseprite"; exit 2 }
$out = Join-Path (Split-Path $PSScriptRoot -Parent) 'exports'
foreach ($file in 'fillya', 'fillya_potret') {
    # Piping makes PowerShell wait for the windowed executable.
    & $Aseprite -b "$PSScriptRoot\$file.aseprite" --sheet "$out\$file.png" --sheet-type horizontal `
        --data "$out\$file.json" --format json-array --list-tags | Out-String | Out-Null
    if ($LASTEXITCODE -ne 0) { exit 1 }
}
Write-Output 'FILLYA_ART=OK'
