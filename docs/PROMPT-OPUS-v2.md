# PROMPT DE BUILD — OPUS v2
## *Entre Monstros e Máquinas — As Fitas* · UI, menu, boot/login, mecânicas e trilha

> **Modelo:** este contrato é para **Claude Opus** — use o Opus mais recente disponível no seu cliente. “Opus 5.5” é o rótulo que o usuário usa; **não invente um ID de modelo** se o seu cliente não o expõe. Exemplo de CLI: `claude --model opus` (confirme o alias no seu ambiente). Não troque para Sonnet/Haiku no meio da UI. O CLI `claude` não está no PATH desta máquina; instale/autentique antes de rodar.
>
> **Escopo de modelos:** o cowboy do VPK / Drifter é **somente o vilão “Ele” (C-01)**, em silhueta preta com olhos vermelhos. O protagonista é um **humano comum, branco**, com materiais normais; não aplicar a silhueta, os olhos, a garra ou o rig do vilão ao jogador. Ver `PROMPT-VILAO-v4.md`, `PROMPT-VILAO-ANIM-v1.md` e `PROMPT-CARLITO-F01-v1.md`.
>
> **Docs de apoio:** copie `UI-ART-DIRECTION.md`, `MECANICAS-v2.md`, `AUDIO-TRILHA-v2.md`, `ROTEIRO-CAP1.md` e `TECNICO-CAP1.md` para `DreamMazeCarlito/docs/` antes de começar, ou leia os caminhos absolutos:
> `C:/Users/lucas/Documents/Projetos programação/Entre Monstros e Máquinas - As Fitas/`.
>
> **Alvo:** `C:/Users/lucas/Documents/Projetos programação/DreamMazeCarlito` (commit de partida `8bfa924`). **Não** criar `game/`; **não** começar do zero. Este é um refactor incremental da build existente.
>
> **Este arquivo substitui `PROMPT-OPUS-CAP1.md` v1.** O v1 mandava não criar menu principal e apontava para uma pasta `game/` inexistente; as duas instruções estão revogadas.

---

## 0. Leia antes de escrever código

Nesta ordem:

1. `ROTEIRO-CAP1.md` — narrativa, falas exatas, cenas, documentos e finais.
2. `UI-ART-DIRECTION.md` — tokens, telas, ícones, animações e critérios visuais.
3. `MECANICAS-v2.md` — quatro mecânicas novas, todas `[PROPOSTA]`.
4. `AUDIO-TRILHA-v2.md` — cue sheet, referências, extração e mixagem.
5. `TECNICO-CAP1.md` — referência de engenharia; onde conflitar com os docs acima, os docs acima vencem.
6. `ENIGMAS-CRUZADOS.md` — opcional; não implementar agora.

> **Precedência:** roteiro vence na narrativa; UI/áudio v2 vencem na apresentação; este prompt vence no escopo e na ordem.
>
> **Ignore no `TECNICO-CAP1.md`:** §1.3–1.6 (paths, fluxo, `Boot.tscn`/`game/`), §8 (UI antiga), §10 (áudio antigo), §14 (cronograma antigo) e §16 (checklist “criar `game/`”) são v1 e estão superados. Use `UI-ART-DIRECTION.md`, `AUDIO-TRILHA-v2.md` e este prompt. O restante do técnico (player, IA, shaders, puzzles, save) continua referência.
>
> **Ignore também:** `DreamMazeCarlito/docs/DESIGN-CONTRACT.md`, `GUI-REFERENCES.md` e `AUDIO-DIRECTION.md` são v1 e contradizem a v2 (falam “sem asset de terceiros”, “não substituir o HUD”, “não usamos samples”). A fonte é `UI-ART-DIRECTION.md` + `AUDIO-TRILHA-v2.md` + este prompt.

---

## 1. Estado atual (não invente)

A build real é `DreamMazeCarlito`, cena `res://scenes/asfitas.tscn`, script `scripts/asfitas_main.gd` (1115 linhas), commit de partida `8bfa924`.

