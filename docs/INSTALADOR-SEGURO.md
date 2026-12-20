# Instalador sem aviso de "Editor desconhecido"

O Windows mostra **"Editor desconhecido"** no UAC e **"O Windows protegeu o computador"**
(SmartScreen) quando o `.exe` não tem assinatura Authenticode — ou quando tem uma assinatura
de um certificado sem reputação. A única forma de mudar isso é **assinar** o executável.

## Um arquivo só: o próprio instalador (18/12/2026; versão 2.0 em 19/12/2026)

Agora **os amigos só precisam do `DreamMaze_Setup.exe`** — nada de `.bat` nem `.cer`:
- instalação **por usuário** (`PrivilegesRequired=lowest` → `%LOCALAPPDATA%\Programs\DreamMaze`):
  **não pede administrador**, então o diálogo do UAC com "Editor desconhecido" simplesmente
  **não existe**;
- o certificado público vai **embutido** no instalador (`{tmp}`, apagado no fim) e o próprio
  instalador roda `certutil -user -addstore -f Root` + `TrustedPublisher` em silêncio →
  depois de instalar, o jogo (e futuras atualizações assinadas) ficam com
  **"Editor verificado: DreamMaze"** no perfil daquele usuário;
- `UsePreviousAppDir=no`: pasta padrão fixa (não puxa instalação antiga de administrador).

Testado de verdade: instalei em silêncio (`/VERYSILENT /DIR=...`), com Root/TrustedPublisher
zerados antes → depois da instalação contagem 2/2 nos dois stores, entrada em
`HKCU\...\Uninstall\{6C0B1E7A-...}_is1`, arquivos certos; desinstalei em silêncio → pasta e
chave removidas.

Único caso em que o Windows ainda mostra a tela azul do SmartScreen: se o arquivo chegar
marcado como "baixado da internet" (Mark-of-the-Web, típico de download pelo navegador). Aí é
"Mais informações → Executar assim mesmo" (uma vez). Enviar por WhatsApp/Telegram/Discord/e-mail
ou "Desbloquear" nas Propriedades do arquivo evita isso. `Confiar-DreamMaze.bat` + `.cer`
continuam no repositório só como plano B manual.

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

## Para os amigos instalarem (2 PCs) — envie só o instalador

Envie **um arquivo só**: `build\installer\DreamMaze_Setup.exe` (Windows). Ele:
- instala por usuário em `%LOCALAPPDATA%\Programs\DreamMaze` (não pede administrador/UAC);
- copia o certificado público embutido para `{tmp}`, registra em `Root` + `TrustedPublisher`
  do usuário via `certutil -user` em silêncio e apaga o `.cer` temporário no fim;
- cria atalho no menu Iniciar (e na Área de Trabalho, se marcado) e não toca no save
  (`%APPDATA%\Godot\app_userdata\DreamMaze`).

Na máquina deles: execute `DreamMaze_Setup.exe` normalmente. Se o arquivo chegou marcado
como “baixado da internet” (Mark-of-the-Web), o SmartScreen pode aparecer uma vez →
“Mais informações → Executar assim mesmo”, ou use Propriedades → Desbloquear; enviar por
WhatsApp/Telegram/Discord/e-mail evita isso.

