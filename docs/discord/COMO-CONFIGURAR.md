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


## Estado em 21/12/2026 ~04:00 — CONFIGURADO (via Opera do autor, CDP na porta 9222)

- **Art Asset `dreammaze`**: subido em Rich Presence → Recursos de arte (Recursos 1 de 300). O `SET_ACTIVITY` com
  `large_image: "dreammaze"` agora resolve para o asset **`1584462093917224980`** em vez de ser descartado.
  Lição: o Discord **não devolve a key** no eco do SET_ACTIVITY — devolve o ID numérico do asset; um checador que
  compare com a string `"dreammaze"` dá falso negativo. O `tools/discord_check.ps1` passou a aceitar qualquer
  `large_image` na resposta: `ARTE: OK (key 'dreammaze' resolveu para o asset 1584462093917224980)`.
- **Ícone do app**: `54b99f3b…` (a logo nova). **Imagem de apresentação (capa 1024×576)**: `b91e109f…`
  (subida pelo diálogo "Adicionar imagem" → Aplicar → Salvar alterações). **Descrição**: "DreamMaze — terror found
  footage em labirintos gerados. Fita 01 · o Drifter · o elevador."
- **Verificação do app NÃO é necessária** para Rich Presence (arte, ícone, nome, texto): a tela "Verificar seu app"
  (equipe + link dos termos + política de privacidade) só vale para escalar além de 100 servidores / descoberta.
  O ícone "?" no card era só o app sem ícone/asset antes de subir — não a falta de verificação.
- Passo a passo do portal (caso precise refazer): Recursos de arte → "Adicionar imagem(s)" → o modal pede o
  **Nome do recurso** (a key; não dá para editar depois de salva) → "Salvar alterações". No DOM os alvos são
  `input[aria-label="Adicionar imagem(s)"]` (assets) e `input.file-input` (capa), e o nome em
  `input[aria-label="Nome do recurso"]`. A capa abre um editor de recorte: botão **Aplicar** e depois **Salvar alterações**.