- O jogo hoje abre direto no desktop do laptop (`_show_desktop()` no `_ready`), sem menu principal e sem boot/login.
- A UI é montada em código com `Control.new()` e posições absolutas em `desktop_ui.gd`, `hud.gd`, `pause_ui.gd`, `lock_ui.gd`, `note_reader.gd`, `map_ui.gd` e `choice_ui.gd`.
- `scripts/main.gd` + `scripts/menu.gd` são o fluxo legado com `DREAMMAZE`, `FITA 04`, `SETOR 04`, `MORTES` e `SEED`; `scripts/menu_backdrop.gd` **não** é legado (é usado por `asfitas_main.gd` para o corredor). `entity.gd`, `tape_deck.gd`, `map_view.gd` e `prologue_map.gd` só são usados pelo legado e vão para `_legacy/`.
- `desktop_ui.gd` contém o `LEIA-ME` com uma assinatura **“— Kali”** que não existe no texto canônico.
- As músicas são WAV 22.050 Hz mono, 52–92 s; são placeholders.
- Os ingressos de foley/ambiência de referência são: **Outlast** (3,8 GB, 994 arquivos; 55 `.bnk` Wwise, maioria VO em `English(US)/`, + SFX/streams em `AkAudio.upk`/`*.upk`), **IMSCARED** (`data.win`, ~104 MB, 289 arquivos), **Please Love My Computer Game** (1,4 GB, 3.514 arquivos, `www/audio`) e **Stigmatized Property** (3,0 GB, 203 arquivos). **Bad Parenting 1** (218 MB, 194 arquivos) é referência lo-fi. **TheBackroomsLostTape, Phasmophobia, Control, The Outlast Trials** são stubs/vazios **[não verificado]**; **RE7** é stub de 2 arquivos; **RE2/Village/Requiem** não encontrados ou stubs **[não verificado]**. Não contar com eles sem verificar.

**Nada disso é para “consertar com texto”: é para consertar com cena, tema, áudio e teste.**

---

## 2. Objetivo

Refatorar a apresentação do Capítulo 1 para que o jogador:

1. veja um **menu principal** com `NOVO JOGO`, `CONTINUAR`, `OPÇÕES`, `CRÉDITOS` e `SAIR`;
2. ao escolher `NOVO JOGO`, entre na moldura 3D, o laptop do Kali **ligue** e a **Eris faça login** — tudo visível na tela do computador;
3. leia o `LEIA-ME` e use o desktop como menu in-game;
4. jogue a Fita 01 com HUD, pausa, notas, mapas e puzzles legíveis;
5. tenha quatro mecânicas novas opcionais que reforcem a câmera e a fita;
6. ouça uma trilha original, em estilo de terror analógico, com menu/boot/login próprios.

**Fora de escopo:** Capítulo 2, Capítulo 3, site RAM, seis EC, combate, novos puzzles que bloqueiem a Fita 01.

---

## 3. Fluxo canônico

```
Title (Menu principal)
  → NOVO JOGO → aviso de conteúdo
      → FrameLabyrinth (Eris, laptop fechado; push-in)
          → Power on → BootSequence (POST/BIOS/KALI-OS)
              → Login (USER: KALI falha → USER: ERIS)
                  → LEIA-ME
                      → Desktop
                      → FITAS → FITA_01
                          → TapePlayer → Prólogo → Corredor → Labirinto → Escritório
                              → Achados → Capela → Arquivo → Escritório
                                  → Enfermaria → Máquinas → Quarto? → Crisálida
                                      → final → Desktop (FITA_02; FITA_03 GRAVANDO)
  → CONTINUAR → carrega o checkpoint, sem repetir boot/login
  → OPÇÕES / CRÉDITOS / SAIR
```

**Regra:** o desktop **não** é o menu principal; é o menu in-game. O menu principal é a tela `Title`, fora da ficção. As duas camadas convivem.

---

## 4. Mapa de teclas autoritativo

| Tecla | Ação | Observação |
|---|---|---|
| `WASD` | mover | `physical_keycode` para ABNT |
| `Mouse` | olhar | sensibilidade em `Game.settings` |
| `Shift` | correr | faz ruído |
| `Ctrl` | agachar | não usar para respiração |
| `C` | prender a respiração | só em `HideSpot` |
| `E` / `Enter` | interagir / fechar nota | prompt com keycap |
| `F` | visão noturna | não é lanterna |
| `M` | mapa de papel | pausa o mundo |
| `J` | diário/evidências | se implementado |
| `Q` | microfone direcional | hold; `scroll` estreita o cone |
| `R` | rebobinar a fita | hold; não é rollback |
| `RMB` | zoom/foco | `scroll` foca; solta volta |
| `Esc` | pausa / fechar modal | não sai do jogo direto |

**Acessibilidade:** permitir remapear `C`, `Q`, `R` e `RMB`; não remover `F`, `M`, `E`.

---

## 5. O que deve ser feito (UI)

### 5.1 Migração de base

