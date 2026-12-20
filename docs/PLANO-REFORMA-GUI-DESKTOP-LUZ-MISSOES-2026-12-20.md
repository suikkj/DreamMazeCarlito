# Plano de reforma — Menu, Desktop KALI-OS, Luz, Missões e GUI (20/12/2026)

> **Base:** build 2.6 assinado, branch `ui-v2`, commit `7cca40a`.
> **Origem:** feedback do autor de 20/12/2026 (9 itens + prints) e pedido de reanálise geral (GUI, missões, "como elas deveriam aparecer").
> **Status (20/12/2026, noite):** **Fases 1–5 implementadas e verificadas** — F1 `3ced110` (menu, SFX, luz de cone), F2 `67b84c2` (desktop KALI-OS v6), F3+F4 `b067f09` (missões, HUD, Diário v6, mapa/elevador, auditoria de luz), F5 `acc720e` (sons do KALI-OS). **F6** (varredura total + build 3.0 assinado) está registrada no `BUILD_REPORT.md`. Pendências que só o autor resolve: ver §7 e `docs/TEXTOS-NOVOS-REFORMA-2026-12-20.md`. O mockup do desktop (`docs/gui-conceito-html/11-desktop-kali-os-v6.html`) fica local, fora do git, como os demais.
> **Regra do projeto:** nenhuma fase fecha sem gate de QA verde **e** captura analisada. Textos novos passam pelo autor antes do commit (decisão 11).

---

## 0. Resumo

O feedback tem **nove pedidos**. Sete são correções diretas (menu, música, luz, painel); dois são reformas grandes (a tela de fitas e a emulação inteira do desktop do Kali — na prática a mesma obra).

A reanálise achou três problemas maiores que os nove itens:

1. **O objetivo da missão não aparece na tela.** O HUD v5 esconde o objetivo de propósito (`hud.gd:417–422`). O jogador só descobre o que fazer abrindo o Diário (J).
2. **O sistema de missões não acompanha o jogo.** Ele ainda é o do MVP de 9 salas (`STORY_OBJECTIVES` + `current_objective()`). Poço de Carga (3 etapas + perseguição), Lavanderia, Câmara Escura (P1/P2/P3 + bancada) e o player VCR não têm **objetivo ativo** — só pistas de conclusão no Diário. O desenho aprovado em `PLANO-CAP1-FLUXO §0–1` ("a missão nasce de uma descoberta": pergunta → pista ativa com fonte → suspeitas) foi implementado só pela metade: pistas e suspeitas existem, mas o objetivo ativo continua fixo por flag e escondido do HUD.
3. **O desktop do Kali é uma camada v5 por cima de código de gerações anteriores** em 1.610 linhas (`desktop_ui.gd`): topbar, ícones, menubar e taskbar antigos continuam no arquivo (definidos, nunca chamados), além do bezel de laptop e do shell v5, com margens fixas para 1920 px (`96` / `1460`). As janelas são translúcidas e o texto de baixo aparece através delas. Não há minimizar/maximizar, ícones de arquivo, sombra nem um explorador de arquivos de verdade.

**Ordem recomendada:** F1 (correções rápidas → build 2.7 para você testar) → F2 (desktop) → F3 (missões + GUI v6) → F4 (luz por sala) → F5 (áudio) → F6 (QA total + build 3.0).

---

## 1. Os 9 pedidos: causa encontrada e correção

