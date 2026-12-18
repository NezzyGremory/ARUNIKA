# Exports the opening cinematic art.
param([string]$Aseprite = $env:ASEPRITE_BIN)
if (-not $Aseprite) { $Aseprite = 'C:\Aseprite\Aseprite.exe' }
if (-not (Test-Path $Aseprite)) { Write-Output "Not found: $Aseprite"; exit 2 }
foreach ($name in 'carriage', 'sleeper', 'closeup_bg', 'closeup_raka', 'closeup_raka_kaos', 'bangun_layar', 'bangun_kamar', 'bangun_meja', 'bangun_hp', 'bangun_tangan', 'bangun_hp_pegang', 'closeup_hair', 'view_far', 'view_mid', 'view_near', 'cabin_detail', 'cabin_front', 'dream_sky', 'dream_clouds', 'dream_hill', 'dream_canopy', 'dream_grass') {
    if (-not (Test-Path "$PSScriptRoot\$name.aseprite")) { Write-Output "Missing source: $name.aseprite"; exit 1 }
    & $Aseprite -b "$PSScriptRoot\$name.aseprite" --sheet "$PSScriptRoot\$name.png" --sheet-type horizontal | Out-String | Out-Null
    if ($LASTEXITCODE -ne 0) { exit 1 }
}
Write-Output 'INTRO_ART=OK'