- Criar branch `ui-v2`; **o tree já está sujo com estes docs v2**: antes, commit `docs: plano v2 UI/áudio/mecânicas` (recomendado) ou crie a branch preservando os arquivos; não descarte os docs. Não use `8bfa924` como tree limpo sem lidar com isso.
- Fazer backup/commit do estado atual; não apagar `main.gd`/`menu.gd` até a paridade.
- Migrar as telas para `.tscn` + `Theme .tres`; parar de usar `Control.new()` + `position` absoluto para a tela inteira.
- Um tema único em `ui/theme/archive_theme.tres`; tokens em `archive_tokens.gd` com a paleta da UI doc (`RECORD #B3261E`, `AMBER #C9A227`).
- Containers: `MarginContainer` → `VBoxContainer`/`HBoxContainer` → `PanelContainer`; safe area 5%; testar 1280×720, 1920×1080, 2560×1080. **Meça os tamanhos de fonte no pixel final do screenshot**, não no SubViewport; se 14/18 px não passar, aumente a fonte ou use o fallback 2D com bezel.
- `SubViewport` 1280×960 para o laptop; `crt.gdshader` no monitor 3D; HUD em `CanvasLayer` 70, VHS em 60.

### 5.2 Title

- Cena **`Title.tscn` + `title.gd`** (camada de UI), instanciada/gerida por `asfitas_main.gd`; fundo 3D da moldura, câmera com dolly de 12 s; título `DREAMMAZE`; menu vertical; aviso de conteúdo; opções; créditos; sair. Não criar uma segunda `main_scene`; `asfitas_main.gd` continua o dono do fluxo. “Entre Monstros e Máquinas — As Fitas” é o nome do universo/documento, **não** o nome exibido no jogo.
- `NOVO JOGO` abre aviso; `INICIAR GRAVAÇÃO` vai para `FrameLabyrinth` com push-in; `CONTINUAR` só habilita com save e mostra `FITA 01 · SALA · TEMPO`; sem `MORTES`/`SEED`.
- Sem `FITA 04`, `MORTES`, `SEED %` ou painel de cassete no título.
- `SETOR 04` é lore do RAM nos mapas/prologue; **não remover sem decisão**. Se o usuário quiser tirar o meta-vazamento, substituir por `NÍVEL -3 // ARQUIVO` em todos os pontos; o gate não inclui `SETOR 04` por padrão.
- Foco de teclado visível; mouse funcional; som de hover/clique.

### 5.2a Frame 3D (novo)

A build atual **não tem** `FrameLabyrinth`: o frame é `MenuBackdrop` + `AsFitasDesktop` em `CanvasLayer`. Criar:

- `scenes/frame/FrameLabyrinth.tscn`: canto 3D do Labirinto, laptop em uma caixa, `FramePlayer` (câmera da Eris, sem HUD), silhueta, luz da tela.
- Um `SubViewport` 1280×960 com o desktop dentro; `SubViewport.render_target_update_mode = ALWAYS`; `SubViewportTexture` no material da tela do laptop; `crt.gdshader`.
- Mova `AsFitasDesktop` para dentro do `SubViewport`; não o deixe como `CanvasLayer` full-screen.
- **Caminho primário:** o boot/login deve ser visto **na tela do laptop**, com a moldura física visível — o jogador precisa ver que é o computador do Kali, não uma tela de PC solta. Pode ser o monitor 3D via `SubViewport` **ou** um render 2D full-screen que inclua bezel, teclado e as mãos da Eris. O 3D é o establishing/push-in; o 2D com bezel é o fallback de input.
- Interação no monitor 3D: **raycast** no mesh da tela, pegue a **UV** do hit, converta para pixels (`UV * Vector2(1280, 960)`) e envie um `InputEventMouse` traduzido. `SubViewport.push_input(event)` com coordenadas de tela cruas **não** acerta o pixel do monitor.
- **Aceite visual:** um screenshot do login mostra a moldura do laptop, o teclado e a tela; não é só um `Control` full-screen sem contexto.
- **Fallback:** o 2D com bezel usa o mesmo `Desktop.tscn`; o 3D é establishing. Se o `SubViewportTexture` aparecer preto ou o push-in atrasar, use o 2D e registre no `BUILD_LOG.md`.
- `Title` → `NOVO JOGO` → `FrameLabyrinth` com push-in de 1,2 s até a tela ocupar 78% do frame; o boot/login acontece dentro do `SubViewport`.
- **Regra da moldura:** “não olhe para trás” (silhueta avança, bateria cai, tampa pausa) é `[PROPOSTA]`; implementar atrás de `settings.frame_rule`; se cortar, a UI continua.
- **Reuso:** `MenuBackdrop` já constrói o corredor 3D; reutilize-o como fundo do Title e do Frame antes de criar geometria nova. `asfitas_main.gd` já o instancia (linha ~86).

### 5.3 Boot e login

