# LOTE 3 — entrega

**Projeto:** DreamMaze (Godot 4.7.2, PT-BR)
**Clone isolado:** `C:/dm-work/dm-lote3`
**Branch:** `lote3-fixes`
**Base:** `5f4161c`
**Commit de código:** `ed96ff4`
**Commit do relatório:** HEAD (este commit)
**Data:** 2026-12-08

Escopo entregue sem depender das decisões pendentes. O que depende de asset,
ID externo ou hardware está declarado em **Bloqueios** e **Decisões**.

## Resumo

- Microfone real atrás do toggle `Q`, com captura por `AudioEffectCapture`,
  ruído para o `ThreatDirector`, fallback silencioso e teste por flag.
- Silhueta procedural do drifter como base, com hook de GLB; nenhum asset
  Source 2/Valve foi copiado ou usado.
- IA com patrulha, escuta, investigação, perseguição com raycast de linha de
  visão, grade A* amostrada do quarto, busca, recuo e captura configurável
  (`scare` por padrão, `kill` opcional).
- Eventos de roteiro determinísticos por local/objetivo em JSON; o spawn do
  escritório deixou de ser hardcoded no `asfitas_main.gd`.
- Armário oco com porta animada e câmera em primeira pessoa sem clipping
  numérico (`near` 0,014, colisão desligada, entrada/saída suaves).
- Discord Rich Presence atrás de toggle, lendo `DISCORD_APP_ID`; sem ID ou sem
  transporte é no-op documentado. Nenhum Application ID foi inventado.

## Feito

### 1. Microfone real

- `project.godot`: `audio/driver/enable_input=true`.
- `scripts/asfitas/mic_monitor.gd` (`MicMonitor`):
  - cria o bus `MicCapture` em runtime, mudo a -80 dB para não realimentar;
  - `AudioStreamMicrophone` + `AudioEffectCapture` no bus;
  - RMS -> dB -> loudness 0..1,5 (curva quadrática), emitindo
    `ThreatDirector.emit_noise` no máximo a cada 0,12 s;
  - toggle pelo `player.mic_changed` (tecla `Q`); começa desligado;
  - fallback `no_device`: não abre captura, não emite ruído, avisa o HUD;
  - flags de teste: `--mic-fake=<0..1.5>`, `--mic-fake`, `--mic-no-device`,
    `--mic-on`;
  - `status()`, `debug_set_level()`, `simulate_no_device()` para QA.
- `scripts/player.gd`: removido o ruído fixo de 0,55 ao ligar o mic; agora só
  o `MicMonitor` transforma áudio em ruído.
- `scripts/asfitas_main.gd`: `MicMonitor` instanciado, `state_changed` ligado
  ao HUD/notify, `mic.setup` antes de conectar o sinal do player.

### 2. Silhueta do drifter

- `scripts/asfitas/ele_presence.gd`: silhueta procedural (tronco, casaco
  esfarrapado, ombros, braços longos com pivô, pernas, cabeça e dois olhos
  emissivos), animação de respiração/balanço.
- Hook de asset: `user://enemy/drifter.glb` ou
  `res://assets/enemy/drifter.glb`; se existir, substitui o placeholder e
  registra `asset_source`. Nenhum GLB foi fornecido, então o placeholder é o
  resultado atual.
- Nenhum arquivo de `assets_sourced/` foi adicionado ou copiado.

### 3. IA do Ele

- Estados: `DORMANT`, `PATROL`, `INVESTIGATE`, `STALK`, `CHASE`, `SEARCH`,
  `RETREAT`, `CATCH` (o `STALK` legado continua existindo para o smoke).
- Percepção: cone de visão (`vision_fov_deg`), alcance, raycast na camada 1
  (paredes) para linha de visão; escuta pelo `ThreatDirector` com
  `hearing_multiplier` do jogador.
