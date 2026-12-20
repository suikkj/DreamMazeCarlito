# DreamMaze — novo escopo do Capítulo 1: "A Noite de Carlito" (19/12/2026)

> **Status:** em implementação. **C1 (sistema de missões por descoberta + Diário de Missões em [J]) implementado em 19/12/2026** — ver nota no fim. **C2–C7 (fusíveis no labirinto, PERDICAO física, elevador com estados, poço de carga, Lavanderia, Câmara escura) ainda pendentes.**
> **Base:** `docs/PESQUISA-LEVEL-DESIGN-NARRATIVA-2026-12-18.md` (32 princípios, 40 fontes) e `docs/ANALISE-PROGRESSAO-E-INCONGRUENCIAS-2026-12-18.md` (17 incongruências).
> **Decisões já tomadas pelo autor (18/12):**
> - fusíveis no labirinto do andar 6, com 3 obstáculos diferentes;
> - PERDICAO escrito na parede do labirinto do andar 3;
> - o padrão "peça no labirinto do andar" vale **só para a Sala de Máquinas** por enquanto.
>
> Nos outros andares, as travas cruzadas deste documento (§4) podem ficar dentro das salas, sem item escondido no labirinto.

---

## 1. Por que hoje parece "bullshitado"
- **Os andares não dependem uns dos outros.** A progressão é uma fila: 0 → 1 → 2 → … → 10. Cada sala libera a próxima por uma flag (`STORY_DONE_FLAGS`), não porque o jogador **quer** algo que está lá.
- **O jogador não tem pergunta própria.** O objetivo na tela ("ABRA A GAVETA") é uma ordem do jogo, não um desejo do personagem. A pesquisa resume: *objetivo extrínseco sem gancho intrínseco = andar porque sim* (Thomas Grip, "4 Layers"; Mark Brown sobre motivação).
- **Itens nascem onde não deveriam** (fusível em caixa de música) e **as pistas aparecem depois do cadeado**.
- **Voltar a um lugar não rende nada.** Nenhuma sala muda depois de visitada.
- **O Ele é ameaça constante, não ritmo.** Não há fase de descanso nem de pico.

## 2. A pergunta que move o jogador
**Gancho único:** *"O que aconteceu com Carlito na noite de 13 de dezembro?"*

- No começo, a filmadora tem uma **fita com 7 buracos de gravação**: a FITA 01 está picotada, e o contador do VCR mostra trechos `▒▒▒`.
- Cada trecho recuperado é um **segmento real de vídeo** (cutscene found footage de 15–40 s) e responde **uma** pergunta, mas abre **outra**, que aponta para um andar específico.
- A fita completa revela onde está o Quarto. Ninguém escreve "vá ao andar 9": o jogador **vê** no vídeo o número 9 pintado na porta de carga.

É a técnica de "perguntas como ganchos": cada resposta é uma nova pergunta com endereço. Pesquisa: princípios 1–4, Edith Finch / Outer Wilds / Return of the Obra Dinn.

**Camada intrínseca extra:** a **bateria da filmadora** (já existe) é o recurso de exploração. As fitas e pilhas encontradas viram motivo para entrar em salas opcionais.

## 3. Estrutura: elevador como hub + andares em "ciclo"
```
                 [PAINEL DO ELEVADOR = mapa de perguntas]
   -3  -2  -1   0   1   2   3   4   5   6   7   8   9  10  11
   ▓   LAB  ▓  COR ESC ACH ARQ ENF CAP MAQ  7  LAV  ?   ✶  ▓
```
- **Painel diegético:** todos os botões aparecem desde o início.
  - Os mortos ficam escuros.
  - O **9 "QUARTO?"** fica sempre aceso, mas responde com estalo seco e "CARGA" na etiqueta.
  - Os andares **destravam por energia ou chave**, não por roteiro. O jogador vê de cara o que ainda não consegue alcançar (Metroidvania / RE mansion).
- **Cada labirinto de andar é um ciclo curto:** elevador → labirinto → sala → **atalho de mão única** de volta ao elevador (porta de serviço que só abre por dentro). Ninguém fica preso num beco com o Ele (ciclos do *Unexplored*).
- **Landmarks por andar:** cada labirinto gerado tem uma cor de luz e 1–2 marcos únicos, como um carrinho de hospital no 4 ou um crucifixo no 5. Isso ajuda a orientação sem seta.

## 4. Nova ordem (grafo de travas cruzadas)
Legenda: 🔒 trava · 🔑 o que abre · 📼 trecho da fita · ↩ motivo para voltar.

| Ato | Onde | O que o jogador quer | O que encontra | Leva para |
|---|---|---|---|---|
| **I — Chegada** | 0 Corredor | entender onde está | mapa do prédio; **📼1** (Carlito filmando o próprio corredor, rindo: "o Lynnus vai surtar") | o mapa marca o Escritório de Lynnus no 1 |
| | 1 **Escritório** | saber quem é Lynnus | laptop (login no bilhete de Glados) → **diagrama das válvulas** + e-mail: "a caldeira do 6 vai matar alguém"; armário do Lynnus **🔒 chave** | ↩ armário trancado (pergunta aberta) |
| | 2 **Achados** | o calendário do Escritório aponta 12/07 | gaveta 0712 → **chave de fenda**, grampo de Oribela, caderno: "chave do armário → Arquivo, caixa 13" | o caderno aponta o Arquivo |
| **II — A Casa** | **−2 Labirinto principal** (hub de perigo) | chegar ao 3 (o elevador corta energia entre o 2 e o 3: "SOBRECARGA") | **nova trava:** do 3 ao 5 só pela **escada do labirinto**. Primeira exposição longa ao Ele | ensina a esconder |
| | 3 **Arquivo** | abrir a caixa 13 | porta 🔒 PERDICAO (**escrito na parede do labirinto do andar 3**, decisão do autor); VCR + **📼2** (Oribela filmando Carlito com a "ficha C-13"); caixa 13 (chave de fenda) → **chave do armário**, recibo de Jericó | ↩ **volta ao 1**: armário → **diário de Lynnus** ("tirei os fusíveis da caldeira; escondi no andar") + Polaroid + **📼3** |
| | 4 **Enfermaria** | 📼3 mostra Carlito entrando na enfermaria com um bebê no colo | caixa de música (partitura do Escritório + móbile) → **cassete de Oribela** + **cabo da válvula** embrulhado em pano de berço; **📼4** | Enfermaria → Máquinas: porta acorrentada, aberta usando **o cabo como alavanca** |
| | 5 **Capela** | 📼4: alguém reza "Agaleon, Piedade…" | velas na ordem (missal); confessionário → nota de Lynnus: "único lugar onde ele não entra" = **safe room real** (o Ele não entra; save da fita) | a Capela vira descanso permanente |
| **III — A Máquina** | 6 **Sala de Máquinas** (virada) | ligar a energia | ver §5 | energia volta → **muda o mundo** (§6) |
| **IV — O que ele escondeu** | **8 Lavanderia** (sala NOVA) | com energia, o 8 acende no painel; 📼5 mostra lençóis com sangue | máquina de lavar com a **Fita 02** (Oribela) dentro; macacões com o nome "JERICÓ"; tanque com **o crachá de Carlito**. O Ele aparece **pela primeira vez parado, de costas**, dobrando lençóis | o crachá abre o **elevador de carga** do 6 |
| | 7 **Andar 7** (existente, reinterpretado) | 📼6: Carlito embrulhando uma caixa "034" | caixa 034 → **tablet** com o vídeo dele (já existe) | o tablet mostra o **número 9** na porta de carga |
| **V — Quarto?** | 9 **Quarto?** (via elevador de carga) | entender | bancada com 3 encaixes (Polaroid, recibo, grampo) → **📼7** → parede abre | Crisálida |
| | 10 **Crisálida** | — | final (`ending_look`) | — |

