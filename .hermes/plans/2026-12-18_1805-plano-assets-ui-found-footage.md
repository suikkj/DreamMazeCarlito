# Plano de implementação — UI Found Footage v3 + Integração de assets por sala (DreamMaze Cap. 1)

> **Para o Hermes:** executar **uma fase por vez** (subagent-driven-development), com gate de QA
> fechado e aprovação do usuário antes de começar a próxima.

**Data:** 18/12/2026 · **Alvo:** `C:/Users/lucas/Documents/Projetos programação/DreamMazeCarlito`
(branch `ui-v2`, HEAD `9c434bd`) · **Godot 4.7.2** · **Jogo todo em PT-BR**
**Fontes deste plano (lidas em 18/12/2026):**
- `docs/DIRECAO-ARTE-UI-FOUND-FOOTAGE-2026-12-18.md` (v3 — direção canônica de UI; nota: ainda
  não está no git)
- `docs/PESQUISA-GUI-FOUND-FOOTAGE-2026-12-18.md` (v2 — especificação detalhada de inventário,
  notas Godot, acessibilidade, backlog; ainda não está no git)
- `docs/PLANO-INTEGRACAO-ASSETS-SALAS-2026-12-18.md` (análise de 10 salas + `AssetLibrary` v2;
  ainda não está no git)
- Medições no repo: `scripts/asset_library.gd` (240 linhas, 38 chaves), `scripts/asfitas/world_builder.gd`
  (3678 linhas), `export_presets.cfg`, `assets/fonts/`, `assets_sourced/` (Isberg 2467 arquivos,
  Cordatix 486, Oxygen3D 6, Lowbit 18, Vuena 59; packs novos ainda **não** referenciados pelo jogo).

**Objetivo:** (1) trocar toda a UI (menu, HUD, inventário, leitura, pausa, mapa, desktop, teclado,
morte) pela linguagem **found footage v3** ("a fita é o meio": OSD de camcorder/VCR/CRT/papel
filmado); (2) criar o `AssetLibrary` v2 e aplicar os assets já baixados nas 10 salas, uma sala por
vez, aposentando os móveis feitos de `box()` — mantendo 100% dos interatos, puzzles, saves e QA.

**Arquitetura:**
- UI: tema único `scripts/asfitas/found_footage_theme.gd` (tokens + fontes + helpers de OSD) usado
  pelos scripts de tela existentes; shader de vídeo em `CanvasLayer 5`; HUD em `CanvasLayer 10`;
  menus/modos em `CanvasLayer 20`; papéis filmados por `zoom_view.gd`/`note_reader.gd`. Sem
  texturas de UI "de site": OSD é texto + blocos invertidos + 1-bit, arte só em etiqueta de papel.
- Assets: `AssetLibrary.place(key, pos, yaw, opts)` + tabela de chaves v2; `world_builder.gd`
  consome só via chaves; `_door()` ganha folha GLB (`_door_leaf`); colisão/StaticBody continua
  sendo do mundo (nada de depender de malha para colidir).
- Os dois trilhos são independentes e podem andar em paralelo depois da fundação (F0 + U0).

---

## 0. Regras invioláveis (valem para TODA fase)

1. **Não remover/renomear `interact()`** nem trocar strings de prompt que o QA procura
   (`LER ...`, `ENTRAR — ...`, `ABRIR ELEVADOR`, `MAPA`, `CRISÁLIDA`, `ELEVADOR`, ...); se o móvel
   mudar de lugar, **mover a caixa do interato junto**.
2. **Save real intocado** (sha256 `377fd57…`): preferências novas de UI vão em
   `user://dreammaze_settings.json` (separado), nunca no `dreammaze_save.json`.
3. **Nada de arte "vibecoded"** (anti-checklist §8 do doc v3): sem teal/ciano, sem gradiente, sem
   card arredondado, sem blur/glass em modal, sem hover de escala/glow, sem Oswald/Cinzel em
   OSD/menu, sem ícone de biblioteca. Seleção = bloco invertido / `▶` / pisca 1 Hz.
4. **OSD por cima do shader** (`HudLayer 10` > `VHSLayer 5`); o shader nunca borra/escurece texto
   legível (limite: artefato ≤ 25% em "OSD legível"; texto de documento 100% nítido).
5. **PSX com filtro Nearest**, PBR (Poly Haven/tevy/vinish/ambientCG) sem nearest.
6. **Nada de asset novo copiado para `assets/`**: `AssetLibrary` lê de `assets_sourced/` como hoje.
   Packs "no-resale" (Isberg/Cordatix) só existem no repo privado; CC BY (Vinish) entra no
   `CREDITS.md`.
7. **Testes sempre escondidos** (`--qa-offscreen` + `--position=9000,5000`, janela sem foco e
   mouse nunca capturado) — o runner `C:/dm-work/run_qa_phases.sh` já faz isso.
8. **Um commit por task**, mensagem PT-BR; antes/depois de cada fase: `git status --short` e nunca
   `git add -A` (usar `git add <arquivos>`; há trabalho paralelo de assets no mesmo repo).
9. **Captura antes/depois** em `1280×720` e `1920×1080` (`entry/left/right`) + `vision_analyze`
   (thumbnail ≤ 960 px) antes de declarar fase pronta.

### Gates padrão (rodar em toda fase; tudo via bash/MSYS, `unset APPDATA` antes)

```bash
cd 'C:/Users/lucas/Documents/Projetos programação/DreamMazeCarlito'
GODOT='C:/Users/lucas/tools/godot/4.7.2/Godot_v4.7.2-stable_win64_console.exe'
unset APPDATA
timeout 200 "$GODOT" --headless --path . --import > /tmp/imp.log 2>&1
grep -cE 'SCRIPT ERROR|Parse Error' /tmp/imp.log          # esperado: 0
python3 tools/static_checks.py                            # esperado: "OK: nenhuma inconsistência estática encontrada"
bash C:/dm-work/run_qa_phases.sh <tag> diag docs docs_fit clues office_walls glados_door \
     story autoplay mudancas fitas2 facing ending ending_sozinho keys death_ui death nav floors escape
# cada fase: [QA2] PASS ... failures=0 bugs=0
```

- `story` 85/85, `autoplay` 67/67, `diag` 100/100, `floors` 29/29, `ending` 14/14,
  `mudancas` 19/19, `fitas2` 8/8 são os canários; fase de UI nova entra junto (U7/A0).
- Fases que tocam UI/inventário automaticamente: `keys death_ui tablet partitura mobile
  tape_save keypad_mouse nursery_event ending`.
- Build final só na entrega: `DM_SIGN_THUMBPRINT=$(cat /c/dm-work/signing/thumbprint.txt | tr -d '\r\n') bash tools/build_instalador.sh` + smoketest no exe (`--qa-offscreen --qa-phase=facing`).

---

## 1. Estado atual (para o implementador não adivinhar)

| Tela / assumpto | Arquivo hoje | O que existe |
|---|---|---|
| HUD | `scripts/hud.gd` | data `17/12/5912  03:13`, `flash_saved("● SALVO · OBJETIVO CONCLUÍDO")`, prompt, objetivo, room, notice, bateria? |
| Menu principal | `scripts/asfitas/title_ui.gd` + `scripts/menu_backdrop.gd` | reescrito em 18/12 (v2.5 "fita fria"), ainda com acento ciano — **será substituído** |
| Escolha (final) | `scripts/asfitas/choice_ui.gd` | guarda 300 ms, `_buttons`, sinal `chosen` (`ending`/`story` dependem) |
| Pausa | `scripts/asfitas/pause_ui.gd` | lista de ações; `Esc` |
| Inventário | `scripts/asfitas/inventory_ui.gd` | `_selected`, `_use_selected()`, itens incl. `doc_*` que abrem design (`mudancas` usa isso) |
| Documentos | `scripts/asfitas/documents.gd` (26 docs + 36 designs), `zoom_view.gd`, `note_reader.gd` | `_show_note` → zoom do design ou leitor (`docs_fit` 4/4, `docs` 2/2) |
| Mapa | `scripts/asfitas/map_ui.gd` | grade derivada de `data/labyrinth_layout.json` (`map2` 20/20) |
| Desktop | `scripts/asfitas/desktop_ui.gd` | FITAS/REBOBINAR/senha Oribela (`fitas2` depende de `_rewind_list`, `_tape_rows`, `_pw_window`, `_apply_password`, `_on_tape_pressed`) |
| Cadeado | `scripts/asfitas/lock_ui.gd` | teclado numérico (`keypad_mouse`) |
| Tablet/partitura | `tablet_ui.gd`, `zoom_view.gd` (`partitura`, `tablet`, `mobile`) | partitura só no zoom |
| Cutscene final | `ending_cutscene.gd` | documento → falas → opções no meio (`ending` 14/14) |
| Shaders | `shaders/vhs.gdshader`, `vignette.gdshader`, `menu_bg.gdshader` | VHS já existe (base para U1) |
| Assets UI | `assets/ui/v3/`, `assets/ui/icons/` | PNGs/frames do HUD v2 (não reaproveitar como alma do v3) |
| Fontes | `assets/fonts/`: Cinzel, Cormorant, IBM Plex Mono, Special Elite, Oswald, Barlow Condensed | **não há** VCR OSD Mono nem VT323 |
| Assets 3D | `scripts/asset_library.gd` (38 chaves, só altura), `world_builder.gd`; packs em `assets_sourced/` | 0% dos lotes 1–2 acessível; 21 chaves antigas nunca usadas (`panel_door`, `steel_door`, `vault_door`, `steel_shelves` parcial…) |
| Export | `export_presets.cfg` exclui `assets_sourced/cordatix/*` e `assets_sourced/isberg_labs/*` (posto em 18/12 para o PCK não ir a ~950 MB) | **precisa mudar na F0**: só os diretórios usados voltam ao PCK |

