# Imports the project, runs the headless tests, and fails on any script or engine error.
param([string]$Godot = $env:GODOT_BIN)

if (-not $Godot) { $Godot = 'C:\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe' }
if (-not (Test-Path $Godot)) {
    Write-Output "Godot not found at '$Godot'. Set GODOT_BIN or pass -Godot."
    exit 2
}
$project = Split-Path $PSScriptRoot -Parent

$output = & $Godot --headless --path $project --import
$importCode = $LASTEXITCODE
$output += & $Godot --headless --path $project --fixed-fps 60 --script res://tests/test_runner.gd
$testCode = $LASTEXITCODE
$output += & $Godot --headless --path $project --fixed-fps 60 --script res://tests/test_station.gd
if ($LASTEXITCODE -ne 0) { $testCode = $LASTEXITCODE }
$output

$errors = @($output | Where-Object { $_ -match 'SCRIPT ERROR|Parse Error|^ERROR:' })
if ($importCode -ne 0 -or $testCode -ne 0 -or $errors.Count -gt 0) {
    Write-Output "TESTS FAILED (import=$importCode tests=$testCode error_lines=$($errors.Count))"
    exit 1
}
Write-Output 'TESTS PASSED'
