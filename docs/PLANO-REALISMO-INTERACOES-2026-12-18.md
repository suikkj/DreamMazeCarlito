# Plano de implementação — Realismo físico e de interação no DreamMaze (18/12/2026)

> **Status: plano, nada implementado.** Nenhum arquivo de `scripts/`, `data/` ou `tools/` foi alterado.
> Pesquisa de referência: `docs/PESQUISA-REALISMO-GODOT-2026-12-18.md`, com GitHub, Reddit, fóruns, documentação do Godot e GDC.
> Plano de assets por sala, que vem antes deste: `docs/PLANO-INTEGRACAO-ASSETS-SALAS-2026-12-18.md`.
> Direção da UI: `docs/DIRECAO-ARTE-UI-v5.md`.

---

## 1. Diagnóstico: por que o jogo hoje não parece real

Levantamento feito no código (`world_builder.gd`, 3.678 linhas, e os handlers em `asfitas_main.gd`).

**Toda interação é um botão de texto.** `world_builder.interact(id, pos, size, prompt, cb)` cria uma `Area3D` invisível. O jogador aperta **E**, o callback muda uma flag (`Game.set_flag`), põe ou tira itens do inventário (`Game.add_item`) e mostra um texto (`notify` ou `_show_note`). O mundo 3D não muda.

| Mecânica | O que acontece hoje (código) | O que o jogador vê |
|---|---|---|
| Portas entre salas | `_door_use` → `goto_location` = fade de 0,25 s e teleporte para outra cena | a folha da porta nunca se move |
| Válvulas C-A-B (Sala de Máquinas) | `valve_step(nm)` empilha letras numa lista e muda a flag `valves_done` | a válvula não gira; o "vapor" existe só no texto |
| Painel de fusíveis | `machine_panel()` conta `fusivel_1..3` no inventário e liga a flag `fuses_inserted` | nenhum fusível aparece no painel, nenhuma luz acende |
| Armário do Dr. Lynnus | `open_cabinet()` coloca 4 itens no inventário e abre uma nota | a porta do armário continua fechada; os itens não existem no mundo |
| Gaveta (Achados) e Gaveta 03 (Arquivo) | abrem o keypad ou cadeado 2D; o sucesso vira flag + nota | a gaveta não desliza |
| Velas da Capela | `candle_step` muda a ordem e a flag; erro = "As velas apagam." | nenhuma chama acende ou apaga |
| Confessionário | `take_valve_handle` → item + nota | nada se abre |
| Caixa 13, caixa 034 | item + nota | a tampa não abre |
| Caixa de música | keypad de texto "31425" | a manivela não gira e a tampa não abre |
| VHS do Arquivo | `play_archive_tape` | a fita não entra no aparelho |
| Bancada da memória (Quarto) | verifica 3 itens e mostra a nota "Quando a combinação se encaixa…" | nenhum objeto é colocado nos slots |
| Parede secreta, elevador de carga | flag → teleporte | não há movimento |
| Telefone | só texto | o fone não sai do gancho |
| Documentos | nota 2D (`note_reader`) | o papel não é pego |
| Itens | `Game.add_item("id")` → ícone no inventário | o objeto nunca foi visto no mundo |

**Causa raiz:**
1. Não existe vínculo **item ⇄ objeto 3D**. Um item é só um ID.
2. Não existe **estado físico persistente**: ângulo da porta, válvula girada, fusível encaixado, gaveta aberta.
3. As salas são `box()` procedurais com interação por gatilho de área.

Os puzzles **não são o problema**. Eles são bons (cruzam salas e ensinam o tema). Só falta materializá-los.

---

## 2. Objetivo e pilares

1. **Tudo que o texto descreve acontece no mundo.** A nota passa a ser legenda, não substituto.
2. **A mão faz o gesto.** Portas, gavetas, válvulas e manivelas são movidas com o mouse ou o stick, no padrão Amnesia/Penumbra (Frictional) e Outlast.
3. **Item visto, item pego, item colocado.** O fusível existe na caixa, vai para o bolso e aparece encaixado no painel.
4. **O estado persiste.** Sair da sala e voltar mostra a válvula como foi deixada, e o save guarda isso.
5. **Falha diegética** (regra do projeto): ordem errada → vapor explode, luz pisca, o Ele se aproxima. Nunca só um texto.