---

## 2. Decisões a confirmar (defaults propostos — se o usuário não responder, seguir o default)

| # | Questão (origem) | Default proposto |
|---|---|---|
| D1 | Piloto de assets: Achados e Perdidos ou Capela? (PLANO §8.1) | **Achados e Perdidos** (maior ganho, prova balcão largo + mesa + layout) |
| D2 | Layout dos Achados: mover balcão para a frente do spawn (z≈3,6) ou girar spawn para +z? (PLANO §8.2) | **Mover o balcão** e a caixa de `bell`/`ledger`/`drawer` junto (spawn fica) |
| D3 | Portas de sala com folha `panel_door`/`steel_door` mantendo moldura `box()`? (PLANO §8.5) | **Sim** (Vinish CC BY → crédito) na F1 |
| D4 | Quarto?: papel de parede `ash_mod_wall_parlor` em vez de `_mat_wood`? (PLANO §8.3) | **Testar em captura**; só adotar se ficar bom (gate de aprovação) |
| D5 | Quarto?: `asy_mattress_floor` ou `old_bed_frame`? (PLANO §8.4) | **`asy_mattress_floor`** (fiel ao roteiro) |
| D6 | Fonte OSD (UI v3 §3.2) | **VCR OSD Mono** (`VCR_OSD_MONO_1.001.ttf`, grátis p/ comercial, crédito Riciery Leal); fallback `VT323` (OFL) |
| D7 | 4:3 ou 16:9 (UI v3 §3.4) | **16:9 default**; "Moldura 4:3 original" como opção em Opções (implementação simples: pilares + OSD deslocado; SubViewport 1440×1080 fica como stretch depois) |
| D8 | Título DREAMMAZE | **Etiqueta manuscrita** (Special Elite) + OSD; aposentar Cinzel/Barlow/Oswald de toda UI (ficam só em placas/carimbos do mundo) |
| D9 | Data/hora do OSD | Manter a data do canon **`17/12/5912  03:13`** (já no HUD e nos QA) — NÃO usar "1998" do rascunho do doc |
| D10 | Abas do inventário (PESQUISA §7.1) | `F1 ITENS` (provas/itens, inclui papéis), `F2 ESCRITOS` (documentos já lidos, capa = design), `F3 MEMÓRIAS` só aparece se houver dados; **não** inventar MEMÓRIAS vazias |
| D11 | Mecânicas novas do inventário (combinar/descartar/arrastar/examinar) (PESQUISA §7.2) | **MVP:** manter o que o jogo já usa (ABRIR/USAR/EXAMINAR-papel). `COMBINAR`/`DESCARTAR`/drag-to-world só se existir regra de jogo real (checar `Game`/`inventory` antes) — não criar UI sem mecânica |
| D12 | Elevador (PLANO §4.10/F8) | **Não tocar** em cabine/portas/display (a "porta que some" está ok; baixo ganho, alto risco) |

---

## 3. Ordem de execução (roadmap)

| Sprint | Fases | Depende de | Por quê nesta ordem |
|---|---|---|---|
| **S0** | **U0** (tema/fonte OSD) + **F0** (`AssetLibrary` v2) | — | Fundações independentes; dá para paralelizar em 2 subagentes |
| **S1** | **U1** (camada VHS+opções básicas), **U2** (Título), **U3** (HUD) | U0 | Identidade visual global primeiro; todo print de sala depois já sai com o HUD final |
| **S2** | **U4** (Inventário/Acervo), **U5** (Documento/Inspeção/Mapa), **U6** (Pausa/Opções/Desktop/Cadeado/Morte/END OF TAPE) | U1–U3 | Fecha as 10 telas do doc v3 |
| **S3** | **U7** (Acessibilidade+QA visual) | U1–U6 | Escala OSD, OSD legível, fotossensibilidade, moldura 4:3, `ui_found` |
| **S4** | **F1** — Corredor + Achados e Perdidos (piloto, aprovação do usuário) | F0 (+U3 ideal) | Prova o pipeline de sala + capturas com HUD final |
| **S5** | **F2** Capela → **F3** Enfermaria → **F4** Máquinas | F1 | Ordem do PLANO §0.4 |
| **S6** | **F5** Escritório → **F6** Arquivo → **F7** Quarto?+Crisálida → **F8** Labirinto/andar 7 | F4 | idem |
| **S7** | Modelos no Blender (estátua Agaleon, Crisálida, confessionário, Piedade, mochila, sino) | F2/F7 | Só se após F2/F7 ainda faltar "hero" (backlog) |

Regra de parada: cada seta só começa com **gate verde + captura aprovada pelo usuário** da
anterior (o PLANO pede aprovação por sala; o mesmo vale para as telas de UI).

---

## 4. TRILHA U — UI Found Footage v3

> Referência obrigatória: `docs/DIRECAO-ARTE-UI-FOUND-FOOTAGE-2026-12-18.md` §2–§9 (tokens,
> layout por tela, movimento, acessibilidade, anti-checklist). Conceitos: `docs/img/gui-conceito/01…10.png`.
> O doc v3 **substitui** a linguagem visual v2 (`UI-ART-DIRECTION.md`); a v2 continua valendo só
> para legibilidade mínima, tokens de papel e foco/teclado.

### U0 — Tokens, tema e fonte OSD

**Objetivo:** materializar tokens/fontes/helpers num só lugar, sem tocar em nenhuma tela ainda.

**Arquivos:** criar `scripts/asfitas/found_footage_theme.gd`; `assets/fonts/VCR_OSD_MONO_1.001.ttf`
(+ `assets/fonts/CREDITOS-VCR-OSD-MONO.txt`), opcional `VT323-Regular.ttf`; `CREDITS.md`;
`tools/static_checks.py` (opcional: token banido).

**Tarefas**
1. Baixar `VCR_OSD_MONO_1.001.ttf` (dafont — "100% free, commercial use ok" confirmado pelo autor
   no doc v3 §10) para `assets/fonts/`; registrar crédito "Riciery Leal — VCR OSD Mono" no
   `CREDITS.md`. Se o download falhar, usar `VT323-Regular.ttf` (OFL) e registrar a troca.
2. Criar `found_footage_theme.gd` (`class_name AsFitasFoundUI` ou pré-carregado; **sem autoload novo
   se não precisar**): constantes de cor (`TAPE_BLACK #070806`, `LCD_OSD #B4BCAF`, `OSD_WHITE #F2F1EA`,
   `VCR_BLUE #182A8C`, `REC_RED #D0342C`, `DATE_AMBER #D9B24A`, `NV_GREEN #9DFF9A`,
   `LABEL_PAPER #E7DFC6`, `LABEL_INK #1D1A15`, `MARKER_RED #A83228`, `PAPER #D8C9A4`, `PAPER_INK #1B1712`),
   fontes (`font_osd()`, `font_mono()`, `font_label()`, `font_doc()`), `blink(phase_hz := 1.0) -> bool`
   (usar `Time.get_ticks_msec()`), `osd_label(text, size, color) -> Label` com sombra dura 1 px
   (`font_shadow_color` preto, offset 1/1, `outline_size` 0) e caixa alta, `invert_stylebox()` (bloco
   `OSD_WHITE`/preto sem cantos arredondados, `StyleBoxFlat` de borda 0), `paper_label(text) -> Control`
   (etiqueta `LABEL_PAPER` + Special Elite, leve rotação ±1,5°).
