# LOTE 1 — bugs objetivos e UI/feedback visual

Clone: `C:/dm-work/dm-lote1` · branch `lote1-fixes` · base `5f4161c`
Save real **não tocado**: `C:/Users/lucas/AppData/Roaming/Godot/app_userdata/DreamMaze/dreammaze_save.json`
sha256 começa em `869370ec6c06f78e` (conferido antes/depois). Testes rodaram com
`APPDATA=C:/dm-work/appdata-lote1` e save de teste `save-b722.json` restaurado
ao fim. Godot sempre sob `mkdir C:/dm-work/godot-test.lock` (loop 5 s) + `rmdir`.

## Feito

1. **Enfermaria — saída errada.** `_build_nursery` deixou de usar `_shell` e
   passou a construir a casca com **dois vãos reais**: saída sul para o
   labirinto (porta + prompt `VOLTAR AO LABIRINTO`) e abertura leste para a
   Sala de Máquinas (`IR À SALA DE MÁQUINAS`), com lintel e batentes. O gate de
   progressão existente (`music_box_open`) continua valendo para as máquinas.
2. **Andar B2 em todas as salas — fonte única.** `Game.floor_for_location` virou
   a autoridade (inclui `floor_0..floor_11`), com `Game.current_floor()` para
   exibição e `Game.sync_floor(loc)` como único ponto de escrita do cache em
   `_load_location`. Mapa, painel do elevador e HUD passaram a ler o local, não
   `run.floor`; `Game.floor_label()` unifica `B2`/`01`/`04`. O HUD ganhou o
   campo `ANDAR xx` no rodapé (antes não mostrava andar nenhum).
3. **Mapa em Tab.** `game.gd` (action `map`), `asfitas_main`, `map_ui` e textos
   de HUD/mapa trocados para `KEY_TAB`/`TAB MAPA`. O `_input` do Main consome
   Tab **sempre** em `mode == "game"`, antes do foco da UI; o `map_ui` só fecha
   por ESC para não consumir o mesmo evento duas vezes.
4. **Agachar não atrai o inimigo.** `player.gd` zera `noise_level` ao agachar,
   não emite `hear_noise`/`emit_noise` nesse estado e mantém o passo local mais
   baixo (`-35 dB`, pitch 0,92, cadência maior). Correr fica desabilitado
   enquanto agachado.
5. **Papel fora da mesa.** `notepads`, `clipboard` e a folha de `_desk_paper`
   foram movidos para dentro do tampo (x ±0,95 / z −0,75..0,15) e a folha
   passou a 1,5 mm acima do tampo, fora do mouse pad.
6. **Keypad.** O painel 3D do elevador trocou as 12 caixas de `_mat_metal`
   (metálico sem reflexo = blocos pretos) por teclas plásticas com número
   (`Label3D`), moldura de visor, tela verde emissiva e uma luz curta de
   leitura. A foto de keypad da Vinish foi removida da face para não duplicar
   teclado. O modal 2D (`lock_ui`) já estava legível: 12 teclas, sem overlay.
7. **Pause.** `pause_ui` foi redesenhado: cartão central com slot simétrico
   (não desloca ao abrir configurações), título/subtítulo/metadados, três ações
   verticais, foco âmbar com barra lateral, rodapé de atalhos e fundo em
   vinheta radial em vez de preto chapado. Sem cortes em 1280×720.
8. **Armário.** `_metal_cabinet` e `HideSpot` (o armário do escritório) ganharam
   aço com textura PBR, rodapé recuado, duas portas com almofada em relevo,
   venezianas, dobradiças cilíndricas, puxador em barra com afastadores, fecho
   e etiqueta. Luz de preenchimento curta no escritório e no esconderijo.
9. **Retângulos pretos / monolito.** `_dark_silhouette` deixou de ser
   `UNSHADED` (era um buraco chapado) e os vultos do labirinto, arquivo,
   capela e enfermaria viraram figuras humanoides com cabeça, ombros, torso,
   braços e pernas (`_figure_silhouette`), com rim light curto.

## Evidência (execução real, 08/12/2026)

