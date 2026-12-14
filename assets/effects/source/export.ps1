# Exports the reaction marks to the PNG the game reads.
param([string]$Aseprite = $env:ASEPRITE_BIN)
if (-not $Aseprite) { $Aseprite = 'C:\Aseprite\Aseprite.exe' }
if (-not (Test-Path $Aseprite)) { Write-Output "Not found: $Aseprite"; exit 2 }
$out = Join-Path (Split-Path $PSScriptRoot -Parent) 'exports'
& $Aseprite -b "$PSScriptRoot\tanda.aseprite" --save-as "$out\tanda.png" | Out-String | Out-Null
if ($LASTEXITCODE -ne 0) { exit 1 }
Write-Output 'MARKS_ART=OK'