**Salas novas:**
- **8 Lavanderia**, mais o **labirinto principal como passagem obrigatória** entre o 3 e o 5.
- **Fora do caminho crítico (vida e recompensa), opcionais:**
  - **−1 Sala dos Seguranças:** monitores CCTV ao vivo mostrando **onde o Ele está agora** em 4 andares. É ferramenta: custa ir até lá e tem 1 pilha. Pesquisa: Alien: Isolation, princípio do "conhecimento como recurso".
  - **−3 Caldeira:** só depois da energia; rende a melhor recompensa opcional (bateria grande + um trecho "fantasma" da fita que muda o final).
  - **11 Telhado / Antena** ligado à Kali/Eris no RAM; **trancado no Cap. 1**, com o botão visível como promessa da Fita 03.

## 5. Sala de Máquinas (implementação imediata, decisões aprovadas)
1. Ao entrar: painel com **3 soquetes vazios** e fuligem. Na parede, a **planta do andar 6** com 3 marcas a lápis. A Sala de Máquinas some do labirinto quando o painel está morto: **o andar 6 fica sem luz**.
2. **Fusíveis no labirinto do andar 6**, em células sorteadas pela seed e salvas em `Game.run.fuse_cells` (marcas da planta = mesmas células):
   - **F1, caixa de passagem parafusada:** a chave de fenda gira 4 parafusos.
   - **F2, no cano escuro:** só visível com a **visão noturna** (F), que gasta bateria.
   - **F3, no nicho da rota do Ele:** é preciso esperar ele passar, escondido (`hide_spot` próximo).
3. Os fusíveis **saem** do armário, da caixa 13 e da caixa de música. Na migração de save, quem já os tem no inventário os mantém, e o socket aceita.
4. Socket → alavanca → as **válvulas com símbolos**. Exigem o diagrama do laptop (C-A-B traduzido), o que dá uso ao item órfão.
5. Ordem errada: **vapor + barulho, o Ele vem ao andar 6**. Ordem certa: a energia volta.

## 6. O mundo muda (motivo para voltar)
Quando a energia volta (`valves_done`):
- **luzes dos labirintos** acendem em metade dos andares (menos medo, mas o Ele passa a **ouvir** melhor: troca de ameaça);
- o **Escritório**: o telefone toca, e atender rende um recado de Lynnus gravado (📼 bônus);
- a **Enfermaria**: as incubadoras ligam e uma delas tem algo dentro (só olhar);
- o **painel do elevador**: o 8 acende; o −3 destrava;
- o **Arquivo**: a TV do VCR liga sozinha e mostra a Capela **com alguém sentado** (o Ele dentro da safe room só nesse momento = quebra de regra planejada, uma única vez).

## 7. O Ele como diretor de ritmo
Pesquisa: o AI Director de Left 4 Dead e Alien: Isolation.
- **Medidor de stress** do jogador: Ele perto, corrida, bateria baixa e luz apagada aumentam o valor; Capela, salas e tempo parado diminuem.
- **Fases:** acúmulo → pico (perseguição) → **relaxamento garantido de 60–90 s** → silêncio. Durante o relaxamento o Ele **não** spawna perto.
- O Ele recebe **pistas de área** (andar e quadrante), não a posição exata. Barulho do jogador (válvula errada, cadeado errado, corrida) aumenta a pista.
- Integra com `threat_director.gd` e `ele_presence.gd`, que já existem.

## 8. "O que aconteceu aqui" — cada sala conta uma cena
Uma composição de objetos por sala, sem nota longa:

| Sala | Cena |
|---|---|
| Escritório | cadeira tombada, café com mofo, tela do laptop ainda logada |
| Achados | etiquetas com nomes de quem "sumiu" |
| Arquivo | gavetas C-01 a C-13, todas vazias menos duas |
| Enfermaria | berço com o colchão afundado no formato de um adulto |
| Capela | marcas de joelho no chão diante do confessionário |
| Máquinas | as 3 marcas de fuligem e uma luva queimada |
| Lavanderia | lençóis pendurados em ordem e um faltando |

## 9. Fases de implementação
| Fase | Entrega | Teste |
|---|---|---|
| **E1** (aprovada) | §5 completo: fusíveis no labirinto do andar 6, sem fusíveis nas caixas, diagrama obrigatório, apagão do andar 6. **PERDICAO** na parede do labirinto do andar 3, a gaveta deixa de dar a palavra, o texto das velas é corrigido | `--chain`, `story` e uma fase nova `fuses_maze` com input real; hash do save do autor |
| E2 | Fita picotada (7 trechos) + VCR/filmadora reproduzindo trechos + painel do elevador como mapa de perguntas | `story` |
| E3 | Nova ordem: o labirinto principal obrigatório entre o 3 e o 5, a volta ao armário, a corrente da Enfermaria, a Capela como safe room real | `story` |
| E4 | Energia muda o mundo (§6) + Ele diretor de ritmo (§7) | fase de pacing com medição de stress |
| E5 | Lavanderia (andar 8) + crachá → elevador de carga | `story` completo |
| E6 | Opcionais: Seguranças (−1) e Caldeira (−3) | fases dedicadas |

