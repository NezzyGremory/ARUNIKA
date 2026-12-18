# Exports the students to the PNG the game reads: one row of 16 frames per person.
param([string]$Aseprite = $env:ASEPRITE_BIN)
if (-not $Aseprite) { $Aseprite = 'C:\Aseprite\Aseprite.exe' }
if (-not (Test-Path $Aseprite)) { Write-Output "Not found: $Aseprite"; exit 2 }
$out = Join-Path (Split-Path $PSScriptRoot -Parent) 'exports'
& $Aseprite -b "$PSScriptRoot\mahasiswa.aseprite" --sheet "$out\mahasiswa.png" --sheet-type rows --sheet-columns 16 | Out-String | Out-Null
if ($LASTEXITCODE -ne 0) { exit 1 }
Write-Output 'STUDENTS_ART=OK'