- Navegação: `scripts/asfitas/nav_grid.gd` (`DrifterNavGrid`) constrói
  `AStarGrid2D` amostrando o espaço físico com formas; fallback de movimento
  direto se a grade não puder ser construída.
- Patrulha determinística por waypoints amostrados da grade (sem RNG).
- Captura: `catch_mode = "scare"` por padrão (tremor de câmera + sting), com
  `"kill"` configurável; cooldown de 6 s para não repetir o susto em loop.
- Configuração total via `configure({...})`; números no dicionário `config`.

### 4. Eventos por roteiro

- `data/story_events.json` + `scripts/asfitas/story_events.gd`
  (`StoryEvents`): tabela declarativa com `id`, `location`,
  `objective_contains`, `action`, `once`, `enabled`, `payload`.
- Ações suportadas: `enemy_spawn`, `enemy_activate`, `enemy_dormant`,
  `enemy_teleport`, `noise`, `subtitle`, `flag`, `clear_enemy`.
- `asfitas_main.gd` registra handlers; o spawn do escritório agora vem da
  tabela (`escritorio_presenca`), não de código hardcoded.
- `validate()` rejeita id duplicado, ação desconhecida e gatilho sem local ou
  objetivo. O exemplo por objetivo (`exemplo_objetivo_armario`) está
  desabilitado de propósito até o roteiro definir o pacing.

### 5. Armário em primeira pessoa

- `scripts/asfitas/hide_spot.gd`: corpo oco em painéis (fundo, laterais, teto,
  piso), material com `cull_mode = CULL_DISABLED` para as faces internas,
  luz interna mínima, porta com pivô/dobradiça, frestas e puxador.
- Entrada: porta abre, câmera desliza 0,42 s até o interior, `camera.near`
  desce para 0,014, colisão do player é desligada; saída inverte.
- `player.gd`: `hidden` continua imediato (smoke/hearing dependem disso) e o
  deslocamento é só visual; `E` durante a entrada aborta a transição.
- Corrigido o ponto de saída: o destino original ficava atrás do armário (+z),
  atravessando o fundo/parede; agora fica à frente da porta (-z), dentro do
  escritório. A posição não foi validada visualmente; o teste cobre
  distância/estado, não colisão com mesa/props.

### 6. Discord Rich Presence

- `scripts/asfitas/discord_presence.gd`: toggle por `DREAMMAZE_DISCORD=1` ou
  `--discord` (padrão desligado); lê `DISCORD_APP_ID` do ambiente.
- Sem ID: status `no_app_id`, log único, no-op.
- Com ID mas sem GDExtension: status `no_transport`, no-op documentado.
- Com singleton compatível (`DiscordRPC`/`DiscordSDK`/`discord_rpc`/`Discord`):
  chama `initialize(app_id)`/`set_activity(dict)`.
- Nenhum ID, token ou IPC caseiro foi inventado.

### 7. Integração em `asfitas_main.gd` (hunções mínimos)

1. 3 `preload`s novos (`MIC_SCRIPT`, `STORY_SCRIPT`, `DISCORD_SCRIPT`).
2. 3 vars novas (`mic`, `story`, `discord`).
3. `_ready`: instancia `MicMonitor`, `StoryEvents` e `DiscordPresence` depois
   do `ThreatDirector`; conecta `state_changed` e `event_fired`.
4. `_ensure_player`: `mic.setup(player, threat)` antes de conectar o sinal do
   player; conecta `player.scared`.
5. `_on_mic_changed`: guarda para não anunciar "MICROFONE LIGADO" quando o
   monitor já caiu para `no_device`.
6. `_spawn_ai` reescrito para delegar ao `StoryEvents`; novos
   `_on_story_event`, `_spawn_ele`, `_payload_vec`, `_on_mic_state`,
   `_on_player_scared`.
7. Chamada `_spawn_ai(loc, world.objective)`.
8. `discord.set_activity(...)` no `_load_location` (no-op se desligado).

Aproximadamente 106 linhas alteradas no arquivo compartilhado, sem reformatar
o restante.