- Nova cena/script `BootSequence.tscn`/`boot_sequence.gd` + `Login.tscn`/`login_screen.gd`, dentro do `SubViewport` do laptop.
- Sequência: power → fan/HDD → POST → splash `KALI-OS 0.13` → login `USER: KALI` → `SENHA INCORRETA` → `USER: ERIS` → `****` → `BEM-VINDA, ERIS` → **LEIA-ME (tela cheia)** → desktop. Duração 12–18 s.
- **Senha `[PROPOSTA]`:** `0313` (a hora que Kali e Eris combinaram; Post-it no bezel). A Eris digita; o jogador assiste. Se o jogador digitar, a senha é a mesma e a dica está no Post-it; errar não bloqueia (a Eris assume). Marcar no `BUILD_LOG.md` como `[PROPOSTA]` até o usuário confirmar.
- `USER: KALI` falhar e `USER: ERIS` funcionar explica o “Só você teria o acesso” do LEIA-ME; não é puzzle.
- Primeira vez completa; depois, 1,5 s de splash e vai ao desktop; pular só após 3 s e se `boot_seen` estiver no save.
- Tudo na tela do laptop; a câmera 3D vê teclado/mãos na borda; sem HUD de jogo.

### 5.4 Desktop

- Migrar `desktop_ui.gd` para `Desktop.tscn` + `desktop.gd`; ícones 64 px, labels 14 px, grid 96 px; janelas 900×640; title bar 32 px; taskbar 40 px.
- Ícones novos em `assets/ui/icons/`: gerar SVGs por `tools/gen_icons.py` (grid 24, traço 4 px, 1-bit) e exportar PNG 48/96, como os outros `tools/gen_*.py`; alternativa: game-icons.net com crédito. **Não** redesenhar ícones em `_draw()` nem usar emoji/FontAwesome.
- `LEIA-ME`: **primeira abertura em tela cheia** (papel 1280×960 dentro do SubViewport); quando reaberto pelo ícone, janela 900×700. Special Elite 20 px, typewriter, **remover “— Kali”**; o texto termina em “Se der bosta então você vai ver o porquê.”
- `FITAS`: lista, `FITA_01 [ABRIR]`, `FITA_02 [BLOQUEADA]`, `FITA_03 [GRAVANDO]`; sem grid de cards.
- `SISTEMA`: opções em abas; `SAIR` confirma; `DESLIGAR` fecha a tampa e aproxima a silhueta; `LIXEIRA` `nao_abra.txt`.
- Cursor custom; foco visível; `Esc` fecha a janela ativa.

### 5.5 HUD, pausa, notas, mapas, locks, escolha

- HUD: 18 px mínimo; REC com ponto; bateria em segmentos; timecode; prompt com keycap; legendas com backplate; sem `ProgressBar`; sem minimapa.
- Pausa: barra inferior 220 px; botões 18 px; `RETOMAR`, `CONFIGURAÇÕES`, `FECHAR A FITA` (com confirmação); foco 3 px.
- Notas: papel 900×700; 20–22 px; sem `AcceptDialog`.
- Keypad: 3×4, teclas 72 px; letras: 8 discos; erro com shake; sem bloqueio permanente.
- Mapa: papel full-screen; `M`; sem marcador do inimigo.
- Escolha final: sem HUD; dois botões; `FECHAR OS OLHOS` / `FILMAR`.

### 5.6 Limpeza obrigatória

- Remover do **runtime** (`scripts/`, `scenes/`, `ui/`): `FITA 04`/`FITA_04`, `MORTES`, `SEED %` e `— Kali`.
- **`SETOR 04` fica** como lore do RAM nos mapas/prologue até o usuário decidir; não remover sem confirmação. O gate não inclui `SETOR 04`.
- Escolher `asfitas_main.gd` como fluxo canônico; depois da paridade, mover `main.gd`, `menu.gd`, `scenes/main.tscn`, `entity.gd`, `tape_deck.gd`, `ui/map/map_view.gd` e `ui/map/prologue_map.gd` para `_legacy/` com um `.gdignore`. **`menu_backdrop.gd` fica** (é usado pelo `asfitas_main.gd` e pelo Title/Frame). O gate roda com `--exclude-dir=_legacy` apenas.
- Não “limpar” `map_view.gd`/`tape_deck.gd`: eles são legado e vão para `_legacy/`. `ui/map/prologue_map.gd` e `map_view.gd` só são referenciados por `main.gd`; o fluxo canônico usa `scripts/asfitas/map_ui.gd`.
- `game.gd`: hoje `Game.die()` incrementa `run["deaths"]` (linha 280). No fluxo canônico `asfitas_main.gd` **não há IA nem chamada de `player.die()`**; a perseguição é scripted (`README`). Se a IA for adicionada, criar `player.capture()` que emite `caught` e **não** chama `Game.die()`; em `_on_caught`, trocar `hud.death_flash()` por `hud.rewind_flash()` e voltar ao checkpoint. Não descrever `entity.gd` como parte do fluxo canônico: ele é legado.
- Cadeia legada, para referência: `entity.gd:336` → `player.die()` (`player.gd:545-550`, emite `caught` e chama `Game.die()`) → `asfitas_main.gd:1063-1072` (`_on_caught`, `hud.death_flash()` e reload) → `game.gd:279-282` (incrementa `deaths`). O fluxo novo não usa essa cadeia; se usar, remover o incremento.