`DreamMaze-CodeSign.cer` e `Confiar-DreamMaze.bat` continuam em `build\installer\` (e no
repositório) apenas como **plano B manual** para quem quiser confiar no certificado antes de
instalar. Em Linux, o equivalente é `build\installer\DreamMaze_Setup_Linux.sh`
(auto-extraível, instala em `~/.local/share/DreamMaze`, atalho `~/.local/bin/dreammaze`).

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

## Teste silencioso 19/12/2026 — versão 2.0 (aprovado)
`build\installer\DreamMaze_Setup.exe /VERYSILENT /SUPPRESSMSGBOXES /NORESTART` → rc=0; instalou em `%LOCALAPPDATA%\Programs\DreamMaze` (`DreamMaze.exe` 957.604.056 B, `Get-AuthenticodeSignature` = Valid, `CN=DreamMaze`); o executável instalado passou `--qa-playtest --qa-phase=facing` **4/4 PASS**; `unins000.exe /VERYSILENT` → rc=0 e a pasta foi removida sem resíduo.

## Build 2.2 (19/12/2026) — consolidação C1–C6 assinada
- `installer/dreammaze.iss`: `MyAppVersion` 2.0 → **2.2**, `VersionInfoVersion` 2.0.0.0 → **2.2.0.0**.
- `bash tools/build_instalador.sh` (DM_SIGN_THUMBPRINT=55ACA4DBAA90C5340F2D5C4674E9EAAE1E81CE97) + `bash tools/build_linux_installer.sh` executados com sucesso; `DreamMaze_Setup.exe` e `DreamMaze.exe` verificados por `Get-AuthenticodeSignature`: **Valid | CN=DreamMaze, O=DreamMaze, C=BR**.
- Tamanhos (bytes): `build/DreamMaze.exe` **957.731.984** (20:37); `build/linux/DreamMaze.x86_64` **922.110.200** (20:37); `build/installer/DreamMaze_Setup.exe` **634.119.208** (20:39); `build/installer/DreamMaze_Setup_Linux.sh` **850.115.447** (20:39).
- Inclui todo o trabalho desde a 2.0: áudio v2, C1 (Diário), C2 (parede PERDICAO + fusíveis no labirinto 6), C3 (Capela abrigo, poço/corrente, escada de emergência e corte do elevador 2→3), C4/C5 (Poço de Carga, mão do Drifter/CS11, perseguição CS10, Lavanderia, FITA 02 no tambor 02, calha 04, corredor CS13, painel QUEDA pós-`elevator_fallen`), C6 (Câmara Escura/P2, P1+P2+P3 na bancada, vitrola/P3, erro/batidas na bancada) e o CS12 (Drifter dobrando roupa na Lavanderia).

## Build 2.3 (19/12/2026) — consolidação C7 + CS14/CS15 + P1
- `installer/dreammaze.iss`: `MyAppVersion` 2.2 → **2.3**, `VersionInfoVersion` **2.3.0.0**, `VersionInfoProductVersion` 2.0.0.0 → **2.3.0.0** (corrigido após o primeiro compile: o instalador saía com ProductVersion 2.0.0.0; recompilado só o Setup com ISCC + `tools/sign_windows.ps1`).
- `bash tools/build_instalador.sh` + `bash tools/build_linux_installer.sh` (DM_SIGN_THUMBPRINT=55ACA4DBAA90C5340F2D5C4674E9EAAE1E81CE97) concluíram.
- Tamanhos (bytes): `build/DreamMaze.exe` **958.396.416** (21:37); `build/linux/DreamMaze.x86_64` **922.774.632** (21:37); `build/installer/DreamMaze_Setup.exe` **634.776.288** (21:43, recompilado com ProductVersion 2.3.0.0); `build/installer/DreamMaze_Setup_Linux.sh` **850.777.814** (21:40).
- Verificação: `Get-AuthenticodeSignature` → **Valid | CN=DreamMaze, O=DreamMaze, C=BR** para `DreamMaze_Setup.exe` e `DreamMaze.exe`; `VersionInfo` do Setup: ProductVersion **2.3.0.0**, FileVersion **2.3.0.0**.
- **Conteúdo novo desde a 2.2**: C6 (Câmara Escura/P2, P1 maquete + régua 3D, P3 Vitrola, bancada P1+P2+P3, erro/batidas na bancada, CS14 overlay da polaroid, CS15 luz/poeira na parede secreta) e C7 (FITA 01 — 7 TRECHOS no Diário, player VCR `AsFitasTapePlayer` com stills found-footage animados, estática nos bloqueados, zoom/flicker/relógio, painel do elevador como mapa de perguntas 0–10).
- **QA da consolidação (`f23pre`, antes do build)**: `story` 94/94, `autoplay` 76/76, `c7_vcr` 9/9, `c7_painel` 4/4, `c7_fita` 6/6, `c6_cs14` 4/4, `c6_cs15` 6/6, `journal` 13/13, `ui_kit` 3/3, `ui_sizes` 19/19 — todas PASS.

## Build 2.4 (19/12/2026) — inclui os vídeos OGV da FITA 01 (player VCR)
- `installer/dreammaze.iss`: `MyAppVersion` 2.4, `VersionInfoVersion=2.4.0.0`, `VersionInfoProductVersion=2.4.0.0`; `README.md` 2.4.
- `bash tools/build_instalador.sh` + `bash tools/build_linux_installer.sh` (DM_SIGN_THUMBPRINT=55ACA4DBAA90C5340F2D5C4674E9EAAE1E81CE97).
- Tamanhos (bytes): `build/DreamMaze.exe` **961.053.392** (22:14); `build/linux/DreamMaze.x86_64` **925.431.608** (22:14); `build/installer/DreamMaze_Setup.exe` **637.034.840** (22:15); `build/installer/DreamMaze_Setup_Linux.sh` **853.178.028** (22:16).
- Verificação: `Get-AuthenticodeSignature` → **Valid | CN=DreamMaze, O=DreamMaze, C=BR** em `DreamMaze_Setup.exe` e `DreamMaze.exe`; Setup `ProductVersion 2.4.0.0` / `FileVersion 2.4.0.0`.
- **Novo desde a 2.3**: clipes `assets/video/fita01_t1..t7.ogv` + `.uid` (7 s, 640×480, libtheora, zoom/grão/scanlines), `VideoStreamPlayer` no `AsFitasTapePlayer` (toca o OGV sobre o still de fallback; bloqueados = estática) e método `video_playing()`; QA `c7_vcr` 10/10 e `c6_measure` 5/5 (após reverter a tentativa de divisória/3 cômodos que quebrou a navegação até a maquete).

## Build 2.5 (19/12/2026) — consolidação final: 3 cômodos + overlay CS15
- `installer/dreammaze.iss`: `MyAppVersion "2.5"`, `VersionInfoVersion=2.5.0.0`, `VersionInfoProductVersion=2.5.0.0`; `README.md` 2.5.
- `bash tools/build_instalador.sh` + `bash tools/build_linux_installer.sh` (DM_SIGN_THUMBPRINT=55ACA4DBAA90C5340F2D5C4674E9EAAE1E81CE97).
- Tamanhos (bytes): `build/DreamMaze.exe` **960.753.832** (23:27); `build/linux/DreamMaze.x86_64` **925.132.048** (23:27); `build/installer/DreamMaze_Setup.exe` **636.753.576** (23:28); `build/installer/DreamMaze_Setup_Linux.sh` **852.888.617** (23:28).
- Verificação: `Get-AuthenticodeSignature` → **Valid | CN=DreamMaze, O=DreamMaze, C=BR** no Setup e no exe; Setup `ProductVersion 2.5.0.0` / `FileVersion 2.5.0.0`.
- **Novo desde a 2.4**: Quarto? em 3 cômodos (armário `vintage_cabinet` na parede sul, mesa/maquete/luminária no Estúdio NE, divisória z −1,20 com vão de 3,45 m e letreiros ESTÚDIO/QUARTO?, régua com billboard) e CS15 como overlay dedicado (`AsFitasWallCutscene`, 4,2 s, OSD/3 legendas/letterbox, não bloqueia input).
- **QA final**: `c6_measure` 6/6, `c6_cs15_overlay` 6/6, `c6_cs15` 6/6, `c6_camara` 11/11, `c6_vitrola` 6/6, `quarto_real` 13/13, `c6_cs14` 4/4, `c6_knock` 5/5, `c7_vcr` 10/10, `story` **94/94** (`c6ovs`), `autoplay` **76/76** (`c6room_a2`).

## Build 2.6 (20/12/2026 00:03–00:05) — apoios do diag (planta da Sala de Máquinas + braço da vitrola)
- `installer/dreammaze.iss`: `MyAppVersion "2.6"`, `VersionInfoVersion=2.6.0.0`, `VersionInfoProductVersion=2.6.0.0`; `README.md` 2.6.
- `bash tools/build_instalador.sh` + `bash tools/build_linux_installer.sh` (thumbprint 55ACA4…CE97).
- Tamanhos (bytes): `build/DreamMaze.exe` **960.753.848** (00:03); `build/linux/DreamMaze.x86_64` **925.132.064** (00:03); `build/installer/DreamMaze_Setup.exe` **636.752.432** (00:05); `build/installer/DreamMaze_Setup_Linux.sh` **852.888.699** (00:05).
- Verificação: `Get-AuthenticodeSignature` → **Valid | CN=DreamMaze, O=DreamMaze, C=BR** em Setup e exe; Setup `ProductVersion 2.6.0.0` / `FileVersion 2.6.0.0`.
- **Novo desde a 2.5**: apoios que eliminam os dois avisos de malha flutuante do `diag` (pernas/travessa da placa “PLANTA — ANDAR 6” na Sala de Máquinas e pino de apoio do braço da vitrola no Quarto?) — `diag` 100/100 (`f25e`).
- **Varredura completa**: 87 execuções em 4 lotes (`f25a`–`f25d`): tudo PASS; `story` 94/94, `autoplay` 76/76; `diag` tinha 98/100 e passou 100/100 após a correção; `tools/static_checks.py` sem inconsistências.

## Build 2.7 (20/12/2026 02:21–02:23) — reforma F1 (menu, SFX de UI, luz, painel)
- `installer/dreammaze.iss`: `MyAppVersion "2.7"`, `VersionInfoVersion=2.7.0.0`, `VersionInfoProductVersion=2.7.0.0`; `README.md` 2.7.
- `bash tools/build_instalador.sh` + `bash tools/build_linux_installer.sh` (thumbprint 55ACA4…CE97), a partir do commit `3ced110` (árvore rastreada limpa durante o build).
- Tamanhos (bytes): `build/DreamMaze.exe` **960.778.688**; `build/linux/DreamMaze.x86_64` **925.156.904**; `build/installer/DreamMaze_Setup.exe` **636.770.008**; `build/installer/DreamMaze_Setup_Linux.sh` **852.903.025**.
- Verificação: `Get-AuthenticodeSignature` → **Valid | CN=DreamMaze, O=DreamMaze, C=BR** em Setup e exe; Setup `ProductVersion 2.7.0.0` / `FileVersion 2.7.0.0`. (O `DreamMaze.exe` solto mostra `1.0.0.0` no recurso de versão; só o Setup carrega a versão do produto, como nas builds anteriores.)
- **Novo desde a 2.6**: SFX de UI global; menu v8 (TV de frente, flash de 1 quadro, título em silêncio, sem a frase do rodapé); cone/halo de luz suaves; painel do elevador sem o mapa de perguntas.

## Build 3.0 (20/12/2026 04:51–05:07) — reforma F1–F5 consolidada (desktop KALI-OS v6, missões, luz, sons)
- `installer/dreammaze.iss`: `MyAppVersion "3.0"`, `VersionInfoVersion=3.0.0.0`, `VersionInfoProductVersion=3.0.0.0`; `README.md` 3.0.
- `bash tools/build_instalador.sh` (14 min 53 s; thumbprint 55ACA4…CE97) + `bash tools/build_linux_installer.sh`, a partir do commit `acc720e` (só docs e `.iss` mudaram depois do export).
- Tamanhos (bytes): `build/DreamMaze.exe` **960.954.224**; `build/linux/DreamMaze.x86_64` **925.332.440**; `build/installer/DreamMaze_Setup.exe` **636.914.048**; `build/installer/DreamMaze_Setup_Linux.sh` **853.050.379**.
- Verificação: `Get-AuthenticodeSignature` → **Valid | CN=DreamMaze, O=DreamMaze, C=BR** (carimbo DigiCert) em Setup e exe; Setup `ProductVersion 3.0.0.0` / `FileVersion 3.0.0.0` (o exe solto segue com `1.0.0.0` no recurso de versão, como nas anteriores).
- Instalação silenciosa de teste (`/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /DIR=C:\dm-work\test_single_install /TASKS=`): 22,7 s, log do Inno com `Installation process succeeded` e os 2 `certutil` com código 0; sha256 do exe instalado igual ao de `build/DreamMaze.exe`; 13 rodadas de QA no exe instalado, 382 checks, 0 falhas; desinstalação (`unins000.exe /VERYSILENT`) sem resíduo (pasta, chave HKCU e Menu Iniciar).
- **Novo desde a 2.7**: desktop KALI-OS v6 em tela cheia (janelas, explorador, reprodutor de fitas com REBOBINAR, terminal), boot em tela cheia, missões em tabela única com rastreador no HUD, Diário v6, mapa e painel do elevador com o destino, auditoria de luz por sala (corredor da calha e Quarto? corrigidos) e 5 sons do sistema. Detalhes e números em `BUILD_REPORT.md` (F2–F6).
- Lembrete: o PCK leva o Drifter e os assets privados (jogo do autor e dos 2 amigos). Não publique estes instaladores numa release pública sem decisão do autor.