## Evidência de teste

| Teste | Comando | Resultado |
|---|---|---|
| Editor (frio) | `godot --headless --editor --path . --quit` | exit **139** (segfault durante o reimport inicial; o critério "editor/load 0" só passou no warm — pendência de estabilidade, não ruído) |
| Editor (warm) | idem, segunda execução | exit **0**, 0 `ERROR:` |
| Runtime Lote 3 | `godot --headless --path . res://tests/lote3_runtime_test.tscn` | exit **0**, `[LOTE3-RT] checks=56 failures=0` |
| Smoke | `godot --headless --path . --fixed-fps 30 --quit-after 900 -- --smoke --loc=corredor` | exit **0**; `[SMOKE] locations ok`, `[SMOKE] AI ok`, `[SMOKE] rewind ok`, `[SMOKE] UI ok` |
| Flow | `... -- --flow` | exit **0**; `[FLOW] title`, `boot`, `desktop`, `game`, `pause`, `[FLOW] ok` |
| Chain | `... -- --chain --loc=escritorio` | exit **0**; `[CHAIN] ok` em start, lockout, calendar, glados note, cabinet gate, drawer 0712, login, missal, archive PERDICAO, candles, archive box, cabinet, music box, freight gate, fuses, valve, freight to quarto, quarto memory, chrysalis, ending choice, tape01 done, `[CHAIN] ok` |
| Save b722 | `godot --headless --path . --script res://tests/test_b722_load.gd` com `APPDATA` isolado | exit **0**; `[B722] ok=true version=2 seed=1796656694 deaths=0 loc=labirinto` |
| Áudio | `test_audio_buses.gd` | exit **0**, `failures=0` |
| UI layout | `test_ui_layout.gd` | exit **0**, 33 controles em 1280/1920/2560, `failures=0` |
| Fontes | `test_theme_fonts.gd` | exit **0** |
| Strings gate | `rg "FITA 04|FITA_04|MORTES|SEED %|— Kali" scripts scenes ui project.godot` (fallback `grep -rEn` se `rg` faltar) | **RC 1** (nenhuma ocorrência no runtime) |
| Strings do lote | grep nos 12 arquivos alterados | **RC 1** (nenhuma ocorrência) |
| Diff check | `git diff --check` nos arquivos do lote | **RC 0** |
| Save real | `sha256sum` antes/depois | `869370ec6c06f78e59f6f6e0eba81280d06006a60ff852d9f06dd08c0968d256` **intacto** |
| b722 origem/cópia | `sha256sum` antes/depois | `b72253aaaed64cd5662e63be09b4b7e9d898adc7707a29a24aa90b53b000fbf5` **idêntico** |

Observações de execução:

- O primeiro `--editor --quit` com cache frio deu segfault **depois** do
  reimport; a segunda execução (warm) passou com exit 0 e zero erros. Não foi
  determinado se o segfault é do projeto ou do fechamento do editor nessa
  versão; ele não se repetiu. Não considero o critério "editor/load 0" limpo
  na primeira execução: a evidência de load é o warm.
- A execução `--chain` sem `--loc` terminou com exit 0 sem imprimir nenhum
  `[CHAIN]`, então foi descartada; apenas `--chain --loc=escritorio` conta como
  evidência.
- Os `.import` reescritos pelo editor foram restaurados com
  `git checkout HEAD --` antes do commit. Nenhum artefato de importação entrou
  no commit. O `git diff --check` global emite avisos de CRLF/LF em `.import`;
  nos arquivos do lote o RC foi 0.
- `test_audio_buses` vê apenas os 8 buses do layout; `MicCapture` é criado em
  runtime pelo `MicMonitor` e não aparece nesse teste de script.
- Warnings de `ObjectDB`/`resources still in use at exit` aparecem nos testes
  headless; são ruído de encerramento, não falha dos checks.

## Decisões pendentes — defaults [PROPOSTA]