---

## 6. Mecânicas novas (todas `[PROPOSTA]`)

Implementar atrás de flags de configuração; nenhuma bloqueia a Fita 01.

| Mecânica | Entrada | Efeito | Custo | Laço no Capítulo 1 |
|---|---|---|---|---|
| **Foco manual** | `RMB` + `scroll` | zoom 1,0–2,5× e foco; lê microtexto | +0,8%/s | recibo do Escritório, etiqueta da caixa 13, ficha C-11; EC-01/05 bônus |
| **Microfone** | `Q` hold; `scroll` cone | waveform; ouve through walls | +1,2%/s | corredor da Enfermaria, voz no Arquivo, primeira aparição; EC-03 bônus |
| **Prender a respiração** | `C` hold em `HideSpot` | 4 s sem ruído; gasp | gasp = 8 m | primeira perseguição dos Achados, Enfermaria, Máquinas |
| **Rebobinar** | `R` hold | replay 8 s; captura volta ao checkpoint | +2,0%/s | primeira aparição, mão no corredor, EC-02/04 bônus |

**Bateria:** 100% inicial; NV 0,62%/s; zoom 0,8; mic 1,2; rewind 2,0; limite combinado 2,6%/s; recarga idle 0,055%/s; pilhas +35%. Sem barra de vida.

**Rewind técnico:** ring buffer de 8 s a 10 fps, 480×270, 80 frames; playback em grayscale + tracking; o mundo continua; **não** há rollback de posição/flags/inventário. Na captura, estática + rewind de 3 s + checkpoint; sem tela de morte.

---

## 7. Áudio

- Ler `AUDIO-TRILHA-v2.md`.
- P0: `title`, `boot`, `login`, `desktop`, `explore`, `tension`, `chase`, `safe`.
- P1: `archive`, `chapel`, `nursery`, `machine`, `quarto`, `crisalida`, `endings`, `postcredits`.
- Formato final 48 kHz stereo OGG; loops sem clique; substituir os WAV 22 kHz mono.
- Trilha original; samples de foley/ambiência de Outlast/IMSCARED são permitidos no build privado, com registro em `CREDITS.md`; não colar temas completos.
- Ferramentas de extração **não estão instaladas** (vgmstream, wwiser, umodel, UndertaleModTool, AssetRipper): instalar é passo opcional; se falhar, usar placeholders procedurais e seguir.
- `Music` autoload mantém a API; adicionar estados novos; dois players com crossfade; `AudioStreamPlayer3D` para o “Ele”; `area_mask` explícito.
- Boot: fan, HDD, BIOS, CRT, teclado; login: nota de piano detuned; desktop: room tone; menu: drone/piano/fita.
- **Pipeline P0:** `tools/gen_chapter1_music_v2.py`/`tools/gen_*.py` → WAV 48 kHz stereo → `/c/yt-dlp/ffmpeg -i in.wav -c:a libvorbis -q:a 5 out.ogg`. `numpy` existe; `scipy`/`soundfile` não. Faça P0 inteiro antes de extrair sample de Outlast/IMSCARED (ferramentas não instaladas).

---

## 8. Milestones

Cada milestone termina com: rodar, corrigir, screenshots em 1280×720/1920×1080/2560×1080, `BUILD_LOG.md`, commit na branch.

### UI0 — Base (1–2 dias)

- Branch, backup, tema/tokens, migração de containers, safe area, cena de teste.
- **Aceite:** `--headless --editor --quit` exit 0; screenshot de uma tela vazia em 3 resoluções; sem erro de parse.

### UI1 — Title (2–3 dias)

- `Title.tscn`, fundo 3D, menu, aviso, opções, créditos, sair, continuar.
- **Aceite:** `NOVO JOGO` → frame; `CONTINUAR` desabilitado sem save; foco/teclado/mouse; sem strings legadas; screenshot.

### UI2 — Boot/Login (2–3 dias)