Regras do canon e dos puzzles **não mudam**: respostas, ordem C-A-B, 31425, MINERVA, PERDICAO, velas AGALEON → PIEDADE → PERDIÇÃO.

---

## 3. Arquitetura proposta

### 3.1 Componente base `Interactable3D` (substitui o uso cru de `interact()`)
```
scripts/interact/
  interactable.gd        # class_name Interactable3D extends Node3D — prompt, enabled, highlight, estado salvo
  grab_hinge.gd          # porta / tampa / armário / portinhola (dobradiça): arrastar com o mouse
  grab_slider.gd         # gaveta / bandeja / porta de correr
  grab_rotary.gd         # válvula / manivela / disco de cofre / dial de rádio
  socket.gd              # encaixe de item (fusível, fita VHS, cabo de válvula, foto na bancada)
  pickup.gd              # objeto que existe no mundo e vai para o inventário
  physics_prop.gd        # RigidBody3D que pode ser segurado, empurrado ou jogado (latas, caixas, papéis)
  button_lever.gd        # alavanca, interruptor, botão de elevador (curso + clique)
  readable.gd            # papel ou livro que se pega e se segura na frente da câmera
  world_state.gd         # autoload: dicionário {node_path_id: estado} salvo junto com Game
```
- **Compatível com o que existe:** `interact()` continua funcionando. A migração é sala por sala, e os handlers antigos (`valve_step`, `machine_panel`…) passam a ser chamados **pelo componente quando a ação física termina**. Os testes `--chain`/`--qa-playtest` seguem funcionando durante a transição.
- **Raycast:** o `InteractRay` do player passa a reconhecer `Interactable3D` (layer 4, igual à atual). O prompt vira o da v5 ("armário de aço · E examinar"). A dica muda pelo tipo: `segurar E e arrastar`, `girar`, `colocar fusível`.

### 3.2 Modelo de manipulação (padrão Frictional, detalhes na pesquisa)
- **Abrir arrastando:** segurar E (ou LMB) "agarra" o objeto e o movimento do mouse vira ângulo ou deslocamento.
  - Porta e tampa: rotação em torno da dobradiça.
  - Gaveta: translação no eixo local.
  - Válvula: soma do giro do mouse em volta do centro projetado na tela.
- **Duas implementações, escolhidas por objeto:**
  - **Cinemática** (padrão): o ângulo e a velocidade são calculados no script e aplicados ao `AnimatableBody3D`. É estável, determinística, fácil de salvar e não sofre com tunneling. Atende porta, gaveta, válvula, manivela e dial.
  - **Física real** (`RigidBody3D` + `HingeJoint3D` no Jolt): só onde o caos ajuda, como porta empurrada pelo Ele, tampa que cai ou caixa que tomba. Use com limites, amortecimento e `can_sleep`.
- **Atalho de acessibilidade:** apertar E sem arrastar executa a ação completa em animação (abre tudo / gira uma volta). Fica ligado no menu de opções `interacao_simplificada` e é usado pelo QA.
- **Inércia e resistência:**
  - porta pesada = ângulo segue o mouse com `lerp` e massa;
  - válvula enferrujada = torque mínimo antes de soltar, com rangido (`valve_turn.ogg` do pacote v2);
  - limites com batente e som de "toc".

### 3.3 Itens com corpo: `ItemDef`
```
data/items/<id>.tres  (Resource ItemDef)
  id, nome, descricao_curta, icone (gerado do modelo),
  scene_mundo:   PackedScene  (o objeto como aparece no mundo / no socket)
  scene_mao:     PackedScene  (viewmodel opcional quando segurado)
  scene_inspecao: PackedScene (malha de alta para o zoom 3D)
  tags: ["fusivel"], peso, som_pegar, som_encaixar
```
- `Game.add_item(id)` continua igual. A **origem** muda: o item sai de um `pickup.gd` no mundo, que esconde a malha e toca o som.
- O inventário v5 mostra a `scene_inspecao` em `SubViewport`; `zoom_view.gd` reaproveita a mesma cena.
- **Socket** (`socket.gd`):
  - aceita tags (`fusivel`, `fita_vhs`, `cabo_valvula`, `foto`…);
  - com o item no inventário e mirando o socket, o prompt vira "colocar fusível";
  - ao confirmar, a `scene_mundo` é instanciada no socket com um tween de encaixe (aproxima → gira → clique), toca o som e consome o item;
  - o socket guarda o estado (`ocupado: id`) e emite `filled(id)`;
  - o puzzle escuta os sockets, não o inventário.