| # | Pedido | Causa (evidência) | Correção | Aceite |
|---|---|---|---|---|
| 1 | Botões do menu sem efeito sonoro | `ui_click.ogg`, `ui_hover.ogg` e `ui_clunk.ogg` existem em `assets/audio/`, mas **nenhum script toca `ui_click` nem `ui_hover`**; `ui_clunk` só é tocado 3× em `options_ui.gd` (184/192/236). `title_ui._horror_button` só troca estilo e foco. | SFX de UI **global** no autoload `Audio`: hover, foco por teclado, clique, voltar, erro, tick de digitação. Gancho automático em todo `BaseButton`/`LineEdit`/slider novo da árvore (`node_added`), com opt-out por meta `no_ui_sfx` e anti-duplicação hover+foco. | Fase `ui_sfx`: ↓/↓/ENTER no título gera `hover`≥2 e `click`=1 no contador de QA; arquivos carregam; bus UI audível. |
| 2 | Criatura preta deve piscar **1 quadro** | `menu_backdrop.gd` (v6): a figura `EleMenu` fica visível 1,5 s a cada 11 s e, após 9 s sem input (`IDLE_GRACE`), **caminha até a TV e fica lá** — é o que aparece no seu print (SP · 0:01:32). O flash de 1 quadro (v7, `_flash`) já existia, mas era **invisível**: os 4 pontos estavam virados de costas (yaw 180–215°) e o corpo é preto sobre fundo preto — a captura `ui_menu_drifter_flash.png` não mostrava nada. | Remover `EleMenu`, `IDLE_GRACE`, `fig_z` e a luz vermelha crescente. Só o flash: 1 quadro garantido por `RenderingServer.frame_post_draw`. Ponto principal atrás da TV, virado para a cadeira. Respeita `fotossensibilidade` (sem flash). Sem som. | `ui_menu`: após `flash_now()` o nó fica visível por **exatamente 1** `frames_drawn`; com 12 s ocioso não há figura persistente (captura analisada). |
| 3 | Tirar "não fique parado na frente da tela." | `title_ui.gd:172` (`hint`). | Remover o Label; o rodapé fica só com o contador `SP · h:mm:ss`. | Nenhum Label do título contém "não fique parado"; `static_checks` proíbe a frase. |
| 4 | Televisão bugada | O modelo `lb_crt_tv` tem a **frente em +Z** (tela emissiva `M_tv_screen` em z=+0,202; antenas atrás). `AssetLibrary.place()` não corrige yaw, e o menu usa yaw 205° → a TV fica **de costas** para a câmera. Para disfarçar, existe um quad de chiado 0,40×0,30 colado na traseira — maior que a tela real escalada (0,33×0,25). Resultado do print: uma tela flutuante + antenas, corpo preto invisível. | Yaw ≈ +12° (frente para câmera/cadeira); remover o quad; aplicar o shader de chiado **na superfície `M_tv_screen`** (UV derivada da posição local, não do UV do modelo); luz de recorte fria e baixa para o corpo ler; escala 0,68. | `ui_menu`: normal da tela · direção da câmera > 0,6; nenhum quad avulso; material da superfície = shader de chiado; captura mostra corpo, tela e antenas coerentes. |
| 5 | Refazer a tela de fitas p/ parecer desktop | Ver §2.1 (G9) e Fase 2. | Fase 2. | Fase 2. |
| 6 | "Música muda do menu" só depois de criar/entrar num jogo | `Music.play("menu")` toca no título (`asfitas_main.gd:672`), no boot (704), no desktop (747) e no retorno do final (4541). | **Interpretação adotada:** título em **silêncio** (só SFX de UI); a faixa `menu` entra quando o jogador pressiona NOVO JOGO / CONTINUAR (boot/desktop). `Music.stop(0.8)` ao voltar ao título. (Se a intenção era outra, é uma linha para ajustar — ver §7, P1.) | Fase `menu_audio`: `Music.state==""` no título; `=="menu"` após NOVO JOGO; `=="explore"` ao entrar no mundo. |
| 7 | Refazer toda a emulação do desktop do Kali | Fase 2. | Fase 2. | Fase 2. |
| 8 | "A luz está bugada" | `mrf_an_swinging_lamp.glb` (corredor, `world_builder.gd:1726`) traz duas superfícies de efeito: `fx_light_cone` (alpha-scissor, textura 128² com alpha **só 0 ou 1**, branca, unshaded, 1,75 m de altura) e `fx_glow_halo`. O cone vira uma **pirâmide branca com listras** que ocupa 1/4 da tela (ver `ui_hud_sala.png` e seu print). O mesmo padrão existe em outros modelos (halos de vela/lampião, fumaça, vapor). A luz real (OmniLight + fog volumétrico já ativo) está correta e faz o feixe sozinha. | Política `fx_*` central em `AssetLibrary`: cone → material aditivo suave com fade por distância à câmera; halo/fumaça/vapor → billboard suave aditivo de baixa intensidade; chama de vela permanece. Lâmpada do corredor ganha SpotLight real. Auditoria por sala (Fase 4). | Fase `light_fx`: nenhuma superfície `fx_light_cone` com alpha-scissor; no corredor, fração de pixels quase brancos (>0,92) no terço direito < limiar; captura antes/depois. |
| 9 | Tirar o mapa de perguntas do seletor de andar | `floor_panel.gd` (`FLOOR_QUESTIONS`, `_questions`, `qparts`) — adicionado no commit `7d87ae2`; no seu print o texto ainda corta no fim ("10° O que dorme na Crisálida?"). | Remover constante, Label e montagem; painel volta ao layout original. | `c7_painel` perde o check do mapa; `floors` 29/29 continua verde; captura do painel. |

