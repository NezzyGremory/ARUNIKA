# Exports the village's .aseprite files to the PNG/JSON the game reads.
param([string]$Aseprite = $env:ASEPRITE_BIN)
if (-not $Aseprite) { $Aseprite = 'C:\Aseprite\Aseprite.exe' }
if (-not (Test-Path $Aseprite)) { Write-Output "Not found: $Aseprite"; exit 2 }
$out = Join-Path (Split-Path $PSScriptRoot -Parent) 'exports'

function Export-Art([string]$Name, [string[]]$Options) {
    # Aseprite exits 0 even when the input is missing, so check first.
    if (-not (Test-Path "$PSScriptRoot\$Name.aseprite")) { Write-Output "Missing source: $Name.aseprite"; exit 1 }
    # Piping makes PowerShell wait for the windowed executable.
    & $Aseprite -b "$PSScriptRoot\$Name.aseprite" --sheet "$out\$Name.png" @Options | Out-String | Out-Null
    if ($LASTEXITCODE -ne 0) { Write-Output "Aseprite failed: $Name"; exit 1 }
}

foreach ($name in 'desa_rumah', 'desa_gerobak', 'desa_benda', 'desa_sampah', 'desa_flora', 'desa_sekolah', 'desa_pagi') {
    Export-Art $name '--data', "$out\$name.json", '--format', 'json-array', '--list-slices'
}
foreach ($name in 'desa_jalan', 'desa_mid', 'asap', 'anjing', 'anjing_gang', 'tidur') { Export-Art $name @() }
Export-Art 'desa_warga' '--sheet-type', 'rows', '--sheet-columns', '16'
Export-Art 'bonceng' '--sheet-type', 'rows', '--sheet-columns', '8'
Export-Art 'bendera_kibar' '--sheet-type', 'horizontal'
Export-Art 'kucing_abu' '--sheet-type', 'horizontal'
Export-Art 'kucing_putih' '--sheet-type', 'horizontal'
Write-Output 'VILLAGE_ART=OK'
