# Assina (Authenticode) um ou mais executáveis do DreamMaze e verifica.
# Uso:
#   powershell -NoProfile -ExecutionPolicy Bypass -File tools\sign_windows.ps1 build\DreamMaze.exe
#   (com certificado de CA comprado: defina DM_SIGN_PFX + DM_SIGN_PFX_PASS,
#    ou DM_SIGN_THUMBPRINT com o certificado no repositório Cert:\CurrentUser\My)
# Sem -Pfx/-Thumbprint usa DM_SIGN_THUMBPRINT / DM_SIGN_PFX / DM_SIGN_PFX_PASS do ambiente.
param(
  [Parameter(Mandatory = $true, Position = 0)][string[]]$Files,
  [string]$Thumbprint = $env:DM_SIGN_THUMBPRINT,
  [string]$Pfx = $env:DM_SIGN_PFX,
  [string]$PfxPassword = $env:DM_SIGN_PFX_PASS,
  [string]$TimestampUrl = $(if ($env:DM_SIGN_TS) { $env:DM_SIGN_TS } else { 'http://timestamp.digicert.com' })
)
$ErrorActionPreference = 'Stop'

function Find-SignTool {
  $roots = @('C:\Program Files (x86)\Windows Kits\10\bin', 'C:\Program Files\Windows Kits\10\bin')
  foreach ($r in $roots) {
    if (-not (Test-Path $r)) { continue }
    $hit = Get-ChildItem $r -Directory -ErrorAction SilentlyContinue |
      Sort-Object Name -Descending |
      ForEach-Object { Join-Path $_.FullName 'x64\signtool.exe' } |
      Where-Object { Test-Path $_ } | Select-Object -First 1
    if ($hit) { return $hit }
  }
  throw 'signtool.exe não encontrado — instale o Windows SDK (Windows Kits 10).'
}

$signTool = Find-SignTool
foreach ($f in $Files) {
  if (-not (Test-Path $f)) { throw "arquivo não existe: $f" }
  $stArgs = @('sign', '/fd', 'sha256', '/td', 'sha256', '/tr', $TimestampUrl)
  if ($Pfx) {
    $stArgs += @('/f', $Pfx)
    if ($PfxPassword) { $stArgs += @('/p', $PfxPassword) }
  } elseif ($Thumbprint) {
    $stArgs += @('/sha1', $Thumbprint)
  } else {
    throw 'sem certificado: defina DM_SIGN_THUMBPRINT (store do usuário) ou DM_SIGN_PFX/DM_SIGN_PFX_PASS.'
  }
  $stArgs += $f
  & $signTool @stArgs | Out-Host
  if ($LASTEXITCODE -ne 0) { throw "signtool falhou em $f (rc=$LASTEXITCODE)" }
  $sig = Get-AuthenticodeSignature -FilePath $f
  '{0}: {1} — {2}' -f (Split-Path $f -Leaf), $sig.Status, $sig.SignerCertificate.Subject
  if ($sig.Status -ne 'Valid') { throw "assinatura não validou: $f ($($sig.Status): $($sig.StatusMessage))" }
  $ts = $sig.TimeStamperCertificate
  if ($ts) { '  carimbo de tempo: {0}' -f $ts.Subject } else { '  AVISO: sem carimbo de tempo' }
}