**Riscos:**
- O escopo dobra o tempo de jogo do Cap. 1 (estimativa de 45 → 80 min).
- Cada fase exige atualizar `STORY_FALLBACK`, `FLOOR_LOCATIONS`, os textos e o QA.
- Os trechos de vídeo da fita precisam ser gravados no jogo (câmera roteirizada) ou feitos em vídeo.

## 10. Decisões pendentes
1. Aprovar o gancho da **fita picotada em 7 trechos** como motor da história?
2. **Lavanderia** no andar 8 e o labirinto principal obrigatório entre o 3 e o 5?
3. As opcionais **Seguranças (−1) e Caldeira (−3)** entram no Cap. 1 ou ficam para depois?
4. Confirmar que **E1 começa já**, conforme as decisões de 18/12.

---

## 11. Implementação C1 (19/12/2026) — concluída
- **`Game.clues` + `Game.objective_log`** persistidos em `run` (save/rebobinar/reset): `CLUE_DEFS` liga 17 pistas a flags do mundo; `SUSPICION_DEFS` deriva 7 suspeitas por combinação; `sync_clues()` é idempotente e roda em `set_flag`/`add_note`.
- **`current_objective()` legado preservado** (mesmas strings de `STORY_OBJECTIVES`) para não quebrar `story`, `autoplay`, `--mission-test` e `continue`.
- **Diário de Missões em [J]** (`scripts/asfitas/journal_ui.gd`, CanvasLayer 124): PERGUNTA fixa “O QUE ACONTECEU COM CARLITO NA NOITE DE 13 DE DEZEMBRO?”, OBJETIVO ATUAL, PISTAS com seta para o alvo, SUSPEITAS em vermelho, HISTÓRICO DO OBJETIVO e contadores; fecha em J/Esc/Tab/Backspace, usa o mesmo `_modal`/mouse do inventário, entra em `_close_gameplay_modals` e `_has_visible_modal`.
- **QA nova `journal` 13/13 PASS** (fase real com clique/tecla): abre/fecha, pergunta, vazio inicial, pistas por flag, suspeita derivada, objetivo legado, histórico, contadores e texto na tela. `story`/`autoplay` e o sweep completo das 62 fases rodam no build final.
- **C2 (feito em 19/12/2026)**: parede riscada `AGALEON · PIEDADE · PERDICAO` no labirinto do andar 3 (QA `c2_wall` 4/4) **e** os 3 fusíveis agora nascem no labirinto do andar 6 em células sorteadas/salvas em `Game.run.fuse_cells` — F1 caixa de passagem exige `chave_fenda`, F2 cano escuro exige visão noturna, F3 nicho exige esconder-se 1 s no `hide_spot` (`maze6_waited_hidden`); armário/caixa 13/caixa de música não dão mais fusíveis (saves antigos mantêm os seus via migração); QA `fuses_maze` 10/10. Também no C2/E1: enquanto `fuses_inserted` é falso o labirinto do andar 6 fica **sem luz** (só uma emergência vermelha perto do elevador) — com os fusíveis no painel as luzes voltam; a **planta do andar 6** está na parede da Sala de Máquinas (`hit_machine_blueprint`) com 3 marcas a lápis nas mesmas células de `Game.run.fuse_cells` + bilhete de Lynnus. QA `fuses_maze` 15/15; `story` 86/86.
- **O que falta daqui (C2b–C7)**: mover os 3 fusíveis para o labirinto do andar 6 com 3 obstáculos e apagar a Máquinas no labirinto morto; PERDICAO escrita na parede do labirinto 3; elevador com estados SOBRECARGA/religado/queda e labirinto obrigatório 3→5; poço de carga + perseguição roteirizada + descida animada; **Lavanderia (andar 8)** + calha/corredor; Quarto em 3 cômodos + Câmara escura + 4 encaixes; vídeo da fita em 7 trechos (CutsceneDirector); ajuste de ritmo/playtest.

---

## 12. Implementação C3 (parcial, 19/12/2026)
- **Estados do painel do elevador**: tooltips novos em `floor_panel.gd` — andares **3/4/5** mostram “SOBRECARGA — religue o painel no Arquivo Morto” enquanto `archive_box_open` é falso; o **9** mostra “CARGA — Quarto? só pelo elevador de carga”; o 8 segue “INTERDITADO — SEM CARGA” e o 11 “SEM CARGA — O ELEVADOR RECUSA”.
- **Travas reais**: `_floor_gate_reason(4/5)` devolve “SOBRECARGA — religue o painel no Arquivo Morto primeiro.” até a caixa 13 ser aberta; ao abrir a caixa 13 grava `elevator_restored` (equivalente ao “painel do Arquivo religa o elevador até o 5”); `_floor_gate_reason(9)` passou a dizer “CARGA — o Quarto? só sobe pelo elevador de carga depois de fechar a válvula principal.”.
- **Diário de Lynnus**: o armário do Escritório agora abre “DIÁRIO DE LYNNUS — ARMÁRIO DO DR. LINUS” com o texto “Tirei os três fusíveis... Escondi pelo andar 6. Marquei na planta, na parede da Sala de Máquinas.” (nota, polaroid, fita VHS e cartão de hino); pista `armario` do Diário C1 atualizada.
- **QA `c3_elevator` 8/8 PASS** (`c3c`): SOBRECARGA nos andares 4/5 antes do Arquivo, CARGA no 9, tooltips do painel (04 e 09), `elevator_restored` gravado pela caixa 13, SOBRECARGA some depois, tooltip do 04 atualizado; `floors` 29/29 PASS. Captura `c3_panel_estados.png`.
- **Capela como abrigo real**: `_on_story_event` ignora `enemy_spawn`/`enemy_activate`/`enemy_teleport` quando `current_location == "capela"` (além de `_spawn_ai` já nunca criar o Ele fora do labirinto); o confessionário grava `chapel_safe_room`; nota de Linus e pista `abrigo` no Diário C1. QA `c3_safe` 5/5.
- **Corrente da Enfermaria / poço de serviço**: parede oeste da Enfermaria ganhou a porta acorrentada `hit_service_shaft` (“POÇO DE SERVIÇO — ACORRENTADO”); sem `cabo_valvula` ela não cede (mensagem “Algo de ferro, comprido, serviria de alavanca.”); com o cabo, `service_shaft_use()` grava `service_shaft_open`, abre a corrente e a escada de serviço desce ao **labirinto do andar 6** (flag `maze_floor = 6`, fade, spawn do labirinto). QA `c3_shaft` 4/4.
- **Volta ao armário**: o objetivo do Arquivo já mandava “VOLTE AO ESCRITÓRIO E ABRA O ARMÁRIO” depois da caixa 13; QA `c3_elevator` agora cobre isso (9/9).
- **Escada de emergência dos Achados / corte do elevador 2→3**: o painel do elevador recusa o andar 3 com “SOBRECARGA — o elevador não para no andar 3. A escada de emergência dos Achados desce pelo labirinto.” até `archive_open`; na parede leste dos Achados há a porta/placa `hit_emergency_stairs` (“ESCADA DE EMERGÊNCIA → LABIRINTO · ANDAR 3”) e `emergency_stairs_use()` desce ao labirinto do andar 3 (`floor/elevator_floor/maze_floor = 3`); lá a porta do Arquivo (8 discos) pede PERDICAO sem flag. QA `c3_stairs` 4/4; `tape_save` 12/12 (painel 3 SOBRECARGA em vez de teclado).
- **C3 concluído** (com `story` 83/83 no commit): C4–C7 continuam conforme §11.

