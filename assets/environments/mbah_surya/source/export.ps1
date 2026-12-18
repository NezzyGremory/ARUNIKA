# Exports the .aseprite files here to the PNGs the game reads.
param([string]$Aseprite = $env:ASEPRITE_BIN)
if (-not $Aseprite) { $Aseprite = 'C:\Aseprite\Aseprite.exe' }
if (-not (Test-Path $Aseprite)) { Write-Output "Not found: $Aseprite"; exit 2 }
$out = Join-Path (Split-Path $PSScriptRoot -Parent) 'exports'
foreach ($file in Get-ChildItem $PSScriptRoot -Filter *.aseprite) {
    & $Aseprite -b $file.FullName --sheet "$out\$($file.BaseName).png" | Out-String | Out-Null
    if ($LASTEXITCODE -ne 0) { Write-Output "Aseprite failed: $($file.BaseName)"; exit 1 }
}
Write-Output 'MBAH_ART=OK'
