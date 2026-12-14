# Exports the lane's .aseprite files to the PNG/JSON the game reads.
param([string]$Aseprite = $env:ASEPRITE_BIN)
if (-not $Aseprite) { $Aseprite = 'C:\Aseprite\Aseprite.exe' }
if (-not (Test-Path $Aseprite)) { Write-Output "Not found: $Aseprite"; exit 2 }
$out = Join-Path (Split-Path $PSScriptRoot -Parent) 'exports'
# Piping makes PowerShell wait for the windowed executable.
& $Aseprite -b "$PSScriptRoot\gang_kenanga.aseprite" --sheet "$out\gang_kenanga.png" --data "$out\gang_kenanga.json" --format json-array --list-slices | Out-String | Out-Null
if ($LASTEXITCODE -ne 0) { exit 1 }
& $Aseprite -b "$PSScriptRoot\gang_jalan.aseprite" --sheet "$out\gang_jalan.png" | Out-String | Out-Null
if ($LASTEXITCODE -ne 0) { exit 1 }
& $Aseprite -b "$PSScriptRoot\gang_bayang.aseprite" --sheet "$out\gang_bayang.png" | Out-String | Out-Null
if ($LASTEXITCODE -ne 0) { exit 1 }
Write-Output 'LANE_ART=OK'
