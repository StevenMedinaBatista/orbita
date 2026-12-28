# Run from Windows PowerShell 5.1. Requires network access to the Clink release.
$ErrorActionPreference='Stop'
$original=$env:LOCALAPPDATA
$project=Split-Path $PSScriptRoot -Parent
$base=Join-Path $project '.trial'
$test=Join-Path $base ([guid]::NewGuid().ToString('N'))
try {
    $env:LOCALAPPDATA=$test
    $folder=Join-Path $test 'Microsoft\Windows Terminal'
    New-Item -ItemType Directory -Path $folder | Out-Null
    $file=Join-Path $folder 'settings.json'
    '{"defaultProfile":"old","profiles":{"list":[{"guid":"old","name":"Original"}]},"schemes":[]}' | Set-Content $file
    & "$project\install.ps1" -Name Luna -Default CMD
    & "$project\install.ps1" -Name Luna
    $wt=[IO.File]::ReadAllText($file) | ConvertFrom-Json
    if ($wt.profiles.list.Count -ne 3 -or $wt.schemes.Count -ne 1) { throw 'Duplicate or missing profiles' }
    if ($wt.defaultProfile -ne $wt.profiles.list[1].guid) { throw 'Wrong default' }
    $app=Get-ChildItem "$test\OrbitaTerminal\app-*" | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if ((Get-Content "$($app.FullName)\profile\orbita.lua" -Raw) -match '__GIT_') { throw 'Unresolved template' }
    & "$($app.FullName)\welcome.ps1"
    & "$project\install.ps1" -Uninstall
    $restored=[IO.File]::ReadAllText($file) | ConvertFrom-Json
    if ($restored.defaultProfile -ne 'old' -or $restored.profiles.list.Count -ne 1 -or $restored.schemes.Count) { throw 'Restore failed' }
    Write-Host "OK - $test"
} finally { $env:LOCALAPPDATA=$original }