- `BootSequence`, `Login`, `SubViewport`, sequência KALI→ERIS, skip, `boot_seen`.
- **Aceite:** 12–18 s na primeira vez; 1,5 s depois; `BEM-VINDA, ERIS`; `LEIA-ME` abre; screenshot de POST/login/desktop.

### UI3 — Desktop (2–3 dias)

- `Desktop.tscn`, ícones, janelas, LEIA-ME, FITAS, SISTEMA, LIXEIRA, DESLIGAR; remover “— Kali”.
- **Aceite:** ícones 64/labels 14; janela arrasta/fecha; FITA_02 bloqueada; FITA_03 GRAVANDO; screenshot.

### UI4 — HUD/Pausa/Notas (2–4 dias)

- HUD, pausa, notas, keypad, mapa, escolha; type sizes; focus; contrast.
- **Aceite:** 18 px corpo; REC com ponto; pausa 220 px; nota em papel; screenshots.

### M0-AI — IA mínima e HideSpot (2–4 dias) — **pré-requisito de M**

> Pode rodar depois da UI4; a mecânica de respiração (`C`) **não** funciona sem `HideSpot`, e mic/rewind não reagem sem os sinais do `ThreatDirector`.

- A build canônica **não tem IA**; as perseguições são scripted. Para as mecânicas de mic/respiração/rewind reagirem, criar um mínimo:
  - `HideSpot` (`Area3D`; `E` entra/sai, `C` segura a respiração; câmera entra no esconderijo; `hearing_multiplier = 0.3`).
  - `ElePresence` FSM `DORMANT → STALK → CHASE → RETREAT`, com audição 16 m, visão 22 m/60°, `NavigationAgent3D` + fallback direto. Sem combate.
  - `ThreatDirector` emite `heard_noise(position, loudness)` e `saw_player`; as mecânicas consomem esses sinais.
- **Fallback:** se a IA atrasar, as reações são gatilhos scripted por sala (o build não pode ficar bloqueado). Registrar no `BUILD_LOG.md`.
- **Aceite:** uma sala de teste com `HideSpot` e um `ElePresence` que investiga ruído; sem crash; `C` reduz a audição; `Q`/`R` geram ruído.

### M — Mecânicas (3–5 dias)

- Foco, mic, respiração, rewind; bateria; tutorial; flags.
- **Aceite:** cada uma funciona sem bloquear; rewind não faz rollback; respiração com `C`; screenshots.

### A — Áudio (3–6 dias)

- P0/P1; 48 kHz stereo; loops; boot; menu; mix.
- **Aceite:** sem 22 kHz mono; loop sem clique; `title`/`boot`/`login` audíveis; LUFS; screenshot de espectro/medição.

### QA — Regressão (2–3 dias)

- `--smoke`, `--flow`, greps, 3 resoluções, fluxo completo, puzzles, finais, save/continue.
- **Aceite:** todos os critérios da seção 9.

---

## 9. Critérios de aceite

1. O jogo abre no **Title**, não no desktop; `NOVO JOGO` leva ao frame/boot/login.
2. O boot dura 12–18 s e mostra POST, splash, `USER: KALI` falhando, `USER: ERIS`, `BEM-VINDA, ERIS`.
3. O desktop tem ícones 64 px, labels 14 px, janelas com title bar e taskbar; LEIA-ME sem “— Kali”.
4. O HUD tem corpo ≥18 px, contraste ≥4.5:1, REC com ponto, bateria em segmentos, prompt e legendas.
5. A pausa tem 220 px, botões 18 px, foco visível e confirmação ao fechar a fita.
6. Nenhuma tela principal usa posições absolutas; reflui em 720p/1080p/21:9.
7. Nenhuma string `FITA 04`/`FITA_04`, `MORTES`, `SEED %` ou `— Kali` no runtime. O título exibido é `DREAMMAZE`; `SETOR 04` fica como lore até decisão do usuário (ver §13).
8. As quatro mecânicas são opcionais, têm prompt/som/feedback e não bloqueiam puzzle.
9. Rewind: ring buffer 8 s/10 fps/480×270; mundo continua; sem rollback; captura = checkpoint; sem “deaths” na UI.
10. Áudio: 48 kHz stereo OGG; loops sem clique; P0 completo; sem faixa completa de terceiros.
11. A Fita 01 continua jogável do início ao fim; os puzzles `0712`, `PERDICAO`, `PIEDADE2004`, `31425`, `C→A→B`, velas e slots passam.
12. Save/continue funciona; não re-assiste à Fita 01; não duplica itens.
13. Screenshots em 1280×720, 1920×1080 e 2560×1080; nenhum texto cortado; foco visível.
14. `--smoke` imprime `[SMOKE] locations ok` e `[SMOKE] UI ok`; `--flow` percorre tudo ou, se ainda não existir, o teste manual documentado passa.
15. `BUILD_REPORT.md` honesto: o que funciona, o que é placeholder, o que não funciona.