---

## 2. Reanálise geral

### 2.1 GUI (capturas em `shots/qa2_new/f25*`)

| ID | Tela | Achado | Sev. | Ação |
|---|---|---|---|---|
| G1 | HUD | Prompt de interação ("retirar mapa / E examinar"), REC, contador e "bateria" são minúsculos e de baixo contraste sobre cenas claras (ex.: `ui_hud_sala.png`). | Alta | Mínimos a 1080p: prompt 20 px, dicas 16 px; sombra/contorno de 1 px; respeitar `osd_scale`. |
| G2 | HUD | **Nenhum objetivo na tela** (`hud.gd:417–422`, decisão v5). Só "anotado" + legenda no instante da descoberta. | Alta | Tracker discreto (F3). Reabre a decisão v5. |
| G3 | Diário (J) | Hierarquia plana: pergunta, objetivo, 7 trechos (6 são "▓▓▓ sem gravação"), pistas, suspeitas, histórico — tudo com o mesmo peso; "(passo 0)" vaza índice interno; sem sala/andar nem "como". | Alta | Diário v6 (F3). |
| G4 | Acervo / Pausa | O cartão do nome da sala ("CORREDOR DE PEDRA") fica atrás das abas e colide com o título. | Média | Esconder o cartão enquanto houver overlay. |
| G5 | Acervo / Desktop | Gradiente radial com **anéis visíveis** (banding): prévia 3D do item e fundo do desktop. | Média | Shader de gradiente com dithering. |
| G6 | Mapa (Tab) | Papel inclinado com texto minúsculo; só o andar atual; sem marcação da missão; lista de andares duplicada dentro e fora do papel. | Média | Pinos (visto / destino) e texto maior (F3). |
| G7 | Painel do elevador, Tablet | Estilo caixa com borda verde, diferente do idioma v5 (sem caixa, Cinzel + mono). | Média | Unificar no kit v6. |
| G8 | Áudio de UI | Botões mudos em todas as telas (ver pedido 1). | Alta | F1. |
| G9 | Desktop KALI-OS | Ver §2.5. | Alta | F2. |
| G10 | Textos | Vídeo do tablet legendado em inglês; jargão ("provas 01/26", "escala de osd"). | Baixa | Revisar com o autor. |
| G11 | Título → OPÇÕES | É só um modal de aviso ("Os controles … ficam no desktop do KALI-OS durante a fita"); as opções reais só existem na pausa e no desktop. Quem abre o jogo não consegue ajustar volume/legendas antes de começar. | Média | Abrir a tela de opções real a partir do título (F3). |

### 2.2 Missões — o que o design diz × o que o código faz

`PLANO-CAP1-FLUXO §0–1` define: (a) missão nasce de **descoberta**, com a fonte entre parênteses; (b) três camadas — **Pergunta** (por ato), **Pista ativa** (o que fazer agora), **Suspeitas** (ganchos opcionais); (c) atualização no momento da descoberta com `page_turn` e "anotado", sem popup; (d) sem seta — o mapa só marca o que foi visto.

| Divergência | Código hoje | Consequência |
|---|---|---|
| Fonte única | `STORY_OBJECTIVES` (fixo, 9 salas) **e** `current_objective()` (derivado de flags) com textos diferentes (`"RETIRE O MAPA DA PAREDE E ENTRE NO ELEVADOR"` × `"RETIRE O MAPA DA PAREDE"` → `"ENTRE NO ELEVADOR E APERTE O PAINEL"` → `"VÁ PARA O ESCRITÓRIO"`). | Dois textos para a mesma missão. |
| Cobertura | `STORY_FALLBACK` tem só `corredor…crisalida`. `current_objective()` não tem passos para o Poço de Carga (andar 6, 3 etapas + perseguição de 60 s), Lavanderia/calha 04 (8), Câmara Escura e P1/P2/P3 (9) nem para o player VCR (C7). Só existem pistas de **conclusão** no Diário (`poco`, `queda`, `fita02`, `memoria`). | O jogador fica sem guia justamente nos trechos novos e mais difíceis. |
| Visibilidade | Objetivo escondido no HUD; no Diário aparece como uma linha em itálico. | Quem não abre o J não sabe o que fazer. |
| Fonte da missão | Texto fixo por flag, sem "(fonte)" nem local. | Perde a regra "missão só nasce de descoberta". |
| Mapa/Elevador | Não sabem a missão. | O jogador testa os 15 andares. |