3. Helper de foco: `apply_vcr_row(btn: Button)` com variações `normal` (sem fundo), `focus/hover`
   (bloco invertido `OSD_WHITE`, texto `TAPE_BLACK`), `pressed` (flash 1 quadro), `disabled`
   (40% alpha) via `theme_type_variation` ou overrides — sem `StyleBoxEmpty` como único foco.
4. `tools/static_checks.py`: novo check `ui_tokens()` — nenhuma tela de UI usa
   `#6FD3C0`/teal/ciano, `corner_radius > 0` em StyleBox de menu, nem `Cinzel/Oswald/Barlow` em
   `title_ui/choice_ui/pause_ui/hud/inventory_ui/map_ui/zoom_view/note_reader/lock_ui/desktop_ui`.
   (O check falha enquanto as telas antigas existirem → **ativo só a partir de U2**, ver task
   U7.5; em U0 só as constantes/helpers.)

**Verificação:** `--headless --import` 0 erros; um print de teste (cena `qa_playtest --qa-phase=ui_kit`
ou cena mínima em `tools/`) mostrando os 12 tokens, 4 fontes e o bloco invertido; `vision_analyze`
confirma contraste.
**Commit:** `feat(ui): tokens found-footage, fonte VCR OSD Mono e helpers de OSD (found_footage_theme.gd)`.

### U1 — Camada de vídeo VHS + opções que a controlam

**Objetivo:** `CanvasLayer 5` com `ColorRect` + shader lendo `hint_screen_texture`: grão (≤8%),
scanlines (2 px, ≤15%), chroma bleed 1–2 px, vinheta leve, poeira/riscos ocasionais, head-switch
no rodapé (16–20 px), time-base wobble 0–1 px; e os efeitos de tensão (tracking band, roll 2–4
quadros, dropout branco) expostos por API (`pulse(force)`), **nunca** estática 24/7 nem ESCURECER.

**Arquivos:** `shaders/vhs_screen.gdshader` (novo, ou evoluir `shaders/vhs.gdshader` sem quebrar
quem o usa), novo `scripts/asfitas/vhs_overlay.gd` (`CanvasLayer`, `layer = 5`, `process_mode =
PROCESS_MODE_ALWAYS`), instância em `scripts/asfitas_main.gd` (criar em `_ready`, abaixo do HUD),
`scripts/game.gd` (ler `user://dreammaze_settings.json`: `reduzir_vhs`, `osd_legivel`,
`fotossensibilidade`, `osd_scale`, `legendas`, `moldura_43`).

**Tarefas**
1. `Game`: carregar/salvar `user://dreammaze_settings.json` (dict simples, JSON; default
   `{"reduzir_vhs": false, "osd_legivel": false, "fotossensibilidade": false, "osd_scale": 1.0,
   "legendas": true, "moldura_43": false}`) com `get_setting/set_setting` + sinal `settings_changed`.
   **Não tocar** em `dreammaze_save.json` (save real).
2. Shader: uniforms `grain`, `scanlines`, `chroma_px`, `vignette`, `head_switch_h`, `tracking_y`,
   `roll_px`, `burst` (0..1), `ENABLE_43` não (moldura fica em Control). Defaults do doc v3 §3.3;
   multiplicadores: `osd_legivel` → grão/chroma/tracking ×0,25 e jitter 0; `reduzir_vhs` → desliga
   jitter/ruído animado; `fotossensibilidade` → roll/burst ≤ 2 quadros.
3. `vhs_overlay.gd`: `_process` só anima `Time`/`phase` (1 Hz global), método `pulse(kind := "tracking")`
   para transições; `mouse_filter = IGNORE`; `material` único (sem BackBufferCopy por elemento).
4. Integrar em `asfitas_main.gd` (criar depois do world, **antes** do HUD): `VHSLayer` sempre ativo
   em gameplay/desktop; nos menus VCR (tela azul) desligar (o VCR de menu tem tela chapada).
5. Teste visual: sala escura (corredor) e clara (escritório) em 1280×720 e 1920×1080;
   `vision_analyze`: texto do HUD/prompt legível sobre o frame mais claro; `osd_legivel` e
   `fotossensibilidade` conferidos por print.

**Verificação:** gates padrão (diag 100/100 sem regressão de luminância); `planes` 22/22;
prints `ui_vhs_corredor/osd_legivel`.
**Commit:** `feat(ui): camada de vídeo VHS found-footage (shader + overlay em layer 5) com opções de redução`.

### U2 — Tela 01: Menu principal (VCR sobre fotograma congelado)

**Arquivos:** `scripts/asfitas/title_ui.gd` (reescrever visual), `scripts/menu_backdrop.gd`
(fotograma congelado — pode manter a cena 3D do corredor parada com grão/scanline, sem blur),
`found_footage_theme.gd` (helpers), `scripts/qa_playtest.gd` (fase `ui_found` — ver U7.4; nesta
fase só o mínimo para não quebrar QA de título).

**Layout (doc v3 §4.1):** fotograma do corredor congelado ao fundo; OSD `❚❚ PAUSE` piscando devagar
no topo esquerdo; **etiqueta de fita física** (`LABEL_PAPER` + Special Elite: "DREAMMAZE — FITA 01",
fita adesiva, canto rasgado) à esquerda; abaixo, em OSD: `FITA 01 — CARLITO PASCOAL   SP   0:00:00`;
lista `1 NOVO JOGO` / `2 CONTINUAR` / `3 OPÇÕES` / `4 CRÉDITOS` / `5 SAIR` em VCR OSD Mono 44 px;
**seleção = bloco invertido** (sem glow/tween); `CONTINUAR` desabilitado (MUTED, sem bloco) se não
há save; cantos: topo direito `17. DEZ. 5912  03:13` (âmbar, `:` pisca 1 Hz), rodapé
`▲▼ SELECIONAR   ENTER CONFIRMAR   ESC VOLTAR`, canto inferior direito `SP` + contador.
Abertura: 0,6 s de tela azul `PLAY ▶` + static burst (2–6 quadros) — se fotossensibilidade, só corte.

**Tarefas**
1. Criar o nó de layout (Control root + MarginContainer 96×54 + VBox para lista; foco em botões com
   `focus_neighbor_*` e `grab_focus()` no 1º item habilitado).
2. Aplicar `found_footage_theme` (rows VCR, etiqueta, OSD de cantos); zero teal/gradiente.
3. Preservar API que o `asfitas_main.gd`/QA usam (`open()/close()`, sinais, `_start_new`,
   `_continue`, “CONTINUAR” disabled logic, `debug_open`…): **grep em `asfitas_main.gd` e
   `qa_playtest.gd` antes de mexer**.
4. Som: `Audio.play_sfx("ui_clunk"/"ui_confirm"...)` se existirem amostras; senão silêncio por
   enquanto (registrar TODO no `BUILD_REPORT`). Sem “click de web”.
5. Capturas 1280×720 e 1920×1080 (`title_screen`, `title_continue_off`) + `vision_analyze` contra
   `docs/img/gui-conceito/01-menu-principal.png` (adaptado, sem Oswald).

**Verificação:** abrir o jogo (ou fase `ui_found`): 5 itens navegáveis por setas/Enter/Esc/mouse;
foco sempre visível; `CONTINUAR` desabilitado sem save; `Esc` sai da confirmação; QA `keys` 14/14,
`death_ui` 13/13, `mudancas`, `story` ok.
**Commit:** `feat(ui): menu principal found-footage (etiqueta de fita + lista VCR em bloco invertido)`.

### U3 — Tela 02: HUD da camcorder

**Arquivos:** `scripts/hud.gd` (reescrever desenho), `found_footage_theme.gd`, `scripts/player.gd`
(sinais de estado: gravando/zoom/bateria/NV — só expor o que já existe; não inventar bateria que
drene se não houver mecânica), `scripts/asfitas_main.gd` (chamadas novas se preciso),
`assets/ui/v3/` (se algum ícone 1-bit for desenhado em PNG; preferir `_draw()`).

**Layout (doc v3 §4.2):**
- Topo esq.: `STBY` (LCD, 26 px) ↔ `REC ● 0:00:12` (ponto vermelho pisca 1 Hz + timecode; embaixo
  `SP   FITA 01`) quando o estado de gravação existir; senão só `STBY`.
- Topo centro: barra de zoom `W [▭     ] T` (só se o jogo já tem zoom de câmera; senão, esconder).
- Topo dir.: bateria 88×40 em `_draw()` (4 células hachuradas; ≤15% pisca 1 Hz) — **só** se a
  mecânica de bateria existir (`Grep battery` no `player.gd`); senão desenhar fixa/ocultar.