---

## 10. Comandos

```bash
GODOT="C:/Users/lucas/tools/godot/4.7.2/Godot_v4.7.2-stable_win64_console.exe"
GODOT_WIN="C:/Users/lucas/tools/godot/4.7.2/Godot_v4.7.2-stable_win64.exe"
PROJ="C:/Users/lucas/Documents/Projetos programação/DreamMazeCarlito"

# importar/registrar class_name e fontes
"$GODOT" --headless --editor --path "$PROJ" --quit

# smoke atual
"$GODOT" --headless --path "$PROJ" --quit-after 900 -- --smoke

# fluxo completo (criar se não existir)
"$GODOT" --headless --path "$PROJ" --quit-after 3000 -- --flow

# screenshots (a pasta precisa existir)
mkdir -p "$PROJ/shots/ui_title_1280"
"$GODOT_WIN" --path "$PROJ" --resolution 1280x720 --write-movie "$PROJ/shots/ui_title_1280/f.png" --fixed-fps 12 --quit-after 60 -- --ui=title

# abrir para teste manual
"$GODOT_WIN" --path "$PROJ"
```

**Flags atuais:** `--loc=`, `--ui=`, `--smoke`, `--devlight`, `--topdown`, `--noprops`, `--look=`, `--openlift`, `--showhands`. Adicionar `--ui=title`, `--ui=boot`, `--ui=login` para QA.

**Nota:** `--headless` não renderiza; use `--write-movie` para pixels. `--quit-after` conta frames. `--script` não carrega autoloads; prefira cenas/flags.

---

## 11. Gate de strings

Rodar antes de cada commit:

```bash
cd "$PROJ"
! grep -RInE "FITA[ _]04|MORTES|SEED %|— Kali" scripts scenes ui --exclude-dir=_legacy
```

Se retornar algo, corrigir antes de seguir. `docs/` pode conter histórico; o gate é no runtime (`scripts/`, `scenes/`, `ui/`).

---

## 12. Não tocar

- `scripts/asfitas/world_builder.gd` — geometria das salas; só ajustar se a UI exigir um ponto de interação.
- `scripts/player.gd` — movimento/câmera/bateria; só adicionar as mecânicas novas, sem reescrever o controller.
- `scripts/game.gd` — save/flags; **exceção:** estender `_setup_input()` para aceitar eventos de mouse (`MOUSE_BUTTON_RIGHT`, `MOUSE_BUTTON_WHEEL_UP`, `MOUSE_BUTTON_WHEEL_DOWN` via `InputEventMouseButton`) sem mudar as ações existentes; mapeamentos-alvo `hold_breath=KEY_C`, `mic=KEY_Q`, `rewind=KEY_R`. A roda chega como *press+release no mesmo frame*: trate o zoom em `_unhandled_input(event)` com `event.is_action_pressed("zoom_in"/"zoom_out")`, **nunca por polling**; o RMB (hold) pode usar `Input.is_action_pressed`. Adicionar `settings.frame_rule` e `settings.mechanic_*` (default `true`). Também remover a exibição/incremento de `deaths`, sem quebrar saves antigos.
- `scripts/asfitas_main.gd` — lógica de puzzles, salas e finais; só o fluxo de cenas e os ganchos de UI.
- `scripts/audio_director.gd` — manter a API `play/stop/set_volume`.
- `scenes/asfitas.tscn` — root; adicionar o Title como nova cena/fluxo, não substituir a cena de jogo.
- Site `Sites/RegressaoAMedia` — fora do escopo.

---

## 13. Decisões pendentes (`[PROPOSTA]`)

Implementar com fallback e registrar no `BUILD_LOG.md`; o usuário confirma depois:

1. **Senha do login:** `0313`; `USER: KALI` falha, `USER: ERIS` entra.
2. **Nome do SO:** `KALI-OS` (já usado no desktop atual).
3. **Quatro mecânicas:** foco, microfone, respiração, rewind.
4. **Jericó:** nome próprio separado (C-11) vs. apelido de Oribela; o roteiro atual usa pessoa separada. Não mudar sem o usuário.
5. **Áudio:** trilha original + foley/ambiência extraídos de Outlast/IMSCARED para uso privado; se o usuário preferir 100% original, não extrair.
6. **Regra da moldura:** “não olhe para trás”/silhueta/bateria/tampa é `[PROPOSTA]`; se cortada, o Frame continua com a silhueta ambiental.
7. **Sunny Dantas:** a terceira entrega é `[PROPOSTA]`; o canon fixo é Jericó + Oribela.
8. **`SETOR 04`:** fica como lore do RAM em mapas/prologue até decisão do usuário; não remover sem confirmação.

