# Isolate both AppData roots and test settings containing comments and nested values.
$ErrorActionPreference='Stop'
$project=Split-Path $PSScriptRoot -Parent
$local=$env:LOCALAPPDATA
$roaming=$env:APPDATA
try {
    $env:LOCALAPPDATA=Join-Path $project ('.trial\Code Test '+[guid]::NewGuid())
    $env:APPDATA="$env:LOCALAPPDATA\Roaming"
    $folder="$env:APPDATA\Code\User"
    New-Item -ItemType Directory $folder | Out-Null
    $file="$folder\settings.json"
    $sample=@'
{
    // Existing preferences
    "workbench.colorTheme": "My Theme",
    "terminal.integrated.profiles.windows": {
        "Other": {"path":"cmd.exe","args":["/d","a,b"]},
    },
    "terminal.integrated.defaultProfile.windows":"Other",
    "example": {"editor":"a}b"},
}
'@
    [IO.File]::WriteAllText($file,$sample)
    $installer="$project\install.ps1"
    & $installer -VSCodeOnly -Default CMD -Name Luna
    & $installer -VSCodeOnly -Name Luna
    $text=[IO.File]::ReadAllText($file)
    if (($text -split '"Órbita CMD":').Count -ne 2 -or $text -notmatch '"Órbita PowerShell"' -or $text -notmatch 'windows":\s*"Órbita CMD"') {throw 'Profiles or default incorrect'}
    & $installer -VSCodeOnly -Uninstall
    $after=[IO.File]::ReadAllText($file)
    if (($after -replace '\s','') -cne ($sample -replace '\s','')) {throw 'Restore failed'}
    [IO.File]::WriteAllText($file,'{}')
    & $installer -VSCodeOnly -Default CMD
    $obj=[IO.File]::ReadAllText($file)|ConvertFrom-Json
    $start=$obj.'terminal.integrated.profiles.windows'.'Órbita CMD'.args[-1]
    if (!(Test-Path -LiteralPath $start)) {throw 'Missing launcher'}
    & $installer -VSCodeOnly -Uninstall
    if (([IO.File]::ReadAllText($file) -replace '\s','') -ne '{}') {throw 'Expected empty settings'}
    Write-Host "OK - $env:LOCALAPPDATA"
} finally {
    $env:LOCALAPPDATA=$local
    $env:APPDATA=$roaming
}
