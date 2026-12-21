# Diagnóstico completo do DreamMaze — 21/12/2026

**Pedido do autor (21/12/2026, 00:53, build 3.1):** “Rode um diagnóstico completo no jogo sobre tudo que é visual e faça uma lista de prioridades sobre elas. Erros de mecânica, erros visuais, erros de lógica, etc”.

- **Base:** `ui-v2` commit `15863a8` (o commit-base do slot `agent/c03_diagnostico`, `C:/dm-work/agents/slots/c03_diagnostico`). Nada de código do jogo foi alterado neste pedido — só este documento.
- **Pós-base (repositório principal, não commitado ainda em 21/12):** o autor já aplicou correções rápidas em `hud.gd`, `game.gd`, `settings_apply.gd`, `audio_director.gd`, `ele_presence.gd` e `asfitas_main.gd`. O que foi corrigido lá está marcado em §2.3 e **não** é cobrado como pendência; onde a correção ficou incompleta o item continua na tabela com a observação.
- **Como foi feito:** (1) leitura da skill do projeto e do código dos sistemas frágeis; (2) 53 execuções de fase de QA no slot (52 válidas + 1 chamada com nome errado), com `APPDATA` isolado e janela fora da tela (`qa_slot.sh`, semáforo global), **1.278 checks, 11 falhas em 4 fases**; (3) 434 capturas reais em luz normal (`light_audit`, `views`, `autoplay`, `*_real`, `ui_*`, `gui_kit`, `mapa`, `tutorial`, e as fases novas `elevador_visual`, `keypad_elevador`, `viagem_elevador`, `porta_manutencao`, `bilhete_mesa`…); (4) cada captura foi olhada com `vision_analyze`, com recorte/ampliação (`region`) e contraste levantado quando o grão VHS atrapalhava; (5) uma sonda própria (`scripts/qa/phase_c03_lab_dark.gd`, não versionada) para medir a luz da cabine de chegada; (6) varredura de lógica no código citando `arquivo:linha`.
- **Limites:** as capturas de QA são 1280×720 (é o `DM_RES` padrão do runner); a legibilidade em 1920×1080 só foi testada pelas fases `ui_sizes`/`mapa` (os PNGs `mapa_res_1920x1080.png` e `mapa_res_2560x1440.png`). O desktop KALI-OS/boot entrou pelas fases `desk_boot`, `desk_shell` e `desk_files` (§6.1); `desk_apps`, `desk_windows` e as fases de lógica `story`, `hide`, `keys`, `mobile`, `partitura`, `docs`, `journal_v6`, `map_pins`, `hud_objective`, `missions_table` e `visor3d` não foram rodadas (orçamento). `vision_analyze` erra texto pequeno sob grão: onde a leitura é incerta o texto diz “leitura incerta” e não vira item.
- **Evidências:** todas em `C:/dm-work/agents/slots/c03_diagnostico/shots/qa/e3_<fase>/` (PNG + `run.log` + `qa2_report.json`). A lista completa está em §5.

---

## 1. Resumo executivo

| | |
|---|---|
| Itens na tabela | **38** (P0: 0 · P1: 15 · P2: 23) |
| Causa raiz mais frequente | elevador procedural novo (b02): 4 itens (`planes`, `diag`, cabine na chegada, prompt do painel) |
| UI/UX | 9 itens (prompts “E examinar”, botão da Crisálida cortado, prompt sobre o cadeado, rodapé da morte, pausa, opções, título, acervo, HUD da chegada) |
| Lógica/mecânica (código + QA) | 9 itens, incluindo 1 correção pós-base **incompleta** (D-01) e 1 atalho que fura a morte (D-02) |
| Visuais de sala | 12 itens (quarto 86 % esmagado, parede do selo ilegível, máquinas, crisálida, escritório…) |
| Falhas de QA nesta rodada | `planes` 2/22, `diag` 4/100, `elevator_lab` 2/18, `prompt_sombra` 3/18 (resíduo conhecido a 720p); o resto verde |
| Fases PASSADAS e frias | `light_audit` 45/45, `views` 11/11, `props` 33/33, `autoplay` 76/76, `floors` 29/29, `escape` 17/17, `respawn` 35/35, `elevador_softblock` 36/36, `viagem_elevador` 58/58, `keypad_elevador` 57/57, `gui_kit` 74/74, `mapa` 39/39, `tutorial` 60/60… |

**Não há P0 confirmado** (nada que quebre o jogo ou perca progresso de forma reproduzível nesta bateria). O que mais se aproxima: **D-02** (a morte pode ser “cancelada” saindo para o desktop e reabrindo a fita, mantendo o progresso não salvo), **D-01** (o Drifter adormecido ainda acorda por visão depois do patch do autor) e **D-03** (o texto da escolha final da Crisálida aparece cortado no clímax do jogo).

---

## 2. Tabela priorizada

Legenda: **P0** quebra jogo/perda de progresso · **P1** atrapalha a experiência ou quebra a promessa do autor · **P2** polimento.
Categorias: MECÂNICA · VISUAL · LÓGICA · ÁUDIO · UX-TEXTO. Esforço: **P** (≤1 h) · **M** (1–3 h) · **G** (>3 h).

### 2.1 P1 — atrapalha a experiência / quebra a promessa

