# Operate on property spans so comments, trailing commas and other preferences survive.
function Get-JsonFields([string]$Text) {
    $tokens = [regex]::Matches($Text,'"(?:\\.|[^"\\])*"|//[^\r\n]*|/\*[\s\S]*?\*/|[{}\[\],:]|[^\s{}\[\],:"/]+')
    $depth = 0
    $key = $null
    $previous = $null
    foreach ($token in $tokens) {
        $v=$token.Value
        if ($v.StartsWith('/')) { continue }
        if ($depth -eq 1 -and ($v -eq ',' -or $v -eq '}') -and $key) {
            [pscustomobject]@{ Name=($key.Value | ConvertFrom-Json); Start=$key.Index
                Value=$start; End=$previous.Index+$previous.Length
                After=if ($v -eq ',') { $token.Index+1 } else { $previous.Index+$previous.Length } }
            $key=$null
        }
        if ($depth -eq 1 -and $v -eq ':') { $key=$previous }
        elseif ($depth -eq 1 -and $previous.Value -eq ':') { $start=$token.Index }
        if ($v -in '{','[') { $depth++ }
        if ($v -in '}',']') { $depth-- }
        $previous=$token
    }
    if ($depth -ne 0) { throw 'settings.json incompleto.' }
}

function Get-JsonValue($Text,$Name) {
    $fields=@(Get-JsonFields $Text | Where-Object Name -eq $Name)
    if ($fields.Count -gt 1) { throw "Clave duplicada en settings.json: $Name" }
    if ($fields.Count) { return $Text.Substring($fields[0].Value,$fields[0].End-$fields[0].Value) }
    return $null
}

function Set-JsonValue($Text,$Name,$Json) {
    $field=Get-JsonFields $Text | Where-Object Name -eq $Name
    if ($field) {
        if ($null -eq $Json) {
            $end=$field.After
            if ($end -eq $field.End) {
                $prev=Get-JsonFields $Text | Where-Object Start -lt $field.Start | Select-Object -Last 1
                if ($prev) { $Text=$Text.Remove($field.Start,$end-$field.Start); return $Text.Remove($prev.After-1,1) }
            }
            return $Text.Remove($field.Start,$end-$field.Start)
        }
        return $Text.Remove($field.Value,$field.End-$field.Value).Insert($field.Value,$Json)
    }
    if ($null -eq $Json) { return $Text }
    $open=[regex]::Match($Text,'(?s)^(?:\s|//[^\r\n]*|/\*.*?\*/)*\{')
    if (!$open.Success) { throw "Se esperaba un objeto para $Name" }
    $comma=if (@(Get-JsonFields $Text).Count) { ',' } else { '' }
    return $Text.Insert($open.Length,([Environment]::NewLine+'    "' +$Name+'": '+$Json+$comma))
}

function Set-OrbitaCode {
    $folder=Join-Path $env:APPDATA 'Code\User'
    $file=Join-Path $folder 'settings.json'
    $saved=Join-Path $root 'vscode-previous.json'
    if (!(Test-Path -LiteralPath $folder)) { throw 'Abre VS Code estable antes de instalar.' }
    $exists=Test-Path -LiteralPath $file
    $before=if ($exists) { [IO.File]::ReadAllText($file) } else { '' }
    $text=if ($before.Trim()) { $before } else { '{}' }
    $profilesKey='terminal.integrated.profiles.windows'
    $defaultKey='terminal.integrated.defaultProfile.windows'
    $profilesJson=Get-JsonValue $text $profilesKey
    $oldDefault=Get-JsonValue $text $defaultKey
    $names=@('Órbita CMD','Órbita PowerShell')
    $selected=$oldDefault -in '"Órbita CMD"','"Órbita PowerShell"'
    $history=$null
    if (Test-Path -LiteralPath $saved) { $history=[IO.File]::ReadAllText($saved) | ConvertFrom-Json }
    if ($Uninstall -and !$history) { throw 'No hay una instalación de Órbita para VS Code.' }
    $isNew=!$profilesJson
    if (!$profilesJson) { $profilesJson='{}' }
    if ($profilesJson -notmatch '^\s*\{') { throw 'Revisa terminal.integrated.profiles.windows.' }
    foreach ($name in $names) {
        $current=Get-JsonValue $profilesJson $name
        if ($current -and $current -notmatch 'OrbitaTerminal') { throw "Ya existe un perfil personalizado llamado $name." }
        $json=$null
        if (!$Uninstall) {
            $cmd=$name -eq $names[0]
            $profile=[ordered]@{
                path=if ($cmd) { '${env:SystemRoot}\System32\cmd.exe' } else { '${env:SystemRoot}\System32\WindowsPowerShell\v1.0\powershell.exe' }
                args=if ($cmd) { @('/K','call',"$target\start.cmd") } else { @('-NoLogo','-NoProfile','-NoExit','-ExecutionPolicy','RemoteSigned','-File',"$target\prompt.ps1") }
                overrideName=$true
                icon=if ($cmd) { 'terminal-cmd' } else { 'terminal-powershell' }
            }
            $json=$profile | ConvertTo-Json -Compress
        }
        $profilesJson=Set-JsonValue $profilesJson $name $json
    }
    if ($Uninstall) {
        if ($selected) { $text=Set-JsonValue $text $defaultKey $history.original }
        if ($history.created -and !@(Get-JsonFields $profilesJson).Count) { $profilesJson=$null }
    } else {
        if (!$history -or !$selected -or $isNew) {
            $record=@{original=$oldDefault;created=($isNew -or $history.created)}
            [IO.File]::WriteAllText($saved,($record|ConvertTo-Json),$utf8)
        }
        if ($Default -ne 'Keep') { $text=Set-JsonValue $text $defaultKey ('"Órbita '+$Default+'"') }
    }
    $text=Set-JsonValue $text $profilesKey $profilesJson
    $backup="$file.orbita-$([guid]::NewGuid().ToString('N')).bak"
    if ($exists -and [IO.File]::ReadAllText($file) -cne $before) { throw 'VS Code cambió sus ajustes. Reintenta.' }
    [IO.File]::WriteAllText("$backup.tmp",$text,$utf8)
    if ($exists) {
        [IO.File]::Replace("$backup.tmp",$file,$backup)
        Write-Host "Respaldo de VS Code en $backup"
    } else { [IO.File]::Move("$backup.tmp",$file) }
    if ($Uninstall) { [IO.File]::Move($saved,"$saved.$([guid]::NewGuid()).bak") }
    Write-Host 'VS Code actualizado. Abre una terminal nueva.'
}
