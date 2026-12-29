#requires -Version 5.1
[CmdletBinding()]
param(
    [ValidatePattern('^[\p{L}\p{M}0-9 ._-]{1,30}$')][string]$Name,
    [ValidateSet('Keep','CMD','PowerShell')][string]$Default='Keep',
    [switch]$VSCodeOnly,
    [switch]$Uninstall
)
$ErrorActionPreference='Stop'
function Get-ZipHash($Path) {
    $sha=[Security.Cryptography.SHA256]::Create()
    try { [BitConverter]::ToString($sha.ComputeHash([IO.File]::ReadAllBytes($Path))).Replace('-','') }
    finally { $sha.Dispose() }
}
$root = Join-Path $env:LOCALAPPDATA 'OrbitaTerminal'
$state="$root\previous.json"
$utf8=[Text.UTF8Encoding]::new($false)
if (!$Uninstall) {
    if (!$Name) { $Name=($env:USERNAME -split '[ ._]')[0] -replace '[^\p{L}\p{M}0-9-]','' }
    if (!$Name.Trim()) { $Name='Amigo' }
    $version='1.9.38'
    $hash='875AC3407B4CDEF5D72F4A939EB1C9CBF7D230ABEB0F70B0A2044A283F9A296E'
    $zip="$root\clink-$version.zip"
    $target="$root\app-$([guid]::NewGuid().ToString('N'))"
    New-Item -ItemType Directory -Path "$target\profile" | Out-Null
    if (!(Test-Path -LiteralPath $zip) -or (Get-ZipHash $zip) -ne $hash) {
        [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12
        Invoke-WebRequest "https://github.com/chrisant996/clink/releases/download/v$version/clink.$version.b2497f.zip" -UseBasicParsing -OutFile $zip
    }
    if ((Get-ZipHash $zip) -ne $hash) { throw 'El SHA-256 de Clink no coincide.' }
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [IO.Compression.ZipFile]::ExtractToDirectory($zip,"$target\clink")
    $arch=if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') {'arm64'} elseif ([Environment]::Is64BitOperatingSystem) {'x64'} else {'x86'}
    $clink="$target\clink\clink_$arch.exe"
    if (!(Test-Path -LiteralPath $clink)) { throw 'Falta el ejecutable de Clink.' }
    Copy-Item -LiteralPath "$PSScriptRoot\src\prompt.ps1","$PSScriptRoot\src\welcome.ps1" -Destination $target
    Copy-Item -LiteralPath "$PSScriptRoot\src\clink_settings" -Destination "$target\profile"
    [IO.File]::WriteAllText("$target\name.txt",$Name.Trim(),$utf8)
    $gitPath=[string](Get-Command git.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1).Source
    if ($gitPath -match '[%!"\x27]') { $gitPath='' }
    $lua=[IO.File]::ReadAllText("$PSScriptRoot\src\orbita.lua")
    $lua=$lua.Replace('__GIT_EXE__',$gitPath.Replace('\','\\')).Replace('__GIT_AVAILABLE__',([bool]$gitPath).ToString().ToLowerInvariant())
    [IO.File]::WriteAllText("$target\profile\orbita.lua",$lua,$utf8)
    if ($VSCodeOnly) {
        $cmd=[IO.File]::ReadAllText("$PSScriptRoot\src\start.cmd").Replace('clink_ARCH.exe',"clink_$arch.exe")
        [IO.File]::WriteAllText("$target\start.cmd",$cmd,[Text.Encoding]::ASCII)
        # Emit RGB only inside these profiles. Keep the editor and other terminals unchanged.
        $rgb=@{90='170;169;202';91='255;181;210';92='177;243;197';93='255;218;171';94='163;153;218';95='199;174;255';96='139;233;211';31='255;150;172'}
        foreach ($path in 'welcome.ps1','prompt.ps1','profile\orbita.lua','profile\clink_settings') {
            $source=[IO.File]::ReadAllText("$target\$path")
            foreach ($key in $rgb.Keys) {
                $color='38;2;'+$rgb[$key]
                $source=$source.Replace("[$($key)m","[$($color)m").Replace('color="'+$key+'"','color="'+$color+'"').Replace("sgr $key","sgr $color")
            }
            $encoding=if ($path.EndsWith('.ps1')) { [Text.UTF8Encoding]::new($true) } else { $utf8 }
            [IO.File]::WriteAllText("$target\$path",$source,$encoding)
        }
    }
}
if ($VSCodeOnly) {
    . "$PSScriptRoot\src\vscode.ps1"
    Set-OrbitaCode
    return
}
$settings = Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json'
if (!(Test-Path -LiteralPath $settings)) {
    $settings=Join-Path $env:LOCALAPPDATA 'Microsoft\Windows Terminal\settings.json'
}
if (!(Test-Path -LiteralPath $settings)) { throw 'Abre Windows Terminal estable una vez antes de instalar.' }
$raw=[IO.File]::ReadAllText($settings)
$wt=ConvertFrom-Json -InputObject $raw
if ($null -eq $wt.profiles.list) { throw 'Se requiere profiles.list en settings.json.' }
$cmdId='{c36ed719-bbab-4994-9f12-67129d7a15bd}'
$psId='{f09d7e67-25a8-4f58-a021-89bf34578050}'
$scheme='Órbita Pastel'
$profiles=@($wt.profiles.list | Where-Object { $_ -and $_.guid -notin $cmdId,$psId })
$schemes=@($wt.schemes | Where-Object { $_ -and $_.name -ne $scheme })
if ($Uninstall) {
    if (!(Test-Path -LiteralPath $state)) { throw 'No se encontró una instalación de Órbita.' }
    if ($wt.defaultProfile -in $cmdId,$psId) {
        $wt.defaultProfile=([IO.File]::ReadAllText($state) | ConvertFrom-Json).original
    }
} else {
    $palette=[IO.File]::ReadAllText("$PSScriptRoot\src\palette.json") | ConvertFrom-Json
    $palette.name=$scheme
    $schemes+=$palette
    $exe='%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe'
    $app='%LOCALAPPDATA%\OrbitaTerminal\'+(Split-Path $target -Leaf)
    $cmdLine='%SystemRoot%\System32\cmd.exe /K title Órbita CMD & "'+$exe+'" -NoLogo -NoProfile -ExecutionPolicy RemoteSigned -File "'+$app+'\welcome.ps1" & "'+$app+'\clink\clink_'+$arch+'.exe" inject --quiet --nolog --profile "'+$app+'\profile"'
    $psLine=$exe+' -NoLogo -NoExit -ExecutionPolicy RemoteSigned -File "'+$app+'\prompt.ps1"'
    foreach ($shell in 'CMD','PowerShell') {
        $profiles+=@{
            name="Órbita $shell"; tabTitle="Órbita $shell"; suppressApplicationTitle=$true
            guid=if ($shell -eq 'CMD') { $cmdId } else { $psId }
            commandline=if ($shell -eq 'CMD') { $cmdLine } else { $psLine }
            font=@{face='Cascadia Mono';size=12}; colorScheme=$scheme
            cursorShape='filledBox'; padding='16, 12, 16, 12'; tabColor='#373550'; hidden=$false
        }
    }
    if ($wt.defaultProfile -notin $cmdId,$psId) {
        [IO.File]::WriteAllText($state,(@{original=$wt.defaultProfile}|ConvertTo-Json),$utf8)
    }
    if ($Default -eq 'CMD') { $wt.defaultProfile=$cmdId }
    if ($Default -eq 'PowerShell') { $wt.defaultProfile=$psId }
}
$wt.profiles.list=$profiles
$wt | Add-Member -Force -NotePropertyName schemes -NotePropertyValue $schemes
$json=$wt | ConvertTo-Json -Depth 100
$null=$json | ConvertFrom-Json
if ([IO.File]::ReadAllText($settings) -cne $raw) { throw 'settings.json cambió durante la instalación. Reintenta.' }
$backup="$settings.orbita-$([guid]::NewGuid().ToString('N')).bak"
$tmp="$backup.tmp"
[IO.File]::WriteAllText($tmp,$json,$utf8)
[IO.File]::Replace($tmp,$settings,$backup)
Write-Host "Copia de seguridad en $backup"
Write-Host 'Abre una pestaña nueva en Windows Terminal.'
