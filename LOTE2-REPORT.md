# LOTE2-REPORT — progressão linear, andar por sala e portas móveis

**Clone:** `C:/dm-work/dm-lote2` · **Branch:** `lote2-fixes` · **Base:** `5f4161c`
**Commit de código:** `54045be` — `feat(lote2): progressao linear, andar por sala e portas moveis`
**Data:** 2026-12-08 · **Jogo fechado; nenhum push.**

## 1. Feito

### 1.1 Progressão linear por história (não por sala)
- `Game.story_order()` lê `story_order` de `data/labyrinth_layout.json`; fallback em
  `STORY_FALLBACK`. A ordem default é exatamente a **[PROPOSTA]**:
  `corredor → escritorio → achados → arquivo → enfermaria → capela → maquinas → quarto → crisalida`.
- Cada passo fecha por uma flag já existente (`STORY_DONE_FLAGS`):
  `map_taken`, `office_note_read`, `drawer_open`, `archive_box_open`,
  `music_box_open`, `candles_done`, `valves_done`, `memory_done`, `tape01_done`.
- `Game.story_step()`, `current_story_room()`, `story_objective()`,
  `story_progress_text()` e `room_gate_reason()` são a API única. O HUD mostra
  `ETAPA/OBJETIVO` da história, inclusive no labirinto/corredor.
- Gates: `_door_use` (mundo) e `goto_location`/`_floor_gate_reason` (Main)
  recusam salas futuras com a mensagem do próximo passo. `story_bypass` só é
  ligado pelos modos de QA (`--smoke`, `--chain`, `--travel-test`, etc.).
- **Ajuste de coerência da [PROPOSTA]:** como o Arquivo vem antes da Capela,
  a chave de fenda e a palavra PERDICAO passaram para a gaveta dos Achados
  (o caderno já citava a oração). Assim a caixa 13 e a porta do Arquivo são
  abríveis no passo 3; o missal da Capela continua como confirmação/lore e a
  rota do labirinto continua válida. O `--chain` continua passando.
- O `Game.save_game()` grava `story_step` para diagnóstico; o passo é sempre
  derivado das flags (não há estado paralelo).

### 1.2 Andar por sala — fonte única
- `Game.FLOOR_LOCATIONS` é a única tabela andar→sala; `Game.ROOM_NAMES` dá o
  nome de exibição e `rooms_for()` é derivado dela. A tabela duplicada
  `ROOM_FLOORS` foi removida.
- `Game.set_location(loc)` grava a location e deriva `run["floor"]`; `_load_location`
  deixou de mexer em `run["floor"]` por conta. `map_ui.open()` e `floor_panel.open()`
  usam a mesma fonte.
- HUD: `ANDAR n · <sala>` (ou `NÍVEL -2 · LABIRINTO`).
- `floor_panel`: cada parada com sala mostra `número` + nome curto na segunda
  linha (B2 LABIRINTO, 00 CORREDOR, 01 ESCRITÓRIO, 02 ACHADOS, 03 ARQUIVO,
  04 ENFERMARIA, 05 CAPELA, 06 MÁQUINAS, 07 ANDAR 7, 09 QUARTO?, 10 CRISÁLIDA).
- `map_ui`: a renumeração 3/4/5 do PNG deixou de ser hardcoded; usa
  `Game.floor_for_location("capela"/"arquivo"/"enfermaria")`. O `num` do
  `labyrinth_layout.json` foi alinhado (arquivo 3, enfermaria 4, capela 5).

### 1.3 Portas móveis
- `data/labyrinth_layout.json` ganhou `door_slots` (3 slots por sala, todos em
  células de corredor alcançáveis — verificado por BFS) e `door_rule:
  "rotate_on_exit"`.
- `Game.door_slots/door_slot_index/door_slot/rotate_room_door`: estado em
  `run["door_state"][sala] = {index, exits}`, seed em `run["door_seed"]`.
  Hash aritmético próprio (LCG) determinístico; nunca repete o slot atual.
- `world_builder._build_maze` sela **todos** os slots candidatos e abre só o
  ativo antes de gerar as paredes; o vão antigo volta a ser parede. O vão novo
  recebe a porta e a área `hit_door_*` (6/6 preservadas).
- `goto_location` rotaciona a porta da sala **ao sair** dela. `maze_entry_pose`
  usa o slot ativo, então o jogador entra no labirinto pelo vão novo, nunca
  dentro de parede (slots são centros de célula; BFS cobre todos).
- `map_ui` desenha um marcador vermelho + sigla no slot ativo de cada sala e
  cobre o desenho antigo do PNG quando a porta mudou.
- Limite documentado: elevador de serviço, elevador de carga e parede secreta
  não rotacionam a porta do labirinto; a rotação é do vão de sala do labirinto.

### 1.4 Migração de save
- `SAVE_VERSION = 3`, aceita 2..3. `Game.migrate_run(d)` é pura/idempotente:
  - `floor == -3` → 0 (ou andar da location);
  - `floor == -2` com sala (≠ labirinto) → andar da sala; `-2` no labirinto
    continua `-2` (camada legítima do formato novo, inclusive b722);
  - `elevator_floor == -3` → 0; `door_seed`/`door_state`/`story_step` criados;
  - chaves desconhecidas preservadas.
- `load_run(path := SAVE_PATH)` permite testar o caminho real de disco com save
  sintético; `save_disabled` impede o teste de lógica de escrever no save.
- Save real (`869370ec…`) **nunca foi aberto para escrita**; o b722 foi copiado
  para `APPDATA` isolado e restaurado ao fim.