---

## 13. Implementação C4 (em andamento, 19/12/2026)
- **Queda do elevador principal**: em `_machine_generator_on()` (quando as válvulas C‑A‑B fecham e o gerador liga), o jogo grava `elevator_fallen`, toca `elevator_motor` + `glitch` e notifica “O gerador liga. Lá fora, o elevador principal range, o cabo arrebenta — a cabine fica presa entre os andares.”; a porta do elevador de carga abre em seguida. Nova pista `queda` no Diário C1 (“Quando o gerador ligou... o caminho agora é o elevador de carga.”).
- **QA `c4_crash` 4/4 PASS**: `elevator_fallen` falso antes, gravado depois do gerador, porta de carga aberta, pista `queda` no diário.
- **Poço de Carga (sala nova, antessala da Máquinas)**: `_build_poco_carga()` (10×8×3,4, duas lâmpadas industriais) com plataforma de metal, 3 luzes de etapa (`ETAPA 1 DISJUNTOR / ETAPA 2 GRADE / ETAPA 3 MANIVELA`), caixa do disjuntor com alavanca, grade pantográfica e manivela; interatos `hit_poco_breaker` (“ABAIXAR O DISJUNTOR”), `hit_poco_gate` (“FECHAR A GRADE PANTOGRÁFICA”), `hit_poco_crank` (“GIRAR A MANIVELA (3 VOLTAS)”) e `hit_poco_exit` (“VOLTAR À SALA DE MÁQUINAS”). `poco_step(1/2/3)` grava `poco_breaker_done`, `poco_gate_done`, `poco_crank_steps` (3), acende as luzes/rotaciona alavanca e manivela/levanta a grade (`poco_apply_state`) e ao completar grava `poco_carga_done`, toca `elevator_motor` e notifica “A plataforma despenca 1 m, segura — e começa a descer pelo poço.” (plataforma desce 1 m no visual; o destino Lavanderia fica para a C5). Porta `hit_poco_carga_door` na parede oeste da Sala de Máquinas; pista `poco` no Diário C1. QA `c4_poco` 8/8.
- **Fluxo C4→C5 integrado**: `freight_elevator()` agora leva da Sala de Máquinas ao **Poço de Carga** (em vez de ir direto ao Quarto); no poço, cumpridas as 3 etapas (`poco_carga_done`), o interato `hit_poco_platform_action` (“DESCER NA PLATAFORMA”, `poco_descend_use()`) desce à **Lavanderia (andar 8)**; lá a **calha de roupa** (`hit_calha`, parede oeste, “CALHA DE ROUPA / 2 DÍGITOS”) abre `open_calha_lock()` com o cadeado de 2 dígitos **04** (o lençol que falta no varal); `_on_lock_accepted("calha")` grava `calha_open`, mostra a nota da calha e, ao fechar, `_enter_quarto_from_calha()` leva ao corredor/porta do **Quarto? (andar 9)**. O `story` percorre a rota completa (freight → poço → 3 etapas → plataforma → Lavanderia → calha 04 → Quarto?) e subiu para **88/88 PASS**; `autoplay` 70/70, `c45_flow` 7/7.
- **Painel do elevador após `elevator_fallen`**: `_on_floor_selected` recusa qualquer andar com “QUEDA — o elevador principal está fora de serviço. O caminho é o elevador de carga na Sala de Máquinas.” (som `door_locked`); `floor_panel` deixa todos os botões não-atuais desabilitados com tooltip “QUEDA — elevador principal fora de serviço”. QA `c4_crash` 6/6.
- **Ainda falta do C4**: perseguição roteirizada do Drifter (~55–70 s) disparada ao tocar na primeira etapa, animação de descida com a mão do Drifter na grade e a cena CS09–CS11. C5–C7 idem §11.

---