---

## 14. Definição de pronto

Um jogador abre o jogo, vê o Title, escolhe `NOVO JOGO`, assiste ao laptop ligar e à Eris logar, lê o LEIA-ME, abre a Fita 01, joga o Capítulo 1 inteiro com o HUD/pausa/notas novos, usa (ou ignora) as quatro mecânicas, ouve a trilha nova, escolhe um dos dois finais e volta ao desktop com a Fita 02 — sem erro de parse, sem texto cortado, sem string legada, com screenshots e `BUILD_REPORT.md`.

---

# ANEXO A — CANON LOCK (verbatim)

**LEIA-ME (6.0), sem assinatura “— Kali”:**

> Eris,
>
> Só você teria o acesso pra ler isso então... Você estar aqui e ler isso é porque deu muita merda, não é? Não vou me precipitar e pensar que você veio parar aqui. Então vou ser rápido.
>
> Basicamente, eu achei duas fitas aqui. Uma do Carlito e uma da Oribela. Não sei se você já sabe sobre mas Carlito era uma pessoa que eu achei uns vídeos a um tempo atrás. Tava tudo no server da base. Os da Oribela também. Provavelmente se você já saiu você já leu mas ok ta bom. Enfim, tem fitas.
>
> Eu vou sair do 4 andar e tentar concluir uma teoria minha. Vou deixar uma câmera no peito gravando minha visão e deixar aqui a gravação. Se der bosta então você vai ver o porquê.

**Voz / “Ele” (não corrigir a sintaxe):**

- “Não olhe. Prossiga.”
- “Você trilhou um caminho cosmicamente perfeito.”
- “As pessoas que você sacrificou foram de grande ajuda.”
- “Mas creio que você guarda certo remorso, não é?”
- “Pensei que teria algo a dizer dessa vez.”
- “Não há nada atrás de você. Prossiga.”
- “Você serviu um bom trabalho.” — **manter o erro**.
- “Seu fim servindo a um grande propósito será de grande ajuda.”
- “Obrigado pelo seu trabalho, Carlito. Nos vemos em sua crisálida.”
- “Agora eu vou falar.” / “Elas já são minhas.”

**Fatos fixos:** Carlito 34, guia, três entregas (Jericó C-11, Oribela C-12, Sunny [PROPOSTA]); 45 dias por cabeça, 135; Glados assina o bilhete; FITA_03 é a câmera no peito do Kali, `GRAVANDO`, **sem senha**, fecha no Cap. 3; o “Ele” C-01 é [PROPOSTA]; não há combate; não há game over tradicional.

# ANEXO B — TABELA DE PUZZLES

| Puzzle | Pista | Solução | Recompensa |
|---|---|---|---|
| Gaveta | calendário 12/07 (DD/MM) | `0712` (MMDD) | caderno, grampo, fita 02 |
| Porta do Arquivo | missal: 3ª palavra | `PERDICAO` | abre o Arquivo |
| Caixa 13 | caderno + chave de fenda da Capela | selo + chave | chave do armário, fusível 3, recibo |
| Armário | chave da caixa 13 | abrir | fusível 1, foto, fita |
| Laptop | `POEOERR` + `AGALEON` + Vigenère + `2004` | `linus` / `PIEDADE2004` | ficha C-13, diagrama |
| Velas | cartão de hino + mural | Agaleon → Piedade → Perdição | chave de fenda |
| Caixa de música | partitura + móbile | `3-1-4-2-5` | fusível 2, cassete |
| Fusíveis | Escritório, Arquivo, Enfermaria | 3 fusíveis | energia |
| Válvulas | laptop/manômetros | `C → A → B` | elevador de carga |
| “Quarto?” | foto + diário + ficha | `MEU`=câmera/chave; `DELES`=foto; `NÃO É MEU`=recibo/grampo | parede, final |

**Anti-brute-force (por lock, não uniforme):** keypad = 3 erros / 60 s; laptop = 3 tentativas / 30 s; caixa de música = 10 s; fechadura de letras = 3 erros; slots de memória aproximam o “Ele”. O “Ele se aproxima” só acontece se o `ThreatDirector`/IA existir; se a sala ainda for scripted, use stinger/estática e um passo de som. Nenhum puzzle bloqueia permanentemente a Fita 01.
