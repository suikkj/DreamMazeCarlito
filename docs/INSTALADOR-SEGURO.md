# Instalador sem aviso de "Editor desconhecido"

O Windows mostra **"Editor desconhecido"** no UAC e **"O Windows protegeu o computador"**
(SmartScreen) quando o `.exe` não tem assinatura Authenticode — ou quando tem uma assinatura
de um certificado sem reputação. A única forma de mudar isso é **assinar** o executável.

## O que foi feito (assinatura privada, 18/12/2026)

Criamos um certificado de **assinatura de código próprio** (autoassinado):
`CN=DreamMaze, O=DreamMaze, C=BR`, RSA 3072 / SHA-256, EKU Code Signing, validade até 18/12/2031.
Ele fica em `Cert:\CurrentUser\My` (thumbprint `55ACA4DBAA90C5340F2D5C4674E9EAAE1E81CE97`) e o
backup PFX com senha fica **fora do repositório**, em `C:\dm-work\signing\` (nunca versionar:
`*.pfx`, `*.p12` e `signing/` estão no `.gitignore`).

O que foi assinado (com carimbo de tempo RFC 3161 da DigiCert, `Get-AuthenticodeSignature` = **Valid**):
- `build\DreamMaze.exe` (payload, assinado antes de montar o instalador);
- `build\installer\DreamMaze_Setup.exe` (assinado depois do ISCC).

Neste computador o certificado público já está em **Autoridades de Certificação Raiz Confiáveis**
(usuário) e **Editores Confiáveis** (usuário) → o UAC mostra **Editor verificado: DreamMaze**.
O exe assinado foi testado: fase `facing` 4/4 no executável.

## Para os amigos instalarem (2 PCs) — sem "Editor desconhecido"

Envie juntos (estão em `build\installer\`):
1. `DreamMaze_Setup.exe`
2. `DreamMaze-CodeSign.cer` (só o certificado público — não tem chave privada)
3. `Confiar-DreamMaze.bat`

Na máquina deles: **1)** clique com o botão direito no `Confiar-DreamMaze.bat` → Executar
(não pede administrador: instala o certificado no perfil do usuário e tira o bloqueio de
origem do instalador); **2)** execute o `DreamMaze_Setup.exe` normalmente. O UAC passa a
mostrar **"Editor verificado: DreamMaze"** e o SmartScreen não acusa editor desconhecido.

Sem o `.bat`, o instalador assinado com certificado autoassinado ainda aparece como
"Editor desconhecido" na máquina deles (o Windows não conhece a raiz).

## Limite honesto — para valer em qualquer PC sem passo nenhum

Isso exige um **certificado de assinatura de código de uma Autoridade Certificadora pública**
(OV ou EV, ex.: SSL.com, Sectigo, Certisign/Serasa no Brasil). Preço típico: OV ~US$ 200–400/ano
(reputação no SmartScreen é construída com o tempo); EV ~US$ 400–700/ano (confiança imediata
no SmartScreen, costuma exigir empresa/CNPJ). Quando comprar, é só exportar o PFX e usar o
mesmo pipeline:

```bash
export DM_SIGN_PFX='C:/seguro/dreammaze-codesign.pfx'
export DM_SIGN_PFX_PASS='senha-do-pfx'
# ou, com o certificado instalado no store do usuário:
# export DM_SIGN_THUMBPRINT=...
bash tools/build_instalador.sh
```

`tools/build_instalador.sh` exporta Windows + Linux, assina o payload, roda o ISCC, assina o
instalador, copia `DreamMaze-CodeSign.cer` + `Confiar-DreamMaze.bat` para `build\installer\` e
mostra os tamanhos. Sem `DM_SIGN_*` ele compila **sem assinar** (avisa).
`tools/sign_windows.ps1` acha o `signtool.exe` do Windows SDK sozinho, usa `/fd sha256`, carimbo
`/tr http://timestamp.digicert.com` (ajustável com `DM_SIGN_TS`) e valida cada arquivo
(`Get-AuthenticodeSignature` precisa dar `Valid`, senão falha).

## Observações

- O **desinstalador** gerado pelo Inno Setup não é assinado (aparece "Editor desconhecido" só
  ao desinstalar). Se precisar, configure `SignTool`/`SignedUninstaller` no ISCC com o mesmo
  certificado.
- Remover o certificado confiado deste PC (desfazer):

```cmd
certutil -user -delstore Root DreamMaze
certutil -user -delstore TrustedPublisher DreamMaze
certutil -user -delstore My 55ACA4DBAA90C5340F2D5C4674E9EAAE1E81CE97
```

- Verificar assinatura a qualquer momento:

```powershell
Get-AuthenticodeSignature build\DreamMaze.exe, build\installer\DreamMaze_Setup.exe
```