## 14. Implementação C5 (início, 19/12/2026)
- **Lavanderia (andar 8) — sala nova**: `FLOOR_LOCATIONS[8] = "lavanderia"`, `ROOM_NAMES["lavanderia"] = "LAVANDERIA"`, `floor_for_location("lavanderia") = 8`; no painel o andar 8 deixou de ser fixo “SEM ACESSO”: fica desabilitado com “LAVANDERIA — SEM CARGA (religue a energia)” até `valves_done`, depois acende como “ANDAR 8 — LAVANDERIA” e `_floor_gate_reason(8)` fica vazio; o labirinto gerado do andar 8 ganha a porta `door_lavanderia_*` automaticamente.
- **`_build_lavanderia()`** (16×11×3,4, piso de azulejo, duas `_lamp` + `_fixture` fluorescente central): varal central com cinco lugares (lençóis 01, 02, 03, **04 ausente** com Label3D “04 — FALTA”, 05); três máquinas de lavar na parede norte (tambor circular), a primeira com `hit_washer` (“ABRIR A MÁQUINA DE LAVAR”) e Label3D “LAVAR — TAMBOR 02”; dois macacões pendurados com “JERICÓ” na parede leste; placa “LAVANDERIA / ANDAR 8”; `_door("labirinto","LABIRINTO",...)` para voltar ao labirinto do 8.
- **`open_washer()`**: grava `washer_done`, toca `box_open`, adiciona `fita_02` (se ainda não houver) e abre a nota “MÁQUINA DE LAVAR — TAMBOR 02” (lençol manchado, fita ORIGINAL — O. NARCISO. NÃO REPRODUZIR).
- **QA `c5_lavanderia` 8/8 PASS** (`c5b`): gate do 8 responde SEM CARGA antes da energia; sala carrega; `hit_washer` existe; porta ao labirinto existe; máquina grava `washer_done` e entrega `fita_02`; com `valves_done` o gate do 8 fica vazio; labirinto do 8 tem a porta da Lavanderia. Captura `c5_lavanderia_antes.png` analisada por visão: varal com 01/02/03/05 e o vão “04 — FALTA”, máquina/tambor ao fundo e luminária central visíveis.
- **FITA 02 só no tambor 02**: a gaveta dos Achados não entrega mais a fita (nota da gaveta agora só menciona a chave de fenda e o grampo da Oribela); a FITA 02 sai exclusivamente da máquina de lavar da Lavanderia (`open_washer`, `washer_done`), no caminho principal entre o poço e a calha. QA `c5_lavanderia` 8/8, `c45_flow` 8/8 (inclui máquina → FITA 02), `autoplay` 71/71 e `story` 89/89 (confere a fita saindo do tambor 02).
- **CS12 (parcial) — Drifter dobrando roupa na Lavanderia**: figura procedural “Dobrador” (`_build_lavanderia`, atrás do vão vazio do 04, x 2,2 z −2,4) de costas, com braços em pivôs animados por seno (dobrando um lençol claro `_lav_fold_cloth` à frente) e cabeça em pivô; `_process` mede o ângulo do olhar da câmera (dot > 0,965, dist < 10 m): encarar por 2,4 s contínuos para o gesto (`_lav_fold_done`), gira a cabeça (y 0,85 em 0,55 s), pisca as duas luzes (`flicker_lav_lamps`) e chama `drifter_fold_look()` → flag `drifter_fold_seen`, som `glitch` e aviso “Ele para de dobrar o lençol. A cabeça vira um pouco... Não olhe por muito tempo.” (sem morte; o olhar acumulado decai 0,7×/s quando desvia). QA `c5_drifter` 4/4.
- **CS13 — corredor de madeira e porta “QUARTO?”**: nova sala `corredor_calha` (1,9×6,2×2,35, piso/parede/teto `_mat_wood`, `ROOM_NAMES["corredor_calha"]="CORREDOR"`, `floor_for_location=9`), entre a calha e o Quarto: duas `_lamp` quentes (2,7/7,5 + 1,6/4,8) + `_fixture`, faixas de papel de parede infantil claras com estrelas `Label3D` (“★”) nas duas paredes, porta ao fundo (1,06×2,02×0,08, sólida) com `Label3D` “QUARTO?” a giz (`PlacaQuarto`) e maçaneta em pivô `Cs13Knob` (esfera + barra) girando por dentro (`_process`, 2,1 rad/s). Quando o jogador chega a < 2,45 m da porta (`_cs13_door_pos`), a maçaneta para (`_cs13_knob_stopped`) e `cs13_knob_stop()` avisa “A maçaneta para de girar. Do outro lado, alguém solta o puxador.” Ao fechar a nota da calha, `_enter_quarto_from_calha()` agora leva a `corredor_calha` (em vez de direto ao Quarto); `hit_cs13_door` (“ABRIR A PORTA — QUARTO?”) chama `cs13_door_use()` → flag `cs13_seen`, som `door_creak`, aviso e `goto_location("quarto")`. QA `c5_cs13` 6/6; `c45_flow` 9/9; `autoplay` 72/72; `story` 90/90.
- **CS11 (parcial) — descida da plataforma com a mão na grade**: a plataforma do Poço de Carga ganhou guarda-corpo (barra 3,36 m a y 0,62/z 2,02, posts e 4 barras verticais) e a `Cs11Hand` procedural (palma 0,29×0,075×0,18, 4 dedos em duas falanges caídas à frente da barra a z 2,065, polegar, punho e manga escura; material de pele 0,58/0,52/0,45; luz frontal extra 1,25/3,2), escondida até a descida. `poco_descend_use()` agora roda a sequência: repõe a plataforma em y 0 (`cs11_show_hand`), toca `freight_elevator` + `elevator_motor`, avisa “A plataforma despenca 1 m, segura — e começa a descer pelo poço.”, mostra a mão por 0,75 s, toca `glitch`, avisa “No andar 6, uma mão escura agarra a grade do elevador.”, segura 1,15 s, esconde a mão, grava `cs11_seen`, faz fade e para na Lavanderia. `autoplay` espera 4,3 s pela descida. QA `c5_cs11` 4/4; `c45_flow` 9/9; `autoplay` 72/72; `story` 90/90.
- **CS10 (parcial) — perseguição roteirizada no Poço de Carga**: figura procedural `Perseguidor` (`_build_poco_carga`, sul do poço em z 3,85, 0,68×1,18×0,36 de tronco, cabeça esfera 0,17/0,34, dois olhos emissivos 0,028 âmbar, braços/pernas escuros), invisível até o primeiro `poco_step(1)`: `_poco_start_chase()` grava `poco_chase_started`, toca `glitch` (dB −16) + `Music.play("chase", 1.0)` e avisa “No fim do corredor, uma figura começa a andar — devagar, mas sem parar.”; `world._process` anda a figura de z 3,85 a 1,55 em 60 s (lerp + bob `abs(sin(t·5,2))·0,035`); ao completar as 3 etapas (`poco_carga_done`) ou iniciar a descida, `poco_stop_chase()` para e esconde a figura; se o tempo de 60 s esgota antes, `poco_chase_close()` dispara `glitch` dB −6 e avisa “A figura está perto demais. Ela para — por enquanto — mas o tempo acabou.” (susto sem morte injusta; a ameaça real/de tempo fica para o ajuste C7). QA `c4_chase` 6/6.
- **Ainda falta da C5/escopo novo**: a animação de câmera/luzes de andar passando da CS11 (hoje a mão + avisos do 6 cobrem o essencial em primeira pessoa), a morte/alcance real da perseguição CS10 e o ajuste de ritmo/tempo (C7), o Quarto em 3 cômodos/Câmara escura (C6) e a fita em 7 trechos (C7).