### 3.4 Estado persistente
- `WorldState` (autoload) guarda `{ "maquinas/valve_C": {"angle": 720.0, "done": true}, "maquinas/fuse_slot_2": {"item": "fusivel_2"} … }`.
- Cada `Interactable3D` restaura o próprio estado no `_ready()`.
- O save (`dreammaze_save.json`) ganha o campo `world_state`. A migração de saves antigos converte as flags atuais em estado: `fuses_inserted` → 3 slots ocupados; `valves_done` → válvulas fechadas; `cabinet_open` → porta a 100°.
- **Física e pausa:** objetos `RigidBody3D` ficam com `freeze` ao abrir modal ou pausa, e a posição é salva só quando estão parados (`sleeping`).

### 3.5 Mãos e câmera
- O jogador já tem `camcorder` como viewmodel (`player.gd:115`). O plano adiciona:
  - **mão livre** que aparece segurando o objeto agarrado (IK simples ou só a pose da mão no ponto de agarre);
  - **item na mão** quando o jogador seleciona um item rápido (1–4): o fusível aparece na mão esquerda e vai até o socket;
  - **head bob e inércia leve** (já existe parte), passos por material com as amostras do pacote áudio v2 e respiração em esforço ao girar a válvula.
- **Leitura física:** o `readable.gd` traz o papel até a frente da câmera. O texto fica legível no papel 3D, e a transcrição v5 aparece ao lado como acessibilidade.

### 3.6 Portas entre salas (a maior quebra de imersão)
Hoje cada porta é **fade + teleporte**. Há duas opções:
- **A (recomendada para o Cap. 1):** a porta abre fisicamente (arrastando) até cerca de 35° e mostra um **vestíbulo escuro** (dobra de luz). Só então o fade curto (0,15 s) carrega a sala. Não muda o streaming e é barata.
- **B (futuro):** salas como cenas instanciadas em memória com portais/occlusion e transição contínua. Exige refatorar `_load_location`, a rotação de portas (`rotate_room_door`, canon do Lote 2) e o mapa. **Não fazer agora.**

---

## 4. Plano por sala (todas)

Formato: *interação atual → versão realista → sistemas → assets*. Os nomes de asset vêm do pool `assets_sourced/` e do `AssetLibrary`.

### 4.0 Comum a todas
- Portas: `grab_hinge` + opção A. Maçaneta com animação; porta trancada balança 2–3° e faz "trac" (`door_locked`).
- Interruptores de luz reais nas salas com lâmpada (`button_lever`). A luz liga com o estalo da fluorescente (`amb_fluorescent`).
- Papéis soltos e lixo como `physics_prop` (não críticos), para o jogador poder chutar ou empurrar.
- Iluminação realista (§5).

### 4.1 Corredor de pedra / prólogo (`_build_corridor` l.1452)
| Atual | Realista |
|---|---|
| `map_board` "RETIRAR MAPA" → item | O mapa está **preso por 4 tachinhas**. Segurar arranca o papel (som de rasgo) e ele dobra na mão. No quadro fica a marca mais clara do papel e as tachinhas |
| `maintenance_door` trancada | Maçaneta gira e trava; a porta empurra 1 cm contra a corrente (`grab_hinge` com limite 2°) |
| Elevador (`elevator`, `elevator_pad`) | Botão de chamada afunda e acende. As portas abrem em duas folhas (`AnimatableBody3D`). Painel interno com **15 botões físicos** (-3…11) que afundam; os mortos não acendem e o 11 acende e apaga. A cabine treme (camera shake leve + `elevator_motor`). A máquina de estados do elevador já existe; só ganha corpo |

### 4.2 Labirinto (`_build_maze` l.1670)
- Rádio da cena (`radio_scene`): o dial gira (`grab_rotary`) para sintonizar, e a estática diminui perto da frequência. É opcional e vira mini-ação atmosférica.
- Sombras e cenas "OLHAR": mantêm o gatilho de olhar (mecânica do Ele). Nada de físico.
- Portas das salas: §3.6 A.