- Inferior dir.: `HD` com marcas de perfuração, `AUTO` em bloco invertido, `F2.4`, olho NV quando
  `player.night_vision` (sinal existente).
- Inferior esq.: data `17/12/5912  03:13` (âmbar, 28 px) + contador pequeno acima (se houver).
- Centro: 4 cantos de foco finos (só quando há interativo sob a mira) + cruz 12 px; poeira de lente
  (2–4 pontos estáticos por sessão, determinísticos por seed); nada de barra de vida/stamina.
- Prompt: `▸ [E] ABRIR PORTA` em OSD 28 px **sem caixa**, sombra 1 px, `▸` pisca 1 Hz; **o TEXTO
  deve continuar idêntico ao atual** (`player.current_prompt` já vem pronto; o HUD só desenha).
- Título de lugar transitório (2,5 s): `INT. CORREDOR — SUBSOLO` sob o REC, wipe em degraus.
- Notificação/objetivo: cartão OSD (sem card arredondado) — **manter as strings exatas** que QA
  procura (`OBJETIVO · ...`, `● SALVO  ·  OBJETIVO CONCLUÍDO` em `flash_saved`, 3 s).
- Legendas: IBM Plex Mono 30 px sobre backplate preto 70%, acima do prompt, no máx. 2 linhas;
  respeitar `Game.legendas`.
- NV: muda o **vídeo** (o shader/CanvasModulate já existente), não a cor do OSD.

**Tarefas**
1. `grep -nE 'func |signal |var ' scripts/hud.gd` e listar a API usada por `asfitas_main.gd`,
   `qa_playtest.gd`, `qa_autoplay.gd`; **manter todos os métodos e propriedades** (set_objective,
   set_room, set_date, flash_saved, notice/notify, show/hide...). Onde houver dúvida, adaptar só o
   desenho interno.
2. Implementar OSD em `_draw()`/Labels com fontes novas (sem `hud_frame_1920.png`); layout em
   Control full-rect `mouse_filter=IGNORE`; margem segura 96×54 px (escalar com
   `Game.osd_scale`).
3. Prompt/labels: manter `Label` para o QA ler texto (não desenhar texto em `_draw` sem também
   expor a string nos nós que o QA inspeciona — conferir como `qa_playtest` lê `current_prompt`
   hoje: é no player, então ok).
4. Piscar só 1 Hz (`found_footage_theme.blink()`); nada de `Timer` por elemento.
5. Prints 1280/1920 de: corredor (prompt visível), sala escura com NV, salvamento/objetivo, dano?
   (`death_ui` cobre a morte), legenda de fala. `vision_analyze` contra `02-hud-exploracao.png`.

**Verificação:** `diag` 100/100, `keys` 14/14, `office_walls` 15/15, `clues` 5/5, `mudancas` 19/19,
`docs_fit` 4/4; prints sem sobreposição legenda×prompt; `flash_saved` continua visível 3 s.
**Commit:** `feat(hud): visor de camcorder found-footage (OSD cantos, prompt sem caixa, legenda com backplate)`.

### U4 — Tela 03: Acervo / Inventário ("Biblioteca de Fitas")

**Arquivos:** `scripts/asfitas/inventory_ui.gd`, `found_footage_theme.gd`, `scripts/asfitas/documents.gd`
(se precisar de rótulo de tipo), `scripts/qa_playtest.gd` (fase `mudancas` usa `_selected`/`_use_selected`).

**Layout (doc v3 §4.3 + PESQUISA §7):** uma tela, três zonas, **lista índice** (não grade de cards):
- Cabeçalho OSD: `ACERVO — FITA 01` · `PROVAS 03/08` · `❚❚ PAUSA`; teclas `[F1] ITENS` `[F2] ESCRITOS`
  (e `[F3] MEMÓRIAS` só se houver dados) — ativa em bloco invertido.
- Esquerda: lista de linhas OSD (timecode/nº + nome + selo `NOVO` em vermelho numa coluna própria,
  não colado); seleção = bloco invertido + `▶` + sombra dura. Itens `doc_*` (papéis) entram aqui e
  abrem o **design** (como hoje via `main._show_note`/zoom).
- Centro: janela 4:3 do "monitor" com o preview do selecionado — papel → design (`AsFitasDocs.DESIGNS`);
  item sem arte → `SEM REGISTRO` com ruído; **não** criar um render 3D novo no MVP (opcional depois).
- Direita/baixo: ficha — etiqueta de papel (`LABEL_PAPER` + Special Elite) com o nome + descrição
  (fonte: `ITEM_DESCRIPTIONS`/nomes que já existem) + ações em OSD: `E ABRIR / USAR` (o que o item
  tiver), `ESC FECHAR`; se `EXAMINAR` existir (papéis abrem no zoom) mostrar.
- Rodapé: `▲▼ SELECIONAR   E ABRIR / USAR   F1/F2 TROCAR   I / ESC FECHAR`.
- Estados: vazio (`NENHUM REGISTRO NESTA ABA`), NOVO (some ao examinar), selecionado.

**Tarefas**
1. **Inventário atual:** ler `inventory_ui.gd` inteiro (API: `open/close/toggle`, `_selected`,
   `_use_selected`, sinais); mapear itens dinâmicos (`doc_*`, chaves, fusíveis...) vs
   `ITEM_NAMES/ITEM_DESCRIPTIONS`. **Manter** `_selected` (índice) e `_use_selected()` e a lista
   de itens no mesmo membro que o QA lê (`grep -n "main.inventory" scripts/qa_playtest.gd`).
2. Reescrever o desenho: `MarginContainer` + `HBox`: `VBox` lista (Button rows com
   `apply_vcr_row`) | `VBox` monitor (TextureRect 4:3 com `AsFitasDocs.DESIGNS` do selecionado) +
   ficha. Sem abas-pill, sem card, sem blur.
3. Aba `ESCRITOS`: lista dos documentos já lidos (`Game.get_flag("doc_read_<id>")`/docs já
   disponíveis — conferir como o jogo registra lidos; se não registrar, mostrar os que o jogador
   possui) — capa = design; ação `E LER` → mesma via `main._show_note`.
4. Navegação: setas/click; `I`/`Esc` fecha; `F1/F2` troca aba; foco sempre num item (`grab_focus`) e
   volta ao abridor ao fechar; mouse `_gui_input`.
5. **Não** implementar `COMBINAR`/`DESCARTAR`/drag sem regra de jogo real (D11); se depois o
   usuário pedir, entra como fase `U4b` (tabela em `data/combinations.json` + testes).
6. QA: manter `mudancas` 19/19; ajustar se o índice mudar de ordem; print 1280/1920 `inventory`;
   `vision_analyze` contra `03-inventario-grade.png` (que é lista-índice no doc v3).

**Verificação:** abre/fecha com I/Esc; `mudancas` verde; print sem corte; foco visível.
**Commit:** `feat(inventario): acervo found-footage em lista-índice com monitor 4:3 e etiquetas de papel`.

### U5 — Telas 04/05/07: inspeção, documento e mapa ("papel filmado")

**Arquivos:** `scripts/asfitas/zoom_view.gd` (designs/papéis/partitura), `scripts/asfitas/note_reader.gd`
(docs sem design), `scripts/asfitas/map_ui.gd`, `found_footage_theme.gd`, `scripts/asfitas_main.gd`
(`_show_note`/`_on_modal_closed`).

**O que muda (doc v3 §4.5 e §4.7):**
- **Documento (05):** o papel/design continua como está (36 designs em `assets/docs`), nítido; por
  cima só o que a câmera escreveria: `❚❚ PAUSA  00:14:22` (topo esq.), `FITA 01 / TRECHO 2 DE 4`
  (topo dir. — usar contagem real se existir), data `17/12/5912` no canto inf. dir., colchetes de
  foco nos cantos da folha; zoom dentro da moldura sem perder nitidez; `[E]/[ESC] FECHAR` +
  `← → VIRAR PÁGINA` se houver mais de um doc no grupo. **Sem typewriter** (leitura direta) e
  **sem painel por cima do papel**. `docs_fit` (4/4) tem de continuar passando: ele mede se o
  corpo cabe na carta — não mudar fonte/tamanho do corpo.
- **Inspeção (04):** para itens sem papel (se houver), o mesmo molde com foco/zoom; se não existir
  item inspecionável além de papéis, **não criar tela nova** (YAGNI) — registrar no BUILD_REPORT.