## 2. Evidências (execução real, sob lock)

```
EDITOR: 0                    # --headless --editor --path . --quit
LOTE2_LOGIC_RESULT fails=0   # 115 checks: andares, migração, load_run, história, portas, BFS
DOORS_TEST total=6 passed=6
DOORS_ROT_TEST rotated=6/6 moved=6/6 at_slot=6/6 persisted=true prompts=6/6
TRAVEL_ALL_TEST ok=true back=true visits=1:ok,2:ok,3:ok,4:ok,5:ok,6:ok,9:ok,10:ok
FLOOR_GATE_TEST blocked3=true blocked6=true blocked9=true blocked10=true
FLOOR_UNLOCK_TEST ok=true
ROOM_LAYER_TEST ok=true
FLOOR_MAP_TEST ok=true floors=15
FLOOR_TEST open=true active=true buttons=15 / closed=true
MAP_TEST before=7 after=0 paper=true
MAP_OPEN active=true layer=-2 player_floor=-2   # --map-open segura aberto; exit 124 é intencional
[SMOKE] locations ok / AI ok / rewind ok / UI ok
[FLOW] ok
[CHAIN] ok
STRINGS_EXIT=1              # gate DREAMMAZE|FITA[ _]04|MORTES|SEED %|— Kali, 0 matches
DIFFCHECK=0
b722 CMP=0                  # b72253aa… restaurado no APPDATA isolado
save real: 869370ec…        # hash inalterado
```

**Capturas (1280×720, `/c/dm-work/lote2-shots/`):**
- `map/f00000029.png`: planta do labirinto, cabeçalho `NÍVEL -2`, 6 marcadores
  nos lugares certos — ESC/1, ACH/2, ARQ/3, ENF/4, CAP/5, MAQ/6.
- `floor/f00000023.png`: 15 botões; nomes de sala nas paradas corretas.
- `hud/f00000005.png`: `ANDAR 1 - ESCRITÓRIO DO DR. LINUS` e
  `OBJETIVO: ESCRITÓRIO: LEIA O BILHETE DE GLADOS`.

## 3. Suposições e decisões

1. A [PROPOSTA] foi adotada literalmente; o único ajuste de conteúdo é a
   realocação de `chave_fenda` + `knows_perdicao` para a gaveta dos Achados,
   necessária para o Arquivo (passo 3) ser concluível antes da Capela.
2. A porta móvel é o vão da sala no **labirinto** (não a porta interna da sala).
   A rotação ocorre somente ao sair por `goto_location`; os elevadores e a
   parede secreta não são portas do labirinto.
3. `door_seed` nasce da seed da run; a sequência é `(seed, sala, nº de saídas)`.
4. `labirinto` permanece no andar `-2` no formato novo; o b722 (labirinto/-2)
   não é remapeado para 0.
5. O PNG do mapa ainda tem o subtítulo queimado `NÍVEL -3`; o cabeçalho
   sobreposto mostra a camada atual. Não editei o asset.
6. O HUD usa o objetivo da história; textos locais de sala continuam existindo
   no `world.objective`, mas não são a fonte do objetivo exibido.

## 4. Pendências / limites

- Não houve caminhada física ponta-a-ponta; a ordem e os gates foram provados
  por teste de lógica, handlers (`--chain`) e viagens (`--travel-test`).
- O `--map-open` segura o mapa aberto de propósito (sem `quit`); exit 124 sob
  `timeout` é esperado e o `MAP_OPEN` saiu correto.
- A pista da partitura da caixa de música (`3-1-4`) continua sem objeto
  interativo no Escritório — lacuna pré-existente, não introduzida aqui.
- O seletor do elevador ainda oferece as 15 paradas históricas; 8/11 seguem
  mortas/recusadas. A tarefa pedia as salas no andar certo, não reduzir o
  painel.
- Capturas só em 1280×720; a captura do painel teve um timeout de visão na
  primeira leitura, repetida com sucesso.

## 5. Hunks por arquivo (para o merge do `asfitas_main.gd` compartilhado)

- `data/labyrinth_layout.json`: `story_order`/`door_rule` no topo; `door_slots`
  em cada uma das 6 salas; `num` de capela/arquivo/enfermaria.
- `scripts/game.gd`: versão 3 e constantes de história; `ROOM_NAMES`/`rooms_for`
  derivado; `set_location`; bloco de história; bloco de portas; `_fresh_run`;
  `load_run(path)`; `migrate_run`; `save_disabled`/`story_step` no save.
- `scripts/asfitas_main.gd`: flags `--doors-rot-test`; bypass de QA; chamada do
  teste; `_load_location` (set_location + HUD/objetivo); `goto_location`
  (gate + rotação); `_run_doors_rot_test`; `_floor_gate_reason` (gate de
  história); gaveta dos Achados (chave de fenda + PERDICAO + texto).
- `scripts/asfitas/world_builder.gd`: gate em `_door_use`; helper
  `_maze_cell_for_door`; selagem/abertura dos slots em `_build_maze`;
  posição ativa no `_door`; `maze_entry_pose` pelo slot ativo.
- `scripts/asfitas/map_ui.gd`: andar do jogador por `floor_for_location`;
  renumeração derivada; marcadores de porta móveis + cobertura do slot antigo.
- `scripts/asfitas/floor_panel.gd`: fonte única do andar atual; nome curto da
  sala no botão; status/tooltip com sala.
- `tests/test_lote2_logic.gd` (+ `.uid`): novo teste de lógica pura.

## 6. Commit

- Código: `54045be`.
- Este relatório é o commit de docs imediatamente seguinte.