### 2.3 Luz e mundo

- Cone/halo do `swinging_lamp` (pedido 8). Auditoria de `fx_*` nos GLBs: `fx_light_cone`, `fx_glow_halo`, `fx_candle_flame`, `fx_smoke_1/2`, `fx_steam`, `fx_sparks`, `fx_lampshade_glow`. Histograma medido em cone, halo e chama: alpha só 0 ou 1 (sem meio-tom); os demais usam o mesmo tipo de material (alpha-scissor) e entram na revisão da Fase 4.
- A investigar (não confirmado): cunha triangular escura no teto da Capela (`11_capela.png`) e três "bolhas" de luz duras nas paredes do Quarto? (`14_quarto.png`).
- Várias salas muito escuras no estado inicial; precisa de métrica (percentual de pixels < 0,03) para decidir sem "achismo".

### 2.4 Áudio

- Sem SFX de UI (G8); sem sons de desktop (clique de janela, tecla, erro, chime de boot); a faixa `menu` toca no título; `vhs_hiss`/`vhs_rewind` existem, mas não há chiado de TV para o título (opcional, ver P2).

### 2.5 Desktop — dívida técnica (`scripts/asfitas/desktop_ui.gd`, 1.610 linhas)

- Código morto de gerações anteriores: `_build_topbar`, `_build_icons`, `_build_menubar`, `_build_taskbar` (definidos, sem nenhuma chamada) e classes `LaptopBezel/Base`, `DesktopWallpaper`, `ScanlineOverlay`, `_CrtScan`. Em uso: `_build_v5_shell`, `LaptopDeck`, `_KaliBg`.
- Layout com pixels fixos (`margin_left 96`, `margin_right 1460`, `offset_top −48`) → quebra fora de 1920×1080.
- Janelas (`_window`) têm barra de título, ×, e arrastar simples, mas são `PanelContainer` translúcidos, sem minimizar/maximizar nem sombra; o texto do LEIA-ME aparece **através** da janela FITAS (`fitas_rebobinar.png`).
- Texto de 13–15 px (14 px em 19 pontos, 15 px em 13); glifos Unicode (`▶ ▣ ●`) fazem as vezes de ícone.
- O boot (`boot_sequence.gd`) é bom em lore (tenta `KALI` → "SENHA INCORRETA" → `ERIS` → "BEM-VINDA, ERIS") mas é só texto.

---

## 3. Decisões propostas (você delegou; marque o que discordar)

| ID | Decisão | Motivo |
|---|---|---|
| D1 | Título **silencioso**; música `menu` só depois de NOVO JOGO/CONTINUAR. | Leitura mais provável do item 6; reforça o susto de 1 quadro. |
| D2 | Flash do menu: 1º entre 4–8 s, depois a cada 7–15 s; 1 quadro; sem som; desligado com `fotossensibilidade`. | Subliminar de verdade e acessível. |
| D3 | Desktop em **tela cheia** (sem moldura de laptop), com vinheta, leve brilho de vidro e scanline; sem OSD de camcorder (mantém a decisão 2). | A tela é diegética; moldura come espaço e área clicável. |
| D4 | Desktop **mouse-first** (arrastar, duplo clique), com teclado completo (setas/Enter/Esc/Tab). | Parece desktop de verdade sem perder acessibilidade. |
| D5 | Terminal do Kali **incluído** (P2 da Fase 2), com comandos de flavor e sem atalho que pule a senha da FITA_02. | "Emulação" convincente; baixo risco. |
| D6 | Objetivo **sempre visível e discreto** (1 linha), com opção "só ao mudar"/"nunca". | O jogador precisa de guia; a opção preserva a imersão. |
| D7 | Mantém a regra "sem seta": marcações no mapa só para o que foi visto. | Regra do design aprovado. |
| D8 | Mantém cadeia de contratos: save, flags, senhas, assinaturas de sinais (ver §6). | Evita regressão e invalidar saves. |

---

## 4. Plano por fases

Tamanho: P ≈ meio dia · M ≈ 1 dia · G ≈ 2–3 dias de trabalho contínuo.