| ID | Cat. | Título | Sala / onde | Como reproduzir | Evidência | Correção sugerida | Esf. |
|---|---|---|---|---|---|---|---|
| **D-01** | LÓGICA | Drifter adormecido ainda acorda por **visão**: `_scan()` põe CHASE direto | Labirinto gerado (qualquer andar ≥ 1) | Chegar pelo elevador num labirinto gerado (Ele nasce DORMANT via `_spawn_ai`, `asfitas_main.gd:2361-2364`); andar até a linha de visão dele (cone 62°, 18 m) | Código: `ele_presence.gd:1434-1448` (`_scan` → `_set_state(State.CHASE)` sem checar DORMANT). O patch pós-base guardou `_on_heard_noise` (`:1516`) e `_on_saw_player` (`:1534`), mas `_scan` chama `_set_state` direto **e** `director.report_sight()` cai no `_on_saw_player` já guardado. Fase `floors`/`elevator_lab` não pegam (a chegada é no B2) | `if state == State.DORMANT: return` no topo de `_scan()` (ou só rodar `_scan` quando `activated`) e um check de QA que coloque o jogador no cone do Ele adormecido | P |
| **D-02** | MECÂNICA | “Sair da gravação” fura a morte: reabrir a fita devolve o estado da morte (não o save) | Tela SINAL PERDIDO → desktop → FITA 01 | Morrer → “Sair da gravação” → no desktop abrir FITA 01 → o jogo retoma com `_start_immediate(loc, false)` e a run **em memória** (`asfitas_main.gd:830-835`), que tem tudo o que foi pego depois do último objetivo, no ponto da morte. Pelo **CONTINUAR** do título (`:760-775`) o estado é o do save em disco (`load_run`) | Código: `asfitas_main.gd:5147-5161` (`_on_death_choice(1)` → `_to_desktop()` sem `restore_last_save`), `:816-841` (`_start_chapter`), `:778-795` (`_show_desktop`); contraste com `:5179-5188` (`_rebobinar_fita` → `Game.restore_last_save()`). Fases `death` 7/7 e `death_ui` 13/13 passam porque testam cada caminho isolado | Decidir um só contrato: em `_on_death_choice(1)` chamar `Game.restore_last_save()` (ou `Game.load_run()`) antes de `_to_desktop()`; ou, se o atalho for intencional, o CONTINUAR do título tem de usar a mesma run em memória. Check novo: morrer → sair → reabrir → comparar flags/itens com o save | M |
| **D-03** | UX-TEXTO | Botão da escolha da Crisálida **cortado**: “Se tornar uma mácula — abrir a Crisálida e en” | Crisálida (escolha final) | Chegar à escolha final (ou `--qa-phase=ui_choice` / `gui_kit`) | `shots/qa/e3_ui_choice/ui_choice.png` e `shots/qa/e3_gui_kit/gui_kit_escolha.png` (recorte: o texto termina em “e en”, sem reticências, com espaço sobrando à direita da caixa). `choice_ui.gd:152` `b.custom_minimum_size = Vector2(640, 56)`; texto em `asfitas_main.gd:4828` (“Se tornar uma mácula — abrir a Crisálida e entrar”) | Aumentar a largura mínima (~860 px) ou permitir 2 linhas (`autowrap`) no `UiButton`; alternativa: rótulo curto “Se tornar uma mácula — abrir a Crisálida”. Conferir a 1280×720 e 1920×1080 | P |
| **D-04** | VISUAL | Chegada ao B2 pelo elevador: dois quadros quase pretos com o prompt no centro | Labirinto/B2, chegada pelo elevador | `--qa-phase=elevator_lab` (chegada em B2 após a viagem) | `shots/qa/e3_elevator_lab/lab_arrival.png` e `lab_cabin_screen.png`: luminância média **0,024 / 0,023** (p95 0,07) — só HUD. Sonda `c03_lab_dark` (`e3b_c03_lab_dark/`): mesma pose **0,236** com e sem viagem e em 5 yaws → a cabine está acesa (`CabinCeilingLight` 1,90, `CabinFillLight` 0,95, `LeakLight` 0,85). O log da fase tem 2× `ELE SENTIU VOCÊ.` entre a troca de mundo e o `[LIFT] opening` | Reproduzir com a sequência exata de `_ride_elevator` (interação + clique no painel) e instrumentar `vhs`/`fade`/`death_flash`/câmera cinemática no instante do shot; ver D-05 (o susto/CATCH coincide) | M |
| **D-05** | MECÂNICA | Na chegada o Drifter alcança o jogador **dentro da cabine** e o jogador “atravessa” o corpo | Labirinto/B2, chegada (janela de carência de 16 s) | `--qa-phase=elevator_lab` (ficar parado na cabine) | `e3_elevator_lab/run.log`: `atravessou: t=27513 state=CHASE dist=0.10 drifter=[43.0,58.9] player=[43.0,58.8]` e `t=34256 state=PATROL dist=0.10`; check **FAIL** “jogador não atravessa o Drifter caçando — amostras=2 menor=0.10 m”. `DEATH #1 t=43381` a 22,8 s da chegada (gap ok) | O recuo por carência (`ele_presence.gd:1368-1373`) só dispara com `_catch_cooldown > 0`; no quadro em que ele chega o estado amostrado ainda é CHASE/PATROL. Fix mínimo: no laço de proximidade (`:1277-1280`) não promover a CHASE enquanto `_catch_cooldown > 0` (fazer o susto+RETREAT ali); ideal: cápsula física leve. Nota: o a21 já documentou como flake; nesta rodada reproduziu 2/2 amostras | M |
| **D-06** | ÁUDIO | Trilha de perseguição não toca no primeiro instante de CHASE a <5 m | Labirinto/B2 (e gerados) | `--qa-phase=elevator_lab` | `e3_elevator_lab/run.log`: `música no labirinto: { "": 1, "explore": 60 }; perto=1 (chase 0) longe=0` → **FAIL** “trilha de perseguição toca com o Drifter a < 5 m — 0/1”. `_update_threat_music` (`asfitas_main.gd:5194-5203`) só toca `chase` quando `threat_level() >= 2` (`ele_presence.gd:300-313`), avaliado a cada 0,25 s | Tocar `Music.play("chase", …)` já no `_set_state(CHASE)` (sinal) ou estender a histerese para pegar o 1º tick; no QA amostrar depois de 1 tick | P |
| **D-07** | VISUAL | Elevador novo (b02): perfil de aço **enterrado** na soleira e manchas 0,8 mm acima do piso | Elevador (corredor e todo labirinto) | `--qa-phase=diag` e `--qa-phase=planes` | `e3_diag`: **FAIL** ×4 “nada enterrado sob o piso — @MeshInstance3D sz=1.14x0.01x0.03” em corredor, labirinto_f-2/f1/f7, y=0,01; `e3_planes`: **FAIL** em corredor e labirinto, 3 ALTURA em y=0,013 vão=0,0008. Código: `elevator_builder.gd:324` `_box(Vector3(1.14, 0.014, 0.034), Vector3(0, 0.008, -0.136), _m_steel_bright)` — topo 0,015 abaixo do topo da soleira 0,03 (`:316`); `elevator_builder.gd:328-330` `_stain_floor(…, 0.0128, …)` sobre piso de topo 0,012 (`:318`) | Subir o perfil para y≈0,023 (topo 0,030) ou removê-lo; manchas para y=0,014 e/ou `render_priority`/polygon offset; re-rodar `diag` (100) e `planes` (22) até verde | P |
| **D-08** | UX-TEXTO | Prompt do cadeado de discos (GAVETA 03) desenhado **sobre os discos**, sem fundo | Arquivo Morto, gaveta do arquivista (MINERVA) | Mirar um disco do cadeado e ler o HUD | `shots/qa/e3_archive_real/archive_dial_0.png` (recorte 240,250–1040,620): “disco 1 · girar / E Examinar” cruza a base do 1º disco; sem cápsula; contraste baixo; os algarismos dos discos também não se leem | Enquanto um disco estiver focado, esconder o nome no HUD e mostrar a ação no próprio painel do cadeado (ou mover o prompt para a base da tela / aplicar scrim leve); aumentar o Label3D da letra atual | M |
| **D-09** | UX-TEXTO | Prompts de uma cláusula mostram sempre “E **examinar**” | HUD de interação (todo o jogo) | Mirar qualquer interato cujo rótulo não tenha “ — ”/“ - ” | `shots/qa/e3_ui_hud/ui_hud_corredor.png` (“retirar mapa / E Examinar”), `e3_elevator_lab/lab_arrival.png` (“usar o painel interno / E examinar”), `e3_quarto_real/quarto_panel_slide.png`, `e3_machine_real/machine_real_steam.png` (“válvula: agir”). Código: `hud.gd:394-403` `_split_prompt` devolve `"examinar"` no fallback | Fallback “interagir” (ou o 1º verbo do próprio rótulo: “E retirar”, “E usar”, “E abrir”) | P |
| **D-10** | LÓGICA | Tutorial de teclas só nasce em jogo novo — CONTINUAR nunca o mostra | Corredor inicial | Começar um jogo novo, fechar antes de completar as 10 dicas, CONTINUAR | `asfitas_main.gd:864-865` e `:1813` chamam `_tutorial_maybe_start()`; `_start_immediate` só chama quando `fresh` (`:846-848`), logo `_start_chapter`→`_start_immediate(loc,false)` (`:834`) e `_on_title_continue` (`:773`) não; a flag `tutorial_keys_done` fica false e não há outro gatilho (`:1891-1897`) | Chamar `_tutorial_maybe_start()` também depois de `_load_location("corredor")` não-fresh (respeitando `_tutorial_silenced()`) | P |
| **D-11** | VISUAL | Parede do “elevador que sumiu” é um plano preto ilegível | Labirinto, vão do elevador selado (andar da missão) | Chegar pelo elevador ao andar da missão, afastar-se ≥3,6 m sem olhar para trás | `shots/qa/e3_mudancas/mud_elevador_sumiu.png`: só se lê a legenda “A porta atrás de você não está mais lá.”; sem ela não se distingue parede de vazio (plano quase preto, luz difusa, sem junta/painel) | Usar os painéis/materiais do próprio labirinto no `ElevatorSeal` e uma luz rasa (ou `_lamp` baixa) no vão selado para o contraste da parede nova | P |
| **D-12** | VISUAL | Quarto? com 86 % dos pixels esmagados em uma das três poses; letreiro “ESTÚDIO” sem placa | Quarto? (andar 9) | `--qa-phase=light_audit` (pose 0) / `light_probe` | `e3_light_audit`: `quarto mean_min=0.018 dark_max=0.86` (o pior de todas as salas; `enfermaria` 0,63 e `maquinas` 0,52 vêm depois); `light_quarto_0.png`: piso e cantos somem, “ESTÚDIO” brilha como texto solto. `light_probe`: 6 omnis, a vermelha do teto (1,90, raio 7, sombra) é a única fonte ampla; uma omni âmbar está com energia 0,00 (A/B em `e3_light_probe/probe_quarto_0_*.png`) | Subir a luz de preenchimento do quarto (ou uma omni de piso), dar suporte ao letreiro e re-medir `light_audit` (alvo `dark_max` ≤ 0,70) | M |
| **D-13** | VISUAL | Parede deslizante do Quarto?: plano chapado com “tarja” preta, sem trilho nem corredor atrás | Quarto?, parede da bancada | `--qa-phase=quarto_real` (estado “parede aberta”) | `shots/qa/e3_quarto_real/quarto_panel_slide.png`: painel marrom estriado dominando o quadro, faixa preta horizontal uniforme (sem piso/parede/profundidade), cunhas pretas diagonais, sem folha deslocada visível; prompt “atravessar a parede / E examinar” solto sobre a tarja | Moldura/trilho na folha, luz fria baixa no corredor de trás (ponto de fuga visível) e um batente; conferir com `_shot` de dentro do corredor também | M |
| **D-14** | UX-TEXTO | Rodapé da tela de morte quase invisível; opção secundária apagada demais | Sinal Perdido (morte) | Morrer / `--qa-phase=death_ui` | `shots/qa/e3_ui_choice/ui_death_choice.png`, `e3_death_ui/death_black.png`: “a fita continuou gravando depois disso.” em cinza quase preto sobre preto; “Sair da gravação” quase some | Subir para `HorrorUI.DIM` (72 %) e/ou 16 px mono; o `• REC` e a linha pontilhada também estão fracos | P |
| **D-15** | VISUAL | Sala de Máquinas: forma circular preta sem leitura em primeiro plano; placa amarela ilegível; reflexos estourados no mezanino | Sala de Máquinas (andar 6) | `--qa-phase=light_audit` pose 0 / `machine_real` | `e3_light_audit/light_maquinas_0.png`: grande blob circular/oval preto no piso junto ao spawn (não se lê o que é), placa amarela do guarda-corpo ilegível, paredes superiores estouradas sem fonte | Identificar o objeto (provável tampa/bomba sem material/realce), dar material e luz rasante ou removê-lo; aumentar a placa; baixar `light_energy`/especular do mezanino | P |