---

## 15. Implementação C6 (início, 19/12/2026)
- **Câmara Escura (sala nova do Quarto?, andar 9)**: `ROOM_NAMES["camara_escura"] = "CÂMARA ESCURA"`, `floor_for_location = 9`; porta `hit_camara_door` (“ENTRAR NA CÂMARA ESCURA”) na parede leste do Quarto? (x ≈ 3,58, z 3,0; placa vermelha “CÂMARA ESCURA”); `enter_camara_escura()`/`exit_camara_escura()` fazem `_load_location` direto com `door_creak`.
- **`_build_camara_escura()`** (5,2×4,8×2,6; piso concreto, paredes/teto de madeira): luz vermelha de segurança (`_cam_red_light` 2,3/6,0) + luz branca do interruptor (`_cam_white_light`, apagada) + bancada de madeira/tampo metálico com duas bandejas (`cam_rev_mat`/`cam_fix_mat`, rótulos Label3D “REVELADOR” e “FIXADOR”), interruptor metálico na parede norte (0,34×0,48, rótulo “INTERRUPTOR”), interato `hit_camara_exit` (“VOLTAR AO QUARTO?”) e a polaroid `FotoRevelada` (moldura de papel 0,66×0,012×0,55 + `QuadMesh` 0,60×0,49 com a textura nova `assets/textures/camara_revelada.png` — parede aberta, criança apontando para a bancada e borda “A ÚLTIMA — ANTES”), escondida até a revelação.
- **Puzzle P2 (`camara_action`)**: sequência obrigatória `rev` → `switch` → `fix` em `camara_step` (1, 2, 3). Errado zera `camara_step` (0), toca `glitch` e avisa “Fora de ordem. A imagem vela — comece pelo revelador (bandeja da esquerda).”; revelador acende `cam_rev_mat` e avisa “Revelador: a polaroid mergulha…”; interruptor (`switch`) acende a luz branca (`camara_apply_state`, energia 1,3) e avisa “Interruptor: a luz branca acende num estalo. A imagem fixa.”; fixador acende `cam_fix_mat`, grava `camara_revelada`, toca `box_open`, mostra a nota “A ÚLTIMA — ANTES” (parede aberta + criança apontando a bancada) e revela `FotoRevelada`. Interatos: `hit_cam_tray_rev` (“BANDEJA DO REVELADOR — AGITAR”), `hit_cam_switch` (“ACIONAR O INTERRUPTOR”), `hit_cam_tray_fix` (“BANDEJA DO FIXADOR — AGITAR”).
- **QA nova `c6_camara` 10/10 PASS** (`c6b`): porta no Quarto? existe; entra (`loc=camara_escura`); 3 interatos existem; foto começa escondida; fora de ordem (fixador primeiro) zera `camara_step`; revelador → passo 1; interruptor → passo 2; fixador → `camara_revelada`; `FotoRevelada` visível; saída volta ao Quarto?. Capturas `c6_camara_revelada.png` analisadas por visão: câmara sob luz vermelha, bandejas REVELADOR/FIXADOR e a polaroid central grande com a composição (vão escuro à esquerda, silhueta de criança com braço estendido, mesa à direita) legível em macro; o texto “A ÚLTIMA — ANTES” aparece na legenda/HUD (e na borda da textura, pequeno demais no VHS). **`c45_flow` 9/9** (`c6c`); `story` 90/90 (`c6e`); depois com P2 obrigatório: ver §15 (atualizado).
- **P2 agora é obrigatório para a bancada**: `open_quarto_memory()` e `memory_socket_filled()` recusam fechar enquanto `camara_revelada` for falso, avisando “A bancada não fecha sem a foto revelada. A Câmara Escura ao lado ainda está às escuras.”; o `story` passa pela porta `hit_camara_door`, resolve revelador → interruptor → fixador com `E` real, confere `camara_revelada`, sai pelo `hit_camara_exit` e só então usa a `memory_bench`; o `autoplay` faz o mesmo em chamadas diretas (`enter_camara_escura`, `camara_action` ×3, `_chain_close_note`, `exit_camara_escura`) e soma os checks de câmara; `quarto_real` seta `camara_revelada` antes de encher os 3 sockets (a receita P2+P3+P1 completa fica para o restante do C6). QA `c6_camara` 11/11, `quarto_real` 13/13, `autoplay` 75/75, `story` 92/92.
- **P3 Vitrola + convergência P1/P2/P3 na bancada**: `_build_quarto` ganhou a **vitrola** na parede oeste (x −3,35, z 1,2: móvel 1,05×0,72×0,62, base metálica, prato e disco `CylinderMesh`, braço, `Label3D` “VITROLA”, interato `hit_vitrola` “EXAMINAR A VITROLA” → `vitrola_use()`): 1ª interação sem o cassete avisa “A vitrola está sem agulha. O cassete de Oribela, na mochila, guarda uma.” e não anda; com `fita_cassete_oribela` na mochila desmonta o cassete e grava `agulha_vitrola` (“Presa no carretel: uma agulha de vitrola.”); a 2ª toca o disco ao contrário, grava `vitrola_played` e abre a nota “VITROLA — LADO B”: “A voz de Carlito, rouca, sai do sulco: ‘o meu... o deles... o que não é meu.’”. `_quarto_missing_requirements()` agora exige **`camara_revelada` (P2) + `eo04_solved` (P1, planta × maquete) + `vitrola_played` (P3)** em `open_quarto_memory()` e `memory_socket_filled()`; se faltar algo a bancada avisa “A bancada não fecha: faltam …”. O `story` lê a planta, mede a maquete, desmonta o cassete e toca a vitrola antes da bancada; o `autoplay` chama `read_house_plan()`, `examine_maquette()` e `vitrola_use()` ×2 antes de `open_quarto_memory()`; `quarto_real` seta os três flags antes dos sockets. QA `c6_vitrola` 6/6, `c6_camara` 11/11, `quarto_real` 13/13, `autoplay` 76/76, `story` 94/94.
- **Erro na bancada / batidas do Drifter**: `_quarto_bench_error(pend)` é chamado quando `open_quarto_memory()` ou `memory_socket_filled()` encontram requisitos pendentes: incrementa `quarto_bench_errors`; 1ª vez → `door_creak` e “Os objetos escorregam da bancada e caem no chão. Três batidas secas na porta do Quarto?.”; 2ª → `door_locked` e “As batidas voltam, mais perto. A porta range — mas não abre.”; 3ª+ → `glitch`, grava `drifter_door_try` e avisa “A maçaneta gira por dentro e para. Ele está do outro lado — e não entra.” (sem morte e sem fechar a memória). QA `c6_knock` 5/5.
- **P1 — régua 3D sobre a maquete**: `_build_quarto` cria `ReguaMaquete` (escondida): dois trilhos de papel 0,86×0,012×0,045 (x) e 0,045×0,012×0,56 (z) sobre a maquete em (2,75; 1,04; 0,555/0,85), 9 marcas de 0,008×0,016×0,060 a cada 0,105 m, `Label3D` “18,4 cm × 11,2 cm = 9,2 m × 5,6 m (1:50)” (fonte 40, 2,75/1,20/0,42) e “PAREDE SUL — 4ª JANELA NÃO ESTÁ NA PLANTA” (vermelho, fonte 30, 2,75/1,31/0,42). `examine_maquette()` chama `world.show_maquette_ruler()`, que torna a régua visível e faz um tween de escala z 0,72 → 1 em 0,35 s. QA `c6_measure` 5/5: régua existe e começa escondida; planta lida (`eo04_plan`); maquete medida (`eo04_solved`); régua visível; textos contêm “9,2 m” e “1:50”. Captura `c6_regua_maquete.png` analisada por visão: os dois textos 3D aparecem legíveis sobre a maquete (o segundo mais esmaecido pelo VHS); as marcações finas da régua não se distinguem à distância, só a faixa clara sobre a aresta.
- **CS14 — overlay da foto revelada**: novo CanvasLayer `scripts/asfitas/photo_reveal_ui.gd` (`AsFitasPhotoReveal`, layer 126): fundo quase preto avermelhado, polaroid `camara_revelada.png` central com `modulate.a` 0 → 1 em 5,8 s (SINE/EASE_IN_OUT), véu vermelho, OSD “● REC CÂMARA ESCURA · ANDAR 09” + contador `0:0s.s / 0:08.0`, título “A ÚLTIMA — ANTES” (Cinzel 42), legenda “A parede do Quarto está aberta. Uma criança aponta para a bancada.” (Cormorant itálico 26) e “[qualquer tecla / clique] pular”; dura 8,0 s, pula com qualquer tecla/clique e emite `finished`. `hit_cam_photo` (“VER A FOTOGRAFIA REVELADA”, área 0,74×0,32×0,40 em (0; 1,02; −1,72)) na Câmara chama `main.play_photo_cutscene()`: sem `camara_revelada` avisa “A bandeja ainda está vazia…”, com a foto fechada os outros modais, `_set_modal(true)`, HUD oculto e abre o overlay; `_on_photo_cutscene_finished()` restaura modal/HUD/mouse; `photo_cutscene` entrou em `_close_gameplay_modals`. QA `c6_cs14` 4/4; `c6_camara` 11/11 e `c6_vitrola` 6/6 verdes.
- **CS15 (parcial) — parede desliza com luz e poeira**: `_build_quarto` ganhou `_cs15_light` (OmniLight quente 1,0/0,72/0,30 apagada, em (0; 1,9; −3,25), range 5,5) e 14 partículas de poeira (`_cs15_dust`, caixas 0,02–0,04 claras escondidas acima do vão da parede secreta). Em `_open_secret_wall` (já existente: painel desliza z −0,38 em 0,50 s e x +1,9 em 0,90 s, depois `_finish_secret_wall` entra na Crisálida): grava `cs15_seen`, tween da luz 0 → 2,4 em 0,9 s, cada partícula aparece e cai 1,15–1,85 m com leve deriva em 1,25 s, e um segundo aviso “Poeira cai do teto. Uma luz quente entra pelo vão.” (além do existente “A parede desliza para dentro e para o lado…”). QA `c6_cs15` 6/6: `cs15_seen` falso antes; luz ~0; usar `hit_secret_wall` marca `cs15_seen`, luz > 0,15 durante o slide, ≥ 8 poeiras visíveis; captura `c6_cs15_parede_deslizando.png`; o slide termina e entra na Crisálida. Visão: na captura de 0,40 s o painel ainda aparece emoldurado (o movimento é curto e a câmera está de frente), com brilho âmbar no topo, pontos claros de poeira sobre a parede e a legenda “Poeira cai do teto. Uma luz quente entra pelo vão.” — o corredor dourado em si só fica visível depois que o painel sai da frente, já na transição para a Crisálida.
- **C6 ainda em aberto**: Quarto? em 3 cômodos separados (Estúdio/Câmara/Quarto). CS15 como cutscene dedicada (hoje o slide + luz + poeira acontecem no mundo, sem overlay).