### Fase 0 — Linha de base (P)
- Capturar "antes" (menu, corredor, painel, desktop, diário, HUD) em `docs/img/reforma-antes/`.
- Etiquetar `7cca40a` (`pre-reforma-2.6`).
- Gate: `static_checks.py` OK e `diag` 100/100 antes de tocar em código.

### Fase 1 — Os pedidos rápidos: 1, 2, 3, 4, 6, 8, 9 (M) → **build 2.7** — ✅ implementada (20/12/2026)

**Resultado verificado** (QA com `--qa-offscreen`, save real intocado; capturas analisadas uma a uma):

| Gate | Resultado |
|---|---|
| `ui_menu` / `ui_sfx` / `menu_audio` / `light_fx` / `c7_painel` (novas ou reescritas) | 24 / 15 / 4 / 6 / 4 — todas PASS |
| Regressão: `story` / `autoplay` / `diag` | 94/94 · 76/76 · 100/100 |
| Regressão: `floors` 29 · `ui_hud` 17 · `ui_acervo` 18 · `journal` 13 · `fitas2` 8 · `ui_desk_lock` 9 · `ui_kit` 3 · `ui_sizes` 19 | PASS (`floors`: 1 morte, idêntica à linha de base) |
| Regressão por sala real: Capela 8 · Quarto? 13 · Máquinas 18 · Arquivo 15 · Berçário 14 · Escritório 25 | PASS |
| `tools/static_checks.py` | OK (agora proíbe a frase do rodapé, "MAPA DE PERGUNTAS" e a volta do cone alpha-scissor) |

**O que as capturas mostram** (`shots/qa2_new/r2_*`, `r1_c7_painel`, `r2_light_fx`):
- **Menu:** TV de tubo com corpo azul-acinzentado, tela de chiado virada para a câmera e antenas em V; nenhuma figura à vista; rodapé só com `SP · 0:00:01`.
- **Flash (1 quadro):** ponto 0 (atrás da TV) é o mais discreto — dois olhos vermelhos e uma silhueta quase preta sobre preto; ponto 1 (junto da cadeira) e ponto 2 (perto da câmera) leem como silhueta inteira com olhos vermelhos.
- **Corredor:** antes, pirâmide branca pontilhada ocupando ~1/4 da tela; depois, feixe quente suave que se dissolve até o chão, sem listras.
- **Seletor de andar:** sem o texto laranja; sobra uma faixa vazia entre o status e o rodapé (é o layout de antes do commit `7d87ae2`).
- **Capela (velas acesas):** idêntica antes/depois — a política `fx_*` não regrediu a cena.

**Limites conhecidos** (para você julgar no build 2.7): o flash do ponto 0 pode ser sutil demais num único quadro; o seletor de andar ficou com espaço vazio; o texto "Os controles… ficam no desktop" do título → OPÇÕES continua (ver G11).
1. **SFX de UI global** (`audio_manager.gd`): `Audio.ui(kind)` com `hover/click/back/error/tick/confirm`; mapa para `ui_hover/ui_click/ui_clunk` + `ui_error` e `ui_tick` novos (gerados com ffmpeg `lavfi`, 48 kHz mono OGG); gancho por `node_added`; contadores `ui_counts` para QA; as 3 chamadas existentes de `ui_clunk` em `options_ui.gd` (abrir/fechar/alterar valor) ficam como estão.
2. **Menu** (`menu_backdrop.gd`, `title_ui.gd`): remover `EleMenu`/idle; flash por `frame_post_draw`; TV corrigida; hint removido; música silenciosa no título (`asfitas_main.gd` 672/704/747 e retorno).
3. **Luz** (`asset_library.gd` + `world_builder.gd`): `_tame_fx(inst)` chamado por `place/place_prop/place_raw`; shader `fx_soft.gdshader` (aditivo, `depth_draw_never`, `cull_disabled`, `unshaded`, fade por distância `smoothstep(0.4, 2.0, -VERTEX.z)`); corredor: SpotLight real sob a lâmpada.
4. **Painel de andares**: remover mapa de perguntas.
5. **QA**: `ui_menu` (reescrito), novas `ui_sfx`, `menu_audio`, `light_fx`; `c7_painel` ajustado; `static_checks` ganha as strings proibidas e a varredura de `fx_light_cone` scissor.
6. **Entrega**: capturas analisadas (menu parado 12 s, flash, TV de 3 ângulos, corredor antes/depois, painel), commit, build 2.7 assinado.