### 4.3 Escritório (`_build_office` l.2561)
| Atual | Realista |
|---|---|
| `laptop` → login 2D | A tampa do laptop abre arrastando (`grab_hinge`, 0–110°). A tela liga dentro da cena (SubViewport no monitor) e a UI do KALI-OS aparece no próprio laptop antes de ir para tela cheia |
| notas/bilhete/partitura/calendário/foto/quadro | `readable` (pegar o papel). O calendário vira página por página com 0712 marcado. O quadro de cortiça: aproximar e o zoom mostra os papéis 3D |
| `phone` "ATENDER/DISCAR" | O fone sai do gancho até a mão. **Disco giratório real** (`grab_rotary`, volta com mola) e tom de linha morta (`phone_dead`). Ainda não existe número válido; a ligação é só atmosfera |
| armário do Lynnus (`open_cabinet`, l.1339) | Fechadura com **socket de chave** (`armario_key`): a chave entra, gira 90° e a porta abre por `grab_hinge`. **Dentro, os 4 itens existem como `pickup`** (fusível 1, Polaroid, cartão de hino, fita VHS) em prateleiras. O jogador pega um por um. A nota vira a legenda do último item |
| Gaveta Voltorn (keypad 0712 — fica nos Achados, ver 4.4) | — |

### 4.4 Achados e Perdidos (`_build_lost_found` l.2138)
| Atual | Realista |
|---|---|
| `drawer` → keypad 2D 0712 | **Cadeado de 4 rodas físico** (dial numérico `grab_rotary` × 4) preso na gaveta. As rodas giram com a roda do mouse. Ao acertar, a haste salta. A gaveta desliza (`grab_slider`) e mostra o conteúdo como `pickup`. Mantém 3 tentativas: a tentativa é contada ao puxar a gaveta com o código errado (tranco + som) |
| `bell` | O sino de balcão afunda; o som ecoa |
| `ticket_lamp` | A lanterna de mesa liga no interruptor (`button_lever`); a luz real acende e revela o que estava escrito |
| `ledger`, mochila (tag, diário) | A mochila tem zíper que abre (`grab_slider` curto). O diário é `readable` |
| `teddy` | `physics_prop` que se pode pegar e girar (inspeção) |

### 4.5 Capela (`_build_chapel` l.2261)
| Atual | Realista |
|---|---|
| `candle_*` (ordem AGALEON → PIEDADE → PERDIÇÃO) | **Fósforo como item**. Riscar o fósforo dá chama na mão por 8 s, que se encosta no pavio. A chama real é `GPUParticles3D` + `OmniLight3D` com flicker e deixa a capela visivelmente mais clara a cada vela. Ordem errada: as três apagam com um sopro (vento frio, a fumaça sobe) e o Ele chega mais perto |
| compartimento sob o altar | Depois das 3 velas, a **gaveta do altar desliza sozinha** com um clique (`grab_slider` animado) e a chave de fenda está dentro como `pickup` |
| `confessional` → item | Portinhola do confessionário (`grab_hinge`). O cabo de válvula está **preso na madeira por arame**; segurar e puxar solta. A nota do Lynnus fica presa e é `readable` |
| `missal`, `hymn_card` | `readable`; o missal abre e as páginas viram |
| `chapel_bell` | Corda pendurada: puxar (`grab_slider` vertical) toca `chapel_bell` |
| `agaleon` | Inspeção da estátua, sem física |

### 4.6 Arquivo Morto (`_build_archive` l.2787)
| Atual | Realista |
|---|---|
| porta do Arquivo → cadeado de texto PERDICAO | **Cadeado de 8 discos de letras** (`grab_rotary` × 8). O jogador gira cada disco até formar a palavra, e a trava salta |
| `crypto_drawer` Gaveta 03 (MINERVA) | Mesmo cadeado de discos com 7 letras **sem placa com a resposta** (regra do projeto). A gaveta desliza |
| `vhs_player` "COLOCAR UMA FITA" | **Socket de fita**: a fita VHS (item do armário) entra na boca do VCR (tween + `vhs_insert`), o aparelho puxa sozinho e a TV ao lado liga com imagem real (VideoStreamPlayer/SubViewport com a fita). Botão EJECT devolve a fita (`vhs_eject`) |
| `box13` (precisa chave de fenda) | **Selo de Agaleon parafusado**: a chave de fenda na mão é girada no parafuso (`grab_rotary` em 4 parafusos), o selo cai e a tampa abre (`grab_hinge`). Dentro, `pickup` de chave do armário, fusível 3 e recibo |
| fichas C-13, C-12, documentos | Pastas no arquivo de aço: **gaveta de arquivo desliza** e a ficha sai como `readable` |