| Tema | Default adotado | O que falta |
|---|---|---|
| O Ele mata ou só assusta? | **Só assusta** (`catch_mode = "scare"`); `"kill"` é opção de config | Decisão narrativa final |
| Asset do drifter | **Placeholder procedural** + hook `user://enemy/drifter.glb` / `res://assets/enemy/drifter.glb` | Fornecer GLB com licença |
| Discord Application ID | Lido de `DISCORD_APP_ID`; sem ID = no-op | Criar/app ID e definir transporte (GDExtension) |
| Permissão de microfone | `enable_input=true`, captura só após `Q`, fallback `no_device` | Teste em hardware/Windows real e decisão sobre prompt |

## Bloqueios e limitações

- **Microfone real:** nenhum teste com hardware, permissão do Windows ou voz
  real. Só matemática, flag fake e fallback sem dispositivo.
- **VRR:** não testado, como combinado.
- **Clipping do armário:** validado numericamente (`near`, colisão, posições);
  não houve captura visual em tela.
- **IA em sala real:** grade A* e raycast foram exercitados em runtime vazio e
  em lógica; não houve perseguição longa numa sala mobiliada.
- **Objetivo:** `StoryEvents` avalia objetivo no carregamento da localização;
  mudanças de objetivo que não recarregam sala não são empurradas para a
  tabela. O exemplo por objetivo está desabilitado.
- **Discord:** sem GDExtension/ID, permanece no-op; não há IPC próprio.
- **Editor frio:** segfault único na primeira importação (exit 139); warm 0.
- **`driver/enable_input=true`:** pode fazer o Windows pedir permissão de
  microfone na inicialização do áudio, mesmo com o mic lógico desligado.
- **Ordem do efeito de captura:** o `AudioEffectCapture` fica no bus
  `MicCapture`, que está mudo a -80 dB. Em Godot o volume do bus é aplicado
  depois dos efeitos, então o RMS deve chegar; isso não foi validado com
  hardware real.
- **Patrulha:** o Ele nasce `DORMANT`; a patrulha só começa depois de ruído,
  visão ou evento `enemy_activate`. O spawn da tabela não ativa sozinho.

## Mudanças de comportamento declaradas

- Ligar o mic (`Q`) não emite mais um ruído fixo de 0,55; o ruído vem do nível
  captado (ou é silencioso no fallback).
- O ponto de saída do armário passou de `+z` (atrás/atravessando a parede)
  para `-z` (à frente da porta), dentro do escritório.
- O armário deixou de ser uma caixa sólida e passou a ser oco, com porta
  animada; a entrada leva ~0,6 s.
- Spawn do escritório agora é um evento `once: false` da tabela; reentrar na
  sala recria o casal armário/Ele como antes.
- Susto do Ele toca `chase` + `creature_breath` e aplica tremor de câmera; não
  mata por padrão.
- `asfitas_main.gd` ganhou três nós novos no `_ready`; o restante do arquivo
  não foi reformatado.

## Arquivos do lote

- `project.godot`
- `scripts/player.gd`
- `scripts/asfitas_main.gd`
- `scripts/asfitas/ele_presence.gd`
- `scripts/asfitas/hide_spot.gd`
- `scripts/asfitas/mic_monitor.gd` (+ `.uid`)
- `scripts/asfitas/nav_grid.gd` (+ `.uid`)
- `scripts/asfitas/story_events.gd` (+ `.uid`)
- `scripts/asfitas/discord_presence.gd` (+ `.uid`)
- `data/story_events.json`
- `tests/lote3_runtime_test.gd` + `tests/lote3_runtime_test.tscn`
- `tests/test_b722_load.gd` (+ `.uid`)
- `LOTE3-REPORT.md` (este arquivo)

## Commit

- Código: `ed96ff4` — `feat(lote3): mic real, IA do Ele, eventos de roteiro, armario e Discord opt-in`
- Relatório: HEAD deste commit.