### 2.2 P2 — polimento

| ID | Cat. | Título | Sala / onde | Como reproduzir | Evidência | Correção sugerida | Esf. |
|---|---|---|---|---|---|---|---|
| **D-16** | VISUAL | Atrás do spawn do corredor é breu total | Corredor inicial, 180° | `--qa-phase=views` pose 2 | `e3_views/view_corredor_2.png` (média ~0,02 — só grão e HUD), `light_audit` corredor `mean_min=0.045 dark_max=0.29` | Uma lâmpada de fim de corredor ou parede com detalhe mínimo na parede sul | P |
| **D-17** | VISUAL | Corredor com 767 draw calls (demais salas 136–385) | Corredor | `--qa-phase=views` | `e3_views/run.log`: `FPS ≥ 30 em corredor — min=164 avg=165 draws=767` (escritório 263, arquivo 136) | Agrupar malhas/decalques do corredor (props pequenos, papéis) ou MultiMesh | M |
| **D-18** | UX | Plaqueta “ELEVADOR” do mapa encostada na borda do labirinto e sem indicar o vão | Mapa (papel), camadas de labirinto | `--qa-phase=mapa` | `e3_mapa/mapa_b2.png`: plaqueta vermelha logo abaixo do retângulo, ícone tocando a borda; textos “ROD”, rodapés e “REC” com contraste baixo | Desenhar a abertura do elevador no bitmask (vão sul) e afastar a plaqueta 8 px; corpo maior nos textos de comando | P |
| **D-19** | UX | Acervo: paginação “01/02” e botão “Combinar” quase invisíveis; modelo 3D do mapa = 3 planos cinza + faixa vermelha | Inventário (Acervo) | `--qa-phase=ui_acervo` | `e3_ui_acervo/ui_acervo_lista.png`, `ui_acervo_item3d.png` | Subir paginação/estado desabilitado para `DIM`; dar cartografia mínima ao modelo do mapa (textura/linhas) ou usar o design do documento | P |
| **D-20** | UX | Pausa: descendentes de “Sair para o menu”/“último ponto” encostam na borda do botão; `• REC` quase some; menu sem backdrop | Pausa | `--qa-phase=ui_pauseopts` | `e3_ui_pauseopts/ui_pause.png` (relato de visão: p de “para” toca a borda inferior; `REC` vermelho escuro sobre preto) | Aumentar a altura do botão (ou padding inferior) e usar o vermelho de `HorrorUI.BLOOD`; leve gradiente lateral já existente | P |
| **D-21** | UX | Título: “Continuar” desabilitado quase ilegível e com uma faixa clara atravessando; caixa SLOT encostada no botão | Título | `--qa-phase=ui_menu` (sem save) | `e3_ui_menu/ui_menu_continue_off.png` | Estado desabilitado em 13 % + sufixo “— sem gravação”; afastar a caixa SLOT 16 px; `SP · 0:00:01` mais claro | P |
| **D-22** | UX | Opções: lista abre no meio (“20 / 62”) com linha cortada no topo; 62 linhas; valores com caixa mista; alinhamento irregular | Opções | `--qa-phase=ui_pauseopts` / `opcoes` | `e3_ui_pauseopts/ui_options.png` | Fade no topo da lista, agrupar em sub-abas (Vídeo/Áudio/Controles/Acessibilidade), padronizar caixa dos valores e eixo da coluna | M |
| **D-23** | UX-TEXTO | `machine_real_steam`: “Vapor. A ordem está errada.” e “● SALVO · OBJETIVO CONCLUÍDO” juntos | Sala de Máquinas | `--qa-phase=machine_real` | `e3_machine_real/machine_real_steam.png` (flash_saved de 3 s do objetivo anterior sobrevive ao aviso de erro) | `notify()`/erro limpa o `flash_saved` (ou `flash_saved` deixa de mostrar “OBJETIVO CONCLUÍDO” quando há subtítulo de erro) | P |
| **D-24** | VISUAL | Vapor em bloco retangular pixelado, com um “A” solto no jato | Sala de Máquinas, válvula A | `--qa-phase=machine_real` | `e3_machine_real/machine_real_steam.png` (jato cinza de bordas “escadinha”; o “A” deve ser o Label3D da válvula atrás) | Partículas ou shader de fumaça em vez do quad; conferir o Label3D “A” (pode estar aceso atrás do vapor) | M |
| **D-25** | VISUAL | Crisálida: faixa central do piso quase preta (lê como vazio); anéis verdes no chão parecem decalque solto; hotspot no monólito não ilumina o piso | Crisálida (andar 10) | `--qa-phase=light_audit` pose 0 | `e3_light_audit/light_crisalida_0.png` | Piso central com material claro o suficiente (ou reflexo), base dos anéis nos pedestais, luz do monólito com queda suave | M |
| **D-26** | VISUAL | Escritório: halo da arandela deslocado do disco; viga do teto “solta”; papéis chapados | Escritório | `--qa-phase=views` pose 1 | `e3_views/view_escritorio_1.png` (brilho circular abaixo/direita do disco; viga no canto superior direito) | Reposicionar a omni/luminária; encaixar a viga; dar leve espessura/ombra aos papéis | P |
| **D-27** | VISUAL | Achados: bloco azulado claro no fundo lê como quad emissivo chapado | Achados e Perdidos | `--qa-phase=views` pose 0 | `e3_views/view_achados_0.png` (bloco retangular claro à esquerda, sem sombra) | Identificar o prop (leitura incerta: pode ser placa/quadro) e tirar o tom chapado ou texturizar | P |
| **D-28** | VISUAL | Porta de manutenção: sem batente/fresta legível, folha “colada” na parede; placa grande demais; maçaneta minúscula | Corredor, porta de manutenção | `--qa-phase=porta_manutencao` | `e3_porta_manutencao/frente.png` | Batente com reentrância (2–3 cm) e fresta escura perimetral; reduzir placa; aumentar maçaneta | M |
| **D-29** | VISUAL | Capela: vela cilíndrica com bloom que estoura a silhueta; estatueta da quina parece flutuar | Capela | `--qa-phase=chapel_real` | `e3_chapel_real/chapel_candles_lit.png` | Baixar o bloom da chama, modelar cera/pavio; assentar a estatueta no altar | P |
| **D-30** | VISUAL | Cartaz do tutorial: subtítulo e rodapé (\"SEM MAPA NÃO HÁ SAÍDA\", \"AFIXE NA PAREDE\") ilegíveis; coluna esquerda desalinhada | Corredor, cartaz “OPERAÇÃO DA CÂMERA” | `--qa-phase=tutorial` | `e3_tutorial/tutorial_cartaz_perto.png` | Corpo maior no subtítulo/rodapé; largura fixa para os keycaps | P |
| **D-31** | VISUAL | Acervo/escritório/cofre: silhuetas de fundo somem no preto e sujam a leitura | Acervo | `--qa-phase=ui_acervo` | `e3_ui_acervo/ui_acervo_lista.png` | Clarear levemente o fundo ou remover silhuetas | P |
| **D-32** | LÓGICA | Som `caught` toca antes da guarda de `_on_caught` (som duplicado se chamado com modal aberto) | Qualquer morte | Código | `asfitas_main.gd:5118-5120`: `Audio.play_sfx("caught", -6.0)` antes de `if mode != "game" or _death_choice_open: return` | Mover o som para depois da guarda | P |
| **D-33** | LÓGICA | Snapshot do save por objetivo pode gravar `room_plans` defasado | Save / rebobinar | Código | `game.gd:757-779`: `snap = run.duplicate(true)` antes de `save_game()` sincronizar `run["room_plans"] = room_plans` (`:1025`); `restore_last_save`/`rewind_to_run_save` repõem `room_plans` do snapshot | `run["room_plans"] = room_plans` antes do `duplicate` em `record_objective_save` | P |
| **D-34** | LÓGICA | `rewind_to_run_save(index)` descarta a própria entrada (`slice(0, index)`) e o índice volta a ser reusado | Menu FITAS > rebobinar | Código | `game.gd:814-824`: `keep = run_saves.slice(0, index)`; `run_saves = keep`; depois `save_game(true)`. A lista encolhe e o “ponto” escolhido some | Confirmar se é intencional (rebobinar = refazer o objetivo); se não, `slice(0, index + 1)` | P |
| **D-35** | LÓGICA | Andares −3/−1: rodapé diz “SEM ACESSO” mas `_floor_gate_reason` não os trata | Elevador (painel) | Código + `--qa-phase=floors` | `asfitas_main.gd:3255-3278` (sem regra para −3/−1) e `:3310-3314` (`_travel_to_floor` → “Este andar não tem parada.”); `floor_panel` mostra B3/B1 apagados (`floor_panel.png` do `elevator_lab`) | Se o botão está desabilitado, alinhar o texto; senão, mensagem “SEM ACESSO” em `_on_floor_selected` | P |
| **D-36** | ÁUDIO/UX | Avisos do elevador no substítulo + prompt; `ELE SENTIU VOCÊ` aparece 2× antes de as portas abrirem | Chegada ao B2 | `--qa-phase=elevator_lab` | `e3_elevator_lab/run.log`: 2× `ELE SENTIU VOCÊ.` antes de `[LIFT] opening`; `lab_arrival.png` já mostra o subtítulo | Segurar o `threat` de verdade até `ride_phase = ""` (hoje `_ride_hold_threat_tick` depende do `_process`; 2 sustos escapam) e revisar o textual repetido | P |
| **D-37** | VISUAL | Editor do `leia-me.txt`: numeração de linhas pares (2, 4, 6, 8) desalinhada do texto com quebra automática (os números caem no meio do parágrafo) | Desktop KALI-OS (`leia-me.txt`) | `--qa-phase=desk_shell` | `e3_desk_shell/desk_shell.png` | Desacoplar a numeração do *word wrap* (numerar por item de linha lógico ou desligar wrap) | P |
| **D-38** | UX-TEXTO | Tela de login do boot: rótulos em inglês (`USER`/`PASSWORD`) e erro em português (`SENHA INCORRETA`); nenhum botão/indicação de confirmação nem estado visual de erro no campo | Boot KALI-OS, login | `--qa-phase=desk_boot` | `e3_desk_boot/boot_login_erro.png`, `boot_login_ok.png` | Padronizar em PT (“USUÁRIO”/“SENHA” + “ENTER entrar”) e marcar a borda do campo em erro | P |

### 2.3 Corrigido depois da base (não reportar como pendente)

Confirmado no diff não commitado do repositório principal (`C:/Users/lucas/Documents/Projetos programação/DreamMazeCarlito`, *Depois* de `15863a8`) e nas capturas desta rodada (base):

1. **Prompt sem cápsula preta + nome branco** — `hud.gd` (remoção de `_prompt_scrim`/`_fit_prompt_scrim`, `_prompt_name` em `Color(1,1,1)`). Na base o prompt aparecia com uma **faixa preta de largura total** atravessando a tela (`e3_views/view_escritorio_0.png`, recorte y 330–470; `e3_ui_hud/ui_hud_corredor.png`; `e3_chapel_real/chapel_candles_lit.png`). **Corrigido após a base** — não repetir.
2. **Rótulo “criatura” sem “(drifter)”** — `settings_apply.gd` `option_descs()`: “criatura (drifter)” → “criatura”. Corrigido após a base.
3. **Volumes mais baixos** (geral/criatura/música de caçada) — `game.gd` `DEFAULTS` (0,85→0,78 etc.), `settings_apply.gd` `BUS_MAP` (recortes fixos em dB), `audio_director.gd` `_key_db()` (`chase` −5 dB, `tension` −1,5 dB), `ele_presence.gd` volumes dos players (−3→−6, −7→−10, −2→−8). Na base o `ui_options.png` mostra “Volume geral 85 %”. Corrigido após a base.
4. **DORMANT não acorda por ruído + relocaliza longe na chegada** — `ele_presence.gd`: guarda em `_on_heard_noise` e `_on_saw_player`; `rebuild_navigation` chama `_relocate_far()` quando DORMANT; `asfitas_main._run_ai_smoke` passou a usar `activate("patrol")`. **Parcial**: a **visão** continua acordando (ver D-01).

Observação: a FASE `prompt_sombra` mede justamente o halo/contraste que a correção pós-base mudou; os 3 FAIL a 1280×720 (`porta branca da manutenção`, `laptop`, `bilhete`) são o resíduo já documentado no BUILD_REPORT (legível por visão; passa a 1920×1080) e tendem a mudar de valor depois do prompt novo.

---

## 3. Por sala

> “Bom” = o que a captura/medição sustenta. “Fraco” = o que a visão/medição acusou. Onde a visão leu texto pequeno de forma duvidosa, o item está marcado como leitura incerta e não entrou na tabela.

### Corredor (andar 0)
- **Bom:** `light_audit` 45/45 no geral (corredor `mean_min=0.045 dark_max=0.29 hi=0.001 blob=0.004`); o cartaz “OPERAÇÃO DA CÂMERA” é legível de perto (WASD/MOUSE/SHIFT/CTRL/E/F/Q e M/TAB/J/Z/R/C/ESC); 164–165 fps; tutorial (`tutorial` 60/60) e porta de manutenção (`porta_manutencao` 31/31) verdes.
- **Fraco:** pose 180° sem luz (D-16); 767 draw calls (D-17); cartaz com microtexto ilegível (D-30); porta de manutenção sem batente (D-28); na base o prompt usava faixa preta (2.3).
- **Evidências:** `e3_light_audit/light_corredor_*.png`, `e3_views/view_corredor_*.png`, `e3_autoplay/01_corredor.png`, `e3_tutorial/*`, `e3_porta_manutencao/*`.

### Escritório (andar 1)
- **Bom:** sala mais “mobiliada” (mesa, armário de aço, quadro de cortiça, estante, janela, poltrona, abajur de pescoço); `office_real` 25/25 (fechadura do armário, portas abrindo ±70°, itens, gaveta, telefone, tampa do laptop — `office_cabinet_open.png` mostra a nota de diário com o design do papel e `1 / 2` no canto); `bilhete_mesa` 26/26; `laptop` 36/36.
- **Fraco:** halo da arandela deslocado e viga “solta” (D-26); papéis chapados (sem sombra de contato); mesa grande demais em relação à poltrona (leitura); `mean_min=0.065 dark_max=0.43`.
- **Evidências:** `e3_views/view_escritorio_0..3.png`, `e3_autoplay/03_escritorio.png`, `03_labirinto_andar1.png`, `e3_office_real/*`, `e3_bilhete_mesa/*`.

### Achados e Perdidos (andar 2)
- **Bom:** a sala mais bem exposta (`mean_min=0.102 dark_max=0.05 blob_max=0.017`); estantes com caixas/livros; `doors_real` 21/21.
- **Fraco:** bloco azulado chapado no fundo (D-27, leitura incerta); prateleiras finas e salão muito vazio (leitura).
- **Evidências:** `e3_light_audit/light_achados_*.png`, `e3_views/view_achados_0..3.png`, `e3_autoplay/05_achados.png`.

### Arquivo Morto (andar 3)
- **Bom:** cadeado físico de 7 discos com letras (`archive_real` 15/15; `archive_dial_open.png`); placa “GAVETA 03” e mesa de leitura; `mean_min=0.046 dark_max=0.48`.
- **Fraco:** prompt do HUD sobre os discos (D-08); letras dos discos e o “GAVETA 03” leem-se mal sob grão (leitura incerta: a visão chegou a ler “GAVETA 09”); três “ALTURA” de decalque no piso (D-07).
- **Evidências:** `e3_archive_real/*`, `e3_views/view_arquivo_*.png`, `e3_light_audit/light_arquivo_*.png`.

### Enfermaria (andar 4)
- **Bom:** móbile que gira (`nursery_real` 14/14), 5 teclas físicas da caixa de música; `nursery_event` (11 checks no BUILD_REPORT) cobre a sequência de terror.
- **Fraco:** segunda sala mais escura (`mean_min=0.035 dark_max=0.63`); `nursery_keys_open_note.png`/`nursery_real_done.png` não analisados um a um (só o log).
- **Evidências:** `e3_light_audit/light_enfermaria_*.png`, `e3_views/view_enfermaria_*.png`, `e3_nursery_real/*`.

### Capela (andar 5)
- **Bom:** 3 velas com luz/chama individuais, altar com ídolo e cavidade ciano; `chapel_real` 8/8 (ordem errada apaga, ordem certa acende e libera a nota).
- **Fraco:** bloom da vela estoura; estatueta da quina parece flutuar (D-29); `mean_min=0.046 dark_max=0.44`.
- **Evidências:** `e3_chapel_real/*.png`, `e3_light_audit/light_capela_*.png`.

### Sala de Máquinas (andar 6)
- **Bom:** caldeiras rotuladas (“CALDEIRA 1/2”), 3 válvulas giráveis, 3 soquetes de fusível, nacele do gerador, porta pantográfica; `machine_real` 18/18.
- **Fraco:** blob circular preto no piso (D-15), placa amarela ilegível, vapor em bloco (D-24), feedback “SALVO” + “ordem errada” juntos (D-23); `mean_min=0.042 dark_max=0.52`.
- **Evidências:** `e3_light_audit/light_maquinas_*.png`, `e3_machine_real/*.png`, `e3_autoplay/13_maquinas.png`.

### Poço de Carga (andar 6, fora do painel) · Lavanderia (andar 8) · Corredor da Calha / Câmara Escura (andar 9) · Andar 7
- **Medições:** `poco_carga mean_min=0.143 dark_max=0.20`; `lavanderia 0.054 / 0.43`; `corredor_calha 0.346 / 0.25` (**muito claro** para um corredor de metal — o mais claro do jogo, quase o dobro de qualquer sala); `camara_escura 0.040 / 0.49`; `floor_7 0.078 / 0.22`.
- **Não verificado visualmente:** estas salas não têm fase de captura própria nesta rodada (só as 3 poses do `light_audit`; nenhuma foi analisada individualmente por visão) → **NÃO ANALISADO** para composição/arte.
- **Evidências:** `e3_light_audit/light_{poco_carga,lavanderia,corredor_calha,camara_escura,floor_7}_*.png`, `e3_views/view_labirinto_*.png`, `e3_floors` (29/29), `e3_mudancas` (19/19).

### Quarto? (andar 9)
- **Bom:** `quarto_real` 13/13 (3 soquetes, parede que desliza), `light_probe` 20 capturas A/B.
- **Fraco:** D-12 (86 % esmagado, `mean_min=0.018`), D-13 (parede deslizante não lê), letreiro “ESTÚDIO” (D-12).
- **Evidências:** `e3_light_audit/light_quarto_*.png`, `e3_views/view_quarto_*.png`, `e3_quarto_real/quarto_panel_slide.png`, `e3_light_probe/probe_quarto_*`.

### Crisálida (andar 10)
- **Bom:** cápsulas com corpos suspensos, anéis verdes, monólito central com luz no topo; `light_audit` `0.091 / 0.11` (sem estouro).
- **Fraco:** D-25 (piso central vazio), escala das cápsulas vs. pé-direito, cápsulas cortadas nas bordas do enquadramento.
- **Evidências:** `e3_light_audit/light_crisalida_*.png`, `e3_views/view_crisalida_*.png`, `e3_autoplay/15_crisalida.png`, `16_escolha_final.png`, `17_final.png`.

### Labirinto (B2 e gerados)
- **Bom:** B2 `mean_min=0.115 dark_max=0.11`, gerado `light_audit` labirinto ok; Drifter = silhueta preta + 2 olhos (`close_labirinto_drifter_normal.png`, `face_dot=1.00`, silhueta 6 pretas + 1 olho); `nav` 7/7, `facing` 4/4, `floors` 29/29, `mazegrid` (24 no BUILD_REPORT), `escape` 17/17 (com 2 avisos “plan vazio” do planejador do QA, sem falha de check).
- **Fraco:** D-01 (visão acorda o Dormant), D-04/D-05/D-36 (chegada B2), D-11 (elevador selado).
- **Evidências:** `e3_elevator_lab/*`, `e3b_c03_lab_dark/*`, `e3_light_audit/light_labirinto_*.png`, `e3_views/view_labirinto_*.png`, `e3_autoplay/18_labirinto_drifter.png`.

### Elevador (cabine, painel, viagem)
- **Bom:** `elevador_visual` 35/35, `keypad_elevador` 57/57 (visor `B2`, teclado 3×4 em relevo, carcaça com 6 parafusos), `viagem_elevador` 58/58 (portas fecham 1,15 s, descida 5,05 s, preto, fade-in, ~5 s de muzak, chegada, 13,8 s no total), `elevador_softblock` 36/36, `som_elevador` 26/26, `floors` 29/29.
- **Fraco:** D-07 (perfil enterrado + manchas), D-04 (chegada escura no B2 — a cabine está acesa; ver sonda), D-35 (−3/−1). `keypad_elevador/kp_seletor_aberto.png` tem média 0,038 (o seletor sobre a cabine escura) — **leitura** de layout não feita.
- **Evidências:** `e3_elevador_visual/*`, `e3_keypad_elevador/*`, `e3_viagem_elevador/*`, `e3_elevator_lab/floor_panel.png`.

### Desktop / boot / título / pausa / opções / mapa / diário / acervo / morte
- **Bom:** `ui_menu` 25/25 (título com CRT, cadeira, `01 Novo jogo`…`05 Sair`, caixa `SLOT · FITA 01`), `ui_pauseopts` 22/22, `gui_kit` 74/74 (hover/foco/modal/morte/opções), `ui_choice` 13/13, `ui_sizes` 19/19, `ui_acervo` 19/19 (26 capturas de itens 3D), `mapa` 39/39 (12 PNGs em 720/1080/1440 e 4:3), `ui_hud` 17/17, `fitas2` 9/9, `desk_*` (ver §6), `respawn` 35/35, `death` 7/7, `death_ui` 13/13, `tape_save` 12/12, `continue` 9/9.
- **Fraco:** D-03 (botão da escolha cortado), D-14 (rodapé da morte), D-20 (pausa), D-21 (título), D-22 (opções), D-18 (mapa), D-19/D-31 (acervo), D-09 (prompt “E examinar”), D-34 (rebobinar).
- **Evidências:** `e3_ui_menu/*`, `e3_ui_pauseopts/*`, `e3_gui_kit/*`, `e3_ui_choice/*`, `e3_ui_hud/*`, `e3_ui_acervo/*`, `e3_mapa/*`, `e3_death_ui/*`, `e3_death/*`, `e3_autoplay/16_escolha_final.png`.

---

## 4. Erros de lógica e mecânica (código + QA)

Além dos itens já tabelados (D-01, D-02, D-05, D-06, D-10, D-32…D-36), o que a leitura do código levanta:

1. **DORMANT incompleto (D-01).** `ele_presence.gd:1434-1448`: `_scan()` não consulta `state`; `_physics_process` (`:1287-1292`) chama `_scan()` justamente no ramo DORMANT quando `activated == false`. O patch pós-base fechou ruído e `_on_saw_player`, mas `_scan()` continua chamando `_set_state(CHASE)` e `activated = true`. Também `_scan()` ignora `player.hidden` (retorna cedo, ok, `:1435`).
2. **Dois contratos para o mesmo botão de morte (D-02).** `_on_death_choice(1)` → `_to_desktop()` não restaura o save; `_start_chapter` retoma da memória; `_on_title_continue` recarrega do disco. A morte tem três finais diferentes (Rebobinar = perde o que veio depois do último objetivo; Sair+reabrir = mantém tudo; Sair+Título+Continuar = volta ao save).
3. **Carência de chegada furada (D-05).** `_do_chase` (`:1367-1374`) só faz `scare(0.8)+RETREAT` quando `_catch_cooldown > 0`; mas o gatilho de proximidade de `_physics_process` (`:1277-1280`) promove PATROL/STALK/INVESTIGATE/SEARCH a CHASE **mesmo com o cooldown ativo** — nesse frame o `_do_chase` do mesmo tick vê CHASE e distância < reach+0,5 e recua; se a distância for medida no próximo sample, o estado já é CHASE/PATROL a 0,10 m (foi o que a fase registrou duas vezes: `t=27513 CHASE`, `t=34256 PATROL`).
4. **Música de caçada atrasada (D-06).** `_update_threat_music` (`:5194-5203`) depende de `ele.threat_level()` (`ele_presence.gd:300-313`), chamado no tick de 0,25 s do `_process`; o primeiro sample de CHASE a <5 m saiu com “explore” e a checagem `near == 0 or near_chase/near >= 0.6` reprovou (0/1).
5. **Snapshot do objetivo com `room_plans` defasado (D-33)** e **`rewind_to_run_save` descartando a entrada escolhida (D-34)** — `game.gd:757-779`, `:804-832`.
6. **`caught` antes da guarda (D-32)** — `asfitas_main.gd:5118-5120`.
7. **Tutorial só em `fresh` (D-10)** — `asfitas_main.gd:864-865`, `:834`, `:773`, `:1813`.
8. **Andares −3/−1 sem regra (D-35)** — `asfitas_main.gd:3255-3278`, `:3310-3314`; o rodapé do painel promete “SEM ACESSO” (`floor_panel`), o `_travel_to_floor` responde “Este andar não tem parada.”.
9. **`_on_caught` fecha modais e pausa a árvore** (`:5126-5128`) antes do fade: correto, mas o `get_tree().create_timer(0.45)` e o `_fade_to` só terminam porque o nó `main` é `PROCESS_MODE_ALWAYS` — se algum dia o `main` mudar de modo, a tela de morte congela. Anotado como risco, não como bug.
10. **Elevador sumido só no andar da missão (comportamento a11 confirmado por `elevador_softblock` 36/36)** — ao voltar da sala para o labirinto do andar da missão o elevador continua selado até o objetivo da sala fechar (`_sync_elevator_vanish_rule`, `:5241-5258`). É coerente com a regra, mas significa que **sair da sala sem resolver o objetivo deixa o jogador sem elevador** naquele andar: se o objetivo depender de outro andar (não é o caso na cadeia atual), viraria soft block. Um teste `--qa-phase=floors` já cobre o “volta da sala acorda o Ele”; sugiro um check explícito “sala visitada sem objetivo → elevador continua selado até o objetivo fechar”.
11. **`Game.current_objective()` devolve `""` no `floor_7`** (`game.gd:481-482`) e `_spawn_ai` só existe no labirinto (`asfitas_main.gd:2354-2355`): o andar 7 é um extra sem missão nem Drifter — coerente, mas o HUD fica sem objetivo lá (por design).
12. **`_on_story_event` ignora spawn/ativação na Capela** (`:2389-2390`) — a regra do abrigo está no código; `chapel_real` confirma.

**Não verificados por falta de fase nesta rodada** (candidatos a investigar): `--qa-phase=story` (94 checks, 12–15 min — não rodada por orçamento; cobre a cadeia inteira com `debug_noai`), `hide` (esconderijo), `keys`, `mobile`, `partitura`, `docs`/`docs_fit`, `journal_v6`, `map_pins`, `hud_objective`, `missions_table`, `desk_windows` (2 checks conhecidos), `desk_apps`, `opcoes` (76 checks) e `visor3d` (43). O `story` é o que fecha a lacuna mais importante da parte de lógica.

---

## 5. Lista de evidências

Todas as evidências estão no slot `C:/dm-work/agents/slots/c03_diagnostico/shots/qa/` (relativas abaixo). Cada pasta tem `run.log` (checks, `[BUG]`, `[LIFT]`, `[SAVE]`) e `qa2_report.json`.

**Fases rodadas (52 válidas + 1 chamada inválida “fits2” por erro de digitação do nome):**

| Fase (tag e3) | Resultado | PNGs | Observação |
|---|---|---|---|
| `light_audit` | **PASS 45/45** | 45 | 3 poses × 15 salas; `[LIGHT]` por sala |
| `views` | PASS 11/11 | 44 | 4 yaws × 11 salas; FPS/draw calls |
| `props` | PASS 33/33 | 0 | nada flutuando/atravessando (os 3 ALTURA do `planes` são do bico/soleira) |
| `planes` | **FAIL 20/22** | 0 | 3 manchas da cabine a 0,8 mm do piso (corredor, labirinto) → D-07 |
| `diag` | **FAIL 96/100** | 0 | perfil de aço enterrado na soleira ×4 → D-07 |
| `autoplay` | PASS 76/76 | 20 | fluxo completo até o final |
| `office_real` | PASS 25/25 | 6 | armário/fechadura/laptop/telefone/gaveta |
| `doors_real` | PASS 21/21 | 4 | porta arrastável/entreaberta |
| `archive_real` | PASS 15/15 | 8 | cadeado de discos |
| `chapel_real` | PASS 8/8 | 5 | velas na ordem |
| `nursery_real` | PASS 14/14 | 2 | móbile/teclas/sequência |
| `machine_real` | PASS 18/18 | 11 | fusíveis/válvulas/vapor |
| `quarto_real` | PASS 13/13 | 2 | soquetes/parede |
| `elevator_lab` | **FAIL 16/18** | 12 | música de perseguição 0/1 (D-06), atravessar 0,10 m (D-05) |
| `floors` | PASS 29/29 | 12 | andares, Dormant ao chegar, 30 s de caçada |
| `escape` | PASS 17/17 | 9 | 2 avisos `plan vazio` do planejador (sem falha) |
| `continue` | PASS 9/9 | 1 | save do Lucas (cópia) |
| `tape_save` | PASS 12/12 | 2 | abrir fita não zera o save |
| `death` / `death_ui` | PASS 7/7 · 13/13 | 6 · 2 | Rebobinar/Sair, Sinal Perdido |
| `mudancas` | PASS 19/19 | 2 | elevador sumiu, ramais sem papel |
| `respawn` | PASS 35/35 | 16 | renasce na sala do save |
| `elevador_softblock` | PASS 36/36 | 15 | regra a11 (sumiço por andar) |
| `elevador_visual` | PASS 35/35 | 7 | corredor + labirinto, noite |
| `keypad_elevador` | PASS 57/57 | 11 | geometria/interação/visor |
| `viagem_elevador` | PASS 58/58 | 7 | 13,8 s, tempos e sons |
| `som_elevador` / `som_porta` | PASS 26/26 · 22/22 | 0 · 1 | OGGs do SoundCraft |
| `tutorial` | PASS 60/60 | 18 | cartaz + 10 dicas |
| `porta_manutencao` | PASS 31/31 | 9 | vão real na parede |
| `bilhete_mesa` | PASS 26/26 | 8 | bilhete plano no tampo |
| `ui_menu` / `ui_pauseopts` | PASS 25/25 · 22/22 | 7 · 2 | título/pausa/opções |
| `ui_hud` / `ui_choice` | PASS 17/17 · 13/13 | 5 · 2 | HUD e escolhas |
| `ui_acervo` | PASS 19/19 | 26 | inventário + 13 itens 3D |
| `ui_sizes` | PASS 19/19 | 3 | 3 resoluções |
| `gui_kit` | PASS 74/74 | 23 | botões/painéis/modal |
| `mapa` | PASS 39/39 | 12 | B2, andar 4, corredor, 720/1080/1440, 4:3 |
| `fitas2` | PASS 9/9 | 4 | menu FITAS/FITA 02 |
| `nav` / `facing` | PASS 7/7 · 4/4 | 3 · 1 | navegação do Drifter / encarar |
| `bateria` | PASS 17/17 | 11 | HUD da bateria |
| `teclas` / `texto_pausa` | PASS 26/26 · 8/8 | 5 · 1 | M/TAB, textos da pausa |
| `light_probe` | PASS 1/1 | 20 | A/B de luz no quarto e capela |
| `prompt_sombra` | **FAIL 15/18** | 5 | resíduo conhecido em 720p (2.3) |
| `c03_lab_dark` (e3b) | PASS 1/1 | 5 | sonda da luz da cabine (D-04) |

**Capturas citadas na tabela** (todas relativas a `shots/qa/`):

- `e3_elevator_lab/lab_arrival.png`, `lab_cabin_screen.png`, `approach_01..03.png`, `close_labirinto_drifter_normal.png`, `close_labirinto_drifter_nv.png`, `floor_panel.png`, `death_01.png`
- `e3b_c03_lab_dark/c03_arrival_as_is.png`, `c03_after_ride_panel.png`, `c03_after_ride_doors.png`, `c03_no_ride_panel.png`, `c03_no_ride_doors.png`
- `e3_ui_choice/ui_choice.png`, `ui_death_choice.png`; `e3_gui_kit/gui_kit_escolha.png`, `gui_kit_pausa.png`, `gui_kit_opcoes.png`
- `e3_ui_hud/ui_hud_corredor.png`, `ui_hud_estado.png`, `ui_hud_legenda.png`
- `e3_ui_pauseopts/ui_pause.png`, `ui_options.png`; `e3_ui_menu/ui_menu_title.png`, `ui_menu_continue_off.png`
- `e3_ui_acervo/ui_acervo_lista.png`, `ui_acervo_item3d.png`
- `e3_mapa/mapa_b2.png`, `mapa_andar00_corredor.png`, `mapa_andar04_labirinto_voce.png`
- `e3_death_ui/death_black.png`, `pause_freeze.png`; `e3_mudancas/mud_elevador_sumiu.png`
- `e3_light_audit/light_{quarto,maquinas,crisalida,capela,enfermaria,arquivo,escritorio,corredor,labirinto,floor_7,lavanderia,poco_carga,corredor_calha,camara_escura,achados}_0..2.png`
- `e3_views/view_{corredor,escritorio,achados,arquivo,enfermaria,capela,maquinas,quarto,crisalida,labirinto,floor_7}_0..3.png`
- `e3_tutorial/tutorial_cartaz_perto.png`, `tutorial_passo5_interagir.png`, `tutorial_passo7_mapa.png`
- `e3_porta_manutencao/frente.png`; `e3_chapel_real/chapel_candles_lit.png`; `e3_office_real/office_cabinet_open.png`
- `e3_machine_real/machine_real_steam.png`, `machine_real_start.png`; `e3_quarto_real/quarto_panel_slide.png`
- `e3_archive_real/archive_dial_0.png`, `archive_dial_open.png`; `e3_autoplay/01_corredor.png`, `03_escritorio.png`, `03_labirinto_andar1.png`, `18_labirinto_drifter.png`, `15_crisalida.png`, `16_escolha_final.png`
- `e3_light_probe/probe_quarto_0_*.png`, `probe_capela_0_*.png`

**Arquivos temporários (fora do commit):** a sonda `scripts/qa/phase_c03_lab_dark.gd` foi removida do slot depois da rodada (cópia em `shots/qa/e3b_c03_lab_dark/phase_c03_lab_dark.gd.txt`); `C:/dm-work/agents/scratch/c03/lab_arrival_bright.png` (captura levantada 6× para leitura).

---

## 6. Fim da rodada — acrescentos

### 6.1 Desktop KALI-OS e boot (fases `desk_boot` 9/9, `desk_shell` 18/18, `desk_files` 20/20)

- **Bom:** `desk_shell.png` — barra superior (`▾ Aplicativos`, abas Arquivos/Terminal/`leia-me.txt`, `● FITA_03 eris 89% 03:13`), coluna de ícones (Fitas, leia-me.txt, Rebobinar, Terminal, Lixeira), janela Arquivos em `/home/eris/fitas` com a grade `FITA_01 · Carlito Pascal · abrir`, `FITA_02 · Oribela Narciso · lacrada`, `FITA_03 · Dr. Minerva · ● gravando · 190,1 MB` e `leia-me.txt`, rodapé `4 itens · 1 protegido · 1 gravando`, `leia-me.txt` aberto ao lado com `texto simples · UTF-8 · somente leitura`; `desk_files.png` repete a grade sem sobreposição; `boot_login_erro.png` mostra o cartão KALI-OS com `USER: KALI` e `SENHA INCORRETA`; `desk_epilogo.png`/`desk_senha.png` existem (não analisados um a um).
- **Fraco:** D-37 (numeração do editor dessincronizada do wrap), D-38 (login EN/PT, sem ação de confirmação), contraste baixo dos textos secundários (metadados `abrir`/`lacrada`, cabeçalhos `LOCAIS`/`DISPOSITIVOS`, indicadores do topo — leitura de visão), marca d'água `KALI-OS` muito apagada (proposital?).
- **Evidências:** `e3_desk_shell/desk_shell.png`, `desk_menu.png`; `e3_desk_boot/boot_login_erro.png`, `boot_login_digitando.png`, `boot_login_ok.png`, `boot_post.png`, `boot_rapido.png`; `e3_desk_files/desk_files.png`, `desk_senha.png`, `desk_epilogo.png`.

### 6.2 Contagem final e próximo passo

- **Contagem final:** 53 execuções de fase no slot (52 válidas — inclui `autoplay` em formato próprio e a sonda `c03_lab_dark` rodada duas vezes — + 1 chamada inválida `fits2` por erro de digitação do nome da fase): **1.278 checks, 11 falhas** em 4 fases (`planes` 2/22, `diag` 4/100, `elevator_lab` 2/18, `prompt_sombra` 3/18); `autoplay` 76/76; **434 PNGs**; 0 erros de script nas execuções válidas (a 1ª tentativa da sonda `c03_lab_dark` falhou por inferência de tipo do próprio script — corrigida sem tocar no jogo).
- **Próximo passo sugerido ao autor (ordem):** D-02 → D-01 → D-03 → D-05/D-06 (mesma fase) → D-07 → D-04 → D-12/D-13 → D-08/D-09 → D-11 → o resto por sala.
