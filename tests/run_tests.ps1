# Imports the project, runs the headless tests, and fails on any script or engine error.
param([string]$Godot = $env:GODOT_BIN)

if (-not $Godot) { $Godot = 'C:\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe' }
if (-not (Test-Path $Godot)) {
    Write-Output "Godot not found at '$Godot'. Set GODOT_BIN or pass -Godot."
    exit 2
}
$project = Split-Path $PSScriptRoot -Parent

$output = & $Godot --headless --path $project --import 2>&1 | ForEach-Object { "$_" }
$importCode = $LASTEXITCODE
$output += & $Godot --headless --path $project --fixed-fps 60 --script res://tests/test_runner.gd 2>&1 | ForEach-Object { "$_" }
$testCode = $LASTEXITCODE
$output += & $Godot --headless --path $project --fixed-fps 60 --script res://tests/test_station.gd 2>&1 | ForEach-Object { "$_" }
if ($LASTEXITCODE -ne 0) { $testCode = $LASTEXITCODE }
$output += & $Godot --headless --path $project --fixed-fps 60 --script res://tests/test_world_system.gd 2>&1 | ForEach-Object { "$_" }
if ($LASTEXITCODE -ne 0) { $testCode = $LASTEXITCODE }
$output += & $Godot --headless --path $project --fixed-fps 60 --script res://tests/test_environment.gd 2>&1 | ForEach-Object { "$_" }
if ($LASTEXITCODE -ne 0) { $testCode = $LASTEXITCODE }
$output += & $Godot --headless --path $project --fixed-fps 60 --script res://tests/test_desa_pendek.gd 2>&1 | ForEach-Object { "$_" }
if ($LASTEXITCODE -ne 0) { $testCode = $LASTEXITCODE }
$output += & $Godot --headless --path $project --fixed-fps 60 --script res://tests/test_night.gd 2>&1 | ForEach-Object { "$_" }
if ($LASTEXITCODE -ne 0) { $testCode = $LASTEXITCODE }
$output += & $Godot --headless --path $project --fixed-fps 60 --script res://tests/test_school.gd 2>&1 | ForEach-Object { "$_" }
if ($LASTEXITCODE -ne 0) { $testCode = $LASTEXITCODE }
$output += & $Godot --headless --path $project --fixed-fps 60 --script res://tests/test_scene3.gd 2>&1 | ForEach-Object { "$_" }
if ($LASTEXITCODE -ne 0) { $testCode = $LASTEXITCODE }
$output += & $Godot --headless --path $project --fixed-fps 60 --script res://tests/test_uniru.gd 2>&1 | ForEach-Object { "$_" }
if ($LASTEXITCODE -ne 0) { $testCode = $LASTEXITCODE }
$output += & $Godot --headless --path $project --fixed-fps 60 --script res://tests/test_home.gd 2>&1 | ForEach-Object { "$_" }
$output += & $Godot --headless --path $project --fixed-fps 60 --script res://tests/test_pasar.gd 2>&1 | ForEach-Object { "$_" }
if ($LASTEXITCODE -ne 0) { $testCode = $LASTEXITCODE }
$output += & $Godot --headless --path $project --fixed-fps 60 --script res://tests/test_morning.gd 2>&1 | ForEach-Object { "$_" }
if ($LASTEXITCODE -ne 0) { $testCode = $LASTEXITCODE }
$output += & $Godot --headless --path $project --fixed-fps 60 --script res://tests/test_alun.gd 2>&1 | ForEach-Object { "$_" }
if ($LASTEXITCODE -ne 0) { $testCode = $LASTEXITCODE }
$output += & $Godot --headless --path $project --fixed-fps 60 --script res://tests/test_murkala.gd 2>&1 | ForEach-Object { "$_" }
if ($LASTEXITCODE -ne 0) { $testCode = $LASTEXITCODE }
$output += & $Godot --headless --path $project --fixed-fps 60 --script res://tests/test_kota_events.gd 2>&1 | ForEach-Object { "$_" }
if ($LASTEXITCODE -ne 0) { $testCode = $LASTEXITCODE }
$output += & $Godot --headless --path $project --fixed-fps 60 --script res://tests/test_kota_bugs.gd 2>&1 | ForEach-Object { "$_" }
if ($LASTEXITCODE -ne 0) { $testCode = $LASTEXITCODE }
$output += & $Godot --headless --path $project --fixed-fps 60 --script res://tests/test_main_menu.gd 2>&1 | ForEach-Object { "$_" }
if ($LASTEXITCODE -ne 0) { $testCode = $LASTEXITCODE }
$output += & $Godot --headless --path $project --fixed-fps 60 --script res://tests/test_mbah.gd 2>&1 | ForEach-Object { "$_" }
$output += & $Godot --headless --path $project --fixed-fps 60 --script res://tests/test_kabut.gd 2>&1 | ForEach-Object { "$_" }
$output += & $Godot --headless --path $project --fixed-fps 60 --script res://tests/test_kabut_story.gd 2>&1 | ForEach-Object { "$_" }
$output += & $Godot --headless --path $project --fixed-fps 60 --script res://tests/test_fantasi.gd 2>&1 | ForEach-Object { "$_" }
if ($LASTEXITCODE -ne 0) { $testCode = $LASTEXITCODE }
$output += & $Godot --headless --path $project --fixed-fps 60 --script res://tests/test_kastil.gd 2>&1 | ForEach-Object { "$_" }
if ($LASTEXITCODE -ne 0) { $testCode = $LASTEXITCODE }
$output += & $Godot --headless --path $project --fixed-fps 60 --script res://tests/test_boss.gd 2>&1 | ForEach-Object { "$_" }
if ($LASTEXITCODE -ne 0) { $testCode = $LASTEXITCODE }
$output

$errors = @($output | Where-Object { $_ -match 'SCRIPT ERROR|Parse Error|^ERROR:' })
if ($importCode -ne 0 -or $testCode -ne 0 -or $errors.Count -gt 0) {
    Write-Output "TESTS FAILED (import=$importCode tests=$testCode error_lines=$($errors.Count))"
    exit 1
}
Write-Output 'TESTS PASSED'