- **Mapa (07):** `map_ui.gd` continua derivando a planta de `data/labyrinth_layout.json` + portas;
  ganha moldura de "papel filmado" (OSD `❚❚ PAUSA`, `FITA 01 — SETOR 04`, data, colchetes) e os
  cantos; **não** mudar a lógica de `map2` (20 checks).

**Tarefas**
1. `found_footage_theme`: helpers `doc_osd_frame(parent, title_line)` (4 Labels + brackets 1-bit
   em `_draw`) reutilizado por `zoom_view`, `note_reader`, `map_ui`.
2. `zoom_view.gd`: adicionar a moldura OSD por cima da imagem (CanvasLayer/Control acima, com
   `mouse_filter=IGNORE`), mantendo `open(path, title, meta)` e ESC/E; `partitura`/`tablet`
   continuam funcionando (`partitura` 0 checks, `tablet` 1/1, `docs_fit` 4/4, `docs` 2/2,
   `shots_docs` 1/1).
3. `note_reader.gd`: mesma moldura OSD; `body_fits()` tem de continuar true (não encolher a área do
   texto; a moldura é nas bordas).
4. `map_ui.gd`: moldura OSD + data; preservar navegação (M/Esc, setas de andar) e `map2` 20/20.
5. Prints 1280/1920: `doc_osd` (papel + moldura, sem sobrepor texto), `map_osd`; `vision_analyze`.

**Verificação:** `docs` 2/2, `docs_fit` 4/4, `shots_docs` 1/1, `map2` 20/20, `partitura`, `tablet`.
**Commit:** `feat(documentos/mapa): molduras OSD de 'papel filmado' no zoom, leitor e mapa`.

### U6 — Telas 06/08/09/10 + Opções: pausa VCR, desktop filmado, cadeado, morte/END OF TAPE

**Arquivos:** `scripts/asfitas/pause_ui.gd`, `scripts/asfitas/choice_ui.gd`, `desktop_ui.gd`,
`lock_ui.gd`, `floor_panel.gd` (se for afetado), `scripts/asfitas_main.gd` (fluxo de pausa/morte),
`found_footage_theme.gd`, novo `scripts/asfitas/options_ui.gd` (ou dentro de `pause_ui.gd`).

**O que muda**
- **Pausa (06):** fotograma congelado (mundo já pausa), `❚❚ PAUSE` 96 px piscando 1 Hz, contador
  `0:07:41` topo dir., `SP`, data, etiqueta da fita (`FITA 01 — CARLITO PASCOAL`) no rodapé esq.;
  lista `CONTINUAR`, `OPÇÕES`, `FECHAR A FITA` (sair p/ menu) + rebobinar se existir; seleção em
  bloco invertido. Sem card/blur.
- **Opções (convencional, não-diegético — PESQUISA §10):** tela azul de VCR (`VCR_BLUE`) com
  lista legível: `Volume geral / Música / SFX` (`▮▮▮▮▯`), `Sensibilidade do mouse`, `Escala de OSD`
  (100/125/150%), `Legendas` (on/off), `OSD legível` (reduz artefatos), `Fotossensibilidade`
  (limita roll/burst ≤ 2 quadros), `Moldura 4:3 original` (pilares pretos + OSD deslocado — não
  SubViewport no MVP). Persistir em `user://dreammaze_settings.json` via `Game`.
