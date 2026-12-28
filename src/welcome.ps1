function global:Show-Orbita {
    param([datetime]$Moment = (Get-Date), [string]$Shell = 'Windows PowerShell 5.1')
    $e = [char]27
    $colors = @('[95m','[91m','[93m','[96m','[90m','[0m','[94m') | ForEach-Object { ([string]$e+$_) }
    $greeting = if ($Moment.Hour -lt 6) { 'Buenas noches' } elseif ($Moment.Hour -lt 12) { 'Buenos días' } elseif ($Moment.Hour -lt 19) { 'Buenas tardes' } else { 'Buenas noches' }
    $date = $Moment.ToString('D',[cultureinfo]'es-ES')
    $width = $Host.UI.RawUI.WindowSize.Width
    $planet = @(
        '  {2}✦       {1}▄▄▄▄▄      {3}·   ',
        '       {1}▄████████▄  {2}▄▄▀   ',
        ' {3}·    {0}█████████{2}▄▀▀▀  ▀  ',
        '      {0}█████{2}▄▄▀▀{0}███{2}▄▀    ',
        '   {2}▄▄▀▀▀▀{6}████████▀      ',
        ' {2}▀▀▀   {6}▀███████▀    {1}✦   ',
        '     {3}·   {6}▀▀▀▀▀          '
    )
    $name = (Get-Content -LiteralPath "$PSScriptRoot\name.txt" -Encoding UTF8 -Raw).Trim()
    $glyphs = [Collections.Generic.Dictionary[char,string]]::new()
    foreach ($item in 'A0e11111f111111 B1e11111e11111e C0f10101010100f D1e11111111111e E1f10101e10101f F1f10101e101010 G0f10101711110f H1111111f111111 I0e04040404040e J0702020212120c K11121418141211 L1010101010101f M111b1515111111 N11191513111111 O0e11111111110e P1e11111e101010 Q0e11111115120d R1e11111e141211 S0f10100e01011e T1f040404040404 U1111111111110e V11111111110a04 W1111111515150a X11110a040a1111 Y11110a04040404 Z1f01020408101f a00000e010f110f b10101e1111111e c00000f1010100f d01010f1111110f e00000e111f100e f0609081e080808 g00000f110f010e h10101e11111111 i04000c0404040e j0200060202120c k10101214181412 l0c04040404040e m00001a15151515 n00001e11111111 o00000e1111110e p00001e111e1010 q00000f110f0101 r00001619101010 s00000f100e011e t00081e08080906 u0000111111110f v00001111110a04 w0000111115150a x0000110a040a11 y000011110f010e z00001f0204081f !04040404040004 ¡04000404040404 ,0000000000060408'.Split(' ')) { $glyphs[$item[0]] = $item.Substring(1).PadRight(16,'0') }
    $title = "¡Hola, $name!"
    $banner = @()
    if ($name -cmatch '^[A-Za-z]+$' -and $width -gt 6*$title.Length+3) {
        for ($row=0; $row -lt 4; $row++) {
            $line = '{0}'
            foreach ($ch in $title.ToCharArray()) {
                if ($ch -eq ' ') { $line+='   {1}'; continue }
                $pair = [Convert]::ToInt32($glyphs[$ch].Substring(4*$row,4),16)
                foreach ($bit in 4..0) {
                    $line += ' ▀▄█'[(($pair -shr ($bit+8)) -band 1)+2*(($pair -shr $bit) -band 1)]
                }
                $line+=' '
            }
            $banner+=$line
        }
    } else { $banner+=('{0}¡Hola, {1}'+$name+'!') }
    $banner += @('', ('{3}'+$greeting+'  {4}·  '+$date), ('{1}━━ {2}━━ {3}━━ {6}━━ {0}━━  {4}'+$Shell))
    $wide = $width -gt [Math]::Max(82,6*$title.Length+29)
    $previous = [Console]::OutputEncoding
    try {
        [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
        [Console]::WriteLine()
        for ($i=0; $i -lt 7; $i++) {
            $line = '  '
            if ($wide) { $line += $planet[$i].PadRight(25+3*([regex]::Matches($planet[$i],'{[0-9]}').Count)) }
            if ($i -lt $banner.Count) { $line += $banner[$i] } elseif (!$wide) { break }
            [Console]::WriteLine((($line+'{5}') -f $colors))
            Start-Sleep -Milliseconds 48
        }
        [Console]::WriteLine()
    } finally { [Console]::OutputEncoding=$previous }
}
if ($MyInvocation.InvocationName -ne '.') { Show-Orbita -Shell CMD }