### Fase 2 — Desktop KALI-OS v6 (G) → pedidos 5 e 7

**Arquitetura** (`class_name AsFitasDesktop` e os sinais ficam; o resto é novo em `scripts/asfitas/os/`):
`os_theme.gd` (cores, StyleBoxes, fontes), `os_window.gd` (janela com barra de título, ícone, minimizar/maximizar/fechar, arrastar, foco, z-order, sombra), `os_panel.gd` (painel superior), `os_desktop_icons.gd`, `os_dialog.gd`, `os_notify.gd`, `os_wallpaper.gd` (gradiente com dithering + monograma KALI-OS + traçado de labirinto), apps: `app_files.gd`, `app_player.gd`, `app_text.gd`, `app_settings.gd`, `app_terminal.gd`.

**Aparência** (referência: XFCE/Kali, arte própria; **mockup interativo:** `docs/gui-conceito-html/11-desktop-kali-os-v6.html` — duplo clique nos ícones, arraste as janelas, FITA_02 pede a senha de verdade). Janelas **opacas** com sombra, barra de título (ícone, –, □, ×), foco visível (a ativa fica clara, as outras apagam):
- **Painel superior** (32 px): menu "Aplicativos ▾", janelas abertas, bandeja (rede T.U.R., volume, bateria 89 %, relógio 03:13, usuário `eris`).
- **Ícones na área de trabalho**: Fitas, LEIA-ME.txt, Rebobinar, Terminal, Lixeira (vazia, flavor).
- **Arquivos** (`/home/eris/fitas`): barra lateral, barra de caminho, ícones/lista: `FITA_01.vhs` (visto), `FITA_02.vhs` 🔒, `FITA_03.rec` (gravando, tamanho crescendo), `leia-me.txt`; rodapé "4 itens · 1 protegido · 1 gravando". Duplo clique: FITA_01 → Reprodutor → `tape_selected(1)`; FITA_02 → diálogo de senha (a senha continua `Aurora Narciso`); FITA_03 → "Arquivo em uso".
- **Reprodutor de fitas**: metadados, botão ▶, seção **Pontos de restauração** (o REBOBINAR atual) com data, objetivo e "Restaurar".
- **Editor de texto**: LEIA-ME com fonte mono de editor (texto **idêntico** ao atual).
- **Configurações**: sliders/toggles existentes.
- **Terminal** (P2): `eris@kali:~$`, `ls`, `cat leia-me.txt`, `fitas`, `whoami`, `date`, `clear`, `help`, `exit`; `sudo` responde em flavor. Textos novos → revisão do autor.
- **Notificações** no canto: "FITA_03 gravando… 188,6 MB", "Bateria 9 %".
- **Boot**: POST → splash com logo e barra → login (usuário `kali` falha com shake e "SENHA INCORRETA"; entra `eris`) → desktop com fade. Reaproveita as linhas do `boot_sequence.gd`.
- **Som**: chime de boot, clique, abrir/fechar janela, tecla (terminal/senha), erro, HDD ao abrir fita.

**Contratos preservados:** sinais `tape_selected/run_rewound/close_requested/quit_requested/settings_changed`; `debug_open()`, `show_epilogue()`; flags `tape01_done`, `tape_oribela_unlocked`; `Game.get_run_saves()`/rebobinar; layout por âncoras (sem pixels fixos), virtual 1920×1080 escalado.

**QA**: reescrever `ui_desk_lock`, `fitas`, `fitas2`, `desktop*` e o trecho de epílogo; novas fases `desk_shell`, `desk_windows`, `desk_files`, `desk_terminal`, `desk_boot`; capturas de cada app e do diálogo de senha.

**Gate:** capturas aprovadas por você antes do commit final da fase.

### Fase 3 — Missões + GUI v6 (G)

