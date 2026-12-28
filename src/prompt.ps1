function global:Get-OrbitaGit {
    $dir = [IO.DirectoryInfo]$PWD.Path
    while ($dir -and !(Test-Path -LiteralPath (Join-Path $dir.FullName '.git'))) { $dir=$dir.Parent }
    if (!$dir -or !$global:OrbitaGitExe) { return }
    $e = [char]27
    $rows = @(& $global:OrbitaGitExe --no-optional-locks status --porcelain=v2 --branch --untracked-files=all 2>$null)
    if ($LASTEXITCODE) { return }
    $pending = $staged = $conflicts = 0
    foreach ($line in $rows) {
        switch -Regex ($line) {
            '^# branch.head ' { $branch=$line.Substring(14) }
            '^# branch.oid ' { $oid=$line.Substring(13) }
            '^\? ' { $pending++ }
            '^u ' { $conflicts++ }
            '^[12] ' {
                if ($line[2] -ne '.') { $staged++ }
                if ($line[3] -ne '.') { $pending++ }
            }
        }
    }
    $result = "$e[91m  ⑂ $branch"
    if ($branch -eq '(detached)') { $result = "$e[91m  @ "+$oid.Substring(0,7) }
    if ($conflicts) { $result+="$e[31m  ! $conflicts conflicto"; if ($conflicts -gt 1) { $result+='s' } }
    if ($pending) { $result+="$e[93m  ● $pending pendiente"; if ($pending -gt 1) { $result+='s' } }
    if ($staged) { $result+="$e[96m  ● $staged listo"; if ($staged -gt 1) { $result+='s' }; $result+=' para commit' }
    if (!$pending -and !$staged -and !$conflicts) { $result+="$e[96m  ✓ sin cambios" }
    return $result
}

function global:prompt {
    $saved = $global:LASTEXITCODE
    $path = $PWD.Path
    $e = [char]27
    if ($path -eq $HOME -or $path.StartsWith($HOME+'\',[StringComparison]::OrdinalIgnoreCase)) {
        $path = '~'+$path.Substring($HOME.Length)
    }
    $suffix = ''
    try {
        if ($PWD.Provider.Name -eq 'FileSystem') { $suffix=Get-OrbitaGit }
    } catch { $suffix='' } finally { $global:LASTEXITCODE=$saved }
    return "$e[90m╭─ $e[95m$path$suffix$e[0m"+[Environment]::NewLine+"$e[90m╰─ $e[96m❯ $e[0m"
}

$global:OrbitaGitExe=(Get-Command git.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1).Source
if (Get-Command Set-PSReadLineOption -ErrorAction SilentlyContinue) {
    Set-PSReadLineOption -Colors @{Command='Yellow';String='Green';Parameter='Cyan';Variable='Magenta';Comment='DarkGray'}
}
. "$PSScriptRoot\welcome.ps1"
Show-Orbita
