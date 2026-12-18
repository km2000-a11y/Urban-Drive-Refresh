# Project health check: compiles every script, loads every scene and resource, and checks that
# every file they point at exists. Run from anywhere before committing:
#     powershell -ExecutionPolicy Bypass -File tools\check_project.ps1
# Uses $env:GODOT if set, otherwise the Godot 4.4.1 console executable from CLAUDE.md.
# Exit code 0 = passed, 1 = problems (listed as FAIL lines).

param([string]$Godot = $env:GODOT)

if (-not $Godot) {
    $Godot = "C:\Users\admin\OneDrive\Desktop\Godot_v4.4.1-stable_win64.exe\Godot_v4.4.1-stable_win64_console.exe"
}
if (-not (Test-Path $Godot)) {
    Write-Error "Godot not found at '$Godot'. Pass -Godot <path> or set `$env:GODOT."
    exit 2
}

$project = Split-Path -Parent $PSScriptRoot
$output = & $Godot --headless --path $project res://tools/check_project.tscn 2>&1
$code = $LASTEXITCODE

# Godot's own log is long; show only the check's lines plus engine script errors.
$output | ForEach-Object { "$_" } | Where-Object { $_ -match '^(FAIL |checked |HEALTH CHECK|SCRIPT ERROR|\s+at: )' }
exit $code