- **Morte / Fim de fita (10):** manter os textos que o QA espera (`death_ui` 13/13: "SINAL
  PERDIDO", "A fita corrompeu. Ele chegou perto demais.", opções "Rebobinar a fita" / "Sair da
  gravação", rodapé). Visual: static burst → tela azul `SEM SINAL` → `REBOBINANDO ◀◀` com contador
  regressivo (usar `Game.run_saves`/rewind existente) — **mesma API** que `death_ui`/`mudancas`
  usam (`_on_death_choice`, `rewind_to_run_save`).
- **Desktop KALI-OS (08):** manter funcionamento (janela FITAS, senha, REBOBINAR) e adicionar
  camada OSD de camcorder por cima (`REC ● 0:02:33`, bateria, data, `TELA: KALI-OS`), vinheta
  CRT/moiré leve do monitor (shader existente se houver; senão overlay simples) — **não** trocar
  os nomes que o QA usa: `_open_fitas`, `_rewind_list`, `_tape_rows`, `_on_tape_pressed`,
  `_pw_open`, `_pw_window`, `_apply_password`, `_update_tape_rows` (`fitas2` 8/8).
- **Cadeado (09):** `lock_ui.gd` recebe zoom `T`, colchetes de foco, `REC ●`, `ZOOM 3,2×`, teclas
  em blocos OSD invertidos, `CÓDIGO INVÁLIDO` com shake 2 px e 2 piscadas; **nunca** mostrar a
  resposta; manter `keypad_mouse` 3/3.

**Tarefas**
1. `pause_ui.gd` → layout VCR `❚❚ PAUSE` (substituir a versão atual de 18/12); adicionar entrada
   `OPÇÕES` que abre `options_ui`.
2. `options_ui.gd`: lista de sliders/toggles com teclado/mouse (foco visível), aplica em
   `Game.set_setting`, salva JSON; ESC volta à pausa. É a **única** tela "convencional".
3. `desktop_ui.gd`: overlay OSD + moldura CRT; **só CSS/labels**, sem tocar na lógica de fitas.
4. `lock_ui.gd`: aplicar OSD/foco; preservar dígitos/ENTER/ESC e o lockout.
5. `choice_ui.gd`: alinhar visual ao OSD VCR (lista em bloco invertido, sem caixa); preservar
   `_buttons`, guarda 300 ms, `chosen` (ending 14/14 + story).
6. Morte: `asfitas_main.gd` `_on_death_choice`/textos — só visual; QA `death_ui` 13/13 e `death` 7/7.

**Verificação:** `fitas2` 8/8, `keypad_mouse` 3/3, `death_ui` 13/13, `death` 7/7, `ending` 14/14,
`ending_sozinho` 3/3, `mudancas` 19/19; prints `pause/fitas/options/lock/death`.

**Commit:** `feat(ui): pausa VCR com opções convencionais, desktop filmado com OSD, cadeado e morte em tela azul`.

### U7 — Acessibilidade, QA visual e varredura de anti-padrões

**Arquivos:** `scripts/asfitas/found_footage_theme.gd` (escala), todas as telas de UI (retrabalho
fino), `scripts/qa_playtest.gd` (novas fases `ui_found`, `ui_sizes`), `tools/static_checks.py`
(`ui_tokens()` ativado), `BUILD_REPORT.md`, `docs/TEXTOS-DO-JOGO.md` (seção UI).

**Tarefas**
1. **Escala de OSD** 100/125/150%: aplicar em todas as telas (raiz Control `theme_override` ou
   `content_scale_factor`); testar 1280×720, 1920×1080 e 2560×1080 sem corte.
2. **OSD legível / reduzir VHS / fotossensibilidade**: U1 já consome `Game` settings; conferir
   efeitos em 3 prints e que nada fica ilegível ou cintila > 3 Hz (piscar é 1 Hz).
3. **Legendas** on/off: HUD já mostra; opção desliga.
4. **Fase QA `ui_found`** (em `qa_playtest.gd`, dispatch + `_phase_ui_found`): abre cada tela por
   método real (título, pausa, inventário, opções, mapa, documento/zoom, morte, desktop fitas,
   cadeado); verifica: (a) existe pelo menos 1 Label/Button visível dentro do viewport em
   1280×720 e 1920×1080; (b) nenhum `Control` visível fora do viewport (`get_global_rect()` dentro
   de `Vector2(1280,720)`/escala); (c) foco não nulo depois de abrir (`get_viewport().gui_get_focus_owner() != null`);
   (d) nenhuma cor teal (`#6FD3C0` e vizinhos) em `StyleBoxFlat.border_color/bg_color` das telas;
   (e) `PAUSE`/`PLAY` coerentes por superfície (não existe `REC` junto de `PLAY`); (f) prints 1280
   e 1920 de cada tela em `shots/qa2_new/<tag>_ui_found/`.
5. **`static_checks.ui_tokens()`**: ativar o check (fonte/cores banidas nas telas de UI).
6. **`diag`, `story`, `autoplay`, `mudancas`, `fitas2`, `facing`, `ending…`** de novo; opcional:
   `planes` (molduras OSD não devem ser `PlaneMesh` de papel).

**Verificação:** `ui_found` PASS; todos os canários verdes; revisão visual (vision_analyze) dos
10 prints contra `docs/img/gui-conceito/*.png`; lista de desvios aceitos anotada no BUILD_REPORT.
**Commit:** `feat(ui): QA ui_found/ui_sizes, escala de OSD e opções de acessibilidade; tokens banidos no static_checks`.

---

## 5. TRILHA A — `AssetLibrary` v2 e integração por sala

> Referência obrigatória: `docs/PLANO-INTEGRACAO-ASSETS-SALAS-2026-12-18.md` §3, §4.1–4.10,
> §5 (fases/aceite), §7 (riscos), Apêndice A (60 chaves com caminho real + tamanho medido no
> Godot 4.7.2: `CHECK_OK 151/151`).

### F0 — `AssetLibrary` v2 (fundação, sem mexer em sala)

**Arquivos:** `scripts/asset_library.gd` (240 linhas hoje), `export_presets.cfg`, `CREDITS.md`,
novo `scripts/qa_assets.gd`? **Não**: o QA é em `scripts/qa_playtest.gd` (fase `asset_zoo`);
`scripts/asfitas/world_builder.gd` só recebe helpers novos (`_door_leaf`, `_wall_decal`,
`_lean_prop`, `_label_tag`) **sem ainda trocar nenhum móvel**.

**Tarefas**
1. **Ler `scripts/asset_library.gd` inteiro** e listar a API atual (`MODELS`, `prop()`, `place_fit()`,
   `NEAREST_WITH_MIPMAPS_ANISOTROPIC` etc.). Manter `prop()`/`place_fit()` como wrapper do API v2.
2. `MODELS_V2` (ou `MODELS` estendido sem renomear chaves antigas): entrar as ~60 chaves do
   Apêndice A (Isberg `asy_*`/`mrf_*`/`ash_*`, Cordatix, `oxygen_*` nós, Poly Haven lote 1,
   Lowbit, Vuena; chaves antigas intactas). Cada entrada: `path`, `size` (AABB medida, metros),
   `nearest` (bool), `node` (só oxygen).
3. `static func place(key, pos, yaw, opts := {}) -> Node3D` + `place_fit` como caso particular:
   `fit` = `"height"` (default) | `"width"` | `"native"`; `anchor` = `"floor"` (default) |
   `"ceiling"` | `"wall"` | `"center"`; `size` (altura/largura alvo); `collide: true`;
   `nearest`; `node`; `y`, `pitch`, `roll`; `label` (tag). Devolve o holder e, se `collide`,
   adiciona AABB como hoje (conferir como a colisão é criada hoje e reutilizar).
4. **Nearest para PSX:** após instanciar, percorrer `MeshInstance3D`, clonar material ativo e setar
   `texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST` (ou `NEAREST_WITH_MIPMAPS` se o
   resultado ficar serrilhado demais em captura) **só** em chaves `nearest=true`.
5. **Oxygen:** carregar `assets_sourced/oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb` uma vez
   (cache estático), achar o nó pelo nome (`find_child(node, true, false)`), `duplicate()`,
   reparentar no holder; `queue_free` do resto. Chaves `oxygen_<Nome>`.
6. **`_door_leaf(kind, at, yaw)`** em `world_builder.gd`: folha GLB (`panel_door`/`steel_door`/
   `vinish` steel) com pivô na dobradiça; moldura continua `box()`; **não trocar** `interact("door_...")`
   nem `_door_use` (F1 é quem passa a chamar; em F0 o helper existe sem uso ou atrás de flag).
7. **Export:** reverter parte do exclude de 18/12: manter fora só o que **não** for usado. Estratégia
   recomendada: `exclude_filter` continua excluindo `assets_sourced/cordatix/*` e
   `assets_sourced/isberg_labs/*` **e** o build passa a incluir via `include_filter` **apenas** os
   GLBs usados (caminhos exatos) — ou copiar os GLBs escolhidos para
   `assets_sourced/_used/<pack>/` e excluir o resto. Medir `build/DreamMaze.exe` (referência atual
   409,9 MB; limite aceitável ≈ 450–470 MB; se passar, só os packs CC0 entram inteiros, PSX entra
   por arquivo). `CREDITS.md`: Vinish (CC BY), Isberg/Cordatix (licença privada, sem revenda),
   Poly Haven/Oxygen/Lowbit/Vuena (CC0/OFL etc. — conferir cada linha do Apêndice A).
8. **Fase QA `asset_zoo`** (em `qa_playtest.gd`): instancia 1 GLB de **cada** chave nova nas
   posições de uma grade no corredor (ou carrega só via `AssetLibrary.place` sem mundo), confere:
   (a) `load()` ok, `MeshInstance3D` com triângulos > 0; (b) AABB XZ dentro do esperado (erro ≤ 10%
   do `size` da tabela); (c) key antiga ainda carrega; (d) print 1920×1080 do zoo.
9. `--headless --import` limpo; `diag` 100/100 (nada mudou); `static_checks` 0.

**Verificação:** `asset_zoo` PASS (≥60 chaves), gate padrão verde, print revisto.
**Commit:** `feat(assets): AssetLibrary v2 (60 chaves, fit/anchor, nearest PSX, nós oxygen, place()) + fase QA asset_zoo`.

### F1 — Corredor de Pedra + Achados e Perdidos (PILOTO — precisa de aprovação)

**Arquivos:** `scripts/asfitas/world_builder.gd` (`_build_corridor` L1394–1592,
`_build_lost_found` L2091–2213, `_door` L455–521 via `_door_leaf`), `scripts/qa_playtest.gd`
(checks novos se preciso), `CREDITS.md`, `BUILD_REPORT.md`.

**Corredor (PLANO §4.1):** lâmpada pendurada → `mrf_an_swinging_lamp` (o balanço já existente do
script pode animar por Transform — não depender de anim do GLB); banco → `ash_bench` (ou manter
o quebrado custom se o ash_bench for "novo demais" — decidir em print); extintor →
`SM_Prop_FireExtinguisher_01`; porta da manutenção → folha `steel_door` via `_door_leaf` (mantendo
`interact("maintenance_door")` e sua área); tubulações → `SM_Env_PipeRun_01` se couber sem clipar
nos pilares; remover os `box()` equivalentes substituídos.

**Achados (piloto, PLANO §4.2):** balcão `box()` 4,2 m → `lab_reception_desk` (fit width; **mover
para z≈3,6** ou manter posição atual conforme D2); arara + roupas → `asy_gown_rail` (+
`hanging_coat` se houver); biombo → `asy_screen_folding`; urso/mochila/lanterna: manter custom o
que for interato/história (`teddy`, `doc_mochila_*`), trocar só o que não muda leitura; decals
(`_wall_decal`) para placas/papéis de parede; `steel_shelves` continuam; mover as caixas de
`interact` dos móveis movidos.

**Interatos que DEVEM continuar respondendo (checklist):** `maintenance_door` (corredor);
`doc_mochila_tag`, `doc_mochila_diario`, `bell`, `ledger`, `ticket_lamp`, `drawer`, `teddy`,
`lost_shadow`, doc `prateleiras`.

**Tarefas**
1. Trocar 1 prop do corredor, rodar `diag`+`props`+print; repetir por prop (2–5 min cada).
2. Corredor completo → prints 1280/1920 `corredor_left/right/entry`; `diag` 100/100; `planes`.
3. Achados: balcão → todas as caixas de `bell`/`ledger`/`drawer`/`ticket_lamp` reancoradas no novo
   balcão (calcular posição relativa pelo `at`/`yaw` do móvel); `diag` acusa "interato no ar" se errar.
4. Aplicar `_door_leaf` em `_door()` (kind por sala: madeira nas salas seguras, aço nas demais) —
   se quebrar, manter flag e voltar; checar `doors`? (QA `glados_door` não usa essa porta).
5. Prints + `vision_analyze` (antes: rodar fase e salvar cópia do print atual em
   `shots/qa2_new/<tag>_assets_f1/before_*`).
6. Rodar gates: `diag`, `planes`, `props`, `views`, `story`, `autoplay`, `clues`, `mudancas`,
   `docs`, `docs_fit`, `office_walls`, `glados_door`, `facing`.
7. **Parada para aprovação do usuário**: enviar prints antes/depois + `BUILD_REPORT`.

**Aceite:** `diag` 100/100, `static_checks` 0, autoplay 67/67, story 85/85, prints aprovados,
todos os interatos listados com prompt funcionando (`rooms`/`clues`/`mudancas`).
**Commit:** `feat(salas): F1 corredor + achados com assets (balcão/arara/biombo/extintor/lâmpada/porta GLB)`.

### F2 — Capela de Agaleon (PLANO §4.3)

`asy_pew` ×6 (substitui bancos `box()`; manter colisão e espaçamento), altar a partir de
`asy_altar` (ou peça maior do pack se houver; manter `at`/`yaw` da área interativa), velas /
`asy_candelabra`, `asy_harmonium` (opcional), decals de parede; **não tocar** na estátua de Agaleon,
confessionário nem sino (custom/hero — ficam para Blender). Preservar puzzle das 3 velas (ordem),
IDs `agaleon`, `missal`, `hymn_card`, `confessional`, velas, `chapel_bell`; docs
`quarta_palavra`, `pedido_piedade`. Gates: `diag`, `clues`, `docs_fit`, `story`, `autoplay`,
`planes`, `props`; capturas.

### F3 — Enfermaria / Berçário (PLANO §4.4)

13 berços `box()` → `asy_bed_crib` (fit height ~0.95 m; colisão por berço já existente ou AABB);
4 `old_bed_frame` (dar colisão — hoje não têm!) e biombos → `asy_screen_folding`/kit;
mesa da caixa de música → `ash_writing_desk`/`WoodenTable_01` sem mover `music_box`/teclas;
manter custom: móbile (gira 24 s), cortina/vidro de observação, vulto, `med_sheet`. IDs: `music_box`,
`nursery_mobile`, `med_chart`, `nursery_bear`, `nursery_shadow`, doc `etiqueta_berco`; QA
`nursery_event` 11/11, `diag`, `planes`. Berços = maior bloco procedural (≈117 caixas a menos).

### F4 — Sala de Máquinas (PLANO §4.5)

Caldeiras: manter o `StaticBody3D` 2,2×2,6×2,0 e substituir só a malha de `_machine_tank` por
`mrf_lab_containment_tank` (quando o asset não bater em tamanho, fit height + colisão manual
como hoje); passarela → `mrf_st_catwalk_4m` + `mrf_st_railing_4m` (manter a caixa 13×0,12×1,6
que o jogador pisa); válvulas → `mrf_gp_valve_wheel` (+ recoloração C/A/B por material override na
roda, ou toro colorido por cima — manter os 3 IDs de válvula e o puzzle C→A→B); painel de fusíveis
`_machine_fuse_panel` → `mrf_gp_breaker_panel` mantendo a área e os 3 fusíveis (`fusivel_1..3`);
elevador de carga → `mrf_gp_freight_lift`/`elevator_car` (manter o interato `freight` e o
`elevator_lab`/`floors`); remover `_machine_tank/_machine_valve` **só depois** de tudo verde.
Luminância não pode cair (medir com `planes`/print; AUDIT media 15–18). QA: `floors` 29/29,
`diag`, `planes`, `story`, `autoplay`.

### F5 — Escritório do Dr. Linus (PLANO §4.6)

`_metal_cabinet` (≈35 `box()`) → `vintage_cabinet`/`cabinet` do pack **mantendo** a caixa do
interato `cabinet` (o `main.open_cabinet()` continua igual!); laptop 4 caixas → `classic_laptop`
(Poly Haven) ou `Computer_Case`+`Keyboard` (oxygen) sem cobrir o interato; mesa do telefone → mesa
lateral + telefone (oxygen `Telephone` ou Poly Haven) — conferir se existe interato `phone`;
lixeira `CylinderMesh` → prop; ventilação (6 caixas) → prop/decals; câmeras antigas/menções do
quarto? (essas ficam F7); manter decor atual (`metal_office_desk`, poltronas, luminária, relógio,
estante, livros) — só trocar o que o plano manda. IDs: `cabinet`, `laptop`, `phone`, `partitura`,
`corkboard`, `calendar`, `fish_photo`, `note_poeoerr`, `glados_note`, 13 docs. QA:
`office_walls` 15/15, `docs_fit` 4/4, `docs` 2/2, `glados_door`, `planes`, `diag`.

### F6 — Arquivo Morto (PLANO §4.7)

4 suportes de ficha → `asy_card_index` (x 5,8/3,5/1,35/−3,6 z −4,8; mover a caixa dos docs de
`ficha_c11/c01` junto); mesa de leitura → `mrf_lab_bench_island`/`bench_2m`; mesa de cripto →
`mrf_lab_terminal_desk` (manter `crypto_table`/`drawer`); móvel da TV → `WoodenTable_01`/banco +
`oxygen Recorder`/`VHS` (manter `vhs_player` e `television_02`); caixa 13, diário e gaveta ficam
custom. IDs: `ficha_c11`, `ficha_c12`, `ficha_c13`, `ficha_c01`, `crypto_table`, `drawer`,
`vhs_player`, `archive_docs`, `box13`. QA: `diag`, `planes`, `docs`, `docs_fit`, `clues`, `story`.

### F7 — Quarto? + Crisálida (PLANO §4.8–4.9)

**Quarto?:** cama → `asy_mattress_floor` (D5) ou `old_bed_frame`; armário → `vintage_cabinet`
(mantendo `secret_wall` e o painel secreto); bancada de revelação (manter cubas e o interato
`memory_bench`); mesa da maquete → `ash_writing_desk`/`WoodenTable_01` mantendo `house_plan` e
`maquete`; parede de câmeras antigas → `asy_camera_bellows`/`Camera_01` (×5; ~45k tris — ok no
orçamento, mas se cair FPS em 4K, usar 2-3 GLBs + 2 silhuetas); fita reversa/luminária/quarto
mantêm custom. Papel de parede `ash_mod_wall_parlor` só se D4 aprovar. IDs: `memory_bench`,
`house_plan`, `maquete`, `reverse_tape`, `secret_wall`, doc `recibo_jerico`.

**Crisálida:** aplicar `stasis_tubes` A/B no perímetro (pods restantes), cabos e perímetro;
**manter** a crisálida central, tampa, porta trancada e `chrysalis_door`, `chrysalis`; `doc_wall
aviso_crisalida` intacto. QA: `ending` 14/14, `ending_sozinho` 3/3, `story`, `autoplay`, `diag`,
`planes`; prints 1280/1920.

### F8 — Labirinto (hub B2 + gerados), andar 7 (PLANO §4.10)

- **Labirinto:** dressing determinístico por seed (células com hash(seed,cell) → prop de canto,
  nunca bloqueando corredor; evitar colisões que mudem `nav`/`walk`/`mazegrid`; props de parede/
  chão pequenos: `cardboard_box_01`, `wooden_crate`, `SM_Prop_*`); **não** usar `mrf_an_*` (regra
  do PLANO §6); manter áreas `radio_scene`, `shadow_scene`; QA: `mazegrid` 24/24, `map2` 20/20,
  `nav` 7/7, `walk` 6/6, `gaps` 8/8, `floors` 29/29, `escape` 13/13, `elevator_lab` 14/14,
  `facing` 4/4, `continue` 9/9.
- **Andar 7:** mesa → `WoodenTable_01` / `cordatix cold_steel_table`; adicionar paletes/caixas
  (`psx_bunker SM_Prop_PalletWood_01`, `SM_Prop_CrateWood_01`, `SM_Prop_Footlocker_01`,
  `mrf_mil_ration_crates`); manter caixa 034 custom e `parcel_034`.
- **Elevador:** **não tocar** (D12).

### GAP — Modelos que faltam no Blender (backlog, só se depois de F2/F7 o "hero" ainda parecer fraco)

1. Estátua de Agaleon (pedra + veios, 1,7 m, olhos fechados, mãos no peito, triângulo no colo)
2. Crisálida central ("musgo preto e ouro doente", 2,4 m, pendurada por cabos, tampa abre)
3. Confessionário (madeira, cortina rasgada, grade, banco interno)
4. Estátua da Piedade (mulher + criança sem rosto)
5. Mochila escolar (Achados), sino de balcão fino, telefone anos 80 (opcional)

Exportar GLB em `assets/models/<nome>.glb` (fora de `assets_sourced/`), AABB em metros, ≤ trilhas
do orçamento; registrar no `AssetLibrary` como chave e no `CREDITS.md`.

---

## 6. Testes e gates por fase (resumo operacional)

| Fase | Gates obrigatórios | Extra |
|---|---|---|
| U0 | import 0, static_checks 0 | print do kit de tokens |
| U1 | diag 100/100, planes 22/22 | prints escuro/claro + OSD legível |
| U2 | keys 14/14, death_ui 13/13, story 85/85 | foco/teclado; CONTINUAR desabilitado sem save |
| U3 | diag 100/100, keys, office_walls 15/15, clues 5/5, mudancas 19/19, docs_fit 4/4 | prints HUD 1280/1920 |
| U4 | mudancas 19/19 | print inventário; abas F1/F2 |
| U5 | docs 2/2, docs_fit 4/4, shots_docs 1/1, map2 20/20, tablet 1/1, partitura | prints doc/mapa |
| U6 | fitas2 8/8, keypad_mouse 3/3, death_ui 13/13, death 7/7, ending 14/14, ending_sozinho 3/3, mudancas 19/19 | prints pause/options/desktop/lock/death |
| U7 | ui_found PASS + ui_sizes + todos canários | revisão visual dos 10 prints |
| F0 | import 0, static_checks 0, diag 100/100, asset_zoo PASS (≥60) | PCK size ≤ ~470 MB |
| F1 | diag, planes, props, views, story, autoplay, clues, mudancas, docs, docs_fit, office_walls, glados_door, facing | **aprovação do usuário** + antes/depois |
| F2 | diag, planes, clues, docs_fit, story, autoplay | prints + aprovação |
| F3 | diag, planes, nursery_event 11/11, story, autoplay | prints + aprovação |
| F4 | diag, planes, floors 29/29, elevator_lab 14/14, story, autoplay | luminância (prints) + aprovação |
| F5 | diag, planes, office_walls 15/15, docs 2/2, docs_fit 4/4, glados_door, story | prints + aprovação |
| F6 | diag, planes, docs, docs_fit, clues, story | prints + aprovação |
| F7 | diag, planes, ending 14/14, ending_sozinho 3/3, story, autoplay | prints + aprovação |
| F8 | mazegrid 24/24, map2 20/20, nav 7/7, walk 6/6, gaps 8/8, floors 29/29, escape 13/13, elevator_lab 14/14, facing 4/4, continue 9/9, diag | prints |

Em toda fase: `--headless --import` 0 erros antes de tudo; rodar QA com o runner offscreen; no
fim do sprint, `tools/build_instalador.sh` (com `DM_SIGN_THUMBPRINT`) e smoketest no exe
(`--qa-offscreen --qa-phase=facing`).

---

## 7. Riscos e mitigações (herdados dos docs + novos)

| Risco | Mitigação |
|---|---|
| **QA lê strings/estruturas internas da UI** (prompts, `hud.flash_saved`, `inventory._selected/_use_selected`, `desktop._rewind_list/_tape_rows/_pw_window/_apply_password`, `choice._buttons`, `zoom.open`, `title` sinais) | antes de cada tela: `grep` no `qa_playtest.gd`/`qa_autoplay.gd`/`asfitas_main.gd`; manter membros/métodos; só mudar desenho |
| **Fonte VCR OSD Mono indisponível/licença** | baixar de dafont e guardar o print do texto de uso comercial; fallback `VT323` (OFL) já aceito pelo doc; creditar no `CREDITS.md` |
| **Shaders: legibilidade do OSD sobre cena clara** | OSD sempre acima do VHS (`layer 10 > 5`); sombra dura 1 px; validar em escritório (claro) e corredor (escuro); `osd_legivel` corta 75% dos artefatos |
| **Fotossensibilidade** | piscar 1 Hz (não > 3 Hz), roll/burst ≤ 2 quadros no modo acessível; sem estática 24/7 |
| **Moldura 4:3 obrigar SubViewport** | MVP = pilares + reposicionamento do OSD (sem SubViewport); SubViewport 1440×1080 só se pedirem fidelidade total |
| **Assets PS1 destoam do PBR** | `nearest` + escala correta + luz dedicada; em captura, se destoar, escolher o asset PBR do mesmo móvel (Poly Haven) na sala segura e PSX nas de abandono |
| **Interatos fora do lugar ao trocar móvel** | mover a área `interact` junto (relativa ao móvel); `diag` acusa ("no ar"/"inalcançável"/"sobreposto"); rodar `diag`+`rooms`+`props` a cada prop trocado |
| **Portas com folha GLB e o QA de portas/puzzles** | `_door_leaf` só desenha; `interact("door_<target>_<label>")`, `_door_use`, `door_gate_reason`, `rotate_room_door` continuam intocados; testar `glados_door`, `office_walls`, `mudancas` |
| **PCK explodir com Isberg/Cordatix (≈+570 MB)** | incluir só arquivos usados (include/exclude em `export_presets.cfg` ou `_used/`), medir `build/DreamMaze.exe` a cada sala; teto ~470 MB |
| **Trabalho paralelo no mesmo repo** (packs novos, docs, commits de outras sessões) | `git status --short` antes/depois; commitar só arquivos da fase (nunca `git add -A`); conferir `git log -1` antes do push |
| **Regressão silenciosa em fases longas** (`story` 760 s, `autoplay` 640 s, `floors` 640 s) | rodar em background offscreen com o runner; `grep '\[QA2\] FAIL\|\[BUG\]'` no run.log; não comparar só o PASS |
| **Fase QA `ui_found` medindo o que não existe** (ex.: bateria/zoom/timecode sem mecânica) | só desenhar telemetria que o jogo tem de fato; se não há bateria/zoom, o OSD não finge (decidir na U3 com `grep` no `player.gd`) |

---

## 8. O que NÃO fazer (anti-checklist)

- ❌ teal/ciano, gradiente, card arredondado, blur/glass, hover com scale/glow, abas-pill, toasts,
  badges de site, ícones Material/FontAwesome, Oswald/Cinzel/Barlow em OSD/menu, typewriter em
  documento, `REC` junto de `PLAY`, `ERROR` vermelho gigante, estática 24/7, escurecer a cena
  inteira "para simular fita";
- ❌ trocar `interact()`/IDs/prompts para "ficar bonito";
- ❌ usar Cinzel/Oswald/Barlow para título/menu (ficam só em placas físicas do mundo);
- ❌ implementar COMBINAR/DESCARTAR/drag sem regra de jogo real;
- ❌ mexer no elevador (cabine/portas/display) ou no save real;
- ❌ commitar `assets_sourced/private/` ou chaves/PFX; commitar `shots/`; `git add -A`;
- ❌ declarar fase pronta sem print analisado, `diag` 100/100 e os canários verdes;
- ❌ copiar asset/arte de jogo de referência (Outlast etc.) — a pesquisa só empresta **princípios**.

---

## 9. Definition of Done

**Trilha U:** as 10 telas do doc v3 (01 menu, 02 HUD, 03 inventário, 04 inspeção quando houver,
05 documento, 06 pausa+opções, 07 mapa, 08 desktop, 09 cadeado, 10 morte/END OF TAPE) usando
`found_footage_theme` + `VCR OSD Mono`; zero tokens banidos no `static_checks`; `ui_found` verde em
1280×720 e 1920×1080; acessibilidade (escala OSD, OSD legível, legendas, fotossensibilidade,
moldura 4:3) funcionando e persistida em `user://dreammaze_settings.json`; todos os QA canários
verdes; prints aprovados pelo usuário.

**Trilha A:** `AssetLibrary.place()` + 60 chaves do Apêndice A carregando (`asset_zoo` PASS);
F1–F8 entregues uma a uma com aprovação; 10 salas com os móveis `box()` aposentados onde há
equivalente (13 berços, 6 bancos, balcão, caldeiras, armário de aço, fichários, portas com folha
GLB…); todos os interatos, puzzles, cutscenes e QA verdes; PCK ≤ ~470 MB; `CREDITS.md` completo;
`BUILD_REPORT.md` com antes/depois de cada sala; instalador assinado recompilado no fim de cada
sprint entregue (`tools/build_instalador.sh`).

---

## 10. Orçamento de assets (do PLANO §6, para referência)

- Tris adicionados: Corredor ≈8k, Achados ≈9k, Capela ≈8k, Enfermaria ≈50k, Máquinas ≈17k,
  Escritório ≈50–65k, Arquivo ≈16k, Quarto ≈50–60k, Crisálida ≈5–15k → **≈200–250k tris** somados
  em cenas fechadas (sem streaming simultâneo) — dentro do orçamento do Godot 4.7. Câmeras antigas
  do Quarto (45,6k) são o maior item individual: se necessário, reduzir para 2–3 GLBs + silhuetas.
- `assets_sourced/` já tem ~1,1 GB no repo (privado); **nada novo é baixado** para este plano
  (Poly Haven extra `side_table_tall_01`/`round_wooden_table_01`/`small_wooden_table_01` e os
  modelos Blender do GAP são opcionais e só entram quando a sala pedir).

---

*Plano escrito em 18/12/2026 a partir dos três documentos-fonte; nenhum arquivo de `scripts/`,
`data/` ou `tools/` foi alterado para produzi-lo.*