1. **Modelo de dados único** `MISSIONS` em `scripts/game.gd` (ou `scripts/missions.gd`): `id, ato, titulo (imperativo curto), onde (andar/sala), fonte ("— caderno de transferências"), requer (flags), concluida_por (flag), dicas[3], opcional`. `current_objective()` e `story_progress_text()` passam a ler a tabela (API mantida p/ autoplay).
2. **Cobertura completa C1–C7:** Corredor, Escritório, Achados, Labirinto 3/PERDICAO, Arquivo, Enfermaria, Capela, Máquinas (fusíveis + válvulas), **Poço de Carga (3 etapas)**, **Lavanderia + calha 04**, **Quarto?** (P1/P2/P3 + bancada), **Câmara Escura**, Crisálida, FITA 01.
3. **HUD**: tracker de 1 linha (`▸ RETIRAR O MAPA DA PAREDE`) + fonte em cinza; pulso e `page_turn` ao mudar; some em cutscene/overlay; opção em Opções (`sempre / ao mudar / nunca`); prompt de interação 20 px.
4. **Diário v6**: duas colunas — cadeia de missões (✓ feita / ▸ atual / · futura) e detalhe (passos, onde, dica sob demanda em 3 níveis, pistas, suspeitas); trechos da FITA 01 como barra de progresso (sem 6 linhas de placeholder); "(passo 0)" removido.
5. **Mapa**: pinos "você está aqui" e "destino da pista" (só se a pista foi descoberta); texto maior; lista de andares sincronizada.
6. **Painel do elevador**: realce do andar da pista ativa; motivo do bloqueio legível.
7. **Pausa/Continuar**: última anotação da missão.
8. **Kit v6 / consistência**: caixa fora (painel do elevador, tablet) → idioma v5; gradientes sem banding; esconder cartão de sala sob overlays; contraste mínimo 4,5:1 em texto essencial.
9. **QA**: `missions_table` (todas as flags existem e cada missão é alcançável), `story`/`autoplay` com asserções por etapa, `hud_objective`, `journal_v6`, `map_pins`, `ui_sizes` (100/125/150 %).

### Fase 4 — Auditoria de luz por sala (M)
- Ferramenta de QA: captura de 3 poses por sala + métrica (pixels estourados > 0,92, pixels < 0,03, maior região branca contígua).
- Resolver os itens "a investigar" (§2.3) e quaisquer cones/halos remanescentes; orçamento de luzes com sombra por sala.
- Gate: tabela por sala no `BUILD_REPORT.md` + capturas.

### Fase 5 — Áudio (P)
- Sons gerados (ffmpeg `lavfi`): `ui_error`, `ui_tick`, `os_boot_chime`, `os_window_open/close`, `os_notify`, `os_hdd`.
- Ordem de música: título mudo → `menu` (boot/desktop) → `explore`/…; crossfades revisados.
- (Opcional, P2) chiado baixo de TV no título — só se você quiser algo além do silêncio.

### Fase 6 — QA total e entrega (M)
- Varredura completa (87+ execuções) em 4 processos, `diag` 100/100, `static_checks` OK, save real intacto (hash e data de gravação iguais antes/depois).
- README/BUILD_REPORT/INSTALADOR-SEGURO atualizados; versão **3.0.0.0**; instaladores Windows e Linux assinados; commit + push.

---

## 5. Plano de QA (resumo)

| Fase de QA | Verifica | Tipo |
|---|---|---|
| `ui_sfx` (nova) | contadores hover/click/back/error; arquivos e bus | log |
| `menu_audio` (nova) | estado da música nos 3 momentos | log |
| `ui_menu` (reescrita) | sem hint, sem figura persistente, flash = 1 quadro, TV de frente, sem quad avulso | log + captura analisada |
| `light_fx` (nova) | sem cone scissor; métrica no corredor; antes/depois | log + captura analisada |
| `c7_painel`, `floors` | painel sem mapa de perguntas; 15 paradas | log + captura |
| `desk_*` (novas) | shell, janelas (arrastar/foco/z-order), arquivos, senha, terminal, boot | log + capturas |
| `missions_table`, `hud_objective`, `journal_v6`, `map_pins` (novas) | modelo, HUD, diário, mapa | log + capturas |
| Regressão | `story` 94/94, `autoplay` 76/76, `diag` 100/100, `ui_sizes`, `static_checks` | log |

Regras: QA sempre com `--qa-offscreen` e APPDATA isolado; QA e build não escrevem no save real (conferência por hash + data de gravação antes/depois da rodada). O sha `377fd572…` citado antes era de 15/12 e está defasado: o autor jogou em 20/12 às 01:06–01:11 e o save passou a `caa33ac5…`, que ficou intacto durante toda a reforma.

---

## 6. Contratos que não mudam