### 4.7 Enfermaria (`_build_nursery` l.2961)
| Atual | Realista |
|---|---|
| `music_box` → keypad 31425 | **Caixa de música física com 5 teclas/pentes**: cada tecla afunda e toca `music_box_N`. A sequência correta solta a trava; a tampa abre (`grab_hinge`) e a bailarina gira. Dentro, `pickup` de fusível 2 e fita cassete. Sequência errada: a mola "desanda" (som grave + Ele) |
| `nursery_mobile` | O móbile **gira de verdade** (física de pêndulo simples, ou `RigidBody3D` + `PinJoint3D`). Tocar faz girar e as figuras mostram a ordem das duas últimas notas |
| `med_chart` | `readable` na parede (arrancar ou ler no lugar) |
| `nursery_bear`, sombra no vidro | inspeção / olhar |

### 4.8 Sala de Máquinas (`_build_machine_room` l.3067) — o caso do pedido
| Atual | Realista |
|---|---|
| `fuse_panel` conta os fusíveis do inventário | **Caixa de fusíveis com porta** (`grab_hinge`) e **3 sockets** visíveis e vazios (contatos de cobre). Com o fusível no inventário: mirar o slot → "colocar fusível" → a mão leva o fusível de porcelana, ele entra com clique e a lâmpada piloto do slot acende âmbar. Com os 3 encaixados: **alavanca geral** (`button_lever`, curso de 90° com resistência) → o painel acende, o motor ronca (`power_up`) e a sala ganha luz. Fusível pode ser retirado de volta (anti-softlock) |
| `valve_*` C-A-B → flags | **3 válvulas de volante reais** (`grab_rotary`). Sem o cabo de válvula, o volante está **ausente** (só o eixo). O cabo é colocado como socket na válvula principal. Girar o volante com o mouse em movimento circular; cada válvula exige **2 voltas completas (720°)** para fechar, com ponteiro de manômetro descendo. Ordem errada: o tubo da válvula aberta **explode vapor** (partículas + `steam` + empurrão leve + câmera tremendo) e as válvulas giradas voltam sozinhas (`tween` reverso com rangido). Ordem C-A-B correta: os manômetros zeram, o gerador liga e o elevador de carga abre |
| `freight` | Porta pantográfica do elevador de carga **arrastada lateralmente** (`grab_slider`). Alavanca interna para descer |

### 4.9 "Quarto?" (`_build_quarto` l.3437)
| Atual | Realista |
|---|---|
| `memory_bench` (verifica 3 itens) | **Bancada com 3 sockets físicos gravados** MEU / DELES / O QUE NÃO É MEU. O jogador coloca a câmera, a Polaroid, o recibo e o grampo nos slots (sockets aceitando tag `memoria`). A validação só ocorre quando todos estão ocupados; combinação errada: os objetos tremem e caem no chão (`RigidBody3D` solto). Certa: a parede se abre |
| `secret_wall` | A parede **desliza para dentro e para o lado** (`AnimatableBody3D` com poeira caindo, `secret_wall`) e revela o corredor de metal e ouro; o jogador **anda** até a crisálida (sem teleporte) |
| `maquete`, `house_plan` | Maquete: inspeção 3D com zoom e régua para medir. Planta: `readable` grande |
| `reverse_tape` | Socket de fita num toca-fitas. O botão PLAY afunda e a fita gira visivelmente ao contrário |

### 4.10 Crisálida (`_build_chrysalis` l.3590) e Andar 7 (`_build_floor7`)
- `chrysalis_door`: porta pesada que **não abre arrastando**; ela abre sozinha quando o jogador está a 1 m (o Ele decide).
- `chrysalis` final: a cutscene existente (`ending_cutscene.gd`) mantém o controle da câmera.
- Caixa 034 (andar 7): fita adesiva **cortada com o item** (se houver estilete) ou rasgada com arraste (`grab_slider` curto). As abas abrem (`grab_hinge` × 2) e o tablet está dentro como `pickup`.