---

## 16. Implementação C7 (início, 19/12/2026)
- **FITA 01 picotada em 7 trechos** (`Game.FITA01_TRECHOS`): sete registros narrativos (1 — a filmadora liga no labirinto B2; 2 — corredor de serviço/primeiro elevador; 3 — Achados/gaveta 0712; 4 — Arquivo/caixa 13/VCR; 5 — Enfermaria/Capela; 6 — Máquinas/válvulas/gerador/elevador principal cai; 7 — Quarto?/parede atrás da bancada). `Game.fita01_trecho_open(i)` deriva o progresso dos marcos já existentes: 1 sempre; 2 por `elevator_unlocked`/`mapa`; 3 por `drawer_open`; 4 por `archive_open`/`archive_box_open`; 5 por `music_box_open`/`chapel_safe_room`; 6 por `valves_done`; 7 por `memory_done`/`calha_open`/`cs13_seen`. `Game.fita01_unlocked_count()` devolve o total.
- **Diário [J]**: nova seção **“FITA 01 — 7 TRECHOS”** no topo do corpo (antes de PISTAS): trechos abertos aparecem como “📼 n/7 — texto”; bloqueados aparecem como “n/7 — ▒▒▒▒▒▒▒ (sem gravação)”; o rodapé de contadores ganhou “FITA 01 x/7”.
- **QA nova `c7_fita` 6/6 PASS** (`c7a`): 7 trechos definidos; início 1/7; com `drawer_open` + `archive_box_open` + `valves_done` + `memory_done` → 5/7; Diário aberto mostra o título da seção, o trecho 1 por extenso e os bloqueados em tarja ▒▒▒; `journal` 13/13 continua verde. Captura `c7_fita_journal.png` analisada por visão: Diário de Missões com a seção FITA 01 — 7 TRECHOS listando 1/7, 3/7, 4/7, 6/7 e 7/7 legíveis, 2/7 e 5/7 como tarjas “(sem gravação)” e rodapé “FITA 01 5/7”. O `story` 94/94 não muda (a seção é só leitura; nada no fluxo foi alterado).
- **Reprodução da FITA 01 no VCR (player found-footage)**: novo overlay `scripts/asfitas/tape_player_ui.gd` (`AsFitasTapePlayer`, CanvasLayer 125): fundo quase preto com 48 linhas de varredura VHS, OSD “▶ PLAY · FITA 01 — TRECHO n/7” + “● REC 0:0n:0m”, subtítulo “A NOITE DE CARLITO · 13 DE DEZEMBRO · FITA PICOTADA EM 7 TRECHOS”, status “GRAVADO · ▶” (âmbar) ou “▒▒▒▒▒▒▒”/“SEM GRAVAÇÃO” (vermelho) e texto do trecho em Cormorant itálico 40 (fade 0,22 s ao trocar); rodapé “TRECHO n / 7 · GRAVADOS x/7 · OK/SEM GRAVAÇÃO” + “[A]/[←] anterior · [D]/[→] próximo · [Esc]/[E]/[J] sair · FITA 01 — VCR / FILMADORA”. Navega A/D/setas com wrap 0–6 (`next()`/`prev()`), fecha em Esc/Backspace/Tab/J/E emitindo `closed`; métodos `is_active()`, `current_index()`, `current_text()`. No Arquivo, novo interato `hit_fita01_vcr` (“FITA 01 — REPRODUZIR NO VCR (7 TRECHOS)”, área 0,88×0,74×0,38 em (7,55; 1,15; −4,02)) → `main.open_fita01_player()` (fecha outros modais, `_set_modal(true)`, HUD oculto, abre o player; `tape_player` entrou em `_close_gameplay_modals` e conecta `closed` a `_on_map_closed`). QA `c7_vcr` 7/7: interato existe; player abre; trecho 1/7 gravado; `next()` no 2/7 bloqueado mostra “SEM GRAVAÇÃO”; 3/7 gravado mostra “0712”; `prev()` volta ao 2/7; fechar devolve o jogo no Arquivo sem modal. Capturas `c7_vcr_trecho2.png` e `c7_vcr_trecho3.png` analisadas por visão: tela VCR com OSD PLAY/REC, scanlines, trecho 3/7 dos Achados/gaveta 0712 e rodapé “TRECHO 3 / 7 · GRAVADOS 5/7 · OK”. `tape_save` 12/12 continua verde.
- **Painel do elevador como mapa de perguntas**: `floor_panel.gd` ganhou `FLOOR_QUESTIONS` (paradas 0–10, de “Quem apertou o elevador antes de você?” a “O que dorme na Crisálida?”) e um `Label` `_questions` (fonte mono 11, âmbar 0,86/0,66/0,32, largura mínima 630 px, autowrap) preenchido em `_refresh()` como “MAPA DE PERGUNTAS — 0 ° … · 1 ° … · … · 10 ° …”; o rótulo fica entre o status e o rodapé, sem mexer nos botões/travas (SOBRECARGA/QUEDA etc.). QA `c7_painel` 4/4: painel abre com “MAPA DE PERGUNTAS”, perguntas do 6 (“Quem desligou a energia do prédio?”), 9 (“O que a bancada do Quarto? revela?”) e 10 (“O que dorme na Crisálida?”); `floors` 29/29 segue verde. Captura `c7_painel_perguntas.png` analisada por visão: grade 15 paradas, status “ANDAR ATUAL: 0 · MAPA NA MÃO: 7 LIBERADO” e o bloco âmbar “MAPA DE PERGUNTAS” com as 11 perguntas legíveis (pequenas distorções de pixels do VHS nos nomes próprios).
- **Quadros de vídeo da FITA 01 no player**: 7 stills found-footage geradas em `assets/textures/fita01_t1..t7.png` (640×480, PIL: 1 labirinto B2 com a filmadora no chão; 2 corredor/elevador com painel aceso; 3 gaveta 0712 aberta com caderno; 4 VCR/TV com estática; 5 Enfermaria/Capela com caixa de música e vela; 6 Sala de Máquinas com gerador/luzes; 7 parede aberta do Quarto? com corredor dourado) + `fita01_static.png` (chuvisco para trechos bloqueados); todas com grão, linhas de varredura, vinheta, “PLAY ▶” e carimbo SP. `AsFitasTapePlayer` ganhou `TextureRect _image` (âncoras 0,20–0,80 × 0,10–0,63, KEEP_ASPECT_CENTERED) atrás do texto: trecho gravado mostra o still correspondente (`modulate.a` 0,72), bloqueado mostra a estática (alpha 0,38); status/trecho ganharam contorno preto (outline 6/10) para continuar legíveis sobre a imagem. `current_has_image()` exposto ao QA. QA `c7_vcr` 8/8: trecho 3/7 tem quadro (`fita01_t3`). Captura `c7_vcr_trecho3.png` analisada por visão: janela de vídeo estilizada com a gaveta 0712/caderno atrás da legenda, OSD e rodapé legíveis; microtexto 0712 dentro da arte é pequeno sob scanlines.
- **C7 ainda em aberto**: animação/vídeo em movimento dos trechos (hoje stills com OSD + texto no player) e ajuste de ritmo (tempo da perseguição, densidade do Drifter) com playtest do autor.
