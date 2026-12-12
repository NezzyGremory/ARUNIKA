# Exports dust.aseprite to the strip the game reads.
param([string]$Aseprite = $env:ASEPRITE_BIN)
if (-not $Aseprite) { $Aseprite = 'C:\Aseprite\Aseprite.exe' }
if (-not (Test-Path $Aseprite)) { Write-Output "Not found: $Aseprite"; exit 2 }
& $Aseprite -b "$PSScriptRoot\dust.aseprite" --sheet "$PSScriptRoot\dust_sheet.png" --sheet-type horizontal | Out-String
exit $LASTEXITCODE
