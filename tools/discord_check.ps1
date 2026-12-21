# Verifica de fora se a arte `dreammaze` já está no Application ID (portal do Discord).
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File tools/discord_check.ps1
#   powershell -NoProfile -ExecutionPolicy Bypass -File tools/discord_check.ps1 1584244495875178600
#
# Feche o jogo antes de rodar: o pipe do Discord aceita um cliente por instância.
# Critério: se o SET_ACTIVITY de volta trouxer "large_image":"dreammaze", o card
# do Rich Presence vai mostrar a arte; se vier sozinho o large_text (sem
# large_image), o asset ainda não existe no portal.
param([string]$AppId = '1584244495875178600')

$pipe = $null
foreach ($i in 0..9) {
    try {
        $c = New-Object System.IO.Pipes.NamedPipeClientStream('.', "discord-ipc-$i", [System.IO.Pipes.PipeDirection]::InOut)
        $c.Connect(600); $pipe = $c; break
    } catch { $c.Dispose() }
}
if ($null -eq $pipe) { Write-Output 'NO_PIPE (o Discord esta aberto? o jogo esta fechado?)'; exit 2 }

function Send-Frame($p, [int]$op, [string]$json) {
    $b = [Text.Encoding]::UTF8.GetBytes($json)
    $m = New-Object byte[] (8 + $b.Length)
    [BitConverter]::GetBytes($op).CopyTo($m, 0)
    [BitConverter]::GetBytes($b.Length).CopyTo($m, 4)
    $b.CopyTo($m, 8)
    $p.Write($m, 0, $m.Length); $p.Flush()
}
function Read-Frame($p) {
    $h = New-Object byte[] 8; $got = 0
    while ($got -lt 8) { $r = $p.Read($h, $got, 8 - $got); if ($r -le 0) { return $null }; $got += $r }
    $op = [BitConverter]::ToInt32($h, 0); $len = [BitConverter]::ToInt32($h, 4)
    $b = New-Object byte[] $len; $got = 0
    while ($got -lt $len) { $r = $p.Read($b, $got, $len - $got); if ($r -le 0) { return $null }; $got += $r }
    return @{ op = $op; text = [Text.Encoding]::UTF8.GetString($b) }
}

try {
    Send-Frame $pipe 0 ('{"v":1,"client_id":"' + $AppId + '"}')
    $r = Read-Frame $pipe
    if ($null -eq $r) { Write-Output 'HANDSHAKE: EOF'; exit 3 }
    if ($r.text -match '"evt":"READY"') { Write-Output "HANDSHAKE: READY (app aceito: $AppId)" }
    else { Write-Output ("HANDSHAKE: RECUSADO -> " + $r.text); exit 4 }

    $act = '{"cmd":"SET_ACTIVITY","args":{"pid":' + $PID + ',"activity":{"details":"Checagem de arte","state":"tools/discord_check.ps1","assets":{"large_image":"dreammaze","large_text":"DreamMaze"}}},"nonce":"check-1"}'
    Send-Frame $pipe 1 $act
    $r2 = Read-Frame $pipe
    if ($null -eq $r2) { Write-Output 'SET: EOF'; exit 5 }
    # O Discord NÃO devolve a key: devolve o ID numérico do asset (snowflake) em large_image.
    if ($r2.text -match '"large_image":"([0-9]+)"') { Write-Output ("ARTE: OK (key 'dreammaze' resolveu para o asset " + $Matches[1] + ")") }
    elseif ($r2.text -match '"large_image"') { Write-Output ('ARTE: OK (large_image veio no SET_ACTIVITY)') }
    else { Write-Output 'ARTE: FALTANDO (o Discord descartou o large_image; suba docs/discord/dreammaze_rpc_1024.png em Rich Presence -> Art Assets com a key dreammaze)' }
    if ($r2.text -match '"name":"([^"]+)"') { Write-Output ("APP NAME: " + $Matches[1]) }
    Send-Frame $pipe 1 ('{"cmd":"SET_ACTIVITY","args":{"pid":' + $PID + '},"nonce":"check-2"}')
    [void](Read-Frame $pipe)
} finally {
    $pipe.Close()
}