---

## 5. Realismo visual (Godot 4.7, Forward+)

Detalhes e fontes na pesquisa.
1. **Materiais PBR em todas as superfícies.** Trocar as `box()` com textura plana por PBR 2K (ambientCG/Poly Haven), com normal, roughness e AO. Usar triplanar só em paredes longas. O `AssetLibrary.pbr_material` já existe; ampliar a tabela `MATS`.
2. **Escala correta:** portas 2,10 × 0,90 m, maçaneta a 1,0 m, bancada a 0,9 m, pé-direito real. Hoje há variação (corredor com 4,2 m de largura).
3. **Iluminação baked:** `LightmapGI` por sala (salas pequenas e estáticas são o caso ideal), com luzes dinâmicas só nas fontes que piscam ou mudam (lanterna, vela, fluorescente quebrada). Bake por cena, guardado em `.lmbake`. Medir o tempo de bake e o VRAM.
4. **`ReflectionProbe` por sala** (metal da Sala de Máquinas, vidro da Enfermaria).
5. **Decals** (`Decal`) para sujeira, umidade, arranhões e escrita, em vez de caixas finas. Os decals Cordatix já estão no pool.
6. **Volumetric fog** já está ligado; ajustar por sala (vapor na Sala de Máquinas, incenso na Capela).
7. **Exposição e tonemap:** AgX/Filmic, auto-exposição lenta, simulando a íris da filmadora.
8. **Densidade de props:** "nada fica vazio". Cada sala recebe a lista do plano de assets.

## 6. Realismo de áudio
- Passos por material: o `player.gd` já carrega `step_wood`/`step_concrete`. Adicionar `step_metal` (grade da Sala de Máquinas), `step_tile` (Enfermaria) e `step_carpet`, com detecção pelo material do chão (grupo ou metadado do `StaticBody3D`).
- Cada componente toca o próprio som com volume ou pitch pela velocidade do gesto: porta rápida bate, porta lenta range (`door_creak`); a válvula soma rangidos por volta.
- Reverb por sala via `Area3D` com bus de reverb (Capela longa, Arquivo seco, Sala de Máquinas metálica).
- Oclusão simples: raycast da fonte até o player; se bloqueado, aplicar passa-baixa no bus.

---

## 7. Fases, entregas e testes

Regra da casa: **uma sala-piloto aprovada antes das outras**. Cada fase tem gate de QA com o jogo rodando.

| Fase | Entrega | Gate |
|---|---|---|
| **R0 — Fundação** | `Interactable3D`, `WorldState` + campo no save + migração de flags, `ItemDef` para os ~25 itens, hooks no `InteractRay` e prompts v5 | Import sem `SCRIPT ERROR`; `--qa-playtest --qa-phase=story` PASS; o save antigo carrega e converte (cópia do save, hash do original intacto) |
| **R1 — Kit de manipulação** | `grab_hinge`, `grab_slider`, `grab_rotary`, `socket`, `pickup`, `button_lever`, `readable` numa **cena de teste isolada** `scenes/test/interact_lab.tscn` (uma de cada) + fase `--qa-phase=interact_lab` | Teste automatizado arrasta por input sintético e confere ângulo/posição/estado; captura de cada objeto |
| **R2 — Sala-piloto: Sala de Máquinas** | fusíveis em socket, alavanca, 3 válvulas giráveis, vapor em erro, elevador de carga com porta pantográfica | Fase `machine_real`: insere fusíveis via socket, gira a ordem errada (vapor + reset) e a certa (gerador); confere `WorldState` após sair e voltar; vídeo curto ou sequência de capturas |
| **Aprovação do autor** | — | Lucas joga a sala-piloto |
| **R3 — Portas** | todas as portas com `grab_hinge` + vestíbulo (opção A); trancadas balançam | `story` PASS + captura de porta meio aberta em 3 salas |
| **R4 — Escritório + Achados** | armário com chave e itens nas prateleiras, laptop com tampa, telefone de disco, cadeado de 4 rodas, gaveta | fases dedicadas |
| **R5 — Capela + Arquivo** | fósforo/velas com luz, altar, confessionário, cadeados de discos (PERDICAO / MINERVA), VCR com socket, caixa 13 parafusada | fases dedicadas; a resposta MINERVA não aparece em lugar nenhum |
| **R6 — Enfermaria + Quarto + Crisálida + Andar 7 + Corredor/Elevador** | caixa de música física, móbile, bancada com sockets, parede deslizante, botões do elevador | `story` completo PASS |
| **R7 — Visual** | PBR em tudo, LightmapGI por sala, probes, decals, densidade de props (junto com o plano de assets) | capturas antes/depois por sala; FPS medido na GPU do Lucas (meta 60 fps em 1080p) |
| **R8 — Áudio + polimento** | passos por material, reverb por sala, oclusão, sons por velocidade do gesto | escuta do autor |

