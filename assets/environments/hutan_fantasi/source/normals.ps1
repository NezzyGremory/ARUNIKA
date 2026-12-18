# Draws the normal maps of the forest's sheets (assets/environments/shared/normal_forms.lua).
# Run after export.ps1. Moves old _n.aseprite files aside first, since the script never
# overwrites one.
param([string]$Aseprite = $env:ASEPRITE_BIN)
if (-not $Aseprite) { $Aseprite = 'C:\Aseprite\Aseprite.exe' }
$source = $PSScriptRoot
$exports = Join-Path (Split-Path $source -Parent) 'exports'
$script = Join-Path $source '..\..\shared\normal_forms.lua'
$sheets = @{
    'fantasi_benda'    = 'pohon:round:9,batu:round:6,tunggul:round:4,batang:round:3,akar:round:2,genangan:flat,*:round:3'
    'fantasi_tumbuhan' = 'semak:round:6,daun:round:3,depan:round:4,jamur:round:2,*:round:2'
    'fantasi_tebing'   = '*:round:10'
    'fantasi_tanah'    = '*:plane:4'
}
foreach ($sheet in $sheets.Keys) {
    $old = Join-Path $source "$sheet`_n.aseprite"
    if (Test-Path $old) { Remove-Item $old }
    & $Aseprite -b --script-param exports=$exports --script-param source=$source --script-param sheet=$sheet --script-param forms=$($sheets[$sheet]) --script $script | Out-Host
    if ($LASTEXITCODE -ne 0) { Write-Output "Aseprite failed: $sheet"; exit 1 }
}
Write-Output 'FANTASI_NORMALS=OK'
