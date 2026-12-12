# Opens raka.aseprite in the Aseprite application for editing.
param([string]$Aseprite = $env:ASEPRITE_BIN)
if (-not $Aseprite) { $Aseprite = 'C:\Aseprite\Aseprite.exe' }
if (-not (Test-Path $Aseprite)) { Write-Output "Not found: $Aseprite"; exit 2 }
Start-Process $Aseprite -ArgumentList "`"$PSScriptRoot\raka.aseprite`""