**QA:** todo componente expõe um método `qa_complete()` para os testes headless, mas a fase de cada sala precisa exercitar o **input real** (arrastar com mouse sintético) pelo menos uma vez. O `--chain` sozinho não prova jogabilidade (pitfall conhecido).

## 8. Riscos e decisões pendentes
- **Jolt e física:** RigidBody empurrado pelo CharacterBody pode tremer ou atravessar. Por isso o padrão é cinemático, com física real só no decorativo.
- **Save:** estado físico solto (objetos jogados) **não** é salvo; só o estado de puzzle e de mecanismos.
- **Gamepad:** arrastar com o stick (Amnesia faz isso); precisa ser testado.
- **Tempo de gesto vs. tensão:** girar 720° com o Ele perto é ótimo para terror, mas precisa da opção de acessibilidade `interacao_simplificada`.
- **Decisão do autor:**
  1. Portas: opção A (vestíbulo + fade curto) ou B (contínuo, só no futuro)?
  2. Mão visível ao segurar objetos: sim/não?
  3. Fósforos como recurso limitado (tensão) ou infinitos?
  4. Cadeados físicos (rodas/discos) em vez dos teclados 2D, em todos?

## 9. Referências e o que reaproveitar
A base técnica completa está em `docs/PESQUISA-REALISMO-GODOT-2026-12-18.md`: 47 fontes e 21 repositórios conferidos na API do GitHub. As threads do Reddit não puderam ser lidas porque o site bloqueou o acesso; aparecem só como título e URL, sem valor de evidência.

**Ajustes ao plano vindos da pesquisa:**
- **Antes de R1:** ligar `physics/common/physics_interpolation` e revisar as configurações do Jolt (margem de colisão, uso de "World Node"). Afinar interações sem isso gera jitter.
- **Matemática do arraste (R1, `grab_hinge`):** projetar o delta do mouse na tangente do ponto agarrado e dividir pela distância até a dobradiça, como no Amnesia. Aplicar com velocidade e amortecimento num `AnimatableBody3D`.
- **`socket.gd`:** mostrar uma prévia translúcida ("fantasma") do item no slot enquanto ele está selecionado e é válido. Depois: aproximação → encaixe → clunk → sinal.
- **Segurar objeto (`physics_prop`):** controlar por velocidade, com teto proporcional a 1/√massa; soltar sozinho se o objeto travar longe da mão.
- **Item na mão:** usar o shader anti-clipping e FOV do gist majikayogames (CC0).
- **Passos por material:** `COOKIE-POLICE/godot-material-footsteps` (MIT), disparado no ponto baixo do head bob.
- **Oclusão e reverb reais:** avaliar `undomick/godot-nexus-resonance` (Steam Audio, MIT) na R8.
- **Para estudar (não copiar sem conferir a licença):**
  - `AdeelTariq/First-Person-Horror-Template`: portas e gavetas estilo Amnesia; licença indefinida.
  - `ThiDiamondDev/horror-fps-template`: MIT, arquivado; tem camcorder com visão noturna e portas arrastáveis.
  - `ninetailsrabbit/interaction-kit-3d`: MIT.
  - `MASSHUU12/godot-interaction-system`: MIT.
- **Só ideias, nunca código:** repositórios sem licença (`alvarognnzz/...`, `MacdonaldRobinson/...`, `CommunityPokeOrg/...`).
- **Não verificado ainda:** a API de IK do Godot 4.7, para a mão segurando o objeto. Conferir na documentação antes da R1.