- Save e flags existentes (`map_taken`, `office_note_read`, `drawer_open`, `archive_box_open`, `music_box_open`, `candles_done`, `valves_done`, `memory_done`, `tape01_done`, `tape_oribela_unlocked`, …).
- Senhas: `PERDICAO`, `MINERVA`, login `linus`, `PIEDADE2004`, FITA_02 `Aurora Narciso`.
- PT-BR em tudo; strings proibidas `FITA 04`, `MORTES`, `SEED %`, `— Kali`; nome só "DreamMaze".
- Drifter só no labirinto; `drifter.glb` não vai para build público.
- Teclas: WASD, Shift, Ctrl, E, F, C, Q, R, Z, I, J, Tab, Esc, Backspace.
- Nunca `git add -A`; nada de `assets_sourced/private/`; sem credenciais em arquivos.

---

## 7. Perguntas abertas (com padrão recomendado)

| ID | Pergunta | Padrão se você não responder |
|---|---|---|
| P1 | Item 6: você quer o **título em silêncio** e a música só depois de NOVO JOGO/CONTINUAR (D1)? Ou queria outra coisa (ex.: a troca menu→jogo só depois de entrar no mundo)? | D1 |
| P2 | Chiado baixo de TV no título (diegético) ou silêncio total? | Silêncio total |
| P3 | Terminal do Kali entra (D5)? | Sim, com comandos de flavor |
| P4 | Objetivo sempre visível (D6) ou só ao mudar? | Sempre, discreto |
| P5 | Textos novos (missões, terminal, notificações, diálogos) — revisão antes do commit (decisão 11) | Entrego em lote para revisão |

**Como ficou:** como o autor delegou as decisões, valeram os **padrões** — P1 = D1 (título em silêncio; música só depois de NOVO JOGO/CONTINUAR), P2 = silêncio total, P3 = terminal incluído (F2), P4 = objetivo sempre visível e discreto, com a opção `sempre / ao mudar / nunca` (F3), P5 = textos entregues em lote em `docs/TEXTOS-NOVOS-REFORMA-2026-12-20.md` (as dicas marcadas com ⚠ entregam a resposta; o autor decide se mantém). Qualquer padrão pode ser revertido sem refatorar: P1 em `title_ui.gd`/`audio_director.gd`, P4 em Opções.

---

## 8. Riscos

| Risco | Mitigação |
|---|---|
| Reescrita do desktop quebra `story`/`autoplay`/epílogo | Manter sinais e API; `desk_*` antes de tocar nas fases antigas; rodar `story`/`autoplay` a cada marco |
| Gancho global de SFX duplica sons (hover + foco) | Janela anti-duplicação de 60 ms; meta `no_ui_sfx`; teste de contagem |
| Shader de cone some com fog volumétrico | Teste de captura; parâmetro de intensidade único |
| Flash de 1 quadro não aparece em captura | Verificar por contagem de `frames_drawn` + fase que força `flash_now()` e captura no quadro |
| Tracker de objetivo contradiz "sem popup" do design | É 1 linha estática e discreta; opção para desligar (P4) |
| Tamanho/tempo do build | Builds só nos marcos (2.7 após F1; 3.0 após F6) |

---

## 9. Mapa de arquivos

| Área | Arquivos |
|---|---|
| Menu | `scripts/menu_backdrop.gd`, `scripts/asfitas/title_ui.gd`, `scripts/asfitas_main.gd` (≈672/704/747/4541) |
| SFX | `scripts/audio_manager.gd`, `scripts/audio_director.gd`, `scripts/asfitas/options_ui.gd`, `assets/audio/ui_*.ogg` |
| Luz | `scripts/asset_library.gd` (`place*`), `scripts/asfitas/world_builder.gd` (≈1724–1740), novo `assets/shaders/fx_soft.gdshader` |
| Painel | `scripts/asfitas/floor_panel.gd`, `scripts/qa_playtest.gd` (≈1105–1120) |
| Desktop | `scripts/asfitas/desktop_ui.gd`, `scripts/asfitas/boot_sequence.gd`, novos `scripts/asfitas/os/*` |
| Missões/GUI | `scripts/game.gd` (`STORY_*`, `current_objective`), `scripts/hud.gd`, `scripts/asfitas/journal_ui.gd`, mapa, `scripts/asfitas/pause_ui.gd`, `scripts/asfitas/horror_ui.gd` |
| QA | `scripts/qa_playtest.gd`, `scripts/qa_autoplay.gd`, `tools/static_checks.py`, `C:/dm-work/run_qa_phases.sh` |
