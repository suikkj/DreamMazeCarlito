# Discord Rich Presence — o que já está pronto e o que falta no portal

**Application ID do jogo:** `1584244495875178600` (app **DreamMaze**; não é segredo).

## Lado do jogo (pronto, verificado contra o Discord real em 21/12/2026 03:1x)

- `scripts/asfitas/discord_presence.gd` conecta no Discord aberto pelo pipe local (ponte PowerShell no Windows;
  `StreamPeerUDS` no Linux/macOS), faz o handshake e envia `SET_ACTIVITY` com
  `details`, `state`, `timestamps.start`, `assets.large_image = "dreammaze"` e `assets.large_text = "DreamMaze"`.
- Medido no jogo rodando (log instrumentado, Discord aberto nesta máquina): `READY` em ~4,2 s → `active`;
  o Discord devolve `{"name":"DreamMaze", ...}` no `SET_ACTIVITY` (o ID é aceito).
- Opção `discord_presence` em **Opções → presença no discord** e no KALI-OS → Configurações (padrão ligada;
  `--discord` força, `--no-discord` desliga). Fase de QA `discord` (41 checks) usa um pipe falso e nunca toca o Discord real.
- Observação: se o processo é morto à força (fim de sessão do terminal/`timeout`), a ponte cai junto e o log do
  jogo imprime "Discord fechado; olho de novo…" na saída — é só ruído de encerramento.

## O que falta — só no portal do Discord (precisa do seu login)

Medido em 21/12/2026 contra o Discord real e a API pública do app:

| Campo do portal | Estado agora | Efeito | O que subir |
|---|---|---|---|
| **Rich Presence → Art Assets** (key `dreammaze`) | **não existe** | o `SET_ACTIVITY` devolve só `large_text`; o card fica **sem imagem** | `docs/discord/dreammaze_rpc_1024.png` (1024×1024 PNG) na key `dreammaze` |
| **General Information → App Icon** | `icon: null` | o app/bot "DreamMAze" aparece sem ícone | o mesmo PNG (ou um 512×512 do `icon.svg`) |
| **General Information → Description** | vazio | ficha do app vazia | sugestão: `DreamMaze — found footage horror (Rich Presence)` |

### Passo a passo (1 minuto)

1. Abra https://discord.com/developers/applications/1584244495875178600/rich-presence/assets (faça login).
2. Em **Art Assets**, clique em **Add Image(s)**, escolha `docs/discord/dreammaze_rpc_1024.png` e
   confirme o nome da key como **`dreammaze`** (exatamente isso — é a constante `LARGE_IMAGE` do módulo).
3. Clique em **Save Changes**. (O Discord processa o asset em alguns segundos.)
4. Opcional: em **General Information**, suba o **App Icon** e escreva a **Description**; salve.
5. Confira:

   ```bash
   powershell -NoProfile -ExecutionPolicy Bypass -File tools/discord_check.ps1
   ```

   Saída esperada: `ARTE: OK (dreammaze apareceu de volta no SET_ACTIVITY)` e `APP NAME: DreamMaze`.
   (Feche o jogo antes: o pipe aceita um cliente por instância.)

Depois disso o card no Discord mostra a arte, o nome DreamMaze e o tempo de sessão; nada no jogo precisa mudar.
