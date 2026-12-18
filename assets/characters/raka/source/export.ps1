# Exports raka.aseprite to the sprite sheet and rebuilds the Godot SpriteFrames resource.
param(
    [string]$Aseprite = $env:ASEPRITE_BIN,
    [string]$Godot = $env:GODOT_BIN
)
if (-not $Aseprite) { $Aseprite = 'C:\Aseprite\Aseprite.exe' }
if (-not $Godot) { $Godot = 'C:\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe' }
foreach ($tool in $Aseprite, $Godot) {
    if (-not (Test-Path $tool)) { Write-Output "Not found: $tool"; exit 2 }
}
$raka = Split-Path $PSScriptRoot -Parent
$project = Resolve-Path (Join-Path $raka '..\..\..')

# Piping to Out-String makes PowerShell wait for the windowed Aseprite executable.
& $Aseprite -b "$PSScriptRoot\raka.aseprite" --sheet "$raka\exports\raka_sheet.png" `
    --sheet-type horizontal --data "$raka\exports\raka_sheet.json" --format json-array --list-tags | Out-String
if ($LASTEXITCODE -ne 0) { exit 1 }

# One strip per animation, for viewing or use outside Godot. Godot reads raka_sheet.png.
foreach ($tag in (& $Aseprite -b --list-tags "$PSScriptRoot\raka.aseprite" | Out-String -Stream | Where-Object { $_ })) {
    & $Aseprite -b --frame-tag $tag "$PSScriptRoot\raka.aseprite" --sheet "$raka\exports\raka_$tag.png" `
        --sheet-type horizontal | Out-String | Out-Null
    if ($LASTEXITCODE -ne 0) { exit 1 }
}

# His acting for directed scenes; tools/build_scene3_cast.gd turns it into SpriteFrames.
if (Test-Path "$PSScriptRoot\raka_adegan.aseprite") {
    & $Aseprite -b "$PSScriptRoot\raka_adegan.aseprite" --sheet "$raka\exports\raka_adegan_sheet.png" `
        --sheet-type horizontal --data "$raka\exports\raka_adegan_sheet.json" --format json-array --list-tags | Out-String | Out-Null
    if ($LASTEXITCODE -ne 0) { exit 1 }
}

# His acting in the clothes he wears at home.
if (Test-Path "$PSScriptRoot\raka_adegan_santai.aseprite") {
    & $Aseprite -b "$PSScriptRoot\raka_adegan_santai.aseprite" --sheet "$raka\exports\raka_adegan_santai_sheet.png" `
        --sheet-type horizontal --data "$raka\exports\raka_adegan_santai_sheet.json" --format json-array --list-tags | Out-String | Out-Null
    if ($LASTEXITCODE -ne 0) { exit 1 }
}

# The clothes he wears at home, if they have been made.
if (Test-Path "$PSScriptRoot\raka_santai.aseprite") {
    & $Aseprite -b "$PSScriptRoot\raka_santai.aseprite" --sheet "$raka\exports\raka_santai_sheet.png" `
        --sheet-type horizontal --data "$raka\exports\raka_santai_sheet.json" --format json-array --list-tags | Out-String
    if ($LASTEXITCODE -ne 0) { exit 1 }
}

& $Godot --headless --path $project --import | Out-Null
& $Godot --headless --path $project --script "$PSScriptRoot\build_sprite_frames.gd"
exit $LASTEXITCODE