- `--editor --quit` → **RC 0**, 0 `SCRIPT ERROR`.
- `--smoke --loc=enfermaria` → **0** (`[SMOKE] locations/AI/rewind/UI ok`).
- `--flow` → **0** (`[FLOW] ok`).
- `--loc=enfermaria --doors-test` → **0** (`total=2 passed=2`); no labirinto,
  `total=6 passed=6` (execução anterior, mesma árvore de portas).
- `--loc=corredor --call-test` → **0**; `--pad-test` → **0**.
- `--pause-test` → **0** (`opened=true modal=true paused=true`, fecha limpo).
- `--loc=escritorio --noise-test` → **0** (`walk=0.53 crouch=0.00`).
- `--loc=escritorio --map-open` → `layer=1 player_floor=1` (também 4 e 6 em
  Enfermaria/Máquinas), com `run.floor` podendo estar velho.
- Gate de strings `DREAMMAZE|FITA[ _]04|MORTES|SEED %|— Kali` em
  `scripts/ scenes/ ui/ project.godot` → **exit 1** (0 matches).
- `git diff --check` → **0**.
- Capturas analisadas (1280×720, `--write-movie`, lock):
  `C:/dm-work/shots/{pad,pause,hide,desk,shadow,mdoor,hud_esc,cab,keypad2d}.png`.
  - pad: 12 teclas legíveis, tela verde "3", **sem blocos pretos**.
  - pause: centralizado, sem clipping, foco âmbar claro, fundo em vinheta.
  - hide/cab: portas, puxador, dobradiças, rodapé e etiqueta visíveis.
  - desk: papéis e notepads inteiros sobre o tampo.
  - shadow: silhueta com cabeça/ombros/torso/pernas (não mais retângulo).
  - mdoor: porta leste com moldura e placa "SALA DE MÁQUINAS" + prompt.
  - hud_esc: `ANDAR 01 ... TAB MAPA`.

## Pendências / decisões

- **Volta Enfermaria → Máquinas:** a porta leste é gateada por
  `music_box_open` (regra pré-existente em `_door_use`). Depois de abrir a
  caixa, ela funciona. Não inventei um caminho de retorno alternativo.
- **Monolito:** a silhueta tem contorno humano, mas ainda é muito escura sob a
  luz do labirinto; um rim light mais forte muda a atmosfera. Falta decisão de
  arte (quanto revelar).
- **Armário:** lê como mobiliário, porém ainda é low-poly de caixa; melhoraria
  com bisel/chanfro real, não com mais tiras.
- **`tests/test_ui_layout.gd`** estourou 240 s em duas tentativas (headless).
  Não é um dos critérios do lote; não confirmei regressão nem causa.
- **`--maze-test`** não foi executado (histórico de exit 124).
- Captura da porta leste sem `--devlight` ficou escura; a evidência acima usa
  `--devlight` só para leitura.

## Arquivos alterados

`scripts/game.gd`, `scripts/hud.gd`, `scripts/player.gd`,
`scripts/asfitas_main.gd`, `scripts/asfitas/world_builder.gd`,
`scripts/asfitas/lock_ui.gd` (análise; sem alteração), `scripts/asfitas/pause_ui.gd`,
`scripts/asfitas/map_ui.gd`, `scripts/asfitas/floor_panel.gd`,
`scripts/asfitas/hide_spot.gd`, `LOTE1-REPORT.md`.

## Hunks em `asfitas_main.gd` (compartilhado)

1. textos `TAB MAPA` em `_ready` e `_hud_on`;
2. `_hud_on` chama `hud.set_floor`;
3. `_load_location` usa `Game.sync_floor` + `hud.set_floor`;
4. `_input`: `KEY_M` → `KEY_TAB` (consome sempre em jogo);
5. `_run_doors_test`: total esperado por sala (6 labirinto / 2 enfermaria);
6. `_run_noise_test` + flag `--noise-test`;
7. `_apply_debug_look`: casos `pad`, `shadow`, `hide`, `machines_door`;
8. `_debug_open_ui`: caso `pause`.
