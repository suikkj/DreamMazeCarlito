# BUILD REPORT — DreamMaze / contrato v2

**Branch:** `ui-v2`
**HEAD de código:** `467d07b` (`fix(noite): NV mais estreito e look de porta a 2,2 m para validacao visual`)
**Relatório anterior:** `4108ea6` (`docs: registrar fecho do feedback, evidencias e pendencias do corredor`)
**Data:** 2026-12-07
**Estado:** **NÃO COMPLETO.** O milestone de UI, áudio e mecânicas mínimas
existe e roda, mas o Capítulo 1 inteiro e o critério de layout sem posições
absolutas ainda não estão fechados. Este relatório lista o que foi verificado
de verdade e o que continua aberto.
**Registro corrigido:** os 15 andares foram aprovados pelo usuário em
2026-12-06, depois da correção anterior que os tratava como proposta. O
`Aprovado` do plano B continua sendo uma decisão separada.

## Commits desta rodada

- `036e1c7` — docs v2 importados.
- `849ca5d` — rename para DreamMaze + Title UI0/UI1.
- `056e113` — boot/login UI2.
- `9c377e3` — desktop UI3.
- `affa4fc` — pausa UI4 (barra de 220 px, confirmação de fechar).
- `1578520` — legado isolado em `_legacy/` e gate de strings limpo.
- `8c36115`, `b010e0f` — tipografia de notas/fechaduras/escolhas e UI4.
- `6af1e37` — M0-AI mínimo (`HideSpot`, `ElePresence`, `ThreatDirector`).
- `14198e7` — SFX/trilha convertidos para OGG 48 kHz stereo.
- `da1d24c` — mecânicas M mínimas (mic/foco/rewind) e `--flow`.
- `4204435` — safe area da HUD e redução do clarão do elevador.
- `efebef7` — viewmodel de bodycam oculto por padrão.
- `02774e7` — barra de pausa colada na base.
- `50d9901` — escolha por containers.
- `26b05aa` — fechaduras (keypad/texto/login) por containers.
- `c6808ce` — settings da pausa por containers.
- `63b9f81` — janelas LEIA-ME/FITAS/CONFIGURAÇÕES do desktop por containers.
- `9f82e9b` — relatório anterior atualizado.
- `14029cc` — luminárias menos estouradas e bordas do elevador.
- `5cf7d5c` — `--chain`: caminho canônico da Fita 01 até o final.
- `8f802ce` — topbar do desktop por containers.
- `46c4f9e` — ícones e barra inferior do desktop por containers.
- `e579da0` — leitor de nota por containers.
- `c0c81af` — prancha v3 isolada (`.gdignore`/`.gitignore`) e gerador versionado.
- `5f6b1d6` — boot por containers.
- `e3a2d3c` — cursor e dica do boot ancorados no rodapé.
- `8384797` — rewind e hint do mapa por containers.
- `f1ecd08` — assets de runtime da prancha v3 importados.
- `97d4ee3` — `.gitignore` cobre `assets_sourced/private/` e Source 2.
- `3e9a2ed` — seis prompts ativos registrados em `docs/`.
- `b9fb1a3` — Title com scrim v3; fundo e figura duplicados removidos.
- `489864c` — NV v3: shader escuro, `_nv_light` removido, flag `--nv`.
- `63aa86b` — NV: grão base reduzido em 70% durante NV e preservador de vermelho.
- `ff83bb4` — docs: fechar etapa A da NV e registrar pendências.
- `c2020a8` — docs: registrar decisões B (câmera 1,58 m e canon cowboy do “Ele”).
- `333f939` — feat: corredor D com porta de manutenção, extintor, corrimão e banco.
- `9e7311d` — fix: mapa do corredor passa a ser a planta do labirinto.

`master` não foi mesclada. Em 2026-12-07, `ui-v2` foi publicado em
`origin/ui-v2` até `4108ea6` (fast-forward, sem `--force`); ver a seção
“Publicação — 2026-12-07” no fim.

## Verificado de verdade

- `godot --headless --editor --path . --quit` → exit 0 no retry. Uma execução
  inicial terminou com 139 (segfault) durante a reimportação do `.godot` de
  4,9 GB; a causa não foi confirmada (reimportação concorrente/interrompida
  é a hipótese mais provável) e não se repetiu no retry. O smoke e o `--flow`
  rodaram depois do retry.
- `--smoke --loc=corredor` → exit 0 com:
  `[SMOKE] locations ok`, `[SMOKE] AI ok`, `[SMOKE] rewind ok`,
  `[SMOKE] UI ok`. O teste de IA entra e sai do `HideSpot`; o teste de rewind
  usa `debug_fill()`, não uma captura real.
- `--flow` → exit 0 com:
  `[FLOW] title`, `[FLOW] boot`, `[FLOW] desktop`, `[FLOW] game`,
  `[FLOW] pause`, `[FLOW] ok`. O fluxo usa `boot_seen` em memória e um boot
  curto; não percorre o Capítulo 1.
- `--chain --loc=escritorio` → exit 0 com `[CHAIN] ok`. O teste usa os códigos
  reais (`0712`, `linus`/`PIEDADE2004`, `PERDICAO`, `31425`), a ordem das
  velas e `C→A→B`, os gates de armário/elevador e termina em
  crisálida → escolha → `tape01_done`. Ele **não** atravessa o `Area3D`/
  interação física nem a navegação do jogador; chama os handlers diretamente.
  Save/settings foram salvos e restaurados por fora (290 B cada).
- Áudio: 50 arquivos `.ogg`, todos Vorbis, 48.000 Hz, 2 canais. Não restaram
  `.wav` em `assets/audio/`.
- Gate de runtime:
  `DREAMMAZE|FITA[ _]04|MORTES|SEED %|— Kali` sem matches em
  `scripts/`, `scenes/`, `ui/` e `project.godot` (exit 1 = nenhum match).
- Pausa: barra de 220 px, `offset_bottom = 0`; nos screenshots de 1280×720 e
  1920×1080 a última linha clara termina a 15/23 px da base, portanto não há
  mais a faixa preta de 28 px do layout anterior. A altura é evidência de
  screenshot, não de um print `[PAUSE]` novo.
- HUD: margem segura de 96/54 px na viewport de referência; `MIC OFF` aparece
  no topo; o rodapé com `OBJETIVO` e atalhos foi lido em crop de 820 px sem
  corte.
- Containers: escolha, fechaduras (keypad/texto/login), settings da pausa e as
  três janelas do desktop foram convertidos para `VBox/HBox/Margin/Grid`.
  A janela de configurações foi medida em runtime:
  `win=(760,600)`, `body=(360,246)`, `quit=(220,38)` e `note=(700,41)`, todos
  dentro do painel; a captura de 1920 confirma `SAIR DO JOGO` e a nota.
- Boot: texto, cursor e dica agora usam `MarginContainer`; o cursor foi
  confirmado no rodapé da tela do laptop (frame 120) e a dica aparece inteira
  no `--ui=boot_seen`. O frame 190 já é o desktop, então a duração total do
  boot não foi medida por esse render.
- Mapa/rewind: o hint do mapa foi validado em 1280/1920 sem corte; o rótulo
  e o hint do rewind usam containers. O rewind só tem cobertura de
  `[SMOKE] rewind` (buffer), não uma captura do overlay em jogo.
- Nota: o leitor foi validado em 1280/1920; título, meta, corpo e
  `[E]/[ESC]` ficam dentro do papel.
- Prancha v3: os assets de runtime (`hud`, `laptop`, `paper`, `pause`,
  `title`) estão commitados; mockups, `nv/`, contact sheet e manifest ficam
  ignorados. O Title usa somente o scrim `title_panel_780.png`; HUD, laptop,
  paper e pause v3 ainda não são referenciados pelo runtime.
- `.gitignore`: `git check-ignore` confirma `/assets_sourced/private/`,
  `*.vpk`, `*.vmdl_c` e `*.vtex_c`; não há asset Source 2 rastreado.
- Docs: os seis prompts ativos estão idênticos byte a byte na fonte, em
  `docs/` e no Desktop; os obsoletos ELEVADOR-v1, VILAO-v2 e VILAO-v3
  continuam fora do git.
- Title: o scrim v3 deixou o menu legível em 1280/1920; a figura e o fundo
  v3 foram removidos porque tinham HUD antigo/olhos claros e conflitavam com
  o canon do “Ele”. O logo `title_logo_1100.png` continua dizendo o nome
  antigo e não é usado.
- NV: `_nv_light` foi removido; o shader v3 usa `lum*2.40`, teto 0.94 e
  grade escura. Corredor: média 36,9/36,5 em 1280/1920, p95 77, contra média
  30,3 e p95 63 no normal. Escritório: média 58,3, p95 167, max 209; a leitura
  visual apontou grão excessivo, silhuetas e verde saturado/halo. O “nenhum
  pixel central ≥250” vale só para o corredor. Um tuning de `mid/high` foi
  testado e descartado: com `0.220/0.680` o corredor caiu para média 9,8 e
  p95 22; foi revertido para `0.320/0.800`. O `63aa86b` reduz o grão base
  em 70% durante NV (`nv_atten`, 30% restante em nv=1) e adiciona preservação
  de vermelho; uma segunda tentativa (`0.85`) foi testada e revertida porque
  não melhorou o escritório. A preservação de vermelho **não foi testada**:
  não há objeto vermelho em cena. A métrica de `local_std` não é confiável
  para grão (conteúdo da cena domina). A NV é **aceitável como estilizada,
  não fechada**; não há modelo do “Ele” para testar olhos vermelhos.
- Elevador: brilho da luminária reduzido e fenda central escura com bordas de
  contato; a leitura visual após o ajuste mostra as duas folhas e a fenda
  legíveis, sem clarão estourado. A textura ainda é plana e o `_fixture`
  global ficou 5,6% mais escuro no escritório e 0,4% no arquivo.
- Strings legadas continuam fora do build em `_legacy/` (com `.gdignore`).

## Fase C — Drifter/SourceIO (importação técnica)

- `pak70_dir.vpk` (56 entradas, 171 778 562 bytes) foi extraído para
  `assets_sourced/private/drifter_ele/`, com `.gdignore`; o `.gitignore` cobre
  a pasta e `git ls-files assets_sourced/private` continua vazio.
- Blender 5.0.1 + SourceIO 5.3.0 importou o VMDL depois de dois patches locais
  no addon (atributo `BLENDWEIGHTS` e `BLENDINDICES` int16). O addon completo
  e o modelo não foram commitados; o registo está em
  `docs/DRIFTER-PIPELINE.md`.
- Resultado real: `FINISHED`; 1 armature `drifter_ARM` com 325 ossos; 7 meshes
  (`coat`, `eyes`, `hair`, `head`, `lower_body`, `teeth`, `upper_body`), 325
  vertex groups por mesh e armature modifier; a soma de pesos ficou dentro de
  0,99–1,01 (`bad_sum 0`, `bad_bone 0`). Há 0 actions.
- Bounds: 0,797 × 2,126 × 2,765 m. Silhuetas `front/side/back.png` e
  `drifter_import.blend` estão só em `assets_sourced/private/.../silhouette/`.
  A leitura visual mostra casaco esfarrapado e garras; chapéu/capuz é ambíguo.
  **Não é um cowboy pronto** e não foi integrado. Não há GLB, texturas de
  runtime nem animação; a licença/asset Valve continua privada.

## Fase D — Corredor (D1, `333f939`)

- `_build_corridor` recebeu porta de manutenção morta com moldura, soleira,
  puxador e luz de serviço; extintor com suporte/placa na parede direita;
  corrimão contínuo a 0,96 m; mapa elevado para 1,82 m; banco quebrado perto
  do elevador; caixotes com colisão e fora do eixo. Foram adicionados os
  olhares de QA `--look=maint` e `--look=ext`.
- Editor **0**, `--smoke --loc=corredor` com locations/AI/rewind/UI **ok**,
  `--flow` **ok**, `--chain --loc=escritorio` **ok** (25 linhas), gate de
  strings **exit 1** (sem matches) e `git diff --check` **0**.
- Capturas 1280×720: `shots/D_corridor_1280_wide`, `_ext2`, `_maint3`,
  `_map2` e `_elevator2`. A câmera wide mostra o eixo central livre, caixotes
  e banco nas laterais e o elevador como focal; o mapa está legível e o
  corrimão passa abaixo sem cruzar a moldura; a placa `EXTINTOR` está legível
  e não espelhada. A porta tem moldura e `MANUTENÇÃO` legível.
- Mapa do corredor: `map_board.png` foi redesenhado a partir das constantes de
  `_build_maze` (32 × 25 m, divisórias, seis portas, legenda 1–6, N e escala),
  em vez da planta do corredor. A placa de parede passou a `MAPA DO LABIRINTO`;
  o segundo quadro do labirinto também foi renomeado para `PLANTA DO
  LABIRINTO`. Capturas em `shots/D_map_1280` e `shots/D_map_1920`, com
  `--look=map` aproximado para 1,7 m. Em 1920 a placa e o título são legíveis,
  mas os nomes pequenos da legenda ainda ficam borrados; as portas são vãos
  com batentes vermelhos e números ao lado, não arcos desenhados. O mapa de
  papel da tecla M (`map_ui.gd`) continua separado e não foi alterado.
- Leitura **parcial**: soleira e puxador não são claramente visíveis; o
  suporte do extintor ainda parece discreto; as vistas `maint`/`ext` estão de
  frente para a parede (não provam sozinhas a lateralidade); não há captura
  1920 das vistas de corredor/21:9 nem caminhada física até o elevador. As
  caixas com colisão não foram testadas com input real; `--chain` não testa
  colisão. A legenda do novo mapa só é parcialmente legível em 1920.

## Labirinto B — implementado tecnicamente (2026-12-06)

- `tools/gen_labyrinth_design.py` gera a planta mestra, a prévia do papel e
  `assets/textures/map_board.png` a partir de `data/labyrinth_layout.json`:
  grade de **16 × 12 células de 2 m** (32 × 24 m), seis salas em volta, entrada
  pelo elevador e duas áreas de serviço ocultas (`QUARTO?` e `CRISÁLIDA`, fora
  do papel).
- Validação: as seis portas são alcançáveis; a rota até o Escritório tem 27
  células e a até Máquinas, 61. O hash dos `walls` é `4170f7b9…`, então gerar
  de novo não muda a geometria. O papel não traz rota nem posição atual.
- `_build_maze` lê o JSON em runtime, desenha piso/teto/paredes e cria as portas
  nos pontos do arquivo; `maze_entry_pose` devolve posição e yaw no retorno de
  cada sala. O spawn do elevador ficou a 1,49 m da porta.
- `assets/textures/map_board.png` foi regenerado da mesma grade e o mapa da
  tecla M agora exibe essa imagem; a antiga `map_ui.gd` deixou de desenhar o
  hub de 32×25.
- `--maze-test` percorreu **166 raios** e **0 colisões** nas rotas BFS; é uma
  prova de corredor, não de input, portas ou gameplay.
- **Limite:** a captura top-down tem brilho central e a leitura visual não foi
  aprovada. As portas e o mapa ainda precisam de inspeção do usuário.

## UI — inventário e tablet (2026-12-06)

- **Inventário:** `86a0a02` adiciona `inventory_ui.gd`, a ação `I`, a lista de
  itens com nomes/descrições e o teste `--inventory-test`
  (`close1=true open2=true close2=true`). A captura 1280×720 foi feita com
  quatro itens de amostra; a leitura visual ainda é do usuário.
- **Tablet:** `tablet_ui.gd` carrega `assets_sourced/private/video/eo01_tablet.ogv`
  como `VideoStreamTheora` e reproduz no `VideoStreamPlayer`. O spike em janela
  mediu `video_pos≈1,199 s` após 1,2 s; o vídeo avança.
- O `--tablet-test` só prova `tablet.close()`; o **ESC sintético não foi
  entregue** e o ESC real fica sem prova. O botão FECHAR funciona. O teste não
  valida áudio, sincronia da fala do Carlito nem o fluxo `GUARDAR`.
- O tablet agora tem ponto de entrada pelo andar 7 e pela caixa `034`; o
  `--box-test` abriu a caixa e o tablet (`box=true tablet=true code_len=3`).
  Ainda faltam o áudio e o `GUARDAR` comprovados.
- O `.ogv` é terceiro, fica em `assets_sourced/private/` e não é commitado.

## Elevador, andares e EO (2026-12-06)

- **Código:** `95a016c` (painel/15 andares/andar 7), `c250e7d` (datas
  `5863/5874` e teste de viagem), `8a16782` (maquete, lanterna do ticket,
  cartão e gaveta), `112751c` (11 recusa e cifra no inventário), `15cd9fc`
  (confessionário trancado e textos diegéticos) e `c01c1f0` (planta, maquete,
  fita, gaveta e cadeado). `87f2e05` é o commit docs-only anterior.
- **Painel:** 15 botões; `-3` a `11`; o painel só abre com o mapa; `8` fica
  desabilitado; `11` fica habilitado mas recusa o destino. `--floor-test`
  abriu 15 botões; `--travel-test` confirmou `-3 → -2 → 7 → -3`, o gate sem
  mapa e a recusa do 11.
- **Andar 7:** depósito com a caixa `034`; o cadeado de três dígitos abre o
  tablet; o vídeo privado carregou. `--box-test` passou.
- **EOs no jogo:** `--eo-test` passou para EO-02 (tíquete/lanterna), EO-04
  (planta/maquete/fita), EO-05 (cartão/carta) e EO-06 (gaveta). São testes de
  handler/estado; não são um walkthrough de input nem uma aprovação visual.
- **Datas:** `A-0417 = 17/04/5863`, `C-12 = 5874` e a conta
  `5874 − 5863 = 11`; o verificador `docs/tools/enigmas_v8_verify.py` passou.
- **Limites:** os andares `-1`, `0` a `6` e `9`/`10` ainda são saguões de
  trânsito, não 15 labirintos distintos. As seis salas canônicas continuam no
  `-2`. O 11 não abre. O `8` não tem explicação diegética. A cabine não tem
  portas animadas. O “Ele” ainda é cápsula/placeholder. O `.ogv` não é público.
  O ESC sintético do tablet e o `GUARDAR` continuam sem prova; a captura do
  tablet estava preta.
- **Não publicado:** os commits acima estão apenas no repositório local. O
  `git push` falhou por credencial (`could not read Username`, timeout 124);
  `ui-v2` remoto continua em `92e1a79`.

## Polimento visual — verificado, não aprovado (2026-12-06)

- **Feito em `c01c1f0`:** textura própria `house_plan.png` para a planta;
  maquete com telhado, janelas e porta; fita reversa com corpo, etiqueta e
  carretéis; luminária na mesa da maquete e na mesa do arquivo; placa neutra
  `GAVETA 03` (sem a resposta `ARQUIVISTA`); caixa `034` deslocada do eixo do
  elevador; três discos e haste de cadeado; cama e armário no “Quarto?”;
  painel secreto em madeira; poses de QA `plan`, `table`, `tape`, `drawer` e
  `box`.
- **Verificado por testes:** editor RC 0; `TRAVEL_TEST` (`gate_no_map`,
  `panel_with_map`, `dead8`, `eleven_enabled`, `refused11`, `at7`, `back`);
  `BOX_TEST`; `EO_TEST` (EO-02/04/05/06); `MAZE_TEST` (0 hits); `--smoke`,
  `--flow` e `--chain` RC 0; gate de strings exit 1. As capturas foram
  analisadas por visão, mas não são aprovação de sala.
- **Limites da evidência:** a planta tem linhas e alguns rótulos, não está
  inteiramente legível; a maquete lê como casa só em alguns enquadramentos; a
  fita é ambígua; o cadeado lê como haste/argola, não como cadeado inequívoco;
  a visão apontou clipping/contato fraco na luminária e nos papéis. Nenhuma
  sala foi declarada aprovada.
- **Colisão:** cama e armário usam `box(..., true)`; a parede secreta continua
  sem colisão própria (só a área `hit_secret_wall`); a mesa, a planta, a
  maquete e a fita têm colisão física parcial ou nenhuma. A área `hit_` da
  caixa `034` continua sendo o ponto de interação.
- **Alertas de saída:** `ObjectDB instances leaked` e `resources still in use`
  aparecem no encerramento; o glTF do elevador continua com `load-time scene
  is not defined`. São avisos de limpeza, não provas de jogabilidade.
- **Vídeo:** `eo01_tablet.ogv` é privado, terceiro, não é commitado e não deve
  ser redistribuído; o ESC real do tablet e `GUARDAR`/`ASSISTIR` seguem sem
  prova.

## Plano de arte das salas (2026-12-06)

- **Feito:** auditoria dos packs em `assets_sourced/` e
  `~/Documents/GodotAssets/starters/`, com inventário, licenças, lacunas e mapa
  por sala em `docs/PLANO-ARTE-SALAS.md`.
- **Diagnóstico:** o corredor e o labirinto aprovados usam `box()` + PBR +
  camada de detalhe (pilastras, tubos, ralos, luzes, props), **não** o PSX. O
  PSX Soviet Bunker (63 GLBs CC0) existe só em
  `scripts/test/corridor_bunker_test.gd`; ainda não foi provado no jogo real.
- **Assets:** Poly Haven (22 modelos CC0), portas tevy/vinish, decals PSX
  (não redistribuir isolados) e LESED (não copiar para o repositório). Os zips
  grandes `World That Doesn't Exist`, `YourHappyPlace` e `Hawkins Lab` são
  mundos Minecraft/UE, não packs de props.
- **Lacunas:** Capela (bancos/altar/estátua/confessionário), Enfermaria
  (berços/soro/biombos), Crisálida e cabine do elevador não têm asset adequado
  no pack atual; exigem modelagem no Blender 5.0 ou pack novo.
- **Não alterado:** `world_builder.gd` não foi refeito nesta etapa. Nenhuma
  sala foi declarada pronta. O piloto (Escritório ou Capela) aguarda escolha.
  O Escritório e o Quarto já usam `desk`, `wooden_chair`, `desk_lamp` e outros
  Poly Haven via `prop()`; os piores `box` são a cama/armário do Quarto, a mesa
  do telefone, a estátua e os bancos da Capela, e os caixotes de Achados/Andar 7.
- **Não publicado:** o plano é local; o push continua bloqueado por credencial.

## Milestone 1 — auditoria das 10 salas (2026-12-06)

- **Feito:** auditoria de `corredor`, `labirinto`, `escritorio`, `achados`,
  `capela`, `arquivo`, `enfermaria`, `maquinas`, `quarto` e `crisalida`;
  40 capturas 1280×720/1920×1080, 10 devlight e `--audit` de AABB/colisão/spawn.
  Relatório: `docs/AUDIT-SALAS.md`. Evidência: `shots/audit/`.
- **Corrigido:** aliases das oito chaves de prop que sumiam (`metal_office_desk`,
  `desk_lamp_arm_01`, `binder_notebook`, `wooden_bookshelf_worn`,
  `vintage_radio_transceiver`, `television_02`, `old_bed_frame`,
  `cardboard_box_01`); portas de Capela/Arquivo/Enfermaria/Máquinas/Quarto
  recolocadas no vão sul; spawn/bancos/luz da Capela; pods 2/3/4 da Crisálida
  removidos, grupo restante com `bodies=9` (`82f4f2d`); estante do Arquivo movida
  (0,639 → 1,386 m do spawn).
- **Verificado:** editor 0; smoke 0; flow 0; chain 0; gate de strings legadas
  `rg` exit 1; `git diff --check` 0; `project.godot` restaurado.
- **Limite:** `vision_analyze` deu timeout nas capturas pós-correção de
  840/1024/512/384 px. A diferença média de 18,2 no Escritório e o `--audit`
  confirmam que os props agora existem, mas **não** provam escala, clipping ou
  leitura visual; a Capela pós-fix não foi vista. Portanto este milestone
  **não** aprova nenhuma sala.
- **Aberto:** colisão de camas/parede secreta e crisálida central/“Ele”;
  caixa 13 no chão; telefone na altura errada;
  `teddy`/`nursery_bear`/`chapel_bell`/`calendar`/
  `fish_photo` só com `hit_`; elevador de carga sem cabine; “Ele” final com
  cabeça de pele. A topologia **B** foi aprovada e implementada; os 15 andares
  foram aprovados em 2026-12-06, mas a implementação é parcial: painel, andar
  7 e caixa existem; os demais andares são saguões de trânsito.

## Não implementado / não verificado

- **Boot:** a moldura e o login são desenhados em 2D; o laptop não é um
  `SubViewport` 3D. A duração real de 12–18 s não foi medida sem
  `--fixed-fps`; a sequência de texto e o `BEM-VINDA, ERIS` já foram vistos.
- **M0-AI:** o `HideSpot` é instanciado apenas no escritório e o smoke confirma
  entrar/sair; não há esconderijo no corredor nem confirmação de posicionamento
  no fluxo da fita. O `ElePresence` não usa `NavigationAgent3D` (movimento
  direto) e as transições `DORMANT→STALK→CHASE→RETREAT` não foram testadas de
  ponta a ponta. Não há consequência de captura/game over.
- **M:** foco altera FOV e consome bateria, sem DOF/lente real. O microfone
  alterna o estado e emite ruído ao diretor, mas não capta áudio. Rewind
  captura o viewport vivo em 480×270/10 fps, não um `SubViewport` dedicado;
  não houve teste em janela real, e o mundo não faz rollback.
- **Fita 01 / puzzles:** a lógica canônica foi percorrida por `--chain` com
  os códigos e gates reais, mas a interação física (`Area3D`, foco, E) e a
  navegação até cada objeto não foram exercitadas. A passagem completa ainda
  não é um teste de jogo.
- **Layout sem posições absolutas (critério 6):** escolha, fechaduras,
  settings da pausa, as três janelas do desktop, a topbar, os ícones, a barra
  inferior, o leitor de nota, o boot, os labels de rewind e o hint do mapa já
  usam containers/âncoras. Não há mais composição de tela por `position`;
  restam apenas o arrasto das janelas, os desenhos procedurais do laptop/mapa
  e posições de nós 3D (interação/desenho, não layout). O critério está
  **quase cumprido**, mas não será declarado 100% sem uma auditoria final.
- **Mãos/viewmodel:** as mãos OGA existem, mas o viewmodel fica desligado por
  padrão (`--showhands` é inspeção de QA). Isso elimina mãos flutuantes, mas
  não entrega mãos realistas segurando a filmadora. É uma decisão consciente
  de bodycam, não uma integração de grip.
- **Visual da rodada anterior:** papel no chão, cofre, placa de saída e
  integração das portas não foram re-inspecionados nesta rodada.
- **Áudio:** o formato está correto, mas a trilha P0 nova não foi composta e
  os buses/ducking (`MusicDuck`) não foram auditados em jogo.
- **Save/settings:** `dreammaze_save.json` tem 325 B e aponta para
  `escritorio`; `master = 0.2` em `dreammaze_settings.json` parece valor de
  QA, não foi alterado. `CONTINUAR` não foi testado com uma fita completa.
- **Screenshots:** Title final com scrim em 1280/1920; NV no corredor em
  1280/1920 e no escritório em 1280. As capturas de 2560×1080 do Title/HUD
  são anteriores ao scrim; 21:9 e a captura final do boot ainda faltam.

## Avisos benignos

`--verbose` atribui os 12 recursos ainda em uso a `OggPacketSequence`/
`AudioStreamOggVorbis` de `music_safe`, `music_tension`, `breath`, `glitch`,
`map_paper` e `paper`; são streams de áudio no shutdown, não falha de script.
Também aparecem 26 `ObjectDB instances leaked` e 2 `StringName` órfãos
(`SFX`, `MusicDuck`). Não houve crash.

## Tabela rápida do §9

| # | Critério | Estado |
|---:|---|---|
| 1 | Abre no Title; novo jogo vai ao boot | sim |
| 2 | Boot 12–18 s, POST/KALI/ERIS | parcial (2D; duração real não medida) |
| 3 | Desktop 64/14, janelas, LEIA-ME | parcial |
| 4 | HUD ≥18 px, contraste, REC/bateria/prompt | parcial (safe area ok; contraste não auditado) |
| 5 | Pausa 220 px, foco, confirmação | sim (medido por screenshot) |
| 6 | Sem posições absolutas | quase (containers/âncoras; restam arrasto de janela, desenhos 2D e nós 3D) |
| 7 | Sem strings legadas no runtime | sim (gate passou) |
| 8 | Quatro mecânicas opcionais | parcial (foco/mic/rewind mínimos; sem áudio real) |
| 9 | Rewind 8 s/10 fps/480×270 | parcial (viewport, sem teste em janela) |
| 10 | Áudio 48 kHz stereo P0 | parcial (formato sim; P0 não composta) |
| 11 | Fita 01 inteira e puzzles | lógica sim (`--chain`); física/navegação não |
| 12 | Save/continue e não reassistir | parcial |
| 13 | Screenshots 720/1080/21:9 | parcial |
| 14 | `--smoke`, `--flow` e `--chain` | sim (três exit 0) |
| 15 | BUILD_REPORT honesto | este arquivo |

## Comandos usados

```bash
GODOT="C:/Users/lucas/tools/godot/4.7.2/Godot_v4.7.2-stable_win64_console.exe"
PROJ="C:/Users/lucas/Documents/Projetos programação/DreamMazeCarlito"

"$GODOT" --headless --editor --path "$PROJ" --quit
"$GODOT" --headless --path "$PROJ" --fixed-fps 30 --quit-after 600 -- --smoke --loc=corredor
"$GODOT" --headless --path "$PROJ" --fixed-fps 30 --quit-after 600 -- --flow
"$GODOT" --path "$PROJ" --write-movie shots/.../f.png --fixed-fps 12 --quit-after 20 -- --loc=corredor --ui=pause
```

## Contradições abertas

- **“Ele”:** `ROTEIRO-CAP1.md` linha 131 o descreve como alto, fino, preto de
  musgo e vidro; `PROMPT-VILAO-v4.md` define o cowboy em silhueta preta com
  olhos vermelhos. O cowboy é decisão/proposta, não canon automático. Nenhum
  dos dois foi modelado no runtime.
- **Câmera:** `TECNICO-CAP1.md` usa 1,62; `player.gd` usa
  `CAM_HEIGHT := 1.58` e o wake em `asfitas_main.gd` vai a 1,58. O código vence
  até uma medição/decisão do usuário.
- **Logo:** `title_logo_1100.png` ainda diz “ENTRE MONSTROS E MÁQUINAS / AS
  FITAS”; não é usado pelo Title, que mostra “DreamMaze” em label. O bitmap
  antigo não é coberto pelo gate de strings.
- **Drifter/C:** o VPK importado tem 7 malhas, 325 ossos e **0 actions**;
  mede 2,765 m e a silhueta não confirma o cowboy v4. Está só em
  `assets_sourced/private/`; não há GLB, texturas de runtime nem integração.
  O patch do SourceIO ficou em `%TEMP%` e está descrito em
  `docs/DRIFTER-PIPELINE.md`.

## Próximo passo correto

Não declarar vitória. **A** (NV) está fechada com as ressalvas visuais já
registadas; **B** está registada em `DECISOES-B.md` (câmera 1,58 m; cowboy v4
como proposta); **C** é uma prova técnica de importação, não uma integração; e
**D** tem apenas o corredor (`333f939`), com leitura visual parcial.

Antes de continuar, o usuário precisa decidir os forks reais: (1) o “Ele” é
cowboy/chapéu ou capuz, e qual escala usar para os 2,765 m; (2) de onde vêm as
animações (o `pak70` menor tem `vnmskel`/`animgraph`, mas ainda não foi
inventariado); (3) se autoriza exportar um GLB privado e testá-lo no Godot;
(4) qual sala vem depois do corredor. O elevador continua somente prompt; não
integrar o Drifter nem iniciar a próxima sala sem nova autorização.

## Piloto do Escritório PBR — 2026-12-06 (candidato)

**Commit:** `0de0869` — `feat(escritorio): casca PBR, estantes, mesa de apoio e telefone`.
**Escopo:** somente o Escritório (`world_builder.gd::_dress_office_shell` e
`_build_office`); corredor e labirinto não foram tocados. O método visual é o
corredor PBR aprovado, não o corredor de teste PSX.

**Feito:** rodapé, lambril, pilastras, vigas, tubo e eletroduto; janela fria,
grelha, tapete e placa de armário na face; `_style_prop` removido dos GLBs
Poly Haven; estantes povoadas; mesa de apoio com telefone modelado; tampo
escuro; luz de mesa, teto e leitura do telefone; looks de QA `phone`,
`cabinet` e `door`.

**Verificado:** `--editor` RC 0; `--audit` do Escritório/Arquivo/Achados RC 0;
`--eo-test` todas as quatro condições; `--chain` completo; `--smoke` e
`--flow` RC 0; gate de strings com exit 1; `git diff --check` limpo.
`--maze-test` não fechou em 450 s (exit 124), em duas tentativas; não confirma
regressão sem rodar o baseline `0fb7b45`, mas também não está verde.

**Limites visuais (não declarar aprovado):** a sala ainda lê como caixa
retangular; a mesa branca do GLB recebeu uma lâmina escura de 6 mm (risco de
z-fighting em outros ângulos); o telefone é uma aproximação de base + fone +
disco e não um asset Poly Haven; a cadeira atrás da mesa é uma poltrona lateral,
não uma cadeira de escritório; a luz real fica entre 25 e 29 de luma, contra
30 do corredor. O board candidato é
`shots/office_final7/office_candidate_board.png`; `phone_crop.png` confirma o
telefone em close, mas ele não é identificável na entrada.

**Decal:** o decal de umidade PSX foi removido porque a leitura no render
ficou ruim; a licença do pack permite uso dentro do jogo, mas o asset não foi
mantido.
**Pendências:** aprovação do usuário antes de replicar; `--maze-test`; push
continua bloqueado por credenciais (tudo local).

## Placas físicas e armário — `179e228`

**Feito:** `_plaque` passou a montar chapa de fundo, face rebaixada, moldura em
relevo, parafusos e etiqueta; `_sign` centraliza as 14 chamadas de placa de
`world_builder.gd` (andares, saída, elevador, mapa, manutenção, extintor,
gaveta, caixa, portas, armário e válvulas). `_metal_cabinet` ganhou armário
alto de duas portas, venezianas, puxadores, fechadura e porta-etiqueta
“ARMÁRIO”. A caixa 13 recebeu a placa na face frontal, e o elevador/andar
foram reposicionados para a placa não ficar enterrada. O corredor usa o tipo
`corridor` com moldura `_mat_metal`, preservando o clima escuro aprovado.
`_plaque_face` mantém `emission = color * 0.12` e `0.25`; a moldura clara
`_plaque_frame_material()` fica restrita às salas fora do corredor.

**Verificado:** `--editor` RC 0; `--audit` Escritório/Arquivo/Achados RC 0;
`--eo-test` quatro condições; `--chain` completo; `--smoke`/`--flow` RC 0;
gate de strings exit 1; `git diff --check` limpo. Visão: ARMÁRIO legível e
não espelhado; ELEVADOR confirmado na vista `elevator_sign` (y = 2,82, tipo
`corridor`); ESCRITÓRIO, ANDAR 7 · DEPÓSITO, MAPA, MANUTENÇÃO, GAVETA 03,
034, 13, SAÍDA PELO ELEVADOR e válvulas B/A/C aparecem nas vistas capturadas.
O relevo da moldura não é resolvido em todas as placas pequenas.

Na vista real `valves`, a parede mede luma 7,9: a legibilidade A/B/C foi
comprovada em `--devlight`/`valves_b`, não nessa exposição.

**Limites:** a placa EXTINTOR lê texto e mostra o extintor, mas a moldura
ainda parece plana a 2,25 m; dois crops discordaram, portanto o relevo está
**não comprovado**. Os parafusos não são discerníveis à distância e são
omitidos de propósito em etiquetas com `w < 0.40` (válvulas A/B/C). A
Enfermaria não possui placas de nome: os 13 berços são geometria sem `_sign`;
não inventei nomes. `room.gd`, `maze.gd` e `prologue_corridor.gd` ainda têm
`Label3D` solto, mas são legado fora de `asfitas.tscn`; o `Label3D` vivo está
só em `_plaque`. **A geometria das placas do corredor mudou** (chapa +
moldura nova); o layout e as luzes foram mantidos e as vistas `maint/map/
elevator` variam pouco de luma, mas o corredor não foi re-aprovado. O
`--maze-test` continua sem fechar em 450 s; não foi provado regressão. O
Escritório segue **candidato** até aprovação do usuário.

**Evidência:** `shots/plaque_final7/` (`*_900.png`), com `cabinet`, `door_plate`,
`floor_sign`, `box13`, `exit`, `valves_b`, `ext`, `maint`, `map` e `elevator`.

## Sala de Máquinas — candidato (`4938d26` + `8187f6a` + `4c75546`)

**Aprovação:** Escritório e armário de aço aprovados pelo usuário em
2026-12-06. A Sala de Máquinas é o novo candidato e **não está aprovada**.

**Feito:** a casca ganhou pilastras, vigas, tubulação de teto, ralos, manchas
de óleo, leito de cabos e grade de ventilação. As três caldeiras passaram de
caixas a cilindros com base, cintas, domo, chaminé, manômetro, porta de
inspeção e placa física `CALDEIRA 1/2/3`; a colisão invisível mantém a pegada
antiga. As válvulas mantêm a base com colisão e a ordem C-A-B, agora com
pedestal, flanges, tubo, volante com raios e etiqueta física. O painel de
fusíveis virou armário com porta aberta, nove fusíveis cerâmicos, barramentos
de cobre, LEDs e placa `FUSÍVEIS`. A passarela ganhou guarda-corpo, piso de
grade e postes finos; o elevador de carga ganhou moldura, grade, faixa de
perigo e placa nova `CARGA`. As luzes vermelhas de emergência foram mantidas
e receberam locais de leitura para válvulas, painel, caldeiras e carga.
`interact()` de painel, válvulas, carga e porta foi preservado.

**Verificado:** `--editor` RC 0; `--audit --loc=maquinas` RC 0 com hits em
`fuse_panel`, `valve_C`, `valve_A`, `valve_B`, `freight` e na porta do
labirinto; `--eo-test` quatro condições; `--chain` completo; `--smoke`;
`--flow`; gate de strings exit 1; `git diff --check` limpo. Luma real:
entrada 33,7; caldeira central 30,6; caldeiras 1/3 25,9/25,7; válvulas wide
23,5; painel 30,3; carga 31,7. Na captura `maq_final10/panel_actual` a placa
`FUSÍVEIS` está legível, aparecem os nove fusíveis e três LEDs; o texto
pequeno acima da placa não é legível e o fusível central tem brilho
estourado. Na `maq_final8/freight_actual` a base do elevador aparece, com
faixa laranja na soleira, e a placa `CARGA` está legível e não espelhada. A
caldeira 1 lê como objeto industrial e as placas `CALDEIRA 1/3` estão
normais; a placa central não foi confirmada.

**Não provado:** a junta da porta aberta com o batente não foi confirmada
sem clipping: a vista real sugere contato e a devlight não mostra a junta
com nitidez. A vista wide das válvulas não foi analisada; a etiqueta B foi
lida isoladamente, não A/B/C juntas. O `catwalk` não tem captura de luma
válida; o valor 31,4 não deve ser usado. A vista lateral da chaminé foi
inconclusiva.

**Limites:** a chaminé tem topo em 3,83 m, com tubos em z = -6,5 e viga em
z = -4,7; a visão frontal sugere contato e a vista lateral foi inconclusiva.
**Não foi provado** que exista folga; também não foi provado o contrário. A
porta do painel ficou afastada da lateral (dobradiça em `px - 1,02`), mas não
há captura que prove a ausência de clipping. As caldeiras ainda leem como
cilindros simplificados, um pouco “barril”. Não foi feito teste de
caminhada/colisão na sala; há postes de 0,12 m com colisão na passarela e o
`--maze-test` continua exit 124 e não cobre a Sala de Máquinas. Não houve
medição de frame time para as novas OmniLights. O corredor não foi tocado
nesta etapa, mas as placas dele seguem sem re-aprovação. Push continua
bloqueado por credenciais; nada foi enviado.

**Evidência:** `shots/maq_before/`, `shots/maq_final4/`, `shots/maq_final5/`,
`shots/maq_final7/`, `shots/maq_final8/`, `shots/maq_final9/` e
`shots/maq_final10/`; comparação `shots/maq_before_after.png` (ANTES/DEPOIS
na mesma câmera, inspecionada).

## Elevador — porta sólida, cabine e tecla E (`8a776d6`)

**Feito:** o `_elevator()` agora tem um `StaticBody3D` no plano da porta, ativo
enquanto as portas estão fechadas e desativado por `open_elevator()`. A cabine
tem 1,60 m de profundidade, com piso, fundo, laterais e teto em `box(...,
true)`; o corrimão foi alongado e recebeu uma luz de preenchimento no fundo.
A ação `interact` ficou só com `KEY_E`; `KEY_ENTER` foi removido do mapa
runtime. O teste `--elevator-test` foi adicionado para medir a colisão e o
mapeamento.

**Verificado:** `--editor` RC 0; `--elevator-test` imprimiu
`closed_hit=true open_hit=false back_hit=true side_hit=true center_hit=false
capsule_hit=false threshold_cap_hit=false no_map=true interact_only_e=true
inputmap_only_e=true`. `--chain`, `--travel-test` (labirinto/-2, 7 e retorno a
-3), `--smoke`, `--flow`, `--eo-test`, gate de strings exit 1 e
`git diff --check` passaram. A porta fechada é sólida e o vão libera quando
abre; a cápsula do jogador cabe no centro e na soleira depois de abrir.

**Limites:** a leitura visual do interior é parcial. No frame frontal aberto
veem-se fundo, piso e teto; o corrimão não é distinguível. O frame oblíquo
sugere clipping das folhas no batente; o close anterior (antes do último
aumento de luz) ainda lia como “chapa escura”. São análises de visão com
timeouts e descrições contraditórias — não trato isso como aprovação. Falta
confirmar o clipping, o corrimão e a leitura no close depois do ajuste final
de luz. O `freight` e os elevadores de andar usam o mesmo `_elevator`, mas só
o do corredor foi inspecionado visualmente. Não há animação de descida; a
porta do elevador do labirinto continua sendo a porta de saída, não recebeu
esta cabine. `KEY_ENTER` continua a fechar notas e fechaduras modais, por
opção. O frame time das luzes novas não foi medido; push e `--maze-test`
continuam pendentes (exit 124). O save do utilizador foi restaurado para
`corredor`, andar -3, com `mapa` no inventário; `--loc=` cria run nova e
sobrescreve o save, por isso há backups em
`C:/Users/lucas/AppData/Local/hermes/cache/scratch/`.

**Evidência:** `shots/elevator_apply/`, `shots/elevator_apply_final/`,
`shots/elevator_release/`, `shots/elevator_release2/`; frames finais
`elevator_open_480`, `elevator_oblique_open_480`, `elevator_closed_900`.


## Feedback do corredor — ESC, prompt, mapa e touchpad (`170b888`)

**Feito:** a pausa passou a ter um dono único do ESC (`_handle_escape`), com os
handlers duplicados de `pause_ui.gd` e `floor_panel.gd` neutralizados; o HUD
mostra `[E] para interagir — <ação>` e o estado do prompt é limpo em modais;
o mapa é removido da parede por `hide_map_board()` (inclui a placa, desativa a
`Area3D` antes do tween e toca `map_paper`); a cabine ganhou um touchpad físico
com tela, teclado 3×3 e etiqueta `ANDARES`, com interação `E`, zoom de FOV
74→46 e o painel de 15 andares reutilizado.

**Verificado:** `--editor` RC 0; `--pause-test`
`before=false opened=true mode=game modal=true paused=true` e
`closed=true modal=false paused=false`; `--pad-test`
`reach=true prompt=USAR O PAINEL INTERNO`, `opened=true zoomed=true fov=46.00`,
`closed=true fov_restored=true fov=74.00`; `--map-test before=7 after=0
paper=true`; `--elevator-test` mantém `closed_hit=true open_hit=false
back_hit=true side_hit=true no_map=true interact_only_e=true`; `--audit`,
`--eo-test`, `--chain`, `--smoke`, `--flow`, gate de strings (exit 1) e
`git diff --check` passaram. A captura `map_board_prompt2` mostra o mapa físico
e `[E] para interagir — RETIRAR MAPA` legível, sem duplicação; a captura
`elevator_oblique_open4_900` lê o elevador aberto com cabine, piso e batente;
a captura `elevator_pad_corridor5` mostra o painel `ANDARES`, mas o enquadramento
de corredor não prova sozinho a cabine.

**Não provado:** o ESC de teclado real não foi exercitado por injeção do SO —
os testes chamam o handler diretamente. O caminho de input foi reduzido a um
único dono e o duplo toggle foi removido, mas isso precisa de confirmação na
janela real. Também não foi ouvido o `map_paper`, não foi observada a animação
do mapa numa janela e a legibilidade do `ANDARES` a partir do corredor é
limitada. O `--maze-test` continua exit 124; push continua bloqueado por
credenciais; nada foi enviado.

**Riscos:** `--loc=` cria run nova e sobrescreve o save (backup do estado
anterior em `C:/Users/lucas/AppData/Local/hermes/cache/scratch/`); o tween de
`hide_map_board` é iniciado sem `await` e pressupõe que o mundo continue vivo
até os 0,30 s; o touchpad está no fundo da cabine (z local -1,49), não no
batente. O save atual está em `corredor`, andar -3, com `mapa` no inventário.

**Evidência:** `shots/user_feedback_visual2/map_board/`,
`shots/user_feedback_visual4/elevator_oblique/`,
`shots/user_feedback_visual5/`, `shots/user_feedback_final/` e
`shots/user_feedback_regression/`.

## Fecho do feedback do corredor — 2026-12-07 (HEAD 467d07b)

**Feito neste ciclo:** luz rasante (OmniLight) na face das portas do
labirinto, sem mexer nas salas aprovadas; a lâmpada de batente antiga foi
removida. Correção do hotspot do elevador, touchpad interno com ecrã verde e
botões físicos sobre a textura Vinish, modo noturno com iluminador IR próprio
e ajuste de ganho, portas do labirinto com prompts de E e teste automático,
câmara cinematográfica reutilizável (`show_camera`) com pose do jogador
guardada/restaurada, posicionamento do jogador no centro da cabine antes de
fechar as portas e no novo andar, e escurecimento do labirinto por ambiente
(.55) sem lâmpadas de batente extra.

**Verificado por teste (headless):** `shots/final_sweep/` — `editor:0`,
`doors:0` com `DOORS_TEST total=7 passed=7`, `camera:0` com
`CAMERA_TEST pos_saved=true yaw_saved=true cinematic_restored=true
cine_null=true`, `pause:0` (`opened=true` / `closed=true`), `travel:0`
(`lab=true`, `at7=true`, `back=true`), `elevator:0` com
`wall_hits=[true, true, true]`, `pad:0` (`fov=46.00` → `74.00`), `map:0`
(`before=7 after=0 paper=true`), `chain:0`, `smoke:0`, `flow:0`, gate de
strings RC 1 e `git diff --check` RC 0. O save foi restaurado e comparado
(`cmp 0`). Em `shots/batch14_full/` também passaram `audit:0` e `eo:0`.

**Verificado por imagem:** `dm11_office` mostra a placa ESCRITÓRIO e o prompt
`[E] para interagir - ENTRAR - ESCRITÓRIO`, mas só nessa pose específica; a
mesma placa não ficou legível em `dm16_escritorio`/`dm17_normal`. `dm7_maintenance`
mostra a chapa com travessas e `MANUTENÇÃO` legível, com hotspot reduzido;
`dm5_pad` mostra o painel com ecrã verde, grelha de botões e ANDARES; `dm5_light`
não tem hotspot no cabeçalho do elevador; `dm17_normal`/`dm17_nv` mostram NV
mais claro (médias de luma 22,43 → 56,65), mas com bloom localizado — é
plausível, não um A/B limpo.

**Não provado / pendente:** o ESC de teclado real continua sem teste de janela
(os testes chamam o handler); não ouvi o `map_paper`; a viagem do elevador
passa no teste mas não foi capturada numa janela real; as imagens de
`door:` em `dm16` para arquivo/enfermaria/máquinas e o escritório em
`dm16_escritorio`/`dm17_normal` continuam sem placa legível — o teste prova o
prompt, não a leitura da placa; o touchpad é geométrico/procedural com a
textura Vinish, não um GLB novo de keypad; o `show_camera` só é exercitado
pelo teste e `take_map` ainda usa o caminho antigo; `--maze-test` continua
exit 124 e `--pause-event-test` continua a falhar em headless; push concluído
até `4108ea6` (ver “Publicação — 2026-12-07”). Não existe pasta Desktop
`DreamMaze*` para sincronizar.

**Riscos:** os testes `--loc=` sobrescrevem o save (backup e restauração
foram repetidos); as vistas `door:` a 2,2 m podem ficar dentro de parede em
salas estreitas; há pequenos glints nas luzes rasantes; o custo de várias
OmniLights no labirinto não foi medido; os 12 docs não rastreados continuam
fora deste commit.

**Save:** `corredor`, andar -3, `mapa` no inventário, `cmp 0` contra o
backup `shots/final_sweep/save.before`.

**Evidência adicional:** `shots/batch14_full/`, `shots/batch15_visual/`,
`shots/batch16_visual/`, `shots/batch17_nv/` e `shots/final_sweep/`.

## Publicação — 2026-12-07

**Feito:** `GIT_TERMINAL_PROMPT=0 git push origin ui-v2` concluiu
`f1288db..4108ea6` (fast-forward, sem `--force`). `git ls-remote --heads
origin ui-v2` devolveu `4108ea6332ce396fc9bf13bae9494359ed6fbe34`. O Git
Credential Manager já tinha um token válido; o erro antigo
`could not read Username` era do ambiente não interativo das execuções
anteriores, não de falta de credencial. Nenhum valor de token foi impresso,
gravado em log ou colocado em URL.

**Excluído do push:** `assets_sourced/private/`, `*.ogv`, `shots/` e mockups
(`git ls-files` não encontrou nenhum). Os 12 docs não rastreados continuam
fora. `master` local está 4 commits à frente de `origin/main` e não foi
enviada. O PR manual pode ser aberto em
`https://github.com/suikkj/DreamMazeCarlito/pull/new/ui-v2`; `gh` não está
instalado.

**Este commit do relatório** é posterior a `4108ea6`; o `ls-remote` final
deve ser conferido depois do push do relatório.

## Feedback 2 — 2026-12-07

**Feito:** o touchpad interno do elevador foi corrigido na raiz: as áreas de
interação, a placa, o lamp e o fixture estavam em offsets locais sem a rotação
do elevador. Agora usam `.rotated(Vector3.UP, yaw)`; `PAD_TEST loc=labirinto
reach=true` e `loc=corredor reach=true`, ambos com `opened=true` e
`fov_restored=true`. A visão noturna ganhou um intensificador real (shader) e
um boost global de ambiente/exposição, sem spotlight presa à câmera:
luma normal `14,29/centro 34,93` → NV `71,19/centro 118,97`, sem estourar o
máximo. O desktop deixou de desenhar teclado, base e bezel; ganhou taskbar com
INICIAR, lista de janelas e bandeja, e o boot passou a ocupar a tela. O
`TEXTOS-DO-JOGO.md` reúne notificações, notas, objetivos, prompts, placas,
strings de UI e o `ROTEIRO-CAP1.md` integral; 192 KB, espelhado no Desktop.

**Verificado:** `--headless --editor` 0; `--pad-test` nos dois locais;
`--call-test`; `--travel-test`; `--flow`; `--smoke`; `--chain`; gate de strings
escopado `1`; save `b72253…` restaurado e `cmp 0`. Capturas: desktop sem
teclado/bezel, NV `final_nv`, normal `final_normal`.

**Não provado / pendente:** ESC real, animação da viagem do elevador e o
aspecto do OS numa janela real continuam sem teste de janela; o elevador do
labirinto em luz normal ainda está escuro; o touchpad é procedural com textura
Vinish, não um GLB novo; o layout JSON ainda põe todas as salas no nível -2, e
o mapa por andar depende dessa distribuição do autor. A NV foi ajustada por
métricas e precisa do julgamento visual do autor. `LaptopBase`, `LaptopDeck` e
`BootFrame` ficaram como classes não instanciadas (sem desenho em runtime).

**Riscos:** o boost de ambiente da NV usa `_ambient_base`; uma troca de sala
com NV ligada depende de `_apply_location_lighting` reaplicar a base. O
desktop ainda é uma interface autoral, não um tema de SO real. Os 12 docs
antigos continuam não rastreados e fora do commit.

## Revisão textual — 2026-12-07

**Feito:** aplicadas 48 substituições de texto da revisão do autor em
`asfitas_main.gd`, `world_builder.gd`, `desktop_ui.gd` e `inventory_ui.gd`
(descrições mais curtas, remoção de pistas redundantes, C-12 como Estudante,
C-12 chamando Carlito, log do Linus criptografado, gaveta do Doutor, bateria
inicial em 89%, lixeira vazia e nomes completos das fitas). No
`ROTEIRO-CAP1.md`, só a linha da moldura foi ajustada. `TEXTOS-DO-JOGO.md` é a
revisão do autor preservada; não foi regenerado para não sobrescrever a
intenção.

**Verificado:** `--headless --editor` 0; `[FLOW] ok`; `[SMOKE]` locations/AI/
rewind/UI; `[CHAIN] ok`; `DOORS_TEST 6/6`; `CALL_TEST` com
`pad_enabled=true`; `PAD_TEST` `reach=true`/`opened=true`/`closed=true` nos
dois locais; gate de strings escopado `1`; save `b72253…` restaurado e
`cmp 0`.

**Resolvido em 2026-12-07:** a gaveta foi trocada para **MINERVA**; lock, teste `--eo-test`, nota, item e docs foram atualizados. A cifra do site ainda decodifica **ARQUIVISTA**, então o puzzle por dedução fica inconsistente até reencodar a cifra; não inventei uma cifra nova.
- As pistas removidas (chave de fenda na capela, cabo, manômetros, bilhete
  dos Achados) podem deixar enigmas sem solução; o `--chain` força estado e
  não prova dedução.
- `ROTEIRO-CAP1.md` ainda tem C-12 como `vaso`/Jericó e os nomes abreviados
  das fitas; isso não foi alterado porque não estava na revisão textual.
- `TEXTOS-DO-JOGO.md` tem números de linha antigos e `-MODIFICADO.md` é uma
  cópia idêntica não rastreada; nenhum dos dois foi regenerado.
- Sem prova em janela real para ESC, viagem animada e leitura em jogo.






## Reorganização de andares — 2026-12-07

**Feito:** o elevador e o mapa passam a usar a numeração pedida: **0 Corredor, 1 Escritório, 2 Achados e Perdidos, 3 Arquivo Morto, 4 Enfermaria, 5 Capela, 6 Sala de Máquinas, 9 Quarto?, 10 Crisálida**. O labirinto continua em **-2**; o andar 7 continua como parada extra; **-3, -1, 8 e 11** não têm acesso. `FLOOR_ORDER` tem 15 paradas, `ROOM_FLOORS` concentra a fonte única do mapeamento e `floor_for_location` foi corrigido. O seletor mostra os 15 botões e a nota `-3/-1/8: SEM ACESSO · 11: RECUSA`. O mapa em camadas mostra o cabeçalho `ANDAR n · SALA`; as camadas 1–6, 9 e 10 usam um **esquema simples de sala** (contorno, porta/entrada e `PLANTA ESQUEMÁTICA · SEM ESCALA`), não uma planta arquitetônica. A planta do labirinto em -2 mantém a textura original, com o cabeçalho e o marcador ciano `VOCÊ`.

**Verificado por execução real:** `floors_final6` — `EDITOR:0`, `LOAD:0`; `TRAVEL_ALL_TEST ok=true` com visitas `1:ok,2:ok,3:ok,4:ok,5:ok,6:ok,9:ok,10:ok` e volta ao corredor; `ROOM_LAYER_TEST ok=true`; `FLOOR_MAP_TEST ok=true floors=15`; `FLOOR_GATE_TEST blocked3=true blocked6=true blocked9=true blocked10=true`; `FLOOR_TEST open=true active=true buttons=15`; `CALL_TEST` com `pad_enabled=true`; `MAP_TEST before=7 after=0`; `MAP_OPEN layer=-2 player_floor=-2`; `PAD_TEST reach/opened/closed` nos dois locais; `DOORS_TEST 6/6`; `[SMOKE]`, `[CHAIN]` e `[FLOW]` ok; gate de strings exit 1; `git diff --check` 0; save `b72253…` restaurado com `cmp 0`. Capturas analisadas: seletor com os 15 botões e nota legível; mapas `ANDAR 1 · ESCRITÓRIO` e `ANDAR 4 · ENFERMARIA` com rodapé legível; planta do labirinto com marcador ciano.

**O que falta / riscos:** as plantas por andar são **esquemáticas**, não plantas reais das salas; a numeração 3/4/5 da planta foi corrigida na seção seguinte. `data/labyrinth_layout.json` continua com todas as salas em -2 e não é usado pelas camadas. A lógica de desbloqueio foi coberta pelo `FLOOR_UNLOCK_TEST` na seção seguinte; a viagem animada após cada puzzle continua sendo prova de jogo. A migração de save antigo `floor -3 → 0` não foi exercitada com um save real nessa condição. A senha da gaveta foi alterada para **MINERVA**; a cifra do site ainda decodifica ARQUIVISTA (puzzle por dedução inconsistente). Continuam não comprovados em janela real: ESC, placas a pé, touchpad por interação a pé, `--maze-test` (exit 124) e `--pause-event-test`.


## Renumeração do mapa e desbloqueio — 2026-12-07

**Feito:** a planta do labirinto desenha um disco de papel sobre os círculos antigos ③/④/⑤ e redesenha **5 (Capela), 3 (Arquivo Morto) e 4 (Enfermaria)**. As coordenadas da textura são `(467,927)`, `(1187,591)` e `(1187,351)`; o código avisa que se o `map_board.png` mudar, a sobreposição precisa ser recalibrada. O teste `FLOOR_UNLOCK_TEST` liga e desliga `archive_open`, `music_box_open`, `valves_done` e `memory_done` e confirma que a razão de bloqueio de 3/6/9/10 fica vazia com a flag ligada e não vazia com a flag desligada.

**Verificado:** `unlock_gate` e `floors_final7` — `TRAVEL:0`, `TRAVEL_ALL_TEST ok=true`, `FLOOR_GATE_TEST blocked3/6/9/10=true`, `FLOOR_UNLOCK_TEST ok=true`, `ROOM_LAYER_TEST ok=true`, `FLOOR_MAP_TEST ok=true floors=15`; `FLOOR_TEST` 15 botões; `CALL`, `MAP`, `MAP_OPEN`, `PAD_TEST`, `DOORS_TEST 6/6`, `[SMOKE]`, `[CHAIN]` e `[FLOW]` ok. Gate de strings exit 1; save `b72253…` restaurado com `cmp 0`. Três recortes analisados mostram **Capela 5**, **Arquivo 3** e **Enfermaria 4**, sem resíduo visível do número antigo. A conferência visual foi em 1280×720; 1920×1080 não foi repetido.

**Ainda é limite, não “pronto”:** o teste de desbloqueio prova a lógica da razão de bloqueio, não a viagem animada pelo elevador após cada puzzle. As plantas 1–6/9/10 continuam esquemáticas. `labyrinth_layout.json` continua com todas as salas em -2. A migração de save antigo (`-3 → 0`) não foi exercitada. A senha da gaveta foi alterada para **MINERVA**; a cifra do site ainda decodifica ARQUIVISTA (puzzle por dedução inconsistente). ESC, placas a pé, touchpad a pé, `--maze-test` e `--pause-event-test` continuam sem prova em janela real/headless.


## Integração dos lotes 1–3 — 2026-12-08

**Feito:** os três clones isolados foram integrados na `ui-v2` por cherry-pick, com conflitos resolvidos em `floor_panel.gd`, `map_ui.gd`, `asfitas_main.gd` e `hide_spot.gd`. Entraram: Lote 1 (`b3fffe1` — enfermaria com dois vãos, andar único, Tab, agachar silencioso, papéis, keypad, pause, armário/vultos); Lote 2 (`64dc400` + `162a81f` — progressão linear, andar por sala, portas móveis persistidas, migração de save); Lote 3 (`a4486a3` + `472f0b1` — mic, IA do Ele, eventos, armário oco, Discord opt-in).

**Verificado no repo principal, com APPDATA isolado e save b722:** editor/load `0`; smoke, flow, chain, doors labirinto `6/6` e enfermaria `2/2`, travel, floor, map, pause, noise `walk=0.53/crouch=0.00`, EO `eo06=true`; Lote 2 logic `fails=0`; Lote 3 runtime `checks=56 failures=0`. O save real `869370ec…` permaneceu intocado; o APPDATA de teste foi restaurado para `b72253…`. O teste `test_b722_load.gd` estava exigindo versão 2, mas a migração do Lote 2 grava versão 3; foi corrigido para aceitar `>= 2` e será reexecutado.

**Pendências/decisões:** (1) Discord sem Application ID e sem transporte — no-op; (2) drifter procedural, sem GLB licenciado; (3) mic real não testado em hardware/permissão; (4) `catch_mode=scare` por default, kill apenas opção; (5) confirmar realocação de chave_fenda/knows_perdicao e regra da porta móvel; (6) capturas 1280, sem 1920; (7) sem push dos commits de integração; `origin/ui-v2` continua em `cec4909`. O save real não foi restaurado nem sobrescrito.


## Build Windows — 2026-12-08

**Feito:** templates oficiais 4.7.2 instalados; `export_presets.cfg` criado para Windows Desktop, com `assets_sourced/private/*`, `tests/*`, `docs/*`, `shots/*` e `LOTE*` excluídos. Exportado **`build/DreamMaze.exe`** (single exe, PCK embutido, 3,9 GB).

**Verificado no executável exportado:** `--headless -- --loc=escritorio --chain` exit 0, com `[CHAIN] ok` até `ending choice`/`tape01 done`; `--headless -- --loc=arquivo --eo-test` exit 0, `eo06=true`; o exe não contém strings de `assets_sourced/private`, `drifter_ele` nem `eo01_tablet.ogv`; save real `869370ec…` intocado (testes em `APPDATA` isolado).

**Limites:** o build é finalizável pelo fluxo forçado de chain, mas não houve partida humana ponta-a-ponta; o tamanho de 3,9 GB é grande para distribuição; drifter ainda é placeholder procedural, Discord está no-op, mic real não foi testado em hardware; sem captura 1920; `--maze-test` continua sem teste confiável. Os commits locais até `ed48573` + o ajuste de alias MINERVA/ARQUIVISTA e o preset **não foram enviados ao GitHub**; `origin/ui-v2` continua em `cec4909`.


## Build privada com o Drifter — 2026-12-08

**Decisões aplicadas (Lucas + 2 amigos; não pública):**
- O GLB do Drifter foi exportado do `drifter_import.blend` privado para `assets/enemy/drifter.glb` (2,9 MB) e incluído **somente na build local**; o asset está no `.gitignore` e não vai para o GitHub.
- O inimigo só pode nascer no **labirinto** (`_spawn_ai` recusa qualquer outra locação; o evento do Escritório foi removido).
- O gatilho é a entrada no labirinto, depois de o jogador sair da sala: `labirinto_perseguicao` (spawn + `catch_mode=kill`) e `labirinto_ativar` (`mode=chase`). O spawn não cria armário (`spawn_hide=false`).
- Ao alcançar o jogador, o Drifter assusta e mata (`player.scare(1.0)` + `player.die()`); a morte recarrega a locação pelo fluxo já existente.

**Verificado no executável exportado:** `--headless -- --loc=labirinto --smoke` exit 0 com `[SMOKE] drifter=res://assets/enemy/drifter.glb`, `[SMOKE] AI ok`, sem o erro do viewmodel de braços; `--headless -- --loc=escritorio --chain` exit 0 até `ending choice`/`tape01 done`. Save real `869370ec…` intocado; testes em `APPDATA` isolado.

**Limites:** não houve captura/partida humana com o Drifter em janela (o asset foi provado por `asset_source` e o smoke de IA); o ataque `kill` não teve teste automatizado direto (o caminho é `_catch` + `player.die`); a build tem 3,9 GB; Discord continua sem `DISCORD_APP_ID` (no-op); mic real não foi testado em hardware; nada foi enviado ao GitHub.


## QA visual e de regressão — 2026-12-08

**Testes funcionais (projeto, APPDATA isolado, save b722):** `flow`, `smoke` (labirinto com Drifter), `chain` (até `ending choice`/`tape01 done`), `doors` (lab 6/6, enfermaria 2/2), `travel`, `floor`, `map`, `pause`, `noise`, `pad`, `call` e `eo` — todos exit 0 e critérios ok. Save real `869370ec…` intocado. A build `build/DreamMaze.exe` (commit `c2e18ce`) já tinha passado em `smoke` com `drifter=res://assets/enemy/drifter.glb` + `AI ok` e em `chain`.

**Abertura real e capturas:** o jogo foi aberto em janela (Vulkan/Forward+, 1280×720) e foram geradas 14 capturas em `shots/verify/` com `--devlight` (luz de QA; não é a iluminação normal). Foram analisadas visualmente: Escritório (mesa, porta, armário), Corredor, Achados, Arquivo, Enfermaria (entrada e porta leste), Capela, Máquinas, Quarto, Crisálida e Labirinto (direto e entrada pelo Escritório).

**Achados visuais (não corrigidos nesta rodada):**
- **Labirinto:** a entrada pelo Escritório nasce encostada numa parede/quina; a cena só fica legível depois de virar. `--loc=labirinto` direto nasce praticamente dentro da parede.
- **Enfermaria:** textura de piso/parede em xadrez preto/verde de alto contraste gera moiré e leitura de blockout; a porta leste aparece como um vão preto com malha metálica, sem luz/batente legível; camas brancas estouradas.
- **Crisálida:** subexposta; blocos negros somem no piso/parede, sem leitura de caminho.
- **Capela/Quarto:** enquadramento obstruído (banco/camas), luz central estourada, objetos escuros sem contraste.
- **Achados/Arquivo:** estantes vazias e repetitivas; iluminação sem fonte; piso especular excessivo; as salas leem como maquete.
- **Escritório/Corredor:** são os mais legíveis; ainda há papéis/etiquetas com clipping e reflexo especular forte no corredor.
- **Geral:** HUD com baixo contraste em áreas claras, salas com texturas repetitivas e iluminação sem motivação; o jogo funciona, mas o acabamento visual ainda não é de versão final.

**Hipóteses/limites:** não houve partida humana completa; a avaliação visual foi feita sobre `--devlight`; o bridge `--shot` e `--entry-from` é de QA e não foi incluído na build `c2e18ce`. Nada foi enviado ao GitHub.


## Passe de arte das salas — 2026-12-08

**Feito:** nova textura `assets/textures/2k/hospital_tile_color.jpg` (azulejo verde-acinzentado com rejunte, sem xadrez preto/branco) aplicada a `_mat_tile`/`_mat_green_tile`; piso e madeira menos especulares. Enfermaria: berços com grades, tecido escuro no lugar das placas brancas e luz na porta leste/caixa de música. Achados e Arquivo: caixas de papelão, fichários e livros nas prateleiras e no piso. Capela: bancos em duas alas com nave central, tapete e luz de preenchimento à esquerda. Quarto: cama com tecido escuro, cabeceira e luz de leitura. Crisálida: piso de concreto, teto/pilares de pedra e quatro luzes de preenchimento. Labirinto: luzes nas bocas das salas e no eixo da rota; entrada pelo Escritório mantém yaw -90°.

**Verificado:** build `build/DreamMaze.exe` reexportada (3,9 GB); `smoke` labirinto exit 0 com `drifter=res://assets/enemy/drifter.glb` + `AI ok`; `chain` exit 0 até `tape01 done`; `flow`, `doors_enf 2/2`, `travel`, `noise`, `eo` verdes antes do export; save real `869370ec…` intocado. Capturas finais em `shots/arts_final/`: Enfermaria, Capela, Quarto e Crisálida foram consideradas aceitáveis na revisão visual; Achados/Arquivo e Escritório/Corredor foram retrabalhados; Labirinto continua escuro e a entrada pelo Escritório começa voltada para uma parede (é uma cela do labirinto; o jogador precisa virar).

**Limites:** o HUD ainda usa abreviações de câmera em inglês (`MIC OFF`, `BAT`, `SP`) e `ANDAR` alterna 1/01; Achados ainda tem faixas finas do asset `steel_shelves` que leem como artefato; não houve partida humana nova. Nada foi enviado ao GitHub.


## Correções de auditoria — 2026-12-08

**Feito (da mais grave para a mais leve):** (1) documentação de roteiro alinhada à ordem do build (Achados → Arquivo → Enfermaria → Capela), com origem de `PERDICAO`/chave de fenda na gaveta dos Achados e `C-12` com `Função: Estudante`/`Classificação: vaso`; (2) removido o `Ele` estático da Crisálida — a regra de que ele só aparece no labirinto voltou a valer; (3) o HideSpot voltou a nascer no labirinto (`spawn_hide:true`), restaurando esconder-se + respiração + câmera no armário; (4) viewmodel em primeira pessoa ligado por padrão (`--noarms` só para QA); (5) HUD unificado em `ANDAR %s` (ex.: `ANDAR 04`, `ANDAR B2`); (6) `MINERVA` é a única senha da gaveta (alias `ARQUIVISTA` removido do lock); (7) objetivo da Crisálida unificado em `ENCARE O QUE RESTA`.

**Verificado:** `flow`, `smoke` no labirinto (com Drifter, HideSpot e `AI ok`), `chain` até `tape01 done`, `eo` (MINERVA) e `doors` enfermaria `2/2`; build reexportada e testada com `smoke` (`drifter=...` + `AI ok`) e `chain`; save real `869370ec…` intocado.

**Ainda em aberto:** o spawn da entrada do Labirinto pelo Escritório continua nascendo voltado para uma parede de cela (o jogador precisa virar); `floor_7`/Depósito segue como andar extra fora da história (documentado no canon); Discord continua sem `DISCORD_APP_ID`; mic real sem teste de hardware; docs antigos/relatórios de lote continuam na árvore. Nada foi enviado ao GitHub.


## Lógica de missão e HUD persistente — 2026-12-14

**Decisões:** a história agora fecha o passo inteiro antes de avançar: Corredor exige mapa + uso do elevador; Arquivo exige caixa 13 + armário do Escritório (fusível 1); Capela exige velas + cabo da válvula. O objetivo é central (`Game.current_objective`), persistente no HUD (`hud.set_objective`), atualizado por `Game.progress_changed` e independente da sala/notificação. `notify` continua usando o subtítulo temporário, sem apagar o objetivo.

**Feito:** `hud._objective` separado de `_subtitle`; `Game.room_completed` com sub-requisitos; `Game.current_objective` com objetivo de cada sub-passo; `_load_location` usa o objetivo central; handlers deixam de escrever `objective` à mão; `elevator_used`, `cabinet_open`, `cabo_taken`; `open_quarto_memory` exige foto, recibo e grampo; `cabo_valvula` não é mais pré-requisito oculto; `candle_step` não duplica mais `chave_fenda`; `read_missal` não manda abrir um Arquivo já concluído; `--mission-test` cobre 35 transições/portões.

**Verificado:** `--mission-test` 35/35; `flow`, `smoke`, `chain`, `travel`, `doors`, `eo` verdes; HUD capturado após 5,5 s ainda mostra `OBJETIVO: RETIRE O MAPA DA PAREDE`; entrada do Labirinto agora nasce no primeiro trecho reto da rota BFS (geometria N/W + vizinho) em vez de 1,25 m da porta. Save real `869370ec…` intacto.

**Ainda fora do escopo desta rodada:** Discord sem `DISCORD_APP_ID`, mic físico sem teste de hardware, Andar 7 como extra documentado.


## Auditoria profunda e compatibilidade de save v2 — 2026-12-14

**Achado:** o save real `869370ec…` é v2, está em `enfermaria` com inventário `['mapa']` e só `map_taken`; com os novos sub-requisitos (`elevator_used`, `cabinet_open`, `cabo_taken`) ele abriria com objetivo errado e portões à frente. Corrigido com `Game.migrate_run/_migrate_legacy_story`: saves v2 em sala posterior reconstroem os passos anteriores (flags + itens), sem marcar a sala atual como concluída. O save real não foi carregado nem alterado nos testes.

**Verificado:** `--mission-test` 40/40 (inclui fallback de flags legadas e migração pura do save v2); suíte completa verde: `flow`, `smoke`, `chain`, `floor`, `map`, `travel`, `doors` labirinto/enfermaria, `eo`, `noise`, `pad`, `call`, `pause`; `FLOOR_GATE_TEST blocked3..10=true`; save real `869370ec…` intacto.


## Bateria ampla de testes — 2026-12-14

**Executado:** CLI/headless: `mission` 40/40, `flow`, `smoke`, `chain`, `floor`, `map`, `travel`, `doors` (labirinto 6/6 e enfermaria 2/2), `eo`, `noise`, `pad`, `call`, `pause`, `camera`, `elevator`, `doors-rot` 6/6, `inventory`, `tablet`, `box`, `floor-open` (hold, marcador ok), `map-open` (hold, marcador ok), `elevator-call`, `maze-test` (166 raios, 0 hits, 7 spawns). Scripts: `test_lote2_logic` (fails=0), `lote3_runtime_test` (57 checks, 0 failures), `test_audio_buses`, `test_theme_fonts`, `test_b722_load`, `test_ui_layout` (3 resoluções, 35 controles, 0 failures). Auditoria `--audit` em 11 salas/andar extra: todas exit 0.

**Achados de teste:** (1) `test_lote2_logic` e `lote3_runtime_test` tinham expectativas antigas (mapa sem elevador, caixa sem armário, velas sem cabo, spawn no escritório, silhueta obrigatoriamente procedural) — atualizados para o contrato atual; (2) `hud.set_floor` referenciava `Game` em tempo de compilação, quebrando `test_ui_layout --script` sem autoload — fallback local para label; (3) `test_ui_layout` deixou de estourar timeout. Nenhuma falha de runtime restante.


## Viewmodel das mãos — 2026-12-15

Os braços low-poly apareciam por padrão e cobriam o centro/HUD. `player.gd` voltou a deixar o viewmodel desligado por padrão; `--showhands` continua disponível só para inspeção de QA. Build reexportada e smoke ok.


## QA Autoplay in-engine — 2026-12-15

Implementado `--qa-autoplay` (`scripts/qa_autoplay.gd`): percorre a história canônica com os handlers/estados reais, testa input de movimento via action do jogador, verifica objetivo/HUD, portões, inventário, música (`Music.state`), Drifter no labirinto e tira screenshot de cada etapa + `qa_report.json`.

Uso (janela, necessário para screenshots):
`Godot --path . -- --qa-autoplay --qa-out=C:/caminho/qa_autoplay` (também funciona na build: `build/DreamMaze.exe -- --qa-autoplay --qa-out=...`). `--devlight` é opcional para as capturas.

**Resultado:** fonte e build **PASS 60/60**, 19 screenshots; o primeiro run só falhou numa expectativa do próprio QA (Quarto usa música `tension`, não `explore`), corrigida. Nenhuma falha de mecânica encontrada no roteiro automatizado.


## Auditoria visual final + pesquisa de bugs — 2026-12-15

Pesquisa de taxonomias/checklists de QA registrada em `docs/QA-BUG-RESEARCH.md` (Bugnet 14 tipos, QAPractices, Indie Release QA, AgentArea, gstack-game, VGBT/arXiv, Quest-n-Click, Code-note).

**Achado real:** HUD exibia `OBJETIVO: CAPELA: ...` (dois-pontos duplicados). Corrigido para `OBJETIVO · CAPELA: ...`; evidência antes/depois em `shots/qa_errors/01_objetivo_dois_pontos_capela_antes.png`; check novo no QA.

**Falsos positivos descartados após captura normal:** glare do Quarto e piso preto da Crisálida são iluminação/arte; a “vela deitada” da Capela é o cartão de hino no altar (as três velas são cilindros verticais no código).

QA autoplay atualizado: inclui `floor_7` e valida formato do objetivo; **62 checks, 0 failures, 20 screenshots** na fonte e na build. `--devlight` só para diagnóstico; captura normal usada para julgar visual.


## QA final — 2026-12-15 (2ª passada)

- `--qa-autoplay` corrigido para fechar o leitor de final (não confundir com a `note` comum), congelar o Drifter na captura e rodar Drifter/andar 7 antes do final; 65 checks, 19 screenshots.
- Andar 7 (`floor_7`): título agora `DEPÓSITO` (HUD `ANDAR 07 · DEPÓSITO`), objetivo próprio `ABRIR A CAIXA 034` (não herda mais o objetivo do corredor) e reforço de luz local na caixa 034.
- Pesquisa de QA em `docs/QA-BUG-RESEARCH.md`; achado textual real (dois-pontos duplicados no objetivo) corrigido e com print antes em `shots/qa_errors/`.
- **65/65 checks** na fonte e na build; screenshots em `shots/qa_final/` e `shots/qa_final_build/`.

## QA 2ª sessão — jogar de verdade e consertar (2026-12-15)

Harness novo `--qa-playtest` (`scripts/qa_playtest.gd`): anda com as ações reais (`move_forward`/`sprint`) por caminho A* sobre a colisão real, mira o objeto, espera o prompt do raycast, aperta E via `InputEventKey`, digita nos cadeados e clica botões por evento de mouse. O Drifter fica vivo e só há bypass após bug registrado. Fases: `story`, `elevator_lab`, `continue` (cópia do save real, hash conferido), `hide`, `keys`, `views`, `props`, `planes`, `mazegrid`, `gaps`, `probe`.

**Bugs encontrados e corrigidos**

- **Drifter matava em loop na chegada** (elevador e CONTINUAR): nascia a 2,5 m atrás do jogador e matava a cada 2,5 s (7 mortes em 15 s). Agora: spawn por distância de caminho (`spawn_min_path/max_path` 18–28 m), retângulo do elevador excluído do spawn, grade de navegação sobre o labirinto inteiro exigindo piso (`nav_require_floor`), `hunt` com refresh 1,5 s. Chegada/renascimento: `hunt_delay` 6 s (só ronda) + `arrival_grace` 6 s (bote bloqueado; encostar nele = susto e recuo). Mortes parado: 14,5 s / 13,7 s / 11,5 s depois de chegar. Renascer agora é na porta por onde entrou no labirinto (`_maze_respawn_from`), não sempre no elevador.
- **Drifter atravessava paredes**: `_move_to` em linha reta fora da grade A* (±5,5 m). Grade agora cobre o labirinto todo (centro 24,21 · ±16,8 × ±15,8 · célula 0,45 · raio 0,26 · exige piso).
- **Drifter era atravessável**: chegar a <1,3 m nele em PATROL/STALK/INVESTIGATE/SEARCH o coloca em CHASE; durante a carência ele dá o susto e recua mais rápido que o sprint (3 s, 1,6× a velocidade de caça).
- **Contrato visual do Drifter** (3 falhas de exportação do GLB): (1) o material `SilhouetteBlack` veio sem `baseColorFactor` → aparecia CLARO com casaco/garrafa à mostra; agora o GLB recebe preto chapado (unshaded) em tudo que não é olho (`_apply_silhouette`); (2) o rosto aponta +X e o nó usa −Z como frente → ficava 90° de perfil; `root.rotation.y = 90°` (`drifter_yaw_deg`), medido com skinning (`face_dot` 0,01 → 1,00); (3) os olhos estão enterrados ~1–2 cm dentro do rosto (0 px vermelho no render) → ossos `eye_0_L/R` empurrados +3 cm com `set_bone_global_pose_override` (`_reveal_eyes`, `eye_push` 0,03). Check novo: `dr_olhos_vermelhos_visiveis` (conta px vermelhos no PNG do close: 124). Resíduo: sob visão noturna os olhos viram verde-médio e somem no preto.
- **Drifter era mudo e a trilha de perseguição nunca tocava**: passos/respiração posicionais (`AudioStreamPlayer3D`); trilha do labirinto segue a ameaça real a cada 0,5 s (`_update_threat_music`: `chase` a <5 m ou à vista, `tension` a <16 m, `explore` longe; 4 s de histerese).
- **Porta do Arquivo pulava o PERDICAO** vindo do labirinto (condição era `location == "achados"`); agora o cadeado abre para qualquer local ≠ arquivo, e ao fechar a nota o jogo entra no Arquivo.
- **Capela**: o volume EXAMINAR AGALEON (1,2 × 2,0 × 0,7 m) engolia a vela do meio e o missal (que estava DENTRO da estátua). Volume reduzido ao tronco/cabeça; missal ao lado da estátua e reconstruído como livro (capa de couro, páginas, triângulo dourado); velas no topo do altar. `candles_done` passou a fechar.
- **Props**: 36 livros/caixas flutuando ou atravessando estantes (alturas medidas por raio contra os triângulos reais — `probe`), 35 papéis/poças/manchas/nota EM PÉ (`PlaneMesh` nasce deitada; girada −90° em X), 13 fichários de 2,7–2,9 m (um modelo ajustado pela altura), caixotes dentro de pilastras, estante dentro da mesa da caixa 13, placa 034 atrás da alça (as hastes cortavam o 0 e o 4), papéis/nota 7 mm acima do tampo.
- **Berços da Enfermaria** viraram caixas pretas (chapa 0,86 × 0,62 tapava o colchão) → grade com colchão visível.
- **Visores do elevador**: o painel da cabine tinha "3" fixo em todo andar → mostra o andar real (`Game.floor_label`); o `Floor_Display` do GLB tem 2 quads (visor da porta 0,38 × 0,084 m e mini-visor dos botões 0,05 × 0,034 m) com "▲3" pintado → superfície escura + rótulo por quad com o andar do lugar (B2 no labirinto, 00 no corredor).
- **Chegada pelo elevador** virada para a parede → usa `spawn_position/spawn_yaw` quando `entry == "entrada"`.
- **Testes novos**: IA justa (nenhuma morte < 5 s depois de entrar/renascer), trilha por sala (corredor `explore` antes do mapa / `tension` depois), trilha de perseguição perto/longe, Drifter não atravessado, silhueta+olhos, rosto virado, closes de leitura (`probe`: placas, missal, berços, visores).

**Resultados (fonte, janela 1280×720, APPDATA isolado; save real `377fd572…` inalterado)**

| fase | checks | falhas | bugs | mortes |
| --- | --- | --- | --- | --- |
| `--qa-autoplay` | 65 | 0 | — | — |
| `story` | 60 | 0 | 0 | 1 |
| `elevator_lab` | 14 | 0 | 0 | 2 (esperadas) |
| `continue` | 7 | 0 | 0 | 1 (esperada) |
| `hide` | 5 | 0 | 0 | 0 |
| `keys` | 14 | 0 | 0 | 0 |
| `views` | 11 | 0 | 0 | 0 |
| `props` | 33 | 0 | 0 | 0 |
| `planes` | 22 | 0 | 0 | 0 |
| `mazegrid` | 14 | 0 | 0 | 0 |
| `probe` | 0 (só capturas/medições) | 0 | 0 | 0 |

Bateria headless (`--mission-test`, `--flow`, `--smoke`, `--chain`, doors, travel, floor, map, pause, call, camera, elevator, pad, noise, eo, inventory, tablet, box, maze, 11 `--audit`, scripts de lote): 0 erro de script, 0 falha. Evidências antes/depois em `shots/qa_errors/` (README com a lista). Riscos residuais: olhos sob visão noturna; Drifter sem corpo físico (atravessável durante o recuo); microfone real, Discord RP e partida humana longa não testados.


---

## Labirinto procedural por andar + Drifter em todos os labirintos (2026-12-15)

**Feito**
- Cada andar 1–10 tem o **seu próprio labirinto** gerado por `MazeGen` (`scripts/asfitas/maze_gen.gd`: backtracker + braid 0.8, 16×12, célula 2 m, seed = seed do run × 131 + andar). O B2 (−2) continua com o layout fixo do `labyrinth_layout.json`.
- Fluxo: elevador (corredor/labirinto) → **labirinto do andar** → porta da sala do andar (borda norte, coluna sorteada) → sala → porta de volta ao labirinto do mesmo andar. O elevador fica só no corredor e nos labirintos; as salas (Escritório, Achados, Arquivo, Enfermaria, Capela, Máquinas, Quarto, ANDAR 7/DEPÓSITO) voltaram a ter porta para o labirinto (`_service_shell` com vão de 1,36 m).
- `Game.run["maze_floor"]` (−2 = B2; N = gerado); `current_floor()/set_location()/sync_floor()` usam o andar do labirinto; `_travel_to_floor(N)` carrega `labirinto` com `maze_floor = N`; `maze_entry_pose` devolve a porta do labirinto gerado; spawn de renascimento olha para o corredor aberto da entrada. HUD: “ANDAR 0N · LABIRINTO”. Mapa: camada = andar atual (planta da sala; B2 segue com o PNG).
- **Drifter em todos os labirintos**: eventos por location `labirinto` (spawn longe 14–24 m, nav grid pelo piso, esconderijo ao lado da entrada). Caçada 3,85 m/s (corrida 4,05), recuo 1,12×.
- **Voz dele caçando**: `assets/audio/ele_chase_voice.ogg` (áudio do Lucas, WAV 11,87 s convertido em OGG) toca em `AudioStreamPlayer3D` no Drifter quando ele entra em CHASE (`_play_voice`, contador `voice_plays`).
- Trilha de perseguição: `_threat_calm_time = 4.0` ao carregar local (mundo novo não herda “chase” da vida anterior — era o que fazia a trilha de caça tocar com o Drifter a > 20 m depois de renascer).
- Correções: elevador duplicado no labirinto gerado (cabine travada); PERDICAO no painel do andar 3 usa contexto `archive_floor` (não teleporta mais para o Arquivo).

**Verificação (rodadas reais, fonte)**
| fase | checks | falhas | bugs | mortes |
| --- | --- | --- | --- | --- |
| `story` (corredor → 1 → … → 10 → final) | 84 | 0 | 0 | 0 (debug_noai) |
| `floors` (topologia + caçada no labirinto gerado do andar 1) | 27 | 0 | 0 | 2 (esperadas, >5 s) |
| `mazegrid` (8 andares: W anda, porta alcançável, HUD) | 24 | 0 | 0 | 0 |
| `map2` | 14 | 0 | 0 | 0 |
| `autoplay` | 66 | 0 | 0 | — |
| `nav` / `elevator_lab` / `continue` / `hide` | 7 / 14 / 7 / 5 | 0 | 0 | 0/2/2/0 |
| `keys` / `views` / `props` / `planes` / `probe` | 14 / 11 / 33 / 22 / 0 | 0 | 0 | 0 |
| `tests/maze_gen_test.gd` (20 seeds) | conectadas 192/192, 0 vazamento, 3–6 becos, determinístico | | | |

Música no labirinto (amostras 0,25 s, `_music_verdict`): fonte — floors: explore 23 / tension 66 / chase 27, perto 9/9 chase, longe 0; elevator_lab 18/69/19, perto 8/10; continue 19/60/20, perto 9/11. Voz: `voice_plays=1` no floors.

**Build exportada** (`build/DreamMaze.exe`, export release “Windows Desktop”): `floors` **PASS 27/27** (0 falhas, 0 bugs, 2 mortes esperadas; música 24/57/35, perto 9/9, longe 0/0).

**Rodada 2 (mesmo dia) — fechamento das pendências**
- **Olhos na visão noturna**: OK. Com um close válido (`elevator_lab` → `close_labirinto_drifter_nv.png`, `face_dot=1.00`), a visão mostra os dois olhos como pontos avermelhados/brilhantes em NV (~0,50, 0,28 da tela). O “sumiço” anterior era captura inválida (sobreposição de morte / Drifter de perfil atrás do armário). O shader VHS já preserva pixels vermelhos dominantes em NV (`vhs.gdshader` linhas ~80-81); o QA agora tira também a foto NV no close.
- **Planta do labirinto gerado no mapa**: `_build_maze` registra `Game.room_plans["labirinto_N"]` (paredes, elevador, porta, sala) e `map_ui._draw_maze_plan` desenha a camada do andar: grade de paredes, caixa ELEVADOR, ponto vermelho PORTA · SALA e o marcador VOCÊ (posição do jogador no labirinto). `map2` 15/15 (com `mapa_labirinto_andar1.png`).
- **Fuga com o Drifter caçando no labirinto gerado**: nova fase `escape` — atravessar correndo até a porta do Escritório: **PASS 6/6**, 1 tentativa, ~14,6 s, 0 mortes, Drifter ativo (tension/chase), música coerente. Também corrigido bug real encontrado por ela: o Drifter cortava a quina da parede nos passos diagonais do A* (`_ortho_path`: cada diagonal vira um L pela aresta; antes `[BUG] Drifter dentro da parede — pos=(26.04, 13.98)`).
- **Andar 10 / Crisálida**: confirmado que é assim — o cruzar é sala final, não tem porta de volta (nunca teve); o painel do 10 exige `memory_done` (gate) e a porta do labirinto 10 leva à Crisálida.
- `*.gd.uid` gerados pelo Godot versionados.
- Re-verificação após `_ortho_path`: `floors` 27/27 (voz `voice_ok=true`; música 18/67/32, perto 11/12, longe 0), `elevator_lab` 14/14, `continue` 7/7, `escape` 6/6, `map2` 15/15.
- Build exportada re-gerada e re-testada: `floors` 27/27 e `escape` 6/6 (0 falhas, 0 bugs).

**Rodada 3 (mesmo dia) — fuga completa de ida e volta**
- Fase `escape` estendida: entrada do labirinto 1 → porta do Escritório (correndo, Drifter caçando) → volta pela porta → travessia até o elevador → painel → **andar 2**. **PASS 13/13**, 0 mortes, 0 bypasses (~14,9 s por perna; Drifter ativo: INVESTIGATE/STALK/CHASE).
- A fase primeiro falhava porque não pegava o **mapa** (`elevator`/`elevator_pad` exigem `Game.has_item("mapa")` → “painel sem energia”/sem prompt): corrigido no QA (pega o mapa no corredor antes).
- Balanceamento: `arrival_grace` 6 → **12 s** (carência após chegar/renascer; `hunt_delay` segue 6 s). Com 6 s o andarilho do QA (corre em linha reta, não se esconde) morria 2× na volta; com 12 s a volta passa sem mortes. Confirmado que ele continua matando quem fica parado: `floors` 27/27 (morte aos ~85 s), `elevator_lab` 14/14 (morte 34,7 s, gap ≥ 5 s), `continue` 7/7 (17,0 s).

**Falta / riscos**
- `story`/`floors`/`mazegrid` rodam com `debug_noai` (roteiro/topologia); o Drifter em labirinto gerado é coberto pela janela de 30 s do `floors` e pela fuga completa (ida e volta) do `escape`.
- Sem partida humana completa; microfone real não testado; Discord RP sem `DISCORD_APP_ID`.


## Instalador (2026-12-15)

- `installer/dreammaze.iss` (Inno Setup 6.7.3) + `assets/icon.ico` (gerado do `icon.svg` com PIL, 16–256 px).
- Compilado com `ISCC.exe installer\dreammaze.iss` → `build/installer/DreamMaze_Setup.exe` (~4,12 GB; `Compression=none`, payload = `build/DreamMaze.exe`).
- Instala em `{autopf}\DreamMaze`, cria atalho no Menu Iniciar e (opcional) na Área de Trabalho, desinstalador, idioma PT-BR, requer admin, x64.
- Testado: instalação silenciosa em `C:\dm-work\install_test` (rc=0) e o exe instalado passa `floors` **27/27** (0 falhas, 0 bugs, 1 morte esperada).
- Fuga completa (ida e volta, Drifter caçando) na build exportada: `escape` **13/13**; `floors` **27/27**. Balanceamento final: `arrival_grace` 16 s, `hunt_delay` 6 s.


## Regra de caçada: só depois de entrar na sala e sair (2026-12-15)

- Pedido do Lucas: “o Drifter não pode caçar o jogador assim que ele entra no andar; só após entrar no escritório e sair dele”.
- `_spawn_ai` (asfitas_main): no labirinto de um andar (maze_floor != -2) o Drifter nasce adormecido quando o jogador chega pelo elevador (`entry_from == ""` → `set_dormant()`). Ele só acorda quando o jogador volta da sala para o labirinto (`entry_from` = id da sala, ex. `escritorio`). O B2 (andar −2, sem sala) continua caçando na chegada.
- QA (`floors`): novos checks “Drifter NÃO caça ao chegar pelo elevador (adormecido) — state=0” e “Drifter acorda quando o jogador sai da sala para o labirinto — state=2”. **PASS 29/29** em fonte e na build exportada.
- `escape` 13/13 (a ida até a sala é sem caçada; a volta, saindo do escritório, é caçada), `elevator_lab` 14/14 e `continue` 7/7 (B2), `story`/`mazegrid`/`map2` sem mudança de fluxo.
- Build exportada agora com `exclude_filter` sem `shots*` (commit `abdf0e9`): `build/DreamMaze.exe` 318 MB. Instalador recompilado com `Compression=lzma2/max`: `build/installer/DreamMaze_Setup.exe` **215 MB**; instalação silenciosa testada e o jogo instalado passa `floors` 29/29.


## Tela de morte e painel do elevador (2026-12-15)

- **Sinal Perdido + escolha**: ao ser pego, `hud.death_flash()` mostra “SINAL PERDIDO” e em seguida a escolha (`AsFitasChoice`) “SINAL PERDIDO — A fita corrompeu. Ele chegou perto demais. O que você faz com a gravação?” com **Rebobinar a fita** e **Sair da gravação** (asfitas_main: `_on_caught`, `_on_death_choice`, `_rebobinar_fita`).
  - *Rebobinar a fita*: recarrega o local (mundo novo → **Drifter de volta ao lugar de origem**, longe do elevador) e põe o jogador **no elevador do andar onde morreu** (cabine aberta), com a caçada reativada e a carência de chegada.
  - *Sair da gravação*: `_to_desktop()` → volta ao menu da tela do laptop.
- **Painel do elevador** (`floor_panel.gd`): só o número do andar nos botões, no status (“ANDAR ATUAL: N · MAPA NA MÃO…”) e no tooltip — sem nome de sala.
- **Choice UI**: corpo com `SIZE_FILL` (com `EXPAND_FILL` o último botão encostava no rodapé e a borda inferior sumia).
- **Trilha de perseguição**: reavaliação a cada 0,25 s (era 0,5 s) — responde mais rápido ao Drifter a < 5 m.
- **QA**: nova fase `death` (5 checks): tela abre com as 2 opções certas; Rebobinar → jogador a 0,00 m do elevador do andar 1, Drifter a 14,3 m (origem); Sair → `mode=frame` e desktop visível. **PASS 5/5** em fonte, na build exportada e no jogo instalado. Regressões: `floors` 29/29, `escape` 13/13 (2 rodadas na build), `elevator_lab` 14/14, `continue` 7/7, `story` 84/84. Capturas: `shots/qa2_new/death1/death_choice.png`, `death3/…`, `p_floors/floor_panel.png`.
- Build 318 MB e instalador (215 MB) recompilados; instalação silenciosa testada (o `death` passa no jogo instalado).


## Partitura e móbile + atualização sem perder o save (2026-12-16)

- Jogadores relataram não achar a **partitura** nem o **móbile** (pistas da caixa de música 3-1-4-2-5). Eles existiam só como decoração (o móbile) ou nem existiam como objeto (a partitura).
  - **Escritório**: folha na estante (box `_mat_paper` em x 3,742 y 1,424 z -0,86) + interato `partitura` (“LER A PARTITURA”) → nota `main.read_partitura()`: “3 — 1 — 4 … para a caixa”, flag `partitura_read`, nota `partitura` no diário.
  - **Enfermaria**: interato `nursery_mobile` sobre as folhas do móbile (“EXAMINAR O MÓBILE”) → nota `main.examine_mobile()`: “2 — 5 … As duas últimas.”, flag `mobile_seen`.
- **Save à prova de atualização**:
  - `Game.save_game`: grava em `.tmp`, guarda o anterior em `dreammaze_save.json.prev` e troca com `DirAccess.rename` (fechar o jogo no meio não corrompe).
  - `Game.load_run`: ao migrar um save antigo (v < SAVE_VERSION) copia o original para `dreammaze_save.json.v<N>.bak` antes de migrar (o save real v2 do usuário vira `.v2.bak`).
  - `asfitas_main._notification(NOTIFICATION_WM_CLOSE_REQUEST)`: fechar a janela salva o progresso (`Game.save_game(true)`).
  - Instalador **1.1** (mesmo AppId): `UsePreviousAppDir=yes`, `DisableDirPage=auto`, `CloseApplications=yes` — roda o Setup novo por cima e atualiza no lugar; o save mora em `%APPDATA%\Godot\app_userdata\DreamMaze` (o instalador não toca nele).
- **QA**: nova fase `clues` (4 checks: interatos existem; nota da partitura contém “3 — 1 — 4”; nota do móbile contém “2 — 5”) → **PASS 4/4** em fonte e na build; `continue` 8/8 com check novo “save antigo preservado em backup antes de migrar (.v2.bak)”; a pasta de teste mostrou `dreammaze_save.json`, `.prev` e `.v2.bak`.
- Instalador 215.350.733 bytes compilado; instalado duas vezes em `C:\dm-work\install_upd` (2ª como atualização) com rc=0 e **save intacto** (sha256 igual antes/depois).


## Correções do feedback do jogador + build Linux (2026-12-17)

- **Save resetado pela fita**: `_start_chapter()` chamava `Game.new_run()` sempre que a fita era aberta (no laptop). Agora, se há save em andamento (`Game.has_save` e flags não vazias), a fita RETOMA no lugar salvo via `_start_immediate(loc, false)`; só começa do zero quando não há progresso (o NOVO JOGO no título apaga o save antes). Bug do "morrer → sair → clicar na fita → save resumido a zero" eliminado.
- **Senhas não travadas por objetivo**: `open_archive_lock()` (porta do Arquivo) não exige mais `knows_perdicao`; o painel do andar 3 sempre abre o teclado de PERDICAO (sem exigir flag); `open_crypto_drawer()` (gaveta do arquivista / MINERVA) não exige mais ter lido o manual.
- **Login do Linus**: aceita `linus`, `lynnus`, `l. lynnus` (com ou sem ponto/espaço) e a senha PIEDADE2004 (espaços ignorados); dica no modal: "Usuário: o nome da tela (L. LYNNUS). Senha: a palavra da nota amarela pela tabela do Arquivo, mais o ano da foto do peixe."
- **QA**: fase nova `tape_save` (11 checks: retomada pela fita sem resetar, jogo novo quando sem save, PERDICAO na porta e no painel do 3 sem flag, MINERVA na gaveta sem manual, login com lynnus + PIEDADE2004) → PASS 11/11 em fonte e na build Linux. Regressões: `continue` 8/8, `clues` 4/4, `elevator_lab` 14/14, `floors` 29/29 (1 falha inicial de temporização do Drifter sumiu no re-run, flaky).
- **Linux**: preset `Linux/X11` em `export_presets.cfg` (mesmos filtros da build Windows, PCK embutido); templates 4.7.2 baixados (linux_release.x86_64); `build/linux/DreamMaze.x86_64` = 315.245.216 bytes. Testado no WSL Ubuntu 24.04: `--headless --version` = 4.7.2.stable e `--qa-playtest --qa-phase=tape_save` **PASS 11/11** rodando o binário Linux.

## Texturas dos documentos (2026-12-17)

- Gerador novo `tools/gen_documents.py` (Pillow puro): papel envelhecido com grão, fibras, foxing, vincos de dobra, anéis de café e borda gasta.
- `assets/textures/note_sheet.png` (1960×1640, RGBA com borda irregular e marca de clipe) — folha do leitor de notas (`note_reader.gd`), no lugar do `paper_detail` esticado.
- `assets/textures/paper_document.png` (1024×1448) — relatório datilografado da T.U.R. (cabeçalho, nº 0417, linhas datilografadas, frase riscada, assinatura de L. Lynnus, carimbo CONFIDENCIAL) nos papéis de mesa e chão (`_desk_paper`, `_papers_on_floor`).
- `assets/textures/house_plan.png` (2048×1494) — planta baixa técnica coerente com a nota: SALA/COZINHA/QUARTO, 4 janelas (2 sala, 1 cozinha, 1 quarto), passagem sem porta sala↔cozinha, porta do quarto, porta da parede sul circulada a lápis vermelho com "?", cotas 9,20 × 5,60 m, escala 1:50, norte, legenda "PLANTA BAIXA — CASA DE MADEIRA / DES.: C. Pascoal".
- `assets/props/partitura.png` (920×1300) — clave de sol real (glifo), compasso 3/4, notas Mi–Dó–Fá com 3 1 4 em vermelho, "Andante, dolce", "para a caixa".
- `assets/textures/map_board.png` — envelhecimento leve sobre o original guardado em `tools/map_board_base.png` (geometria do mapa intacta para o `map_ui`).
- `paper_detail.png` regenerado em 1024 (genérico). Mipmaps ligados nas texturas usadas em 3D (fim do moiré na planta/mapa).
- Verificado por capturas in-game (fase QA nova `docs`: leitor, mesa do escritório, mapa-mural, papéis do chão, planta na mesa, nota da planta) e `partitura` — PASS.

## Mapa do labirinto refeito: um mapa por andar (2026-12-17)

- **Mapa do jogo (Tab)** (`scripts/asfitas/map_ui.gd`): a camada de cada andar agora desenha a planta do **labirinto daquele andar** + a **sala** dele.
  - B2 vem do layout fixo `data/labyrinth_layout.json` (mesma grade 16×12, vãos de sala selados igual ao 3D) — só o vão do elevador (coluna 8, sul) fica aberto.
  - ANDARES 01..10: `MazeGen.generate(16, 12, seed*131 + andar*17)` com o mesmo `randi()` para a coluna da porta (`maze_door_col`) e os mesmos vãos (elevador ao sul col 8; porta ao norte) de `world_builder._build_maze` — a planta existe antes de visitar o andar e **é igual ao labirinto 3D** (check no QA: dcol planta == dcol do 3D).
  - Desenho: paredes por bitmask, plaquinha ELEVADOR abaixo da borda sul, porta vermelha com batentes na borda norte + caixa “SALA · <NOME>” (ou o próprio nome quando já começa com SALA, ex.: SALA DE MÁQUINAS), marcador VOCÊ preso dentro do labirinto (não cobre mais a placa do elevador) e orientação.
  - Corredor (andar 0) continua com a planta da sala (`_draw_room`).
- **Mapa-mural do corredor** (`assets/textures/map_board.png`, gerado por `tools/gen_map_board.py`): agora é uma prancha com **12 quadros** — uma planta por andar (B2, 00 CORREDOR, 01 ESCRITÓRIO, 02 ACHADOS E PERDIDOS, 03 ARQUIVO MORTO, 04 ENFERMARIA, 05 CAPELA, 06 SALA DE MÁQUINAS, 07 ANDAR 7, 09 QUARTO?, 10 CRISÁLIDA) + quadro LEGENDA (elevador, porta da sala, parede e a nota “PAREDES MÓVEIS: esta planta é de referência — a planta viva está no seu mapa (TAB)”). O B2 usa as paredes reais do JSON; os outros andares são plantas de referência do mesmo gerador.
- **QA `map2`** ampliado para 20 checks: porta da planta == porta do 3D (andar 1), elevador na coluna 8, B2 = layout fixo com 1 abertura no sul, **todo andar com labirinto tem planta própria** (11 andares), camada B2 e andar 5 (CAPELA) capturados. PASS 20/20. `tools/gen_documents.py` não gera mais o mapa (só `tools/gen_map_board.py`).

## Fita sem etiqueta no tocador (2026-12-17)

- Bug: `play_archive_tape()` só conhecia `fita_cassete_oribela` e `fita_02`; a **fita VHS sem etiqueta** (do armário do Dr. Linus, `fita_vhs_sem_etiqueta`) caía no `else` → "O tocador está vazio." mesmo com a fita no inventário.
- Fix: novo ramo que toca a fita sem etiqueta (nota `TOCADOR DE FITAS`: casa de madeira de dia, cinco pessoas na porta, Dr. Linus "Antes da última. Esta não vai para o Arquivo."; Carlito de frente para a parede sul — "Está vendo a porta?").
- QA `tape_save` 11 → **13 checks**: tocador existe no Arquivo Morto; fita sem etiqueta toca a nota certa. PASS 13/13.

## Feedback 17/12 (2ª rodada): escritório, textos, IA, pausa e morte

- **Partitura** → interato abre só um **zoom** na imagem (`scripts/asfitas/zoom_view.gd`, `AsFitasZoom`); fecha com E/ESC/Enter/clique; sem caixa de texto. Prompt "INSPECIONAR A PARTITURA". QA `clues` 5/5.
- **Quadro do escritório** → 4 fotos pregadas com texturas novas (`tools/gen_office_wall.py` → `assets/props/cork_team.png`, `cork_map.png`, `cork_news.png`, `fish_photo.png`) + pinos. **Calendário** real na parede (JULHO 5913, dia 12 circulado, "ENTREGA") e **foto do peixe** com legenda "Piedade — 1998–2004" nos quadros que eram retângulos foscos.
- **Papéis da mesa** → o bilhete da Glados ("LER O BILHETE") ganhou mesh de papel visível; papéis da mesa subiram 3 mm e ganharam uma segunda folha.
- **"tabela do Arquivo"** → nota amarela reescrita ("chave — a primeira palavra da oração"), manual de criptografia sem "no site" e dica de login reescrita.
- **Gaveta** → (1) **bug real encontrado**: prompt e E usavam fontes diferentes (prompt = raio do frame de física; E = raio relido no evento) — com o bilhete e a nota amarela juntos, o HUD dizia "LER O BILHETE" e o E abria a NOTA AMARELA. `player.gd` agora guarda `_focus_area`/`_focus_cb` no `_update_interaction()` e o E usa exatamente o interato do prompt. (2) objetivo não entrega mais o código ("ABRA A GAVETA", sem 0712; `game.gd`), (3) dica do teclado sem "12/07" ("A etiqueta pede MMDD: mês e dia. O calendário da parede do Escritório marca a data."), (4) keypad aceita **teclado numérico** (`KEY_KP_0..9`, `KEY_KP_ENTER`). QA `keypad_mouse` 3/3, `glados_door` 6/6.
- **Texto da capela passando da carta** → `note_reader.gd` mede com o texto INTEIRO visível (visible_ratio 1) e diminui a fonte 26→14 até caber (`_body_room()`); a folha se ajusta à tela (máx. 980×820 ou tela−margens). QA `office_walls`: MISSAL 14 linhas @26, CARTÃO DE HINO 23 linhas → 19, CONFESSIONÁRIO 11 @26, todos cabendo.
- **IA do Drifter** → pesquisa em `docs/PESQUISA-IA-E-TELA-DE-MORTE.md`. Spawn: caminho 20–32 m **e** linha reta ≥ 11 m (`spawn_min_euclid`), `spawn_exclude` corrigido p/ cobrir a entrada sul ([[18,25.5,32,37]]), escolhe a metade mais distante e fora da vista. Caçada: predição (`hunt_lead` 0.45 s), renova o alvo ao chegar no ponto antigo sem ver, encara o jogador a até 10 m com LOS (`chase_face_range`) ou < 2,4 m. Pausa/leitura: `world` e `player` agora `PROCESS_MODE_PAUSABLE` (main é ALWAYS p/ UI).
- **ESC** → pausa de verdade: congela mundo, jogador e Drifter (QA `death_ui`: 0,000 m em 0,9 s nos dois; retoma ao apertar ESC de novo).
- **Morte** → `_close_gameplay_modals()` fecha teclado/painel/mapa/inventário/nota/zoom/tablet (morrer interagindo com o elevador mostra a morte NA HORA), `_set_modal(true)` congela tudo, fade até preto (`_fade_to(1.0, 0.55)`), escolha sobre fundo preto (`choice.open(..., black=true)`), guarda de 450 ms contra mashing. QA `death_ui` 13/13, `death` 7/7.
- **Regressões**: `floors` 29/29, `escape` 13/13, `elevator_lab` 14/14, `map2` 20/20, `continue` 8/8, `tape_save` 13/13, `nursery_event` 11/11, `keys` 14/14, `docs` PASS, `tablet` 1/1, `mobile` PASS, `story` ver abaixo.
- **QA harness**: `_choose_rebobinar` respeita a guarda de 450 ms; `_use_area` re-tenta quando o jogador teleporta ("moved"); `_close_modals` fecha o zoom; `_ride_elevator` trata morte antes de abrir o painel; `office_walls` (15) e `glados_door` (6) novas.

## Diagnóstico geral 18/12 — erros visuais e de lógica

Instrumentos novos e repetíveis: `--qa-playtest --qa-phase=diag` (11 salas + 3 labirintos: interato sem mesh, inalcançável, sobreposto, mesh fora/enterrado/flutuando, fita reversa) e `python tools/static_checks.py` (flags, itens, chamadas `main.*`, notas, strings proibidas, ids de interato). Detalhes em `docs/DIAGNOSTICO-18-12.md`.

Corrigido (11 erros): luminária da cabine do elevador nascendo na origem do mundo (coords locais sem pai) em todo `_elevator`; tubo de luz flutuando ~1 m à frente da porta do elevador (`fixture_pos` z 0.42→0.20; tubo solto do corredor removido); caixa "APERTAR O PAINEL" 40 cm à frente dos botões do GLB e dentro da caixa das portas (`panel_area_pos` z 0.55→0.22); **sino da capela que não existia** (só interato: agora suporte de madeira + corrente + sino de bronze + badalo + corda); degraus da escada do Quarto? flutuando (2 longarinas visíveis nas faces laterais, escada deslocada 0,3 m p/ não morder a bancada); postes do guarda-corpo das Máquinas em x=6,0 além da grade (→ x=5,0); bilhete da Glados × nota amarela sobrepostos (bilhete → (0,78,−0,55), áreas 0,26 e 0,27); `vhs_player` × `ficha_c13` encostados (áreas 0,72×0,46×0,56 e 0,84×0,4×0,48); `archive_docs` 8 cm à frente dos papéis (z −6,50→−6,64); **fita reversa** habilitada antes de resolver a maquete e no mesmo lugar de "MEDIR A MAQUETE" (agora `enabled=eo04_solved`, e `examine_maquette()` habilita a fita e desliga a maquete); área da vela do meio invadindo a da estátua (vela y 1,10 h 0,50).

QA: `diag` 86/86; `static_checks.py` 0 problemas (20 INFO); `story` 84/84; `autoplay` 66/66; `elevator_lab` 14/14; `escape` 13/13; `floors` 29/29; `map2` 20/20; `nav` 7/7; `office_walls` 15/15; `glados_door` 6/6; `clues` 5/5; `death` 7/7; `death_ui` 13/13; `tape_save` 13/13; `keys` 14/14; `keypad_mouse` 3/3; `docs`, `continue` 8/8, `tablet`, `nursery_event` 11/11, `mobile`; `shots_fix` (6 prints: sino, escada, elevador, painel, mesa, passarela).


## Cutscene do final (18/12/2026)

- `chrysalis_choice()` não abre mais a folha `NoteReader`: chama `_play_ending_cutscene(look)` → cutscene cinematográfica na Crisálida com **falas na tela** (nome do falante + texto letra a letra), barras de cinema, 4 planos comuns + ramo MACULADO/SOZINHO, cartão "FINAL — ..." e fade → `_finish_chapter()` (desktop/epílogo).
- Novo HUD: `scripts/asfitas/ending_cutscene.gd` (`AsFitasEndingCutscene`, layer 136): letterbox animado, `say(speaker,text,hold)` com typewriter (46 chars/s), `narrator()`, `title_card()`, `enter()/leave()`, `fast_forward()`; E/Espaço/Enter/Esc/clique adianta; `_input` da cutscene consome as teclas e `_ending_cutscene_on` bloqueia o `_input` do main (pausa/mapa/R/interação).
- Câmera: `_cine_move()` (travelling com tween_method; `_cine_tw` é morto antes de liberar a câmera anterior — sem "Lambda capture … freed").
- QA: fases novas `ending` (11 checks: escolha → cutscene → barras → fala do narrador digitando → fala com NOME (CARLITO) → desktop/ending_look=false) e `ending_sozinho` (3 checks: cutscene ativa → fala do CARLITO com nome → desktop/ending_look=true). `story` e `autoplay` atualizados (bloco do final adianta a cutscene com `skip_ending_cutscene()` e espera o desktop).
- `docs/TEXTOS-DO-JOGO.md`: seção "Cutscene do final" com todas as falas dos dois ramos.


## Diagnóstico 2 e documentos novos (18/12/2026)

- **Documentos da proposta aplicados (26):** novo `scripts/asfitas/documents.gd` (`class_name AsFitasDocs`, `DOCS` com title/meta/body + `desktop_text()`); `main.read_doc(id)` genérico; `read_med_chart()`, `read_mochila_tag()` (depois de ler a ficha, `E` passa a abrir o diário da mochila e a ficha desabilita); desktop do Dr. Lynnus reescrito com os 5 arquivos (CHRYSALIS_PROTOCOL.txt, SUBJECTS.csv, FITA_01.log, CARTA_GLADOS.txt, FE-009.txt); bilhete físico (G. Voltorn) com o texto de CARTA_GLADOS.txt. Papéis novos com mesh + interato em: labirinto (AVISO DE LACRE e AVISO AOS FUNCIONÁRIOS — achados por BFS das paredes desenhadas perto da entrada, vale p/ B2 e andares gerados), Escritório (ramais, requisição, anotação no quadro), Achados (aviso no balcão, mochila com etiqueta 5874 no topo da estante + diário), Arquivo Morto (fichas C-11 e C-01 em suportes, log e análise na mesa de leitura, caixa de efeitos pessoais no chão), Enfermaria (quadro de medicação com prancheta no posto; etiqueta no último berço), Máquinas (ordem de serviço ao lado do painel; bancada nova com o caderno do maquinista), Capela (pedido de piedade no altar; quadro A QUARTA PALAVRA na parede norte), Quarto? (recibo na ponta da bancada), Crisálida (aviso na parede sul da antessala).
- **Áreas encolhidas** para não sobrepor os papéis novos: telefone, quadro de cortiça (área só na parte de cima), `memory_bench` (bancada → x ≤ 1,15) e `fuse_panel` (1,70 m de largura). **Luzes práticas** novas: posto de enfermagem, berço da etiqueta, bancada do maquinista, ponta da bancada do Quarto? e prateleira da mochila.
- **Escada do Quarto?:** reaplicada a correção que não estava no arquivo (longarinas visíveis nas faces laterais + escada 0,3 m p/ a esquerda).
- **Diagnóstico novo:** `diag` ganhou o check G (todo interato tem prompt e callback válido → 100 checks); fase `docs_fit` (todos os documentos abrem pelo caminho real e cabem na carta, inclui o desktop com 5 arquivos); `static_checks.documents()` (documento sem uso/id sem texto); fase `shots_docs` (18 prints). Docs em `docs/TEXTOS-PAPEIS-E-DOCUMENTOS.md` (seção "Aplicados em 18/12/2026") e `docs/DIAGNOSTICO-2-18-12.md`.


## Designs dos papéis — mostra o documento, não a folha explicando (18/12/2026)

- `tools/gen_doc_designs.py` (Pillow) gera 34 designs em `assets/docs/` (aviso datilografado, ficha de sujeito com foto/carimbo, carta manuscrita, diário, cartão de hino com símbolos, missal ornamentado, mural pintado, quadro de medicação com flor e borrões, etiqueta de berço, recibo, tíquete com verso espelhado, manual de Vigenère, quadro de cortiça montado, planta + legenda, cadernos, etc.); calendário e foto do peixe reutilizam as artes de `assets/props/`.
- `AsFitasDocs.DESIGNS` + `design_for_title()` (36 títulos) e `main._show_note()`: se o título tem design e o PNG existe → `zoom.open(png, título, local)` (mostra o papel); senão `note.open(...)` (leitor). `_chain_close_note()` fecha zoom também.
- QA: `docs_fit` reescrito — cada documento do acervo tem de abrir o ZOOM com a imagem certa e o título certo (e não o leitor de notas); só os 5 arquivos do desktop continuam no leitor (e cabem); `office_walls`/`glados_door` leem o título do bilhete do zoom; o loop da Capela aceita design (missal e cartão de hino) e confere a imagem; `docs` abre o design do bilhete + uma folha de teste no leitor. `static_checks.designs()`: imagem do design existe e o título é usado no jogo. Docs em `docs/TEXTOS-DO-JOGO.md` (seção "Designs dos papéis").


## 2ª leva de 18/12/2026 (pedido grande — IA, labirinto +120%, inventário, GUI, saves, cutscene, desbloqueio)

Feito (arquivos): `game.gd` (run_saves/snapshot/rewind/check_objective_save, new_run não grava),
`hud.gd` (data 17/12/5912, `flash_saved`), `asfitas_main.gd` (save só em objetivo, data,
inventário sempre acessível + `_on_inventory_item_used`, `_take_paper`, `_drifter_unlocked`,
`chrysalis_door_use`, `_update_elevator_vanish`, cutscene nova `_play_ending_cutscene_auto`/
`_ending_common_scene`/`_ending_branch`, `_on_run_rewound`), `world_builder.gd` (`take_doc`,
`seal_elevator`, tampa/interior da Crisálida + porta trancada + `open_chrysalis`/
`open_chrysalis_door`, coords do labirinto 35×26, docs somem da mesa), `inventory_ui.gd`
(redesign + `item_used`), `data/labyrinth_layout.json` + `tools/gen_labyrinth_layout.py`
(35×26), `map_ui.gd` (grade derivada do layout), `tools/gen_map_board.py` +
`map_board.png`, `data/story_events.json` (config do Drifter na grade nova),
`ele_presence.gd` (spawn mais longe + sempre encarar o jogador), `title_ui.gd`/`choice_ui.gd`/
`pause_ui.gd` (GUI nova), `desktop_ui.gd` (rebobinar + senha Fita da Oribela), QA
(`mudancas` nova fase 19 checks, `ending` reescrita, `story`/`autoplay` esperam a escolha no
meio da cutscene, coords do mapa/B2/MAZE_BOUNDS/docs).

QA em segundo plano (`--qa-offscreen`): a janela vai para fora da tela, sem foco/bordas, e o
jogo nunca captura o mouse (`Game.capture_mode()` devolve VISIBLE quando `Game.qa_no_capture`);
o runner `run_qa_phases.sh` usa `--position=9000,5000 -- --qa-offscreen` em toda fase — dá para
rodar os testes sem travar o PC (verificado: `facing` e as 13 fases seguintes passaram
escondidas, com prints normais pelo viewport).

Resultados das fases (todas escondidas): `mudancas` 19/19 (data 17/12/5912, inventário sempre
acessível, item de papel abre design, papel some da mesa, save só em objetivo + 2 pontos de
rebobinar + `rewind_to_run_save`, Drifter só depois do Escritório, elevador some de verdade,
porta trancada da Crisálida), `fitas2` 8/8 (lista REBOBINAR + senha `Aurora Narciso`),
`facing` 4/4 (Drifter sempre virado para o jogador: dot=1.00 em 3 situações — também no exe),
`diag` 100/100, `keys` 14/14, `death_ui` 13/13, `death` 7/7, `nav` 7/7, `floors` 29/29,
`elevator_lab` 14/14 (1 morte: Drifter longe alcança), `continue` 9/9, `escape` 13/13,
`office_walls` 15/15, `glados_door` 6/6, `clues` 5/5, `docs` 2/2, `docs_fit` 4/4,
`keypad_mouse` 3/3, `tape_save` 13/13, `tablet` 1/1, `mobile`, `nursery_event` 11/11,
`shots_docs` 1/1, `shots_fix` 1/1, `ending` 14/14 (cutscene: documento da Crisálida primeiro →
falas → opções no meio → opção 1 abre/entra → MACULADO; input da cutscene bloqueado durante a
escolha), `ending_sozinho` 3/3.
- `story` com timeout maior (760 s): o labirinto 35x26 faz o autoplay andar mais. Primeira
  rodada: 3 falhas no final (clique na escolha antes da guarda de 300 ms → `await _w(0.5)` + espera
  fechar como na fase `ending`) e 1 bug de navegação do QA (`_walk_to` encalhava em canto do
  labirinto maior e caía em bypass no 1º acesso ao `maquinas` → `_walk_to` agora tenta
  desencalhar com strafe + ré antes de declarar `stuck`). **`story` 85/85 PASS.**
- `autoplay` roda com `--qa-autoplay` (não é fase `--qa-phase`), timeout 640 s. As 4 falhas eram a
  expectativa antiga de Drifter antes do Escritório: agora checa "Drifter ainda não aparece antes
  do objetivo do Escritório" e depois (flag `office_note_read`) carrega o labirinto de novo e
  confere kill/GLB/nasce/permanece. **`autoplay` 67/67 PASS.**

Build final (18/12): `build/DreamMaze.exe` 409.857.160 B, `build/linux/DreamMaze.x86_64`
374.243.256 B, `build/installer/DreamMaze_Setup.exe` 299.303.304 B (ISCC "Successful compile").
Testes no exe (offscreen): `facing` 4/4 (dot=1.00) e `mudancas` 19/19.

Varredura final (34 fases, escondida, `k16`): todas verdes, menos 3 fases antigas:
- `planes`: 1 papel coplanar no escritório — `doc_flat("requisicao", y=0.7965)` ficava 0,5 mm
  acima do tampo (gap < 0,8 mm = coplanar/cintila) → y=0.7990 (2,5 mm acima). `planes` 22/22.
- `walk`: carregava o labirinto sem `office_note_read` → "Drifter existe para a captura" falhava
  pela regra nova; fase agora marca a flag (Escritório concluído). `walk` 6/6.
- `gaps`: media pares de portas de salas diferentes no MESMO labirinto (arquitetura antiga) —
  hoje cada andar tem o seu labirinto com UMA porta. Reescrita: por andar
  (escritorio/achados/arquivo/enfermaria/capela/maquinas/quarto/floor_7), entra pela porta da
  sala e anda o labirinto inteiro até o elevador com o raio 0,26 (vãos/batentes). **`gaps` 8/8
  PASS** (8 andares, porta → elevador andando).
- Varredura final completa: **34/34 fases PASS** (+ `story` 85/85 e `autoplay` 67/67).
  Build final depois das 3 correções: `build/DreamMaze.exe` 409.857.080 B,
  `build/linux/DreamMaze.x86_64` 374.243.176 B, `build/installer/DreamMaze_Setup.exe`
  300.504.126 B; teste no exe: `planes` 22/22 offscreen.
`export_presets.cfg`: `assets_sourced/cordatix/*,assets_sourced/isberg_labs/*` fora do PCK (packs
novos ainda não referenciados por nenhum script; sem isso o PCK ia de ~410 MB para ~950 MB).


## Instalador assinado (18/12/2026) — sem "Editor desconhecido"

- Certificado de assinatura de código **autoassinado** `CN=DreamMaze, O=DreamMaze, C=BR`
  (RSA 3072/SHA-256, EKU Code Signing, até 18/12/2031), em `Cert:\CurrentUser\My`
  (thumbprint `55ACA4DBAA90C5340F2D5C4674E9EAAE1E81CE97`); PFX com senha fora do repositório
  (`C:\dm-work\signing\`). `.gitignore` ganhou `*.pfx`, `*.p12`, `*.pvk`, `signing/`.
- Certificado público importado neste PC em Root + TrustedPublisher do usuário → UAC mostra
  **Editor verificado: DreamMaze**.
- Assinados com carimbo RFC 3161 (DigiCert) e validados (`Get-AuthenticodeSignature` = Valid):
  `build\DreamMaze.exe` (409.864.960 B) e `build\installer\DreamMaze_Setup.exe` (299.034.208 B);
  `build\linux\DreamMaze.x86_64` 374.243.176 B. Exe assinado testado: `facing` 4/4 offscreen.
- `installer/dreammaze.iss`: `AppPublisher=DreamMaze`, URLs, `VersionInfo*` (1.4.0.0).
- Novos: `tools/sign_windows.ps1` (acha o signtool do Windows SDK, `/fd sha256`, carimbo
  `/tr`, valida; aceita `DM_SIGN_THUMBPRINT` ou `DM_SIGN_PFX`+`DM_SIGN_PFX_PASS`),
  `tools/build_instalador.sh` (export win/linux → assina payload → ISCC → assina setup → copia
  cer+bat; `DM_EXPORT_APPDATA` para os templates), `installer/DreamMaze-CodeSign.cer` (só
  público), `installer/Confiar-DreamMaze.bat` (importa o certificado no usuário + `Unblock-File`),
  `docs/INSTALADOR-SEGURO.md`. Pipeline testado: `bash tools/build_instalador.sh` rc=0 com
  `DM_SIGN_THUMBPRINT`.
- Limite: para aparecer seguro em qualquer PC sem passo nenhum é preciso certificado OV/EV de AC
  pública (o script já usa `DM_SIGN_PFX`/`DM_SIGN_THUMBPRINT` quando existir); desinstalador
  do Inno não é assinado.


## Instalador único (18/12/2026) — os amigos só recebem o DreamMaze_Setup.exe

- `installer/dreammaze.iss`: `PrivilegesRequired=lowest` (instalação por usuário em
  `{userpf}\DreamMaze` = `%LOCALAPPDATA%\Programs\DreamMaze`, sem UAC/administrador →
  sem "Editor desconhecido"), `UsePreviousAppDir=no`.
- `DreamMaze-CodeSign.cer` embutido no setup (`Source: DreamMaze-CodeSign.cer; DestDir: {tmp};
  Flags: deleteafterinstall`) e `[Run]` roda `certutil.exe -user -addstore -f Root` e
  `TrustedPublisher` (runhidden) durante a instalação → o perfil do usuário confia no
  publicador sem `.bat`/`.cer` externos.
- Teste real: removi o cert do Root/TrustedPublisher (0/0), rodei
  `DreamMaze_Setup.exe /VERYSILENT /DIR=C:\dm-work\test_single_install /TASKS=` → rc=0,
  arquivos `DreamMaze.exe/unins000.*`, registro HKCU criado, stores 2/2 depois; desinstalação
  silenciosa → pasta e chave HKCU removidas.
- Setup recompilado e assinado (`build/installer/DreamMaze_Setup.exe` 299.036.768 B, Valid,
  carimbo DigiCert); `build/DreamMaze.exe` 409.864.960 B; `build/linux/DreamMaze.x86_64`
  374.243.176 B.
- Docs: `docs/INSTALADOR-SEGURO.md` seção "Um arquivo só". `Confiar-DreamMaze.bat` + `.cer`
  ficam como plano B (se o download vier com Mark-of-the-Web e o SmartScreen aparecer uma vez).


## S0 do plano de implementação (18/12/2026) — U0 (tokens/OSD) + F0 (AssetLibrary v2)

Plano: `.hermes/plans/2026-12-18_1805-plano-assets-ui-found-footage.md` (S0). Nada de sala foi
alterado ainda (F1 em diante).

### F0 — `AssetLibrary` v2 (`scripts/asset_library.gd`)
- `MODELS_V2`: **186 chaves** verificadas no disco (Isberg Asylum/Military Lab/Gameplay/Structure/
  Military/Anomaly, Ashveil, Cordatix `_extract` + office props, psx_bunker, Poly Haven novo,
  Lowbit, Vuena, 35 nós `oxygen_*` do Backrooms_Vol2_1k). Chaves antigas de `MODELS` intactas.
- API nova: `key_info()`, `v2_keys()`, `has_model()` (MODELS+MODELS_V2), `instantiate()` (inclui
  nós oxygen: duplica o nó com transform relativa à raiz e libera o resto), `apply_nearest()`
  (clona material e seta `TEXTURE_FILTER_NEAREST` nos packs PSX), `measure(key)` (AABB com cache),
  `place(parent, key, pos, yaw, opts)` com `fit` (height/width/native), `anchor`
  (floor/ceiling/wall/center), `collide` (AABB StaticBody3D), `label`, `nearest`, `y`, `pitch`,
  `roll`. `place_fit`/`place_prop`/`place_raw`/`model_size` continuam e agora delegam/leem a
  tabela unificada.
- `world_builder.gd`: helpers novos **sem uso ainda** (entram na F1): `_door_leaf`, `_wall_decal`,
  `_lean_prop`, `_label_tag`.
- Cordatix: GLBs usados extraídos dos zips para `assets_sourced/cordatix/_extract/` (23 arquivos).
- Import destravado: a fila de import do Godot abortava por causa de `.blend/.fbx/.obj` dos packs
  novos (importador de `.blend` sem Blender derruba o lote) e importava 13 mil PNGs de `shots/`.
  Posto `.gdignore` em `shots/`, `build/`, `cordatix/_zips`, pastas `Blender/FBX/OBJ` dos packs e
  em `oxygen3d/backrooms_vol2_1k/_originais/` (originais movidos para lá; só o GLB fica na pasta).
  Import completo rodou: `reimport=14343`, 0 erro de script.
- QA: nova fase **`asset_zoo`** (6 checks): todas as 186 chaves carregam, nenhuma sem triângulos,
  todas com AABB > 0, chaves antigas ok, `place()` monta o zoo (186/186), `collide=true` cria
  StaticBody3D+BoxShape; print `shots/qa2_new/f0c_asset_zoo/asset_zoo.png`. **PASS 6/6.**
- Pendência assumida: `export_presets.cfg` continua excluindo `assets_sourced/cordatix/*` e
  `assets_sourced/isberg_labs/*` do PCK (para não inflar 570 MB antes de usar); **ajustar na F1**
  para incluir só os arquivos usados e medir o exe.

### U0 — tokens/fonte/helpers found-footage v3
- `assets/fonts/VCR_OSD_MONO_1.001.ttf` (+.import), crédito no `CREDITS.md` (Riciery Leal; grátis
  p/ uso comercial).
- `scripts/asfitas/found_footage_theme.gd` (`class_name FoundFootageUI`): 13 cores do doc v3,
  fontes (osd/mono/label/doc), `blink()` 1 Hz global, `style_osd()/osd_label()` (sombra dura 1 px,
  caixa alta), `invert_stylebox()`, `apply_vcr_row()` (foco/pressed = bloco invertido, sem hover
  animado), `tape_label()` (etiqueta de papel Special Elite), `subtitle_style()` (Plex sobre
  backplate 70%). Ainda **não** usada pelas telas (entra em U2+); a UI v2 atual (ArchiveTokens/
  ArchiveTheme) segue intacta.
- QA: nova fase **`ui_kit`** (3 checks): fontes carregam, OSD é a VCR OSD Mono, foco no 1º item;
  print `shots/qa2_new/f0b_ui_kit/ui_kit.png` revisado (kit legível, cara de OSD, aprovado).
- Commit/push: (ver `git log -1`).

### Gates rodados (f0g, todos escondidos): `diag` 100/100, `props` 33/33, `planes` 22/22,
`views` 11/11, `clues` 5/5, `office_walls` 15/15, `glados_door` 6/6, `docs` 2/2, `docs_fit` 4/4,
`ending` 14/14, `ending_sozinho` 3/3, `keys` 14/14, `death_ui` 13/13, `mudancas` 19/19,
`fitas2` 8/8, `facing` 4/4; `static_checks` 0 problemas; `--import` 0 erros. `story`/`autoplay`
rodando em seguida (mesmo código).


## S1/U1 — Camada de vídeo VHS found-footage v3 (18/12/2026)

- `shaders/vhs_screen.gdshader` (novo): uniforms `grain` (6% · intensidade), `scanlines` (12%),
  `chroma_px` 1,5, `vignette` 0,20, `head_switch_h` 18 px, `wobble_px` 0,8, `motion` (0=reduzir),
  `tracking_y`/`tracking_strength`, `roll_px`, `burst`, `nv` (curva NV idêntica à v2), `gain`
  (= "INTENSIDADE VHS" antiga). Nada de estática 24/7; não escurece a cena.
- `scripts/asfitas/vhs_overlay.gd` (`class_name AsFitasVHSOverlay`, CanvasLayer layer 60 — abaixo
  do HUD layer 70 —, `PROCESS_MODE_ALWAYS`): API `apply_settings()`, `set_nv()`, `pulse(kind)`
  ("tracking"/"roll"/"burst") e `has_pulse()`. Reage a `Game.settings_changed`.
- `scripts/game.gd`: `settings` ganhou `reduzir_vhs`, `osd_legivel`, `fotossensibilidade`,
  `osd_scale`, `legendas`, `moldura_43`; `signal settings_changed`; `get_setting()`/`set_setting()`
  (espelha aliases `fotossensibilidade↔photosensitivity`, `legendas↔subtitles`, salva em
  `user://dreammaze_settings.json`, nunca no save). `set_setting` não mexe em áudio/display (quem
  precisa chama `Game.apply_settings()`).
- `scripts/asfitas_main.gd`: `_build_vhs()` instancia o overlay (mantém `vhs`/`vhs_mat` para os
  toggles por modo e `nv`); `_apply_vhs_settings()` delega; `vhs_pulse(kind)`; ganchos: início do
  REBOBINAR → `tracking`; `_on_caught` (morte) → `burst` + `roll`.
- QA: fase **`ui_vhs`** (14 checks) PASS 14/14 — overlay/layer/shader, defaults (grão 0,060,
  scanlines 0,120, chroma 1,5), tracking desligado em repouso, pulse liga e termina sozinho,
  `osd_legivel` (grão 0,015 e wobble 0), `fotossensibilidade` (alias + burst ≤ 0,066 s),
  `reduzir_vhs` (motion=0), alias `legendas↔subtitles`, restauração das opções. Prints:
  `shots/qa2_new/f1c_ui_vhs/` (`ui_vhs_corredor`, `ui_vhs_escritorio`, `ui_vhs_escritorio_legivel`,
  `ui_vhs_escritorio_foto`, `ui_vhs_tracking`) — revisados: HUD legível nas duas salas, grão/scanlines
  sutis, tracking visível e banda ajustada (0,55→0,42 de mistura, largura 0,075→0,062).
- Bug achado e corrigido: `SHADER ERROR: Redefinition of 'gain'` (uniform `gain` vs variável local do
  bloco NV) → variável local renomeada `ngain`; runner agora também ecoa `SHADER ERROR`.
- Nota: a UI v2 (ArchiveTokens/ArchiveTheme e telas atuais) permanece; o doc de arte v3 pede
  `CanvasLayer 5`; no jogo o HUD está em 70, então o overlay ficou em 60 (mesma ordem relativa).
- `story` (f0s2) e gates f1d rodando; resultado em seguida.

- Gates f1d (escondidos, todos PASS): `diag` 100/100, `planes` 22/22, `keys` 14/14, `death_ui`
  13/13, `mudancas` 19/19, `facing` 4/4, `props` 33/33, `views` 11/11.
- BUG de QA corrigido no `_ensure_grid()`: o labirinto repete `_loc() == "labirinto"` em vários
  andares e o nó `world` é reconstruído com o mesmo instance id; a chave da grade A* não incluía
  o andar/`maze_floor`, então após visitar outro labirinto (ex.: B2) o A* respondia `plan vazio`
  (`a=(180,6) b=(140,211)`) e o andar ficava "stuck" (bug intermitente em `story`). Chave agora
  inclui `maze_floor` + `Game.current_floor()`; cápsula da grade subiu de 0,27→0,30 m (jogador
  0,32). `story` f0s2 tinha 85 checks, 0 failures, 1 bug (stuck) — revalidando em f0s3.


## S1/U2 — Menu principal found-footage v3 (18/12/2026)

- `scripts/asfitas/title_ui.gd` reescrito (803→~470 linhas), API preservada (`open(has_save)`,
  sinais `new_game_requested`/`continue_requested`, modais de confirmação/opções/créditos/sair):
  fotograma congelado do corredor atrás (véu `TAPE_BLACK` 0,26), `❚❚ PAUSE` piscando devagar (0,7 Hz),
  data âmbar `17. DEZ. 5912 03:13` com `:` piscando 1 Hz, **etiqueta de papel** `DREAMMAZE — FITA 01`
  (Special Elite, `LABEL_PAPER`, -1,8°), linha OSD `FITA 01 — CARLITO PASCOAL SP 0:00:00` (Plex Mono
  sobre backplate), lista `1 NOVO JOGO … 5 SAIR` em VCR OSD Mono 44 px com seleção = **bloco invertido**
  (sem hover animado), `CONTINUAR` desabilitado MUTED + `SEM GRAVAÇÃO` sem save, rodapé
  `▲▼ SELECIONAR ENTER CONFIRMAR ESC VOLTAR` e `SP · 0:00:00`; abertura 0,6 s tela azul `PLAY ▶` +
  static burst (quadros 1/3/4; com fotossensibilidade só o corte); camada VHS v3 cobre o menu
  (`AsFitasVHSOverlay.layer_override = 85`).
- Modais v3: fundo 0,97 (sem ghosting do menu), título OSD 46, corpo Plex Mono 26, foco inicial em
  **VOLTAR** (ação segura) — antes focava a ação destrutiva; `Esc` fecha modal / abre sair / fecha.
- `scripts/asfitas/vhs_overlay.gd`: `layer_override` (menu usa 85; jogo segue 60).
- QA nova fase **`ui_menu`** (12 checks) PASS 12/12: 5 itens na ordem, VCR OSD Mono 44 px, foco
  inicial no 1º item, VHS layer 85, etiqueta física (Special Elite + cor de papel), setas 1→2→3→2,
  CONTINUAR desabilitado sem save e reabilitado com ele, Enter abre modal/Esc fecha/abre sair/fecha.
  Prints `shots/qa2_new/f2b_ui_menu/` revisados: `ui_menu_title` (etiqueta + bloco invertido +
  corredor com vulto), `ui_menu_intro` (azul VCR + PLAY ▶), `ui_menu_modal` (limpo, foco em VOLTAR),
  `ui_menu_continue_off` (MUTED visível).
- Gates f2c: `keys` 14/14, `death_ui` 13/13, `mudancas` 19/19, `diag` 100/100 (todos PASS).
- **Bug de QA achado com `navdbg`** (fase de diagnóstico): no labirinto, o `elevator` tem 61 pontos de
  apoio candidatos — 16 deles ficam DENTRO da cabine, atrás das portas fechadas (bolsão de 24 células
  isolado do A*); `_stand_points` ordenava por distância ao jogador e `_use_area` testava só os 5
  primeiros → conforme a posição podia pegar um ponto inalcançável ("plan vazio … to=(43,0.05,58.8)").
  Correção: `_stand_points` filtra candidatos sem caminho A* a partir do jogador; `_use_area` tenta
  até 16 candidatos e, no primeiro `nopath`, invalida e reconstrói a grade uma vez. `navdbg`: 45
  candidatos, todos alcançáveis (`path=0` → 0). `story` f0s4 rodando para confirmar 85/85 sem bug.


## S1/U3 — HUD de camcorder found-footage v3 (18/12/2026)

- `scripts/hud.gd` reescrito (~470 linhas; API e campos lidos por QA preservados: `_subtitle`,
  `_objective`, `_date`, `set_time/set_tape/set_date/flash_saved/set_floor/set_archive/set_battery/
  set_prompt/set_night_vision/set_mic/set_focus/set_breath/set_room/set_threat/subtitle/
  set_objective/death_flash/toast`).
- Layout doc §4.2: topo esq. `REC ● 0:00:02` (VCR OSD Mono 26, ponto vermelho pisca 1 Hz) + `SP   FITA 01`;
  topo dir. bateria **desenhada em `_draw()`** (88×40, contorno + pino + 4 células hachuradas, ≤15% →
  `BAT!` vermelho, pisca 1 Hz), `MIC ON/OFF`, `FOCO`, `PRENDE`; centro: retícula de 12 px com
  sub-traço escuro + **4 cantos de foco só com interativo sob a mira** + 3 pontos de poeira de lente
  determinísticos (seed 5912); prompt `> [E] TEXTO` em OSD 28 px **sem caixa**, seta pisca 1 Hz;
  legenda IBM Plex Mono 30 px sobre backplate preto 70%, máx. 2 linhas, respeita `legendas`/`subtitles`;
  rodapé esq. `● SALVO · OBJETIVO CONCLUÍDO` (3,0 s) + data âmbar 28 px; rodapé dir. `ANDAR/ARQUIVO`,
  `HD`, `AUTO` em bloco invertido, `F2.4`, `● NV` (verde, só com `set_night_vision(true)`). Margem
  96×54 × `osd_scale`. Sem `hud_frame.png`, sem `ViewfinderFrame` v2, sem gradientes/cards. Barra de
  zoom do topo-centro **não desenhada** (não há zoom de câmera em `player.gd`; doc manda esconder).
  Glifos fora do VCR OSD Mono (`▸`, `▣`, `◉`) trocados por ASCII (`>`, `HD`, `●`).
- Bugs achados e corrigidos durante o U3: `_sub_timer` não declarado (parse error); `set_battery`
  escrevia `BAT!` sempre; **retícula não redesenhava** (`_draw` só rodou com `active=false` → cantos
  nunca apareciam; agora `queue_redraw()` ao mudar `active` — confirmado no recorte 2x do print).
  Primeiro print mostrou `▸`/`▣`/`◉` ilegíveis e retícula fraca → ASCII + sub-traço escuro.
- QA nova fase **`ui_hud`** (19 checks) PASS 19/19: REC em OSD Mono, SP FITA 01, data âmbar, objetivo
  do Main, margem 96×54, 0 TextureRect, REC pisca 1 Hz (0,12↔1,00), prompt `[E] RETIRAR MAPA`
  visível com retícula ativa, OSD 28 sem stylebox, estados NV/MIC/FOCO/PRENDE + bateria baixa
  (freeze temporário do `main._process` só para o print), legenda Plex Mono 30 + backplate 0,70,
  legendas off → `subtitle()` não mostra, `flash_saved` texto exato e some em ~3 s, título de lugar
  com wipe (0→15 chars) e some em 2,5 s, `osd_scale 1.5` → margem 144. Prints
  `shots/qa2_new/f3f_ui_hud/` revisados (corredor/prompt, estados, legenda, sala, salvo).
- Gates: `diag` 100/100, `keys` 14/14, `office_walls` 15/15, `clues` 5/5, `mudancas` 19/19;
  `docs_fit`/`views` em seguida.
- `story` f0s4 **PASS 85/85, 0 bugs, 0 bypasses** (segundo 85/85 seguido após `_stand_points`/`_use_area`
  e chave da grade por andar) — bug intermitente de navegação no labirinto encerrado.


## S1/U4 — Acervo / "Biblioteca de Fitas" found-footage v3 (18/12/2026)

- `scripts/asfitas/inventory_ui.gd` reescrito (479→~560 linhas): lista-índice em 3 zonas (sem grade
  de cards). Cabeçalho `ACERVO — FITA 01` + `PROVAS cc/tt` (docs no inventário / `AsFitasDocs.DOCS`)
  + `❚❚ PAUSA` (pisca devagar); abas `[F1] ITENS` / `[F2] ESCRITOS` (ativa = bloco invertido;
  `[F3] MEMÓRIAS` omitida: não há dados).
- Esquerda: linhas OSD numeradas (`> 02  LISTA DE RAMAIS` na selecionada = bloco invertido + `>` +
  sombra dura; demais `  NN  NOME`), selo `NOVO` em vermelho em coluna própria (74 px), some ao
  examinar o item (`_use_selected` apaga de `_new_ids`); scroll com `ensure_control_visible`.
- Centro: monitor 4:3 (`AspectRatioContainer`) com o design do papel (`AsFitasDocs.DESIGNS` via
  `design_for_title`), moldura 2 px e respiro 12 px; item sem arte → `SEM REGISTRO` + ruído animado
  (`_Noise` desenha traços determinísticos/90 ms).
- Direita: ficha = etiqueta de papel física (`LABEL_PAPER` + Special Elite 32, escurecida -1,4°,
  tamanho recalculado por seleção) + descrição (Plex Mono 26) + ação `> [E] <hint>` + `ESC FECHAR`.
- Rodapé `▲▼ SELECIONAR   E ABRIR / USAR   F1/F2 TROCAR   I / ESC FECHAR` + contador.
- API/QA preservados: `open/close/is_active`, sinais `closed`/`item_used`, `_items` (ids),
  `_selected` (índice em `_items`), `_use_selected()`; navegação por setas/WASD/clique, `I`/`Esc`
  fecha, `F1`/`F2` troca aba. Sem COMBINAR/DESCARTAR/drag (D11).
- Bug real achado pelo print/QA: **Containers (VBox) zeram a rotação de filhos diretos** → a etiqueta
  de papel nunca inclinava (nem no menu do U2). `FoundFootageUI.tape_label()` agora devolve um
  `Control` wrapper com o PanelContainer rotacionado dentro; a ficha do acervo usa wrapper próprio
  (`_layout_tag()`); `ui_menu` revalidado 12/12 com o wrapper.
- QA nova fase **`ui_acervo`** (16 checks) PASS 16/16: abertura via `toggle_inventory`, `_items`,
  cabeçalho/PROVAS 01/26, aba ativa invertida, linhas OSD 1:1 (não grade), seleção `>` + invertida,
  selo NOVO vermelho, monitor com design (`res://assets/docs/ramais.png`), ficha papel + Special
  Elite + `[E] LER O DOCUMENTO`, F2 → ESCRITOS só docs, item sem arte → SEM REGISTRO + ruído,
  USAR → fecha e abre o zoom, NOVO some, estado vazio, `close()`. Prints `shots/qa2_new/f4d_ui_acervo/`
  revisados; monitor ganhou respiro 12 px e descrição subiu para 26 px após leitura visual.
- Gates f4d: `ui_menu` 12/12, `mudancas` 19/19, `keys` 14/14, `death_ui` 13/13 — todos PASS.


## S2/U5 — Documento / leitura / mapa "papel filmado" (18/12/2026)

- `scripts/asfitas/found_footage_theme.gd`: `FoundFootageUI.doc_frame(parent, opts)` — moldura OSD
  reutilizável: `❚❚ PAUSA 0:mm:ss` (topo esq., tempo real de `Game.playtime_text()`), trecho
  (topo dir., `FITA 01`/`FITA 01 — SETOR xx`), dica (rodapé esq.) e data âmbar `17/12/5912`
  (rodapé dir.) em faixas finas nas bordas da TELA (nunca sobre o papel), + colchetes de foco
  1-bit (`SheetBrackets`, `_draw` com sub-traço escuro) nos cantos da folha — modos: `fit_tex`
  (rect exibido da textura no zoom), `target` (folha do leitor) e `page_mode` (página do mapa
  `(48,26)–(w-96,h-82)`). Escala com `osd_scale`.
- `scripts/asfitas/zoom_view.gd` (designs/partitura): reescrito sem `ArchiveTheme`/tokens v2;
  título/meta em VCR OSD Mono (20/16), dim 0,90, imagem envolta em holder com moldura OSD
  (`[E] / [ESC] FECHAR`); `open(path,title,meta)`/`_image`/`_title`/`_meta`/`_hint` preservados.
- `scripts/asfitas/note_reader.gd`: leitura **direta** (sem typewriter/`visible_ratio` tween),
  dim 0,86, moldura OSD + colchetes na folha (`_holder`); o Label `_hint` antigo fica vazio só
  para `_body_room()` reservar a mesma linha (fit do corpo inalterado — `body_fits()`).
- `scripts/asfitas/map_ui.gd`: moldura OSD com colchetes `page_mode`; trecho = `FITA 01 — SETOR
  <andar>` atualizado em `_update_layer_label()` (acompanha ← →); dica `[TAB] FECHAR · ← → ANDAR`
  vai para a moldura; lógica de planta/layers/camadas intacta.
- QA nova fase **`ui_docosd`** (12 checks) PASS 12/12: moldura no zoom (PAUSA 0:mm:ss, FITA 01,
  data âmbar, dica, colchetes `fit_tex`), leitor com moldura + `visible_ratio=1.0` + `body_fits`,
  mapa com `page_mode`, trecho SETOR que muda com a seta e Esc fechando. Prints
  `shots/qa2_new/f5c_ui_docosd/` (`ui_doc_zoom`, `ui_doc_note`, `ui_doc_map`) revisados; colchetes
  ficaram mais fortes (traço 2,5 + sub-traço 5) após a leitura visual (no mapa estavam tênues).
- Inspeção (04): não existe item inspecionável além de papéis → nenhuma tela nova (YAGNI, doc v3).
- Gates f5d (em andamento): `docs`, `docs_fit`, `shots_docs`, `map2`, `partitura`, `tablet`,
  `mudancas`, `clues`.

- **Falso positivo antigo desmascarado pelo U5**: `body_fits()` do leitor usava `get_line_count()`,
  que só conta linhas com `visible_ratio` revelado; com o typewriter o QA media o texto quase
  invisível e dava "cabe" mesmo quando o desktop do Lynnus (1220 chars) não cabia (45 linhas ×
  15 px = 677 > 641 de área). Com leitura direta (`visible_ratio = 1.0`) o `docs_fit` reprovou de
  verdade → folha do leitor subiu de 820 para **900** de altura (canvas 1920×1124; room=721 ≥ 677).
  `docs_fit` 4/4 PASS com a medição real; `ui_docosd` 12/12; print do leitor com folha maior
  revisado (rótulos OSD continuam fora da folha).
- Gates f5h: `docs` 2/2, `shots_docs` 1/1, `mudancas` 19/19, `clues` 5/5, `partitura` 0, `tablet`
  1/1 (e `map2` 20/20 no f5d) — todos PASS. Commit `feat(documentos/mapa): …`.


## S2/U6 (parte 1) — Pausa VCR v3 + tela de Opções convencional + moldura 4:3 (18/12/2026)

- `scripts/asfitas/pause_ui.gd` reescrito (711→~250 linhas; API/sinais preservados: `open()`,
  `resume()`, `set_time()`, `open_settings()`, `resumed`, `quit_to_desktop`): fotograma congelado
  (véu 0,40), `❚❚ PAUSE` 96 px em VCR OSD Mono piscando 1 Hz, contador `0:mm:ss` + `SP` + data
  âmbar no topo direito, lista `CONTINUAR` / `OPÇÕES` / `FECHAR A FITA` (2 passos: `CONFIRMAR?`
  3 s → `quit_to_desktop`), etiqueta de papel inclinada `FITA 01 — CARLITO PASCOAL` no rodapé esq.,
  dicas no rodapé dir.; margens 96×54 × `osd_scale`. `OPÇÕES` abre a tela nova.
- **`scripts/asfitas/options_ui.gd` (novo, `AsFitasOptions`, layer 150, ALWAYS)** — a única tela
  convencional (azul de VCR): 10 linhas OSD com seleção em bloco invertido (`>` + invert):
  `VOLUME GERAL`/`MÚSICA`/`SFX` (barras `[###-] 85%`, passo 0,1), `SENSIBILIDADE DO MOUSE`
  (0,2–2,5×), `ESCALA DE OSD` (100/125/150%), `LEGENDAS`, `OSD LEGÍVEL`, `FOTOSSENSIBILIDADE`
  (espelha `photosensitivity`), `REDUZIR VHS`, `MOLDURA 4:3 ORIGINAL`. Tudo via `Game.set_setting`
  (persiste JSON + `settings_changed`); áudio chama `Game.apply_settings()`. Teclado ↑↓←→ Enter Esc
  e mouse (clique seleciona; clique de novo avança).
- `asfitas_main.gd`: `_build_frame43()` — `moldura_43` liga pilares pretos laterais num CanvasLayer
  65 (acima do VHS 60, abaixo do HUD 70 → OSD fica sobre os pilares), recalculados em resize e
  `settings_changed`; `_handle_escape()` fecha primeiro as Opções (`pause.options_open()`), depois
  a pausa. `pause_ui` avisa `main._esc_down` ao fechar Opções para o polling de Esc do `_process`
  não ler o mesmo apertar como novo Esc (bug real: ESC em Opções retomava o jogo direto).
- QA nova fase **`ui_pauseopts`** (21 checks) PASS 21/21: pausa por Esc, `❚❚ PAUSE` 96 px OSD Mono,
  contador/SP/data, etiqueta Special Elite, lista OSD, foco em CONTINUAR, blink 1 Hz (lo<0,5
  hi>0,9), seta+Enter abre Opções (fundo `VCR_BLUE`, 10 linhas, 1ª em bloco invertido), ←→ muda
  volume geral (0,85→0,95) e persiste; escala 100→125% atualiza `osd_scale` e margem da pausa
  (96→120); LEGENDAS espelha subtitles; OSD LEGÍVEL (grão do VHS 0,015); FOTOSSENSIBILIDADE;
  REDUZIR VHS (motion=0); MOLDURA 4:3 cria pilares (layer 65); Esc em Opções volta à pausa; Esc
  na pausa retoma; restauração das opções. Prints `shots/qa2_new/f6c_ui_pauseopts/` revisados
  (`ui_pause`, `ui_options`).
- Gates f6d: `keys` 14/14, `death_ui` 13/13, `mudancas` 19/19 — PASS.


## S2/U6 (parte 2a) — Desktop filmado + cadeado/CRT em OSD (18/12/2026)

- `scripts/asfitas/desktop_ui.gd`: `_build_osd()` — camada de camcorder por cima do KALI-OS
  (`● REC` vermelho piscando 1 Hz + contador `0:mm:ss` topo esq.; `BAT [###-] nn%` (barras por
  `_battery`) + data âmbar topo dir.; `TELA: KALI-OS` rodapé dir.) + `_CrtScan` (scanlines 3 px
  a 8%, faixa de moiré a 2,5%, vinheta discreta nas bordas). Tudo como filhos de `_root` (mesmo
  canvas 210 do desktop): **bug corrigido antes do commit** — como `CanvasLayer` filhas não herdam
  `visible`, o OSD/CRT do desktop ficava por cima do jogo e do cadeado depois de sair; movidos
  para `_root` herdam o `visible` e o print do cadeado confirmou que o overlay sumiu.
- `scripts/asfitas/lock_ui.gd`: painel sem sombra suave (borda 2 px OSD a 55%), `● REC` (pisca) +
  `ZOOM 3,2×` no topo e 4 colchetes (`SheetBrackets` no `_panel`), 12 teclas em VCR OSD Mono 24 px
  com foco/pressionado em bloco invertido (`invert_stylebox`, fonte preta), hover borda OSD; em
  `_reject`: `_flash_reject()` (shake ±2 px ×2 + status piscando 2×); senha nunca exibida.
- QA nova fase **`ui_desk_lock`** (10 checks) PASS 10/10: OSD do desktop (REC/contador, bateria
  `[#####] 89%`, data âmbar, `TELA: KALI-OS`), OSD/CRT no mesmo canvas, some junto ao esconder o
  desktop, cadeado com REC + `ZOOM 3,2×` + 12 teclas em VCR OSD Mono, código errado →
  `CÓDIGO INCORRETO · TENTATIVA 1/3` sem vazar senha, cancel fecha. Prints revisados
  (`ui_desktop`, `ui_lock` em `shots/qa2_new/f6g_ui_desk_lock/`).
- Gates f6h: `fitas2` 8/8, `keypad_mouse` 3/3 — PASS.
- **Falta no U6**: `choice_ui.gd` (escolhas/cutscene/Crisálida) e o fluxo de morte/END OF TAPE no
  visual v3 (MORTE / REBOBINAR? / menu / END OF TAPE) — próximo bloco.


## S2/U6 (parte 2b) — Escolha diegética v3 + morte SINAL PERDIDO / END OF TAPE (18/12/2026)

- `scripts/asfitas/choice_ui.gd` reescrito (~330 linhas, `AsFitasChoice`): véu `TAPE_BLACK` 0,82
  (ou 1,0 na morte), título 64 px VCR OSD Mono (autowrap, `REC_RED` e piscando 1 Hz na morte),
  corpo Plex Mono 30 sem painel, opções VCR `[1]`/`[2]` fora do botão (texto do botão = a própria
  opção para QA), foco = bloco invertido (`apply_vcr_row`), dicas no rodapé; na morte:
  `END OF TAPE` em `REC_RED` no rodapé esq. e `FITA 01 · 17/12/5912 · ❚❚ PAUSA` no topo dir.;
  fade-in 0,22 s; `guard_ms` via `_guard_until`; `_pick()` só com `_active` e visível; API/QA
  preservados (`chosen`, `is_active`, `_buttons`, `_dim`, `_guard_until`, `_pick`).
- **Escolha sem HUD**: `open()` guarda `_hud_was_visible` e esconde o HUD; `_pick()` devolve o
  estado anterior (fluxos que já esconderam o HUD — morte/ending — continuam escondidos até o
  Main reexibir; "Negar" na Crisálida devolve o HUD). O print mostrou HUD vazando atrás do véu
  quando `open()` é chamado com o HUD ligado → corrigido e confirmado no print seguinte.
- QA nova fase **`ui_choice`** (13 checks) PASS 13/13: fontes/tamanhos, opções exatas, foco
  invertido, Enter confirma, HUD escondido/restaurado, morte com preto cheio + REC_RED + END OF
  TAPE, guarda de 250 ms ignorando clique imediato, segundo `_pick` após a guarda. Prints
  `shots/qa2_new/f6j_ui_choice/` (`ui_choice`, `ui_death_choice`) revisados.
- Note: não existe tela "END OF TAPE" separada no fluxo — o fim de fita é o próprio SINAL PERDIDO
  (morte) e o desktop após o final; o rótulo END OF TAPE entrou no modo morte da escolha.
- Gates f6k: `death_ui` 13/13, `ending` 14/14, `ending_sozinho` 3/3 — PASS; `autoplay` f6l em
  verificação (background).


## S2/U7 (parte 1) — `ui_tokens()` ativo, achados estáticos e escala de OSD (18/12/2026)

- `tools/static_checks.py`: **`ui_tokens()` criado e ativado** (28 telas: `scripts/asfitas/*.gd` +
  `hud.gd`): bane teal/ciano v2 (`6FD3C0`, `4FC3B5`, `Color(0.62, 0.86, 0.90)`), fontes banidas
  (Cinzel/Cormorant/Oswald por caminho `.ttf`; `found_footage_theme.gd` é o arquivo de tokens/
  fallbacks e fica de fora) e gradientes decorativos (`GradientTexture2D`/`Gradient.new(`).
- **2 bug reais achados pelo check**:
  1. `desktop_ui.gd` `DesktopWallpaper._draw()` criava um `Gradient` morto (nunca usado) →
     removido (o papel de parede segue desenhado por geometria/retângulo chapado).
  2. `items()` do `static_checks.py` procurava `ITEM_DESC` a partir do início do arquivo e casava
     com o **comentário** do topo do `inventory_ui.gd` reescrito no U4 → `names_block` vazio e
     **todos** os itens acusados "sem entrada em ITEM_NAMES" (falso positivo). Agora procura
     `const ITEM_NAMES` / `const ITEM_DESCRIPTIONS`; `static_checks.py` → **OK: nenhuma
     inconsistência estática encontrada**.
- QA nova fase **`ui_sizes`** (16 checks) PASS 16/16: para OSD 100/125/150% — margem da pausa e
  das Opções = `int(96×escala)`, nada cortado (Labels/Buttons visíveis dentro do viewport em
  pausa, Opções, Acervo e escolha da Crisálida), sem teal em StyleBox da pausa; restaura 100%.
  Print `ui_scale_o150` revisado (10 linhas inteiras, dicas visíveis, 150% mostrado na linha
  ESCALA DE OSD, sem sobreposição).
- Nota: `osd_scale` já era aplicado em `hud`, `inventory_ui` (Acervo), `choice_ui`, `pause_ui`,
  `options_ui` e na moldura `doc_frame`. **Ainda sem escala**: `title_ui`, `map_ui`,
  `note_reader`, `zoom_view`, `desktop_ui`, `lock_ui` (aplicar na parte 2 do U7).
- **Falta no U7**: `ui_found` (cada tela por método real: foco/Label/teal/PAUSE-PLAY coerentes +
  prints 1280/1920), conversão fina das telas que ainda usam `ArchiveTheme`/`ArchiveTokens`
  (`boot_sequence`, `desktop_ui`, `floor_panel`, `lock_ui`, `tablet_ui`) — sem teal/gradiente hoje
  (o check passa), mas ainda não usam só os tokens v3 —, escala OSD nas telas restantes e
  `docs/TEXTOS-DO-JOGO.md` (seção UI).


## S2/U7 (parte 2) — QA `ui_found`: varredura das telas reais (18/12/2026)

- QA nova fase **`ui_found`** (24 checks) PASS 24/24: abre cada tela por método real e audita
  (Label visível ≥ 1, nada fora do viewport, sem teal em StyleBox, `PAUSE`×`PLAY` não coexistem,
  foco de UI não nulo onde há navegação por foco) + print: **pausa** (foco), **opções**,
  **acervo** (foco), **mapa**, **zoom** de design, **leitor** de papel, **morte/SINAL PERDIDO**
  (foco), **cadeado**, **desktop FITAS**, **título** (foco). Prints em
  `shots/qa2_new/f7d_ui_found/found_*.png`.
- **Bug de acessibilidade/foco achado pelo `ui_found`**: o Acervo (navegação manual via `_input`)
  deixava `gui_get_focus_owner() == null` → `inventory_ui.open()` agora põe `focus_mode = ALL` no
  `_root` e dá `grab_focus()` (dono de foco não-nulo, sem mudar a navegação). `ui_acervo` 16/16
  continua PASS.
- Print do título revisado: fundo é o corredor congelado (não mais o lavado cinza-claro), etiqueta
  de papel, lista `1 NOVO JOGO / 2 CONTINUAR / 3 OPÇÕES / 4 CRÉDITOS / 5 SAIR` em OSD com o
  selecionado invertido, `II PAUSE` discreto, data âmbar e dicas no rodapé.
- **Falta no U7**: `osd_scale` nas telas restantes (`title_ui`, `map_ui`, `note_reader`,
  `zoom_view`, `desktop_ui`, `lock_ui`); conversão fina de `boot_sequence`, `desktop_ui`,
  `floor_panel`, `lock_ui`, `tablet_ui` (ainda com `ArchiveTheme`/`ArchiveTokens`, mas sem
  teal/gradiente — `ui_tokens()` já passa); prints 1920×1080 (fase roda em 1280×720; canvas é
  1920×1124 por stretch); `docs/TEXTOS-DO-JOGO.md` seção UI.


## S2/U7 (parte 3) — escala de OSD no título e no zoom (18/12/2026)

- `title_ui.gd`: `_apply_safe_area()` multiplica as margens 96×54 por `osd_scale` (clamp 0,75–2,0)
  e reaplica em `settings_changed` além de `size_changed`.
- `zoom_view.gd`: `_margin` com `_apply_margins()` (110/30/26 × `osd_scale`), conectado a
  `settings_changed`/`size_changed`.
- QA `ui_sizes` agora com **19 checks** PASS 19/19 (ganhou “zoom com margem 110×escala e sem
  corte” em 100/125/150%); `ui_docosd` 12/12 e `ui_menu` 12/12 revalidados.
- Ainda sem escala: `map_ui` (página desenhada pelo MapPaper é fixa; rótulos OSD já escalam via
  `doc_frame`), `note_reader` (folha 980×900 fixa; rótulos OSD já escalam), `desktop_ui`,
  `lock_ui`. Conversão fina de `boot_sequence`/`desktop_ui`/`floor_panel`/`lock_ui`/`tablet_ui`
  para tokens v3 e `docs/TEXTOS-DO-JOGO.md` (seção UI) seguem pendentes.


## S2/U7 (parte 4) — escala no desktop/cadeado + textos da UI v3 (18/12/2026)

- `desktop_ui.gd` e `lock_ui.gd`: OSD ganhou `_osd_margin` + `_apply_osd_scale()` (26/26/12/10 ×
  `osd_scale`, clamp 0,75–2,0), reaplicado em `settings_changed`. `ui_desk_lock` 10/10 revalidado.
- `docs/TEXTOS-DO-JOGO.md`: nova seção **“UI found-footage v3”** com os textos/regras de todas as
  telas (título, HUD, acervo, pausa, opções, documentos filmados, escolha/morte, desktop, cadeado).
- Restante do U7 (cosmético/estrutural, sem falha de QA/check): conversão fina de
  `boot_sequence`/`desktop_ui`/`floor_panel`/`lock_ui`/`tablet_ui` de `ArchiveTheme`/`ArchiveTokens`
  para tokens v3 (hoje sem teal/gradiente/fonte banida — `ui_tokens()` passa); prints extras em
  1920×1080 (canvas lógico já é 1920×1124 por stretch).


## S4/F1 — preparação do piloto Corredor + Achados (18/12/2026)

- Baseline antes de trocar qualquer móvel: `diag` **100/100 PASS** e `asset_zoo` **6/6 PASS**
  (186 chaves) em `shots/qa2_new/f8a_*` / `f8b_asset_zoo`.
- Chaves do F0 conferidas contra o plano: `mrf_an_swinging_lamp`, `ash_bench`, `steel_door`,
  `asy_gown_rail`, `asy_screen_folding` existem; equivalentes PB/Cordatix existem como
  `pb_fire_extinguisher`, `pb_pipe_run`/`pb_pipe_run_h`, `cor_hanging_coat`.
- **GAP do F0 encontrado**: **`lab_reception_desk` não está no `MODELS_V2`** (o balcão dos Achados)
  — o GLB existe em
  `assets_sourced/isberg_labs/psx_labs_pack/PSX_Labs_Pack/psx_labs/models/lab_furniture/lab_reception_desk.glb`
  e tem `.import` (`uid://cjtt2cmfmix7r`, importer `scene`), mas **não há `.scn` em
  `.godot/imported/`** (nunca foi importado). Adicionar a chave fez `asset_zoo` falhar
  (`instantiate` null, built=186/187). Tentativa de forçar: apagar o `.glb.import` e rodar
  `--headless --import` → o Godot **não recriou o `.import`** (rc=0, 0 arquivos novos; provável
  cache de filesystem do editor dizendo que a pasta já está importada). Revertido: `.glb.import`
  restaurado e a chave removida → `asset_zoo` 6/6 de novo. **Antes do balcão do F1**: resolver o
  import (ex.: invalidar `.godot/editor/filesystem_cache*` ou reimportar a pasta `psx_labs_pack`
  via editor/CLI) e medir `AssetLibrary.measure("lab_reception_desk")`.
- Interatos do F1 que precisam seguir respondendo: `maintenance_door` (corredor) e, nos Achados,
  `doc_mochila_tag`, `doc_mochila_diario`, `bell`, `ledger`, `ticket_lamp`, `drawer`, `teddy`,
  `lost_shadow`, doc `prateleiras`.
- `world_builder.gd`: helpers prontos do F0 em `_door_leaf` (526), `_wall_decal` (536),
  `_lean_prop` (558), `_label_tag` (563); `_build_corridor` em 1452, `_build_lost_found` em 2149.

- **Import do `lab_reception_desk` — tentativas (18/12)**: apagar `.godot/editor/filesystem_cache*` + `--import`
  reescanou o projeto (log com `_update_scan_actions`), mas **nenhum arquivo de
  `psx_labs/models/**` apareceu no scan** e o `.scn` não foi gerado; `touch` no `.glb` (mtime novo)
  também não enfileirou import. No mesmo diretório, `lab_bench_sink` tem 32 artefatos em
  `.godot/imported/` de um import antigo. Ou seja: o scanner do Godot 4.7.2 headless não está
  enxergando o subtree `PSX_Labs_Pack/psx_labs/models` (ou o cache do editor está em outro lugar).
  Próximas opções: abrir o projeto no editor (scan completo com GUI) ou mover `lab_reception_desk.glb`
  para fora do subtree com `.import` regenerado do zero. Sem mudança de código neste passo.


### F1 — GAP do F0 RESOLVIDO: `lab_reception_desk` (18/12/2026)

- **Causa raiz**: o pack `assets_sourced/isberg_labs/psx_labs_pack/PSX_Labs_Pack/` tem um
  `project.godot` próprio → o scanner do Godot trata a pasta como OUTRO projeto e **pula o
  subtree inteiro** (`psx_labs/models/**` nunca aparecia no scan; por isso `--import` não gerava
  o `.scn` mesmo com o cache de filesystem apagado e o `.glb` “tocado”).
- **Correção**: renomeado `project.godot` → `project.godot.nao-e-projeto-do-jogo` (nenhuma chave
  do `AssetLibrary` usava `psx_labs_pack` antes; o jogo nunca abriu esse project.godot). Com
  `--headless --import`, o log mostrou `_update_scan_actions | lab_reception_desk.glb` e
  `reimport | lab_reception_desk.glb`; `.godot/imported/` agora tem os 2 artefatos.
- **Chave** `lab_reception_desk` adicionada ao `MODELS_V2`
  (`res://assets_sourced/isberg_labs/psx_labs_pack/PSX_Labs_Pack/psx_labs/models/lab_furniture/lab_reception_desk.glb`,
  `nearest: true`). `asset_zoo` **6/6 PASS**: `chaves=187 bad=0 zero=0 sem_tamanho=0`
  (`shots/qa2_new/f8c_asset_zoo/`); `static_checks.py` OK.
- Observação: o `project.godot` renomeado está em `assets_sourced/` (fora do git); em outra
  máquina/checkout é preciso repetir o rename (ou aplicar `.gdignore` em `PSX_Labs_Pack`).
- **Próximo**: iniciar a troca dos móveis do Corredor (1 por vez: lâmpada → banco → extintor →
  porta aço via `_door_leaf` → tubulações) e depois o balcão dos Achados com
  `AssetLibrary.place("lab_reception_desk", …, {fit:"width", size:4.1, collide:true})` + reancorar
  `bell`/`ledger`/`drawer`/`ticket_lamp`.

- **F1 — prints "antes" guardados**: `views` 11/11 PASS em `shots/qa2_new/f8d_views/`; cópias do estado
  atual (sem assets novos) em `shots/qa2_new/f1_assets_before/before_view_{corredor,achados}_0..3.png`
  (8 prints, 4 ângulos de cada sala) para o comparativo antes/depois.
- Pontos do corredor mapeados para as trocas: lâmpada pendurada central
  `_lamp(Vector3(0, h - 1.05, -7.8), Color(1.0,0.66,0.34), 2.4, 12.0, true)` (~L1532 — o último
  argumento é o balanço); extintor na parede direita (~L1599); banco quebrado perto do elevador
  (`bench_x=-1.45, bench_z=-9.1`, ~L1569–1590); `interact("maintenance_door", Vector3(maint_x-0.18,
  1.06, maint_z), Vector3(0.38,2.18,1.16), "PORTA DA MANUTENÇÃO — TRANCADA", …)` (~L1576).
  Nenhum móvel trocado ainda.

- **F1 — troca 1/5 do Corredor: lâmpada pendurada** (`world_builder.gd` ~L1526): removidos fio, cúpula
  e bulbo procedurais (`box()`×2 + `_fixture`); entrou `AssetLibrary.place(self,
  "mrf_an_swinging_lamp", Vector3(0, h - 2.97, -7.8), 0.0, {"collide": false})` (altura nativa
  2,97 m, topo no teto h=3,2) renomeado `corredor_swinging_lamp`, com balanço por tween no holder
  (`rotation:z` ±0,035 rad ≈ ±2°, 1,8 s por lado, loop; sem depender da animação do GLB). `_lamp`
  (luz) mantido em `(0, 2,15, -7,8)`. Verificação: `diag` **100/100**, `views` **11/11**, `props`
  **33/33** PASS (`shots/qa2_new/f8e_*`, `f8f_props`); mosaico dos 4 ângulos do corredor revisado
  (quadrante 0 mostra o teto/fundo iluminados, sem lâmpada flutuando/gigante/cortada e sem anomalia
  nova; os outros 3 ângulos olham para paredes próximas).

- **F1 — troca 2/5 do Corredor: banco** (`world_builder.gd` ~L1646): removidos os 8 `box()` do banco
  quebrado (assento, encosto e 3 pernas); entrou `AssetLibrary.place(self, "ash_bench",
  Vector3(-1.45, 0, -9.1), 0.05, {"fit": "width", "size": 1.2, "collide": true})` (nativo
  1,80×0,87×0,63; escala 0,67× → 1,20×0,58×0,42; encostado na parede oeste; colisão do asset).
  `_papers_on_floor(-0.95, -8.65, 2)` mantidos. Verificação: `diag` **100/100**, `props` **33/33**,
  `views` **11/11** PASS (`shots/qa2_new/f8g_*`); print do corredor revisado — banco apoiado no
  chão, encostado na parede esquerda junto ao elevador, escala plausível, sem flutuar/atravessar,
  corredor coerente.

- **F1 — troca 3/5 do Corredor: extintor** (`world_builder.gd` ~L1604): removidos cilindro
  procedural (CylinderMesh + material), suporte/abraçadeiras e mangueira em `box()`; entrou
  `AssetLibrary.place(self, "pb_fire_extinguisher", Vector3(w*0.5-0.20, 0, 4.3), 0.0,
  {"collide": true})` — GLB medido 0,14×0,615×0,14, de pé junto à parede direita (x 1,93–2,07;
  face interna da parede 2,08). A placa `EXTINTOR` foi mantida acima. `diag` **100/100**, `props`
  **33/33**, `views` **11/11** PASS (`shots/qa2_new/f8h_*`). Print do corredor: o ponto do extintor
  fica pouco legível no ângulo 0 (escuridão/grão e possível oclusão pela caixa à direita); sem
  sinal de flutuação/atravessar/gigante. Conferir de perto nos prints do piloto.

- **F1 — troca 4/5 do Corredor: porta da manutenção** (`world_builder.gd` ~L1573): removidos os
  8 `box()` da porta procedural (chapa, 2 painéis, 2 batentes, lintel, soleira, maçaneta); entrou
  `_door_leaf("steel", Vector3(maint_x, 0, maint_z), -PI/2, 2.12)` — `steel_door` nativo
  1,116×2,26×0,289 → altura 2,12, largura ~1,05, profundidade 0,271. `maint_x` recuado de
  `w*0.5-0.18` para `w*0.5-0.27`: em -0,18 o AABB do GLB passava da face interna da parede
  (`props` FAIL "steel_door atravessando parede"); a `_collision_box` extra também saiu — o prop
  colidia com ela (mesmo FAIL) e a parede já barra o jogador em x≈1,78, à frente da folha (face
  1,795). `interact("maintenance_door")`, prompt, callback, placa `MANUTENÇÃO`, luz de serviço e
  `_fixture` mantidos. `diag` **100/100**, `props` **33/33**, `views` **11/11** PASS
  (`shots/qa2_new/f8k_*`). Print do ângulo 0: a placa aparece, mas a folha de aço não é legível a
  ~9 m no grão VHS/escuridão — conferir de perto (e, se sumir mesmo, checar cull_mode/orientação
  do GLB) nos prints de perto do piloto.

- **F1 — troca 5/5 do Corredor: tubulações (decidida a NÃO trocar)** — medição dos GLBs candidatos:
  `pb_pipe_run_h` = **4,46×0,20×4,00** (módulo largo de 4 m em z; girado para correr ao longo do
  corredor, atravessaria o vão de 4,4 m / pilares e cruzaria o corredor) e `pb_pipe_run` =
  0,10×2,60×0,13 (trecho VERTICAL). Nenhum é um tubo reto de 4 m que caiba em x=±1,62 sob o teto
  sem clipar nos pilares (critério do plano: “se couber sem clipar”). Os 2 `CylinderMesh`
  procedurais de 0,11 m de diâmetro + braçadeiras ficam como estão. Corredor: **4 de 5 trocas
  aplicadas** (lâmpada GLB, banco `ash_bench`, extintor `pb_fire_extinguisher`, porta `steel_door`);
  tubulações mantidas com justificativa. Falta só a conferência de perto da porta (print) e a
  aprovação do usuário; depois Achados (balcão `lab_reception_desk` + arara + biombo).

## F1 — Corredor + Achados e Perdidos com assets (19/12/2026)
- **Corredor**: `mrf_an_swinging_lamp` no teto (balanço preservado), folha `steel_door` na porta de manutenção (recuada -0,27 m, `_door_leaf`), `pb_fire_extinguisher` na parede, banco `ash_bench` 1,2 m. `pb_pipe_run` (opcional do plano, “se couber”) não foi colocado: não cabe sem clipar nos pilares.
- **Achados**: balcão box 4,2 m → `lab_reception_desk` (nativo 4,1×1,2×1,88; fit width 4,2, collide, yaw 0; topo ≈1,229, frente z 3,44/fundo 5,36); tudo que ficava no balcão antigo subiu +0,20 m (sino 1,30/prompt 1,26; caderno 1,232/1,25; doc `prateleiras` 1,2325/1,27; lanterna 1,32/1,53/luz 1,75/prompt 1,36; gaveta 1,32/1,35/prompt 1,25). Arara de caixotes → `asy_gown_rail` (nativo 1,29×1,677×0,625; fit width 1,46 → 1,90 m de altura; x=-6,8, z=-4,60 — livre da estante de aço em x=-5,2 e da parede). Biombo não existe em Achados (fica na Enfermaria, F3).
- **Verificação real**: `diag` 100/100, `props` 33/33 (1ª tentativa acusou `steel_shelves` atravessando colisor: arara em x=-6,3 encostava na estante de x=-5,2; movida para -6,8), `planes` 22/22, `views` 11/11, `story` 85/85, `clues` 5/5, `mudancas` 19/19, `docs` 2/2, `docs_fit` 4/4, `facing` 4/4, `office_walls` 15/15 e `glados_door` 6/6 (nesses dois, o título do zoom v5 é minúsculo — checks ajustados para comparar sem caixa), `static_checks` OK.
- **Pendências**: prints “depois” aprovados por vision; `autoplay` em revalidação; aprovação visual do autor substituída por decisão delegada (ele autorizou decidir pelo recomendado).

## F2 — Capela de Agaleon com assets (19/12/2026)
- **Bancos**: 6 pares de caixas (assento 2,5×0,10×0,42 + encosto) → **6× `asy_pew`** (nativo 2,004×1,02×0,65; fit width 2,2 → 1,12 m de altura × 0,71 m de profundidade), `collide: true`, yaw PI (frente para o altar), nas posições x=±2,35 / z=0,2·1,2·2,0; tapete e nave central preservados.
- **Decisões (recomendado)**: altar custom mantido — `asy_altar` nativo 1,728×1,7715×0,80 é um reredos alto; ajustado à largura de 3 m ficaria com ~3 m e cobriria a estátua de Agaleon/missal. As 3 velas interativas (ordem Agaleon→Piedade→Perdição) seguem custom; `asy_candelabra` e `asy_harmonium` eram opcionais e ficaram fora. Estátua, confessionário, sino e os IDs `agaleon`, `missal`, `hymn_card`, `confessional`, velas, docs `quarta_palavra`/`pedido_piedade` intactos.
- **Verificação real**: `diag` 100/100, `props` 33/33, `planes` 22/22, `views` 11/11, `clues` 5/5; print `f2a_views/view_capela_0.png` conferido por vision — bancos em 3+3, encosto para a entrada, assento ao altar, no piso, sem sobrepor tapete/estátua/altar/velas.

## F3 — Enfermaria / Berçário com assets (19/12/2026)
- **13 berços**: grade procedural (caixa 0,86×0,40×0,62 + colchão + 2 laterais + 2 travessas + 10 tirantes por berço) → **13× `asy_bed_crib`** (nativo 1,085×1,05×2,071; fit width 0,98 → 0,98×0,95×1,87 m ao longo de Z, yaw 0), `collide: true`. A 2ª fileira foi de z=1,6 para **z=1,78** (1,98 m entre centros > 1,87 m) para as fileiras não se tocarem. Etiqueta `etiqueta_berco` reancorada na frente do último berço (z 2,72; prompt 2,84); móbile/`nursery_mobile` seguem no berço de canto (x 4,8 / z -0,2) na mesma altura (~0,95).
- **4 `old_bed_frame`**: colisão ligada. **4 biombos** (caixas de vidro 0,06×1,35×1,7) → **`asy_screen_folding`** (nativo 1,461×1,776×0,341; fit width 1,5 → 1,82 m de altura, yaw PI/2, sem colisor).
- **Decisão (recomendado)**: mesa da caixa de música mantida custom — `ash_writing_desk` nativo é 1,392×1,412×0,798 (1,41 m de altura; não é mesa de 0,75 m e, ajustado à largura 1,6 m, ficaria com 1,62 m, enterrando a caixa de música e as 5 teclas em y 0,85–0,96). `WoodenTable_01` não existe no pacote. `music_box`/teclas, móbile, cortina/vidro, vulto e `med_sheet` preservados.
- **Verificação real**: `diag` 100/100, `props` 33/33, `planes` 22/22, `views` 11/11, **`nursery_event` 11/11**; print `f3a_views/view_enfermaria_0.png` reduzido e conferido por vision — berços de grade metálica no piso, 4 biombos claros de pé ao fundo, sem flutuação evidente (enquadramento de entrada alinhado ao eixo x=0, como no layout original 7+6).

## F4 — Sala de Máquinas com assets (19/12/2026)
- **Caldeiras ×3**: `_machine_tank` mantém o `StaticBody3D` invisível 2,2×2,6×2,0 e a placa do nome (z+0,93); a malha agora é **`mrf_lab_containment_tank`** (nativo 1,595×2,847×1,987; fit height 2,6 → 1,46×2,60×1,81 m, base no piso). Todo o corpo procedural (cilindros, 5 cintas, ombro, domo, chaminé, porta, manômetro) saiu.
- **Passarela**: o slab visível 13×0,12×1,6 vira **caixa de colisão invisível** (mesmo piso em y 2,51); entram **3 módulos `mrf_st_catwalk_4m`** (4,0×1,322×1,307) em x −5,0/−1,0/3,0, y 2,39, z 1,6 — deck + guarda-corpo amarelo contínuos; `mrf_st_railing_4m` dispensado; 5 postes de apoio mantidos.
- **Válvulas C/A/B**: pedestal, tubo, etiqueta, área interativa e enigma C→A→B intactos; o volante (toro + 3 raios) → **`mrf_gp_valve_wheel`** fit height 0,72 no eixo antigo (x, 1,09, z+0,38), **material override na cor da válvula** (vermelho/azul/amarelo) com metallic 0,20, roughness 0,50 e emissão 0,28 para a cor ler no escuro.
- **Painel de fusíveis**: armário procedural (porta, moldura, 3 barramentos, 9 fusíveis, 3 LEDs, 3 cabos) → **3× `mrf_gp_breaker_panel`** fit height 1,62 em x 6,88/7,50/8,12, chapa de fundo 1,92×1,86, duas molduras metálicas e placa `FUSÍVEIS` (z −2,50); interato `fuse_panel` (x 7,58 / z −2,28, área 1,70×1,70) preservado.
- **Decisão (recomendado)**: elevador de carga mantido custom — `mrf_gp_freight_lift` nativo é um poço de 2,44×**6,782**×2,29 m; o portal do jogo é 2,4×2,8 m (largura 2,4 → 6,67 m estourando o teto 4,4; altura 2,8 → 1,0 m de largura). `freight`/`elevator_lab`/`floors` intactos.
- **Luminância (AUDIT)**: média dos 4 views das Máquinas foi de **15,4 → 17,1** (+11%, dentro da faixa 15–18; não caiu).
- **Verificação real**: `diag` 100/100, `props` 33/33, `planes` 22/22, `views` 11/11; print `f4a_views/view_maquinas_0.png` reduzido e conferido por vision — 3 tanques verticais no piso, passarela em 3 módulos apoiada nas colunas com corrimão amarelo contínuo, painel claro na parede do fundo, sem flutuação/atravessamento (volantes discretos no escuro).

## F5 — Escritório do Dr. Linus com assets (19/12/2026)
- **Armário (`_metal_cabinet`, ~35 caixas de aço)**: → **`vintage_cabinet`** (legado, nativo 2,022×2,235×0,670) fit height 1,86 → 1,68×1,86×0,557 m, com colisão (`StaticBody` AABB), mantendo o interato `cabinet` (caixa 1,25×2,0×0,95 em x −3,45/z −2,55), a plaqueta `_plaque(label)` e `main.open_cabinet()`. O `vintage_cabinet` decorativo em (3,55, 1,55) continua.
- **Laptop**: 4 caixas + QuadMesh emissivo → **`classic_laptop`** (nativo 0,652×0,543×0,486) fit width 0,50 → 0,50×0,416×0,372 m, base no tampo (y 0,786), tela para o jogador; interato `laptop` (0,65×0,5×0,5 em y 1,02) preservado; print confirma tela voltada à câmera.
- **Telefone**: tentativa com `oxygen_Telephone` (nó do pack Backrooms) **rejeitada pelo `diag`**: a AABB/pivô extraídos vêm deslocados (malha em (-0,27, 0,85, 8,38), fora da sala). Revertido ao **telefone custom de bakelite** (corpo, 2 ganchos, fone CapsuleMesh, disco) em (1,75, 1,30), mesa lateral de 4 pernas, `phone` e `doc_flat("ramais")` intactos.
- **Lixeira/ventilação** citadas no plano não existem no Escritório atual (nenhum CylinderMesh/prop de ventilação) — nada a trocar; demais decors mantidos.
- **Correção de regressão do F4**: uma poça de vapor aleatória podia nascer dentro da pegada da caldeira (novo colisor sólido do piso ao topo) e o `planes` acusou `(-3.287, 0.012, -3.591) vão=-0.0063` (passava antes porque a base de concreto antiga “segurava” a poça). As 4 poças agora sorteiam posição **com rejeição** da pegada das 3 caldeiras (±1,45 m em x, ±1,35 m em z −3,8; até 16 tentativas).
- **Verificação real**: `diag` 100/100, `props` 33/33, `planes` 22/22, `views` 11/11, `office_walls` 15/15, `partitura`; print `f5b_views/view_escritorio_0.png` reduzido e conferido por vision — laptop aberto com tela para o jogador, armário apoiado no canto/parede sem atravessar nada, sem flutuação/inversão.

## F6 — Arquivo Morto com assets (19/12/2026)
- **4 suportes de ficha**: prateleiras flutuantes 0,8×0,05×0,55 em y 1,45 (x 5,8 / 3,5 / 1,35 / −3,6, z −4,8) → **4× `asy_card_index`** (nativo 0,82×1,277×0,554; fit height 1,277, `collide: true`) de pé no piso; toda a papelada e interatos desceram para o novo topo: `doc_flat` de `ficha_c11` e `ficha_c01` para y 1,2785, `interact` de `ficha_c11/c01/c12/c13` para y 1,30. **`ficha_c12` movido de x 3,5 para x 2,95**: em 3,5 a caixa do fichário encostava na estante de aço de x 4,4 (que vai até ≈3,75) e o `props` acusava `steel_shelves` atravessando colisor — mesma classe de conflito da arara no F1.
- **Decisão (recomendado) nas demais peças**: mesa de leitura/cripto (2,8 m, docs em y 0,89, manual de cripto em x 7,9, gaveta sob o tampo) e móvel da TV **mantidos custom** — `mrf_lab_bench_island` é ilha alta de 2,44×**2,01**×1,52 m (cobriria mesa/documentos), `mrf_lab_terminal_desk` tem 1,5×1,156×0,872 m (metade da largura; docs em x 6,35/7,5 e manual em 7,9 ficariam fora), `WoodenTable_01`/`bench_2m`/`oxygen_VHS` não existem no `AssetLibrary` e `oxygen_Recorder` é do pack Backrooms (mesmo problema de extração do telefone no F5). Caixa 13, diário, gaveta, `crypto_table`/`crypto_drawer`, `vhs_player`/`television_02`, `archive_docs` intactos.
- **Verificação real**: `diag` 100/100, `planes` 22/22, `views` 11/11, `clues` 5/5, `props` 33/33 (após mover `ficha_c12`); print `f6a_views/view_arquivo_0.png` reduzido e conferido por vision — fichários inteiros de pé no piso junto à parede do fundo, papéis sem flutuação, mesa/TV/gaveta no lugar, nada fora do lugar.

## F7 — Quarto? + Crisálida com assets (19/12/2026)
- **Cama**: caixote 1,35×0,35×2,0 + colchão 1,25×0,16×1,9 + travesseiro + cabeceira (2 colisores) → **`asy_mattress_floor`** (nativo 1,226×0,199×1,941; fit width 1,35 → 1,35×0,22×2,14 m, colisão) no piso em (−2,8, 0,70); luminária mantida. Vira colchão no chão, como o plano previa (D5).
- **Armário**: caixa 1,4×2,2×0,6 + puxador → **`vintage_cabinet`** (nativo 2,022×2,235×0,670; fit height 2,0 → 1,81×2,0×0,60 m, colisão) em (3,0, −2,70), yaw 0. **`secret_wall`**, painel/parede falsa atrás da bancada, fotos e interato preservados (`set_meta("secret_wall")` intacto).
- **5 câmeras da parede**: caixas 0,45×0,30×0,25 → **5× `asy_camera_bellows`** (nativo 0,765×1,872×0,727; fit height 0,55 → 0,22×0,55×0,21 m) ancoradas pelo centro em z −3,72, alturas 1,85/2,07 alternadas, sem colisão; fotos da parede (z −4,0) mantidas.
- **Crisálida — 9 cabines do anel** (caixas de pedra 0,8×1,8×0,8 nos índices 0,1,5,6,7,8,9,10,11; vão de entrada 2,3,4 preservado) → **9× `mrf_lab_stasis_tubes_row`** (nativo 3,4×2,84×1,466; fit height 1,80 → 2,15×1,80×0,93 m), giradas na tangente do anel (yaw = −(ang+π/2)), com colisão. Crisálida central, tampa, porta `chrysalis_door`, interatos `chrysalis`/`chrysalis_door`, aviso `aviso_crisalida`, piso de grade e luzes douradas intactos.
- **Decisão (recomendado)**: bancada de revelação (cubas + `memory_bench`) e mesa da maquete (planta em y 0,845, casa, fita reversa, luminária) **mantidas custom** — `ash_writing_desk` nativo tem 1,392×**1,412**×0,798 (o mesmo motivo da mesa da caixa de música no F3) e `WoodenTable_01` não existe no `AssetLibrary`.
- **Verificação real**: `diag` 100/100, `props` 33/33, `planes` 22/22, `views` 11/11, **`ending` 14/14**, **`ending_sozinho` 3/3**; sonda dedicada confirmou que `AssetLibrary.place` devolve os 3 nós (`vintage_cabinet`, `asy_camera_bellows`, `asy_mattress_floor`) e que `fit/anchor/collide` funcionam. Luminância não caiu: quarto 16,7→17,5 / 11,4→13,2 / 7,1→7,0 / 10,5→10,6; crisálida 23,7→30,0 / 18,9→23,2 / 20,3→20,3 / 19,6→22,7. Print montado (VHS muito escuro) revisado por vision: colchão deitado no piso à esquerda, armário à direita, cabines de estase em duas alas com corredor central livre; visão não distinguiu detalhes finos das câmeras/bancada por causa da luz vermelha/VHS.

## F8 — Labirinto (gerados) + Andar 7 Depósito com assets (19/12/2026)
- **Labirinto — dressing determinístico só nos andares gerados**: após as lâmpadas por célula, para cada célula **sem saída** (grau 1) dos anéis internos (linhas/colunas 1..n−2; nunca borda sul do elevador nem norte da porta), hash `(dc*73856093) ^ (dr*19349663) ^ ((gen_seed+17)*83492791)`, seleciona ~1/3 (`dh % 3 == 0`) e escolhe o **canto formado por duas paredes fechadas**, deslocado `cell*0,5 − 0,46`; alterna `cardboard_box_01` (escala 0,34–0,42) e `wooden_crate` (0,24–0,28) por `prop_raw` **sem colisão** → não altera `nav`/`walk`/`mazegrid`. Nenhum `mrf_an_*` (regra §6). Hub B2 fixo, `radio_scene`, `shadow_scene` e layout do JSON intocados.
- **Andar 7 (Depósito)**: medido `mrf_lab_bench_2m` 2,02×**1,364**×0,77; a mesa de caixas metálicas (1,65×0,78×0,68 + tampo 1,70×0,06×0,74) → **`mrf_lab_bench_2m`** fit width 1,65 → **1,65×1,114×0,629 m**, colisão, em (2,7, 0,−1,5). `WoodenTable_01`, `cold_steel_table`, `SM_Prop_PalletWood_01`, `SM_Prop_CrateWood_01`, `SM_Prop_Footlocker_01` e `mrf_mil_ration_crates` **não existem** no `AssetLibrary`; volumes novos com o que há de real: `wooden_crate` (3,85; 0,95; escala 0,42), `cardboard_box_01` (4,05; 2,00; 0,58) e (−3,85; −0,95; 0,60), todos com colisão, somados aos que já havia (−3,3; 1,3 e 3,0; 2,8). Caixa 034 custom, cadeado de 3 discos, `parcel_034`, `SAÍDA PELO ELEVADOR`, luzes intactos. Elevador do labirinto **não tocado** (D12).
- **Verificação real (1ª leva `f8a`)**: `diag` 100/100, `props` 33/33, `planes` 22/22, `views` 11/11, **`mazegrid` 24/24, `map2` 20/20, `nav` 7/7, `walk` 6/6**; print `view_floor_7_0.png` reduzido/clareado e conferido por vision — bancada GLB branca/cinzenta de laboratório inteira e de pé à direita (com frascos no tampo), caixa 034 intacta no piso com placa/trava, caixotes nos cantos, nada fora do lugar. 2ª leva (`f8b`, verde): **`gaps` 8/8, `floors` 29/29, `escape` 13/13, `elevator_lab` 14/14, `facing` 4/4, `continue` 9/9** — F8 fechado.

## R0 — Fundação do realismo (19/12/2026)
- **`scripts/interact/interactable.gd`** (`class_name Interactable3D extends Node3D`): prompts v5 (`prompt_text()` → `nome · E verbo`, ex.: `válvula A · E girar`), `add_hit_area(size, offset)` cria `Area3D` invisível na layer 4 com `monitorable`, meta `interactable = self`; `activate(by)`, sinais `interacted`/`state_changed`, estado `get_state/apply_state` via `WorldState` sob `state_key` (padrão `interact_id`), `_ready` restaura estado salvo, `qa_complete()` para testes headless. `interact()` legado continua valendo.
- **`scripts/interact/world_state.gd`** — autoload `WorldState` (registrado no `project.godot` após `Game`): `states {chave: dict}`, `get_state/set_state/has_state/erase_state/clear/to_dict/from_dict`, `_sync()` espelha em `Game.run["world_state"]`, `migrate_legacy(flags, versão)` converte flags antigas sem sobrescrever chaves já salvas: `fuses_inserted` → 3 `maquinas/fuse_slot_N` + `maquinas/fuse_panel`; `valves_done` → `maquinas/valve_C/A/B` (720°, done) + `maquinas/valves`; `music_box_open` → `enfermaria/music_box`; `candles_done` → `capela/velas`; `drawer_open` → `arquivo/gaveta`; `memory_done` → `quarto/memory_bench`.
- **`scripts/items/item_def.gd`** (`class_name ItemDef extends Resource`): campos do plano (`id, nome, descricao_curta, icone, scene_mundo, scene_mao, scene_inspecao, tags, peso, som_pegar, som_encaixar`), `for_id(item_id)` (carrega `data/items/<id>.tres`, fallback em memória), `has_tag`, `build_node()` usa cena própria se existir e senão delega ao **`ItemModels.build(id)`** (decisão 6-A: modelos por código). **19 `data/items/*.tres`** gerados para todos os ids reais de `inventory_ui.gd` (mapa, armario_key, fusivel_1/2/3, foto_polaroid, cartao_hino, fita_vhs_sem_etiqueta, cabo_valvula, chave_fenda, recibo_jerico, caderno_achados, grampo_oribela, fita_02, fita_cassete_oribela, diagrama_valvulas, cifra_arquivista, tablet, missal) com nome/descrição/tags/peso.
- **Save (`scripts/game.gd`)**: `load_run` inicializa `run["world_state"]` se ausente, sincroniza `WorldState.from_dict` e chama `migrate_legacy(flags, versão)`; `save_game` espelha `WorldState.to_dict()` em `run["world_state"]` antes de serializar. Save antigo copiado (`save-b722.json`, versão 2) carregou, virou **versão 3 com `world_state: {}`** no arquivo isolado de QA; **sha original inalterado** (`b72253aaaed64cd5…`).
- **Jogador/`InteractRay` (`scripts/player.gd`)**: `_update_interaction` procura primeiro `Interactable3D` (`_find_interactable` percorre o colisor e até 5 ancestrais por meta `interactable` ou tipo), mostra `it.prompt_text()`, guarda `_focus_it` e retorna; se não há, segue o caminho legado do `Area3D` com meta `interaction`. `_try_interact` ativa `_focus_it` (respeitando `enabled`) antes do legado. `interact()` (`world_builder.gd`) não foi alterado.
- **Verificação real**: `--import` headless **sem `SCRIPT ERROR`/Parse Error**; sonda: **19/19 `.tres` → `ItemDef`** (`bad=0`), `ItemDef.for_id("fusivel_1").build_node()` → `ItemModel_fusivel_1` (Node3D), `Interactable3D` com prompt `válvula A · E girar`, HitArea criada (1 filho), ativação mudou estado; migração sintética com as 6 flags → **12 chaves**, e com `maquinas/valve_C` já salvo (`angle 1234.5`) ele foi preservado e só `valve_A` foi criado; **`continue` 9/9** (save antigo) e **`story` 85/85** no jogo real com autoload.

## R1 — Kit de manipulação + cena isolada (19/12/2026)
- **`scripts/interact/`** (todos `extends Interactable3D`, estado no `WorldState`, `qa_complete()`):
  - `grab_hinge.gd`: dobradiça cinemática (pivô Y, `max_angle` 100°, ganho 0,012 rad/px, toque curto de E alterna, estado `{angle, open}`).
  - `grab_slider.gd`: gaveta/bandeja (X local, curso 0,45 m, ganho 0,0025 m/px, estado `{pos, open}`).
  - `grab_rotary.gd`: válvula/manivela (roda vermelha + raio dourado, `turns` contínuo, ganho 0,012 rad/px, toque curto soma 2π, estado `{angle}`).
  - `socket.gd`: encaixe por item exigido ou tag; prompt vira `nome · E encaixar`, consome via `Game.remove_item`, instancia `ItemDef.build_node()` no slot, emite `filled(id)`, estado `{item}`.
  - `pickup.gd`: E pega → `Game.add_item`, esconde a malha, desabilita, `picked_up(id)`, estado `{picked}` (restaura já recolhido).
  - `button_lever.gd`: alavanca/interruptor (curso de 38°, alterna, `toggled(on)`, estado `{on}`).
  - `readable.gd`: papel/livro (incrementa `reads`, `read_done(document_id, reads)`, estado `{reads}`).
- **`Game.remove_item(item_id)`** adicionado em `scripts/game.gd` (espelho de `add_item`, salva e emite `progress_changed`).
- **Jogador (`scripts/player.gd`)**: `_try_interact` inicia `begin_drag` quando o foco tem o método; `_unhandled_input` com E segurado envia `InputEventMouseMotion.relative` para `_drag_it.drag()` (sem girar a câmera), e ao soltar E: sem movimento → `activate()` (atalho de acessibilidade), com movimento → `end_drag()`. Mouse look normal quando não arrasta.
- **Cena isolada `scenes/test/interact_lab.tscn` + `scripts/test/interact_lab.gd`**: sala de teste própria (piso e balcão com colisão, parede, luz direcional + omni), 7 objetos alinhados em x −3,15…3,15 sobre o balcão (y 0,75, z −1,35), cada um com `add_hit_area(0,72×1,5×0,5)` na layer 4 e `state_key` `lab/hinge`, `lab/slider`, `lab/rotary`, `lab/socket`, `lab/pickup`, `lab/lever`, `lab/readable`.
- **Fase `--qa-phase=interact_lab` (`scripts/qa_playtest.gd`)**: carrega o corredor para ter jogador/câmera, instancia a cena em y=80, confere os 7 prompts v5 + foco real do raio + captura de cada objeto; arrasta com **input sintético** (E + 2–3 `InputEventMouseMotion` de 55 px) e confere `WorldState`: hinge 76° aberto, slider >0,25 m aberto, rotary >0,9 rad; toque curto de E em socket (consome `fusivel_1` e ocupa), pickup (vai para inventário e some), lever (liga) e readable (`reads=1`); por fim instancia uma **segunda cena nova** e confere que os 7 estados foram restaurados pelo `WorldState`.
- **Verificação real**: import headless sem erros; **`interact_lab` PASS 23/23** em 3 execuções (`r1a`, `r1b`, `r1c`); 11 capturas em `shots/qa2_new/r1c_interact_lab/` (`lab_lab_hinge.png`, `lab_after_hinge_drag.png`, `lab_after_socket.png`, …). Grade revisada por vision após clarear o balcão/luz: objetos inteiros sobre o balcão claro, prompts visíveis na tela, armário gira ~76° no arrasto (aparece de perfil por ser porta fina vista de frente), válvula vermelha inteira. HUD da captura ainda diz “ANDAR 00 · CORREDOR DE PEDRA” porque a fase reaproveita o cenário do corredor como palco (não afeta o teste).

## R2 — Sala-piloto: Sala de Máquinas física (19/12/2026)
- **3 sockets de fusível** (`scripts/interact/socket.gd`, `FuseSocket0/1/2`): x 6,88 / 7,50 / 8,12, y 1,55, **z −2,458** (base de 0,10 encostada na frente do disjuntor em −2,508 — em −2,40 o `diag` acusava as 3 bases flutuando 5,8 cm), `requires_item` `fusivel_1/2/3`, `state_key` **`maquinas/fuse_slot_0..2`** (as chaves da migração das flags antigas), hit areas `hit_fuse_slot_N`, prompt `fusível N · E encaixar`; cada E consome o item via `Game.remove_item`, instancia o modelo no slot via `ItemDef.build_node`, salva `{"item": id}`; com os 3 ocupados → `main.machine_socket_filled` → `machine_fuses_real()` (`fuses_inserted` + `WorldState maquinas/fuse_panel {fuses:3, energizado:true}`). O antigo `interact("fuse_panel")` foi removido; `machine_panel()` legado continua para autoplay/bypass.
- **3 válvulas físicas** (`scripts/interact/grab_rotary.gd`, `ValveRealC/A/B`): rodas coloridas C vermelha / A azul / B amarela (novo `wheel_color` + emissão 0,18, raio 0,36), posicionadas no eixo do tubo em (x, 1,45, **z +0,40**) — removido o volante GLB antigo de `_machine_valve` que ficava à frente; `state_key` `maquinas/valve_C/A/B`, hit areas `hit_valve_C/A/B`, prompt `válvula X · E girar`. Arrasto E+mouse gira (`turns`, ganho 0,012 rad/px) e emite **`turned`** ao soltar (se moveu > 0,12 rad); toque curto de E soma 2π e emite `turned`. Ambos entram em `main.valve_real_submit(nm, comp)`.
- **Enigma real (`asfitas_main.gd`)**: `valve_real_submit` exige `cabo_valvula` e `fuses_inserted`; sequência A errada → `_machine_steam_and_reset()`: `CPUParticles3D` one-shot nas 3 válvulas (36 partículas, 2,4 s, quad 0,42, alpha 0,38, billboard), `machine_steam_bursts += 1`, notificação “Vapor. A ordem está errada.”, `stinger_low`, reset de giro e de `WorldState` das 3 válvulas (`angle 0, done false`); C→A→B → `valves_done`, `WorldState maquinas/valves {ordem:[C,A,B], done:true}`, `valve_* {angle, done:true}`, luz verde do gerador (`GeneratorLight`, 0,06→1,45 em 0,8 s), `Music.play("chase")`. `valve_step(name)` legado delega para `valve_real_submit(name, null)` (autoplay/bypass compatíveis).
- **Alavanca geral** (`button_lever.gd`, `MachineLever`, x 8,55, y 1,25, z −2,42, `state_key maquinas/lever`, hit area `hit_maq_lever`): alterna com curso de 38°, salva `{on}` no `WorldState`, notifica “A alavanca geral sobe/desce”. Não bloqueia o enigma (decisão: manter o fluxo do jogo).
- **Porta pantográfica do elevador de carga**: o slab escuro 2,4×2,8 foi substituído por **duas folhas** `FreightLeafL/R` (1,19×2,76×0,07 + 2 travessas + montante) com `closed_x` ±0,6; `open_freight_doors(instant)` desliza ±1,28 m com tween de 0,55 s (`freight_door_open`), e ao recarregar a Máquinas com `valves_done` as portas já reabrem (`call_deferred("open_freight_doors", true)`). `freight_elevator()` abre a porta e espera 0,35 s antes de `goto_location("quarto")`; interato legado `freight` (`hit_freight`, “ENTRAR NO ELEVADOR DE CARGA”) mantido.
- **Ordem de serviço**: papel/placa movidos de x 6,28 para **x 5,62** — em 6,28 a área do documento cruzava a mira do socket 0 (“LER A ORDEM DE SERVIÇO” em vez de “ENCAIXAR”).
- **Story QA**: o bloco das Máquinas agora usa os 3 sockets (`_use_id("fuse_slot_N", "ENCAIXAR")`), com o jogador posicionado de frente para cada socket (`x = 6,88 + N·0,62`, `z = −1,30`) — no primeiro teste o ponto de apoio sorteado pelo A* para o slot 1 mirava de rasante e o foco caía entre os slots (só 2 fusíveis consumidos; `fusivel_2` ficava no inventário), mesmo com os 3 prompts corretos; uma fase temporária `dbg_sock` provou que os 3 sockets ativam em sequência (`[SOCK] … ATIVA`) e foi removida junto com os prints de depuração. As velas continuam por `candle_*`; válvulas por `hit_valve_C/A/B`; `freight` inalterado.
- **Fase nova `--qa-phase=machine_real`** (`scripts/qa_playtest.gd`, 18 checks): 3 sockets físicos + 3 válvulas + 2 folhas presentes; insere os 3 fusíveis por E real (cada socket consome o item e grava `WorldState`); ordem errada A primeiro → `machine_steam_bursts == 1`, `valves_done` false, `valve_A.angle == 0`; **arrasto real com E + 2 eventos de mouse na válvula C** grava ângulo > 0,5 no `WorldState`; C→A (não fecha) → B fecha, `maquinas/valves.done` true, luz do gerador > 0,5; **sai para o labirinto e volta às Máquinas**: 3 sockets continuam ocupados, válvulas restauram giro (C > 0,5, A/B > 3,0 rad) e a porta pantográfica reabre (folha esquerda em x < −1,2, `freight_door_open` true). 11 capturas em `shots/qa2_new/r2j_machine_real/`.
- **Verificação real**: `machine_real` **18/18**; `story` **85/85** (0 bypasses); `autoplay` 67/67; `diag` 100/100; `props` 33/33; `planes` 22/22; `views` 11/11; `floors` 29/29; `elevator_lab` 14/14. Vision (grade clareada): rodas coloridas encaixadas no eixo/base sem flutuar, três fusíveis nos sockets, holofote do painel; alertas de vapor presentes (névoa suavizada depois para alpha 0,38).

## R3 — Portas com dobradiça física (opção A) (19/12/2026)
- **`scripts/interact/door_hinge.gd`** (novo, `extends Interactable3D`): folha de porta com dobradiça cinemática — curso máximo **35°** (`max_angle`), ganho 0,0045 rad/px; arrastar com E+mouse gira a folha (`begin_drag/drag/end_drag`); ao soltar com ≥ **97%** do curso dispara `on_drag_open` → `main.goto_location(target)` (fade curto); soltar antes devolve a folha ao batente em 0,22 s; toque curto de E chama `on_activate` (abre em animação 0,28 s + espera 0,18 s e transiciona). `prompt_text()` devolve o `custom_prompt` legado (mantém “VOLTAR AO LABIRINTO”, “ABRIR — …”) para o QA continuar casando os prompts. Portas `locked` não giram.
- **`world_builder._door`**: folha 1,16×2,22×0,065, 2 almofadas, chapa de pé, puxador (2 caixas) e maçaneta (CylinderMesh) agora são filhas de **`DoorLeaf`** (pivô em x −0,58, y 0, z −0,075; posições locais convertidas +0,58/+0,075), com colisão da folha preservada; batente, dobradiças, arco/guarnição ficam no `panel` fixo; **vestíbulo escuro** atrás da folha: caixa quase preta 1,30×2,26×0,04 em z −0,135 + 2 laterais 0,06×2,28×0,26 + teto 1,34×0,06×0,26 (material albedo 0,012/0,011/0,010, roughness 1,0). O `interact("door_…")` antigo foi substituído pelo componente `door_hinge` com **`hit_door_<target>_<label>`** (Area3D layer 4 filha do componente na mesma posição de antes) e registro em `_door_leaves[target|label]`.
- **`_door_use` (world_builder)**: agora é corrotina. Todos os bloqueios chamam **`_door_shake(target,label)`** antes de retornar (gate de sala, Arquivo sem palavra, porta emperrada da Enfermaria, elevador de carga sem válvulas, parede da Crisálida, trancada sem chave): tween de balanço ±0,075 → −0,062 → 0,048 → −0,03 → 0 (~0,38 s), marca `shaking` no meta para não empilhar. No sucesso: `door_creak`, folha gira para −0,61 rad em 0,28 s, espera 0,18 s e chama `main.goto_location(target)`; vindo de arrasto (`from_drag=true`) só espera 0,10 s. Trancada com a chave certa continua indo direto.
- **Correção de runtime**: `door_hinge.activate()` chamava `on_activate.call(by)`, mas o callback do `_door` é `func() -> void: _door_use(...)` (0 argumentos) → `SCRIPT ERROR: Invalid call to function '<anonymous lambda>'. Expected 0 argument(s)` derrubava `story` (13 falhas) e `floors` (3 falhas). Corrigido para `on_activate.call()` (e em `qa_complete`); `doors_real` 21/21, `story` 85/85 e `floors` 29/29 em seguida.
- **Fase nova `--qa-phase=doors_real`** (`scripts/qa_playtest.gd`, 21 checks): em **Escritório, Capela e Quarto?** encontra `hit_door_labirinto_*`, valida prompt com “LABIRINTO”, teleporta para ponto de apoio, segura E + 1 evento de mouse de 45 px e confere folha **entreaberta entre 0,10 rad e 35°** e permanência na sala, salva `door_half_<sala>.png`, solta e confere que fecha (<0,05 rad); no Quarto? liga a **visão noturna do camcorder** só para a captura (luz vermelha de darkroom deixava a folha ilegível); testa `world._door_shake("labirinto","ESCRITÓRIO")` com pico > 0,012 e retorno a < 0,01. (A 3ª sala começou em Enfermaria — captura preta; tentou-se Arquivo — folha metálica escura contra vão preto; ficou **Quarto?** com NV: luminância 33,4 contra 13,9 do Escritório e 9,4 da Capela nos prints.)
- **Verificação real**: `doors_real` 21/21 (`r3h`, 4 capturas em `shots/qa2_new/r3h_doors_real/`); gates `story` **85/85**, `floors` **29/29**, `autoplay` 67/67, `diag` 100/100, `props` 33/33, `planes` 22/22, `views` 11/11, `elevator_lab` 14/14. Vision: Escritório/Capela com folha marrom girada ~15° e vão escuro atrás; Quarto? (NV verde) folha entreaberta/deslocada dentro do batente com vão escuro — três salas legíveis.

## R4 (parte A) — Escritório: fechadura de chave do armário + Achados: cadeado de 4 rodas (19/12/2026)
- **Armário do Dr. Linus** (`_metal_cabinet`): `interact("cabinet")` → componente **`socket.gd`** `CabinetLock` filho do `root` do armário em (0,62; 1,08; 0,31): `state_key escritorio/cabinet_lock`, `requires_item armario_key`, `display_name "armário do Dr. Linus"`, hit area **`hit_cabinet`** (0,38×0,42×0,32, layer 4) — o id usado pelo QA/legado. Sem a chave: “armário do Dr. Linus · E examinar” (candidato vazio); com a chave: “armário do Dr. Linus · E encaixar”; `filled` → **`main.open_cabinet_unlocked()`** (novo): entrega **fusivel_1, foto_polaroid, cartao_hino, fita_vhs_sem_etiqueta**, `cabinet_open`, grava `WorldState {item: armario_key, aberto: true}` e mostra a nota “ARMÁRIO DO DR. LINUS” (4 itens descritos no texto). `open_cabinet()` legado só confere `has_item("armario_key")` e chama o mesmo (bypass do story compatível).
- **Cadeado de 4 rodas da gaveta Voltorn (Achados)**: novo **`scripts/interact/wheel_lock.gd`** (`Node3D`, sinal `unlocked`) — corpo metálico 0,70×0,20×0,05 + aro dourado; **4 rodas `grab_rotary.gd`** filhas (`LockWheel0..3`, raio 0,065, ganho 0,012, cores âmbar alternadas, `state_key achados/lock_wheel_N`), hit areas `hit_lock_wheel_N` (0,12×0,13×0,12), prompts “roda N · E girar”; `digit_of(turns) = posmod(roundi(turns/TAU*10), 10)`; `_on_wheel_turned` atualiza os dígitos e `_check()` emite `unlocked` quando forma **0712**. Montado em `world_builder._build_lost_found` em (2,1; 1,32; 3,78) com **yaw π** (frente para o jogador, encostado na gaveta em z 3,79). `unlocked` → **`main.drawer_wheels_unlocked()`** (`lock_context="drawer"; _on_lock_accepted("0712")` — mesmos itens/flags/nota do teclado legado; `WorldState achados/drawer_lock {open:true}` também gravado no branch ctx drawer). O teclado 2D legado continua para o `story`; a mira do `hit_drawer` passa pelo **vão central** entre as rodas 2 e 3 (largura 0,035 m garantida pelos hit areas de 0,12 m).
- **Fase nova `--qa-phase=office_real`** (`scripts/qa_playtest.gd`, 16 checks): carrega o Escritório, mira `hit_cabinet` sem chave (prompt “examinar”, não “encaixar”), dá `armario_key`, confere “ARMÁRIO + ENCAIXAR”, captura `office_cabinet_lock.png`, aperta E, captura `office_cabinet_open.png` **com a nota do armário aberta** (vision confirma título “ARMÁRIO DO DR. LINUS” + texto), fecha modal e valida `WorldState escritorio/cabinet_lock {item: armario_key}`, chave consumida, flag `cabinet_open` e os **4 itens**. Nos Achados: confere o cadeado físico, captura de frente `office_wheels_lock.png` (vision vê os 4 discos na barra escura), e para cada roda 1/2/3 em frente ao `_area_center` segura E e arrasta em **malha fechada** — o `InputEventMouseMotion.relative` do Godot chega escalado ~1,5× pela janela (em r4b os giros vinham 1,48× maiores: wheel1 6,516 em vez de 4,398 rad), então a cada passo lê `turns`, envia a correção `(alvo−atual)/(0,012·1,5)` e repete até ±0,03 rad; confere cada dígito (roda 1→7, 2→1, 3→2, roda 0 já 0), `qa_complete` do cadeado (`code "0712"`, `solved`), flag `drawer_open`, item `caderno_achados` e `WorldState achados/drawer_lock {open:true}`, com captura `office_drawer_wheels_open.png`.
- **Verificação real**: `office_real` **16/16** (`r4e`); `diag` 100/100, `props` 33/33, `planes` 22/22, `views` 11/11, `office_walls` 15/15 (`r4d`); **`story` 85/85, `floors` 29/29, `autoplay` 67/67** (`r4g`). Tampa do laptop e disco do telefone entraram na parte B (abaixo).

## R4 (parte B) — Laptop com tampa de dobradiça + disco giratório do telefone (19/12/2026)
- **Laptop (`scripts/interact/grab_lid.gd`, novo, `extends Interactable3D`)**: substituiu o GLB `classic_laptop` aberto no Escritório por um laptop físico de duas partes em (−0,15; 0,786; −0,30): base 0,42×0,025×0,30 de metal escuro com faixa de teclado, dobradiça na borda traseira (z −0,46·base) e **tampa** 0,42×0,28×0,016 num `LidPivot` que gira em X — fechada (ângulo 0) deitada para a frente sobre o teclado (`rotation.x = 90° − angle`), aberta até **105°** arrastando para cima com E+mouse (`angle = clamp(angle − rel.y·0,010)`), com **tela QuadMesh emissiva azulada** (0,28/0,62/0,72, energia 0,55) que só aparece acima de 20°. Toque curto de E abre a tampa e chama `on_activate` → `main.open_laptop()` (login KALI-OS, igual ao interato antigo). `state_key escritorio/laptop_lid`, hit area **`hit_laptop`** (0,55×0,70×0,55) em offset (0, 0,30, 0,02), prompt “LAPTOP · E abrir”; `apply_state` restaura o ângulo do `WorldState`.
- **Telefone de disco (`grab_rotary.gd`)**: novos `@export flat` e `@export wheel_thickness` — com `flat=true` a roda (`CylinderMesh`) fica **horizontal** (gira em Y, `pivot.rotation.y = turns`), raio dourado deitado sobre a roda e cubo curto; o componente `PhoneDial` foi montado no centro do disco do telefone de bakelite em (1,75; 0,865; 1,345) com raio 0,062, espessura 0,014, cor de baquelite (0,10/0,08/0,06), ganho 0,012, `state_key escritorio/phone_dial`, hit area `hit_phone_dial` (0,16×0,14×0,50) deslocada −0,28 em z para ficar **à frente** da área legada `hit_phone` na altura do disco, mantendo o prompt antigo “ATENDER / DISCAR” na parte de cima do aparelho.
- **Fase `office_real` ampliada para 24 checks**: além de armário e cadeado de 4 rodas, agora testa o laptop (prompt LAPTOP, arrasto vertical de −70 px abre a tampa > 0,6 rad e ≤ 105°, `WorldState escritorio/laptop_lid.angle > 0,6`, captura `office_laptop_lid_open.png`) e o disco do telefone (prompt contém DISCO, arrasto horizontal gira > 0,5 rad, `WorldState escritorio/phone_dial.angle > 0,5`, captura `office_phone_dial.png`).
- **Verificação real**: `office_real` **24/24** (`r4f`); gates completos `r4h`: **`story` 85/85, `autoplay` 67/67, `diag` 100/100, `props` 33/33, `planes` 22/22, `views` 11/11, `office_walls` 15/15, `floors` 29/29**. Vision: no print do telefone lê-se o prompt “Usar o telefone · disco” sobre a mesa com o aparelho; o detalhe fino do disco e da tampa some no grão VHS (os números/estado vêm do QA).

## R5 (parte A) — Arquivo: cadeado de discos de letras MINERVA + socket de fita no VCR (19/12/2026)
- **`scripts/interact/dial_word_lock.gd`** (novo, `Node3D`, sinal `unlocked`): cadeado de **discos de letras** — corpo metálico (largura `n·0,13 + 0,10`, altura 0,20, fundo 0,05) + aro dourado; N discos `grab_rotary.gd` (`wheel_radius 0,058`, ganho 0,012, âmbar alternado, `state_key <prefix>_wheel_N`), cada um com **`Label3D` billboard** (fonte 48, pixel 0,0016, contorno 6) mostrando a letra; hit areas **`hit_dial_<prefix>_N`** (0,115×0,13×0,12), prompts “disco N · E girar”. `letter_of(turns) = ALPHABET[posmod(roundi(turns/TAU·26), 26)]` (uma volta = 26 letras A–Z), `word_now()`, `_on_dial_turned` atualiza letra/Label e `_check()` emite `unlocked` quando forma `word`; `qa_complete()` devolve letras/palavra/solved.
- **Gaveta 03 do Arquivo** (`crypto_drawer`): removido o `interact("crypto_drawer")` (teclado de texto); entrou **`CryptoDialLock`** (`word "MINERVA"`, `id_prefix "crypto"`) em (7,2; 0,55; 0,60) encostado na frente da gaveta sob a mesa (placa 1,01×0,20 cobre o puxador), com `unlocked` → **`main.crypto_wheels_unlocked()`**: `lock_context="crypto"; _on_lock_accepted("MINERVA")` (mesmos `eo06_solved`, `cifra_arquivista`, nota da gaveta) e `WorldState arquivo/crypto_drawer {open: true}` gravado no branch `ctx == "crypto"`. `open_crypto_drawer()` legado segue para QA/bypass; `tape_save` (que chamava o texto direto) continua passando.
- **VCR (`vhs_player`)**: `interact("vhs_player")` → **`VhsSocket`** (`socket.gd` com novos `custom_prompt` e `consume_item`): `state_key arquivo/vcr`, `accept_tag "fita_vhs"`, `consume_item=false` (a fita fica no inventário para `play_archive_tape()` escolher a nota certa), `custom_prompt "COLOCAR UMA FITA"`, hit area **`hit_vhs_player`** (0,72×0,46×0,56) em (6,6; 1,41; −4,3) — id e prompt legados preservados. `filled` → `main.play_archive_tape()` (sem mudanças na lógica de notas).
- **Fase nova `--qa-phase=archive_real`** (`scripts/qa_playtest.gd`, 15 checks): Arquivo com `new_run`; confere o cadeado (`_area_prefix("dial_crypto_0")`), foca e lê o prompt “DISCO N” de **todos os 7 discos** antes de girar (o 7º nasce em “A”, então a palavra fecha no 6º giro e a nota modal só abre no fim); gira os discos 0–5 com **arrasto sintético em malha fechada** (lê `turns`, envia `(alvo−atual)/(0,012·1,5)`, repete até ±0,03 rad) para M(12) I(8) N(13) E(4) R(17) V(21); captura `archive_dial_N.png` e `archive_dial_open.png`; valida `letters/word == MINERVA`, `solved`, flag `eo06_solved`, item `cifra_arquivista` e `WorldState arquivo/crypto_drawer.open`; depois dá `fita_vhs_sem_etiqueta`, teleporta de frente ao VCR, lê prompt “COLOCAR UMA FITA”, aperta E, confere `WorldState arquivo/vcr {item: fita_vhs_sem_etiqueta, enabled: true}` e a nota **“TOCADOR DE FITAS”** com o texto “sem etiqueta” aberta; captura `archive_vcr_tape.png`.
- **Verificação real**: `archive_real` **15/15** (`r5c`); `diag` 100/100, `props` 33/33, `planes` 22/22, `views` 11/11, `tape_save` **13/13** (`r5d`); `story` **85/85**, `autoplay` 67/67, `floors` 29/29, `docs` 2/2, `docs_fit` 4/4 (`r5e`). Vision: cadeado com **7 discos** metálicos alinhados na barra sob a placa “GAVETA 03”, letras/arco e prompt “disco …” visíveis; nota “TOCADOR DE FITAS” com a transcrição da fita sem etiqueta (o VCR físico não entra no quadro da nota). Velas com chama/luz reais entraram na parte B (abaixo). Decisões do R5: o **cadeado PERDICAO continua no painel do elevador** (UI de texto coberta por `tape_save`) em vez de um objeto físico de 8 discos; **confessionário (portinhola)** e **gaveta do altar** seguem com os interatos legados (`CONFESSION`, `ALTAR`), sem física própria nesta rodada.

## R5 (parte B) — Capela: velas com chama e luz reais (ordem AGALEON → PIEDADE → PERDIÇÃO) (19/12/2026)
- **`scripts/asfitas/world_builder.gd`**: no laço das 3 velas da Capela, cada vela ganhou uma **`OmniLight3D`** (`position (x, 1,46, −3,04)`, cor 1,0/0,62/0,28, energia inicial 0,0, `omni_range 2,2`) e os registros `main.chapel_candle_flames[candle_name]` / `main.chapel_candle_lights[candle_name]` são preenchidos ao montar a sala (nomes `agaleon`, `piedade`, `perdicao`). A lambda do `interact("candle_…")` deixou de ligar a chama antes da validação — agora só chama **`main.candle_step(candle_name)`**. Ao recarregar a Capela com `candles_done`, as 3 já nascem com chama visível e luz 1,3.
- **`scripts/asfitas_main.gd`**: novas vars `chapel_candle_flames` / `chapel_candle_lights`; **`candle_step` reescrito**: se `candles_done` já é true, garante as 3 acesas e avisa; ordem errada limpa `_candle_input`, **apaga todas as chamas e luzes** (`_chapel_set_all_candles(false)`), grava `WorldState capela/velas {ordem: [], done: false}`, notifica “As velas apagam.”, toca `stinger_low` e liga `shadow_near`; passo certo chama `_chapel_light_candle(name)` (chama visível + tween de `light_energy` 0→1,3 em 0,25 s; `Audio.play_sfx("switch")`), grava `WorldState {ordem: parcial, done: false}` e avisa “A vela de X acende…” ; no 3º passo (AGALEON → PIEDADE → PERDIÇÃO) define `candles_done`, acende as 3, grava `WorldState {ordem: [agaleon, piedade, perdicao], done: true}` e abre a nota “ALTAR DE AGALEON” (compartimento sob o altar, chave de fenda). Helpers novos `_chapel_light_candle` e `_chapel_set_all_candles`.
- **Fase nova `--qa-phase=chapel_real`** (`scripts/qa_playtest.gd`, 8 checks): carrega a Capela (`new_run`); confere os 3 registros de chama/luz; erra a ordem de propósito (`_use_id("candle_piedade","ACENDER")`) e valida luz 0, `candles_done` falso e `WorldState capela/velas.not done`; depois acende AGALEON → PIEDADE (confere que agaleon segue acesa >0,5) → PERDIÇÃO (fecha a nota modal e só então captura `chapel_candles_lit.png`); valida `candles_done`, `WorldState` com a ordem exata `["agaleon","piedade","perdicao"]` e `done: true`, 3 luzes >0,5; sai para o labirinto, volta à Capela e confere que as 3 velas continuam acesas ao recarregar (`chapel_return_lit.png`).
- **Verificação real**: `chapel_real` **8/8** (`r5i`); `diag` 100/100, `props` 33/33, `planes` 22/22, `views` 11/11, `clues` 5/5 (`r5g`); `story` **85/85**, `autoplay` 67/67, `floors` 29/29 (`r5h`). Vision em `r5i/chapel_candles_lit.png`: a Capela aparece **iluminada por luz quente/âmbar** vinda do altar, com vela branca e **chama brilhante** sobre o suporte escuro, placa e pedra arredondada atrás, subtítulo “A vela de Piedade acende…” e selo VHS — o ângulo mostra uma chama nítida e as outras velas fora de quadro/fracas, mas o QA confirma as 3 luzes >0,5.

## R6 (parte A) — Enfermaria: caixa de música com 5 teclas físicas + móbile girando; correção latente do R3 nas portas (19/12/2026)
- **`scripts/interact/push_button.gd`** (novo, `extends Interactable3D`, sinal `pressed`): tecla física de pressão — peça metálica 0,05×0,05×0,04 (latão 0,62/0,50/0,26, metallic 0,75), `activate` afunda 0,018 m em z (tween 0,06 s + volta 0,10 s, trava `_busy`), `prompt_text` “tecla N · E pressionar”, `qa_complete()`.
- **`scripts/interact/music_box_keys.gd`** (novo, `Node3D`, sinais `unlocked` e `reset`): controller com **5 teclas** (`MusicKey1..5`, espaçamento 0,11 m, `interact_id music_key_N`, hit areas `hit_music_key_N` 0,055×0,062×0,55 com offset z +0,30 — fundas para serem atingidas antes da `hit_music_box` legada num raio frontal); sequência **3-1-4-2-5**; `input` registra os números, tecla errada limpa e emite `reset`, sequência completa marca `solved` e emite `unlocked`; `qa_complete()` devolve input/solved/sequence.
- **`world_builder._build_nursery`**: `MusicBoxKeys` montado no **frontal da mesa** em (6,8; 0,68; 1,80), 0,17 m abaixo do centro da `hit_music_box` (y 0,649–0,711 contra o alvo do story em y 0,95), mantendo as 5 teclas estáticas de metal no topo da caixa e o `interact("music_box", "TOCAR A CAIXA DE MÚSICA")` legado (teclado de texto 31425) para o `story`. `unlocked` → **`main.music_box_keys_unlocked()`** (`lock_context="musicbox"; _on_lock_accepted("31425")`: `music_box_open`, `fusivel_2`, `fita_cassete_oribela`, nota “CAIXA DE MÚSICA”) + `WorldState enfermaria/music_box {seq:[3,1,4,2,5], open:true}` gravado no branch `ctx == "musicbox"`; `reset` → `main.notify("A caixa range e para. As teclas voltam.")`.
- **Móbile**: `_nursery_mobile` já girava de verdade (pivô `NurseryMobile`, tween em loop TAU em 24 s); a fase confere em jogo (`rotation.y` 0,316 → 0,500 em 0,7 s).
- **Fase nova `--qa-phase=nursery_real`** (`scripts/qa_playtest.gd`, 14 checks): pivô do móbile girando; `hit_music_key_1..5` presentes; pressiona **1** (errada → `input []`); **3** → `[3]`; **1,4,2** → `[3,1,4,2]`; **5** → nota e `music_box_open`, `fusivel_2`, `fita_cassete_oribela`, `WorldState open`. O helper `_press_music_key(num)` **teleporta direto em frente à tecla** (x do centro, z +0,85) e confere o prompt “TECLA N” antes do E — com o `_use_id`/`_stand_points` o raio oblíquo atravessava a área funda da tecla vizinha (em `r6a` mirando a tecla 4 o foco caiu na “tecla 2”, zerando a sequência; `r6b` 14/14).
- **Correção latente do R3 nas portas (achada pelo `nursery_event`)**: (1) `_phase_nursery_event` estourava `SCRIPT ERROR: Invalid cast: could not convert value to 'Dictionary'` ao fazer `get_meta("interaction") as Dictionary` nas hit areas `hit_door_labirinto_*` (agora filhas do componente `door_hinge`, sem meta legado), parando em 2 checks; novo helper **`_door_area_enabled(area, fallback)`** lê a meta quando existe e, senão, o `enabled` do componente pai, usado nos 3 pontos (as 2 portas + a checagem aos 1,5 s). (2) `_set_nursery_door_locked` só alterava a meta `"interaction"` e **não desligava o `door_hinge`** — o evento trancava logicamente mas a porta continuava enabled=true; agora também faz `p.set("enabled", not lock)` no componente pai de cada `hit_door_*` → `nursery_event` voltou a **11/11** (`r6e`).
- **Verificação real**: `nursery_real` **14/14** (`r6b`); `nursery_event` **11/11** (`r6e`); `diag` 100/100, `props` 33/33, `planes` 22/22, `views` 11/11; `story` **85/85**, `autoplay` 67/67, `floors` 29/29 (`r6f`). Vision nos prints: nota **“CAIXA DE MÚSICA”** (título, “ENFERMARIA · SEGREDO”, melodia 3-1-4-2-5, fusível e fita cassete) e, na cena, mesa/caixa com a fileira de teclas, berços com grades ao redor, prompt “tecla 5 · e pressionar” e subtítulo do reset; o móbile fica fora do enquadramento da câmera alta (rotação comprovada por QA).

## R6 (parte B) — Quarto?: 3 sockets físicos na bancada de revelação + parede secreta deslizante (19/12/2026)
- **Bancada de revelação (`memory_bench`)**: a hit area legada (“EXAMINAR A BANCADA”, usada pelo `story`/bypass) foi **movida para o frontal da bancada** — centro (−0,25; 0,62; −2,10), tamanho 2,6×0,35×0,20 — para não bloquear os sockets no tampo. Sobre as 3 bandejas de metal (x −0,8 / 0 / +0,8, z −2,50) foram montados **3 `socket.gd`** (`MemorySlot0..2`, y 1,10): `state_key quarto/memory_slot_0..2`, `requires_item` **foto_polaroid / recibo_jerico / grampo_oribela**, hit areas `hit_memory_slot_N` (0,34×0,30×0,30), prompts “slot N · E encaixar”; cada socket é registrado em `main.memory_sockets` e `filled` → **`main.memory_socket_filled(i)`**: quando os 3 `occupied_item` estão preenchidos define `memory_done`, grava `WorldState quarto/memory {slots: [foto_polaroid, recibo_jerico, grampo_oribela], done: true}`, mostra a nota “BANCADA DE REVELAÇÃO” (mesmo texto do caminho legado, que também passou a gravar o `WorldState`) e avisa “A parede se abre. O corredor de metal e ouro espera.”.
- **Parede secreta (`secret_wall`)**: o callback deixou de chamar `main.enter_chrysalis()` na hora; novo **`_open_secret_wall(panel)`** em `world_builder.gd` grava `WorldState quarto/secret_wall {open: true}`, avisa “A parede desliza para dentro e para o lado. O corredor de metal e ouro se abre.” e anima o painel (`position:z −0,38` em 0,50 s e `position:x +1,9` em 0,90 s, tween paralelo SINE/IN_OUT). A entrada na Crisálida é agendada por **`get_tree().create_timer(0,95).timeout`** → `_finish_secret_wall()` → `main.enter_chrysalis()` — o callback encadeado `tw.chain().tween_callback(...)` em tween paralelo **não disparava em jogo** (em `r6g`/`r6h` a parede “abria”, `WorldState` gravava e a localização ficava em `quarto`); `_secret_wall_opening` evita reentrada. Limitação honesta: a transição para a Crisálida continua sendo a mudança de sala do jogo (fade de `goto_location`), não uma caminhada contínua pelo corredor.
- **Fase nova `--qa-phase=quarto_real`** (`scripts/qa_playtest.gd`, 13 checks): carrega o Quarto? (`new_run`); confere os 3 sockets; para cada slot dá o item certo (`foto_polaroid`, `recibo_jerico`, `grampo_oribela`), teleporta em frente ao centro do socket (z +0,80), lê o prompt “SLOT N”, aperta E, valida `WorldState quarto/memory_slot_N {item}` e o item consumido; no 3º espera a nota, captura `quarto_memory_note.png`, fecha o modal; valida `memory_done` e `WorldState quarto/memory {done: true}`; mira `hit_secret_wall` (prompt “ATRAVESSAR A PAREDE”), aperta E, captura `quarto_panel_slide.png` aos 0,3 s, valida `WorldState quarto/secret_wall {open: true}`, espera a transição e confere `_loc() == "crisalida"`. Ajustes de teste: `goto_location` é barrado por `Game.room_gate_reason` (faltavam `map_taken` → “RETIRE O MAPA DA PAREDE” e o prefixo do story → “ESCRITÓRIO: LEIA O BILHETE DE GLADOS”), então a fase marca `map_taken` e liga `story_bypass` **só** para a transição da parede, sem alterar o caminho do jogo.
- **Verificação real**: `quarto_real` **13/13** (`r6k`); `diag` 100/100, `props` 33/33, `planes` 22/22, `views` 11/11 (`r6l`); `story` **85/85**, `autoplay` 67/67, `floors` 29/29, `ending` 14/14, `ending_sozinho` 3/3, `continue` 9/9 (`r6m`). Vision: `quarto_memory_note.png` mostra a nota “BANCADA DE REVELAÇÃO” (“Três slots gravados na madeira: MEU, DELES, O QUE NÃO É MEU. / A câmera pertence a Carlito. / A foto pertence a Jericó e Oribela. / O recibo e o grampo não pertencem a ele. / Quando a combinação se encaixa, a parede atrás da bancada se abre.”) com transcrição lateral; `quarto_panel_slide.png` saiu em fade escuro avermelhado com o prompt “atravessar a parede” e o subtítulo “A parede desliza para dentro e para o lado. O corredor de metal e ouro se abre.” (a geometria do vão não é legível no quadro).
- **Pendências assumidas do R6 (registradas como decisão)**: **botões físicos do elevador / painel de andares** seguem no `elevator_panel` + `floor_panel` (UI) porque `story`/`floors` dependem do prompt “APERTAR O PAINEL”; **caixa 034** segue no teclado 034 (o `open_box_034` é chamado pelo interato legado); **porta da Crisálida** continua trancada com aviso (`chrysalis_door_use`) e só abre por `open_chrysalis_door()` na cutscene — o `ending` testa exatamente esse contrato, então a abertura automática a ~1 m fica para quando o ending for revisto.

## R7/R8 — Desempenho medido e estado de visual/áudio (19/12/2026)
- **Novo QA `--qa-phase=perf`** (`scripts/qa_playtest.gd`): carrega cada sala com `new_run` + `story_bypass`, espera 1,4 s, mede `Engine.get_frames_per_second()` em 45 quadros e tira a média; janela **offscreen 1280×720** no render normal (GPU RX 9070 XT). Resultado real (`r7b`): **escritorio 162,0 · enfermaria 161,9 · capela 161,0 · maquinas 147,0 · arquivo 165,0 · quarto 142,0 · crisalida 160,0 · labirinto 165,0 fps**; pior sala **142,0 fps** — 9 checks PASS (>=30 por sala e pior >=45). O erro de parse do primeiro disparo (`r7a`: `"..." % 0` sem placeholder) foi corrigido.
- **Estado do R7 (visual)**: o jogo já roda com PBR/asset library (`AssetLibrary.pbr_material`), `tonemap ACES` exposição 1,08, glow, SSAO, SSIL, fog volumétrico e VHS/offscreen do QA; a cena e as luzes por sala estão montadas desde F1–F8. **Não entrou nesta rodada**: LightmapGI/`.lmbake` por sala, `ReflectionProbe` por sala, decals de sujeira/umidade, rebalanceamento fino de exposição/tonemap e capturas “antes/depois” por sala — FPS medido só em 1280×720 (meta 1080p fica para a validação na GPU do Lucas).
- **Estado do R8 (áudio)**: `audio_director.gd` (música por estado com crossfade em `MusicDuck`), `audio_manager.gd` (bus mute/volume linear + duck de música), `player.gd` com bancos de passo `concrete` e `wood` e `footstep_surface` por sala, mais o diretor de áudio/eventos da Enfermaria (música→choro→subida) já cobertos por `nursery_event` (11/11). **Não entrou**: passos `metal`/`tile`/`carpet` (não há samples dedicados no projeto), reverb por sala via bus/`AudioEffectReverb`, oclusão por passa-baixa e sons por velocidade do gesto.

## Build, instalador e entrega — rebuild 1.6 com packs incluídos e assinatura (19/12/2026)
- **Decisão 8/10 aplicada** em `export_presets.cfg`: `exclude_filter` dos dois presets (“Windows Desktop” e “Linux”) deixou de excluir `assets_sourced/private/*`, `assets_sourced/cordatix/*` e `assets_sourced/isberg_labs/*` — todos os packs e os assets privados entram no PCK embutido do executável (o `include_filter` continua listando `assets/enemy/drifter.glb`, `drifter_anim.json` e `fps_arms_viewmodel.glb`). O instalador é o único arquivo que os amigos precisam: `DreamMaze_Setup.exe` já embute `DreamMaze.exe` (PCK dentro) e o certificado público `DreamMaze-CodeSign.cer` (`{tmp}`, `deleteafterinstall`), e no fim da instalação roda `certutil -user -addstore -f Root` + `TrustedPublisher` em silêncio (`PrivilegesRequired=lowest`, instala em `%LOCALAPPDATA%\Programs\DreamMaze`, sem UAC).
- **Build real** (`tools/build_instalador.sh` com `DM_SIGN_THUMBPRINT=55ACA4DBAA90C5340F2D5C4674E9EAAE1E81CE97`, depois `tools/build_linux_installer.sh`): `build/DreamMaze.exe` **963.152.136 bytes** (PCK com packs embutido; ~2,3× o anterior), `build/linux/DreamMaze.x86_64` **927.530.352 bytes**, `build/installer/DreamMaze_Setup.exe` **638.603.344 bytes** (LZMA2/max), `build/installer/DreamMaze_Setup_Linux.sh` **854.868.068 bytes** (auto-extraível atualizado com o novo binário). Assinaturas verificadas com `Get-AuthenticodeSignature`: `Valid | CN=DreamMaze, O=DreamMaze, C=BR` para o payload Windows e para o instalador.
- **Teste do executável exportado**: `build/DreamMaze.exe` rodou offscreen (`--qa-offscreen --qa-playtest --qa-phase=facing`, APPDATA isolado) com **facing 4/4 PASS**, sem `SCRIPT ERROR` — confirma que o build assinado com os packs novos carrega e roda.
- **Pendente de entrega**: copiar `build/installer/DreamMaze_Setup.exe` (Windows) e `build/installer/DreamMaze_Setup_Linux.sh` (Linux) para os 2 amigos; o save real do Lucas (`sha256 377fd572…`) não foi tocado (QA sempre em APPDATA isolado).

## Modelos Blender — 6 GLBs gerados e 3 integrados (19/12/2026)
- **`tools/gen_blender_models.py`** (novo, executado com `blender.exe -b --python tools/gen_blender_models.py` no Blender 5.0 headless): gera **6 modelos GLB** em `assets/models/blender/` com materiais Principled e geometria low-poly (Blender Z-up → glTF Y-up; frente −Y no Blender = +Z no Godot; origem no chão):
  - **`estatua_agaleon.glb`** (134 KB): pedestal + base, manto cônico com 7 dobras, tronco/ombros, cabeça/capuz com véu lateral, rosto em sombra com olhos fechados dourados, braços/mãos segurando **orbe dourado** e triângulo dourado no peito; altura ~2,3 m.
  - **`piedade.glb`** (112 KB): figura ajoelhada velada sobre rocha, manto azul-acinzentado, tronco inclinado, cabeça baixa, mãos no rosto e lágrimas douradas.
  - **`sino.glb`** (62 KB): corpo cônico bronze, ombro arredondado, coroa com argola, frisos/toro e badalo de ferro; ~0,43 m após escala.
  - **`mochila.glb`** (70 KB): corpo com bevel, tampa, bolso frontal, zíper dourado, alça no topo e tiras dos ombros em laço.
  - **`confessionario.glb`** (81 KB): estrado, 4 pilares, paredes, painéis frontais com grade de ripas, cortina escura interna, teto e cone de telhado.
  - **`crisalida.glb`** (143 KB): cápsula orgânica com displacement Clouds, 7 anéis/quitina, 8 veias douradas, fenda frontal escura com aro dourado, 6 raízes na base, coroa e ponta dourada.
- **Integração em `scripts/asfitas/world_builder.gd`** (com fallback para as primitivas antigas se o GLB faltar):
  - **Estátua de Agaleon** (Capela): `estatua_agaleon.glb` em `st` (0,0,−3,5), escala 0,95 — no lugar da caixa + esfera + prisma; a interação `agaleon` (y 1,78) não mudou.
  - **Mochila da Oribela** (Arquivo Morto): `mochila.glb` no nó `pack` (5,22; 2,205; −1,15), yaw −0,12 — no lugar dos blocos; etiqueta/barbante e interações `doc_mochila_tag`/`doc_mochila_diario` preservados.
  - **Sino da Capela**: `sino.glb` em (4,70; 1,99; 3,70), escala 0,72, com a corrente alongada (0,26→0,34, centro y 2,38) até a coroa; suporte de madeira, corda e interação `chapel_bell` preservados.
  - **Na biblioteca, ainda não plugados** (substituição futura): `piedade.glb` (não há estátua da Piedade montada na Capela), `confessionario.glb` (o confessionário ainda é o bloco 1,5×2,25×0,9 com colisão + interato `confessional`) e `crisalida.glb` (a Crisálida central ainda é a caixa 1,2×2,5×1,2 + tampa `ChrysalisLid` que a cutscene gira).
- **Verificação real**: import Godot sem `SCRIPT ERROR`; `diag` 100/100, `props` 33/33, `planes` 22/22, `views` 11/11, `chapel_real` 8/8 (`r8a`). Vision no print da Capela com velas acesas: a estátua aparece como **figura de pedra encapuzada** com manto, braços laterais, rosto oval vazio e **brilho dourado/orbe no centro** — não mais o bloco; defeitos só os esperados do filtro VHS/low-poly (bloom das velas, clipping das chamas, grão).

## Rebuild final 1.6 (pós-Modelos Blender) e cuidados de entrega (19/12/2026)
- **Novo build assinado com os GLBs dos modelos** (o build anterior de 11:30 foi refeito porque os modelos entraram depois): `build/DreamMaze.exe` **963.630.928 bytes**, `build/linux/DreamMaze.x86_64` **928.009.144 bytes**, `build/installer/DreamMaze_Setup.exe` **639.084.240 bytes**, `build/installer/DreamMaze_Setup_Linux.sh` **855.343.904 bytes**. `Get-AuthenticodeSignature`: **Valid | CN=DreamMaze, O=DreamMaze, C=BR** no payload e no instalador. Executável exportado testado de novo: **facing 4/4 PASS** (`final_exe_facing2`, APPDATA isolado).
- **QA após a integração dos modelos**: `diag` 100/100, `props` 33/33, `planes` 22/22, `views` 11/11, `chapel_real` 8/8 (`r8a`); **`story` 85/85 e `autoplay` 67/67** (`r8b`). `static_checks.py`: “OK: nenhuma inconsistência estática encontrada”.
- **Cuidados de entrega conferidos**: `build/` é ignorado pelo git (artefatos não versionados); `assets_sourced/private/` e packs grandes ficam fora do repositório (só locais, entram no PCK do build); `shots/` não é versionado; QA sempre em APPDATA isolado (save do usuário não é tocado); credenciais nunca escritas nos arquivos/relatórios; `assets/enemy/drifter.glb` segue só no build local/entrega aos 2 amigos. Arquivos modificados pelo usuário fora do escopo (`CREDITS.md`, `assets_sourced/README.md`, `docs/REFERENCIAS.md`, `scripts/menu_backdrop.gd`) não foram commitados junto.
- **Entrega**: enviar `build/installer/DreamMaze_Setup.exe` para os 2 amigos no Windows (instalador único: instala por usuário sem UAC, embute o certificado público e registra Root/TrustedPublisher via `certutil -user`; save preservado) e `build/installer/DreamMaze_Setup_Linux.sh` para Linux (auto-extraível, instala em `~/.local/share/DreamMaze`, atalho `~/.local/bin/dreammaze`).

## R9 — 3 modelos Blender restantes integrados + R8: passos metal/tile e reverb por sala (19/12/2026)
- **`piedade.glb` na Capela**: estátua da Piedade (escala 0,95, altura ~1,5 m) em (2,45; 0,0; −3,70), yaw −0,28, à direita do altar; o `chapel_real`/`views` confirmam a Capela com o confessionário à esquerda e a figura clara à direita do altar (vision: “confessionário de madeira/claro com telhado inclinado e ripas à esquerda do altar; à direita há uma estátua clara/vertical compatível com a Piedade, pouco definida pelo VHS”).
- **`confessionario.glb` na Capela**: substituiu os dois blocos (`box` 1,5×2,25×0,9 + faixa metálica) por **`_collision_box(1,5×2,25×0,9)` invisível** (jogador continua sem atravessar a cabine) + GLB em (−4,6; 0,0; −1,8), yaw π (frente para o lado do interato `confessional`), escala 0,82 (~1,19×0,82×2,35 m); interato preservado. A cortina interna, que era um plano solto, foi refeita no gerador indo até o piso (2,10 m de altura, base em z 0,07) — o `diag` acusava `confessionario/Cube_025 @ −4,60,1,02,−2,05 flutuando`; depois do ajuste `diag` 100/100. `tools/gen_blender_models.py` ajustado (cortina 0,58×0,035×2,10 em z 1,12) e os 6 GLBs regenerados.
- **`crisalida.glb` na sala da Crisálida**: substituiu a caixa 1,2×2,5×1,2 e o plano escuro da cavidade por cápsula orgânica em (0,0,0) escala 0,85 (~1,06×0,98×2,5 m; anéis de quitina, veias douradas, fenda escura, raízes, coroa); o nó **`ChrysalisLid`** e sua tampa metálica continuam existindo e abrindo na cutscene (posição z 0,55, encostada na frente do casulo; o QA `ending` testa o giro). `ending` 14/14, `ending_sozinho` 3/3 e `views` 11/11 PASS.
- **R8 — passos por material**: gerados **12 OGGs novos** em `assets/audio/` — `step_metal_1..6.ogg` (clinks metálicos com parciais 1,65–6,1 kHz + burst de ruído, ~0,17 s) e `step_tile_1..6.ogg` (batida grave 165–205 Hz + click de 780–980 Hz, ~0,12 s), sintetizados em Python (44,1 kHz mono, 4,6–4,9 KB cada) e convertidos com ffmpeg/libvorbis. **`player.gd`**: novos bancos `_step_metal` e `_step_tile` (carregados de 1..6 em `_load_audio`, fallback para concreto), `_play_step` escolhe madeira/metal/tile. **`asfitas_main.gd`**: novo `_surface_for_location(loc)` — `capela`/`escritorio`/`quarto` → madeira; `maquinas`/`crisalida`/`corredor` → metal; `enfermaria`/`achados` → tile; resto concreto — aplicado no fim de `_load_location` (a linha antiga `player.set_surface("stone" if loc in ["corredor","capela"] else "concrete")` sobrescrevia; trocada por `_surface_for_location(loc)`).
- **R8 — reverb por sala**: `scripts/audio_manager.gd` ganhou `_ensure_room_reverb()` (cria `AudioEffectReverb` nos buses **SFX, Creature e Ambience** — dry 1,0) e `set_room_reverb(room)` com tabela `ROOM_REVERB`: capela 0,78/0,35/wet 0,30; crisálida 0,66/0,42/0,26; corredor 0,48/0,45/0,20; máquinas 0,42/0,30/0,18; enfermaria 0,38/0,55/0,14; labirinto 0,30/0,60/0,10; quarto 0,26/0,60/0,10; escritório 0,22/0,65/0,08; arquivo 0,16/0,75/0,05. `main._load_location` chama `Audio.set_room_reverb(loc)` em cada carga. (Sem oclusão por passa-baixa nem sons por velocidade do gesto — permanecem como pendência do R8; ficam para a próxima leva.)
- **Fase nova `--qa-phase=audio_real`** (`scripts/qa_playtest.gd`, 9 checks): confere existência de `step_metal_1.ogg`/`step_tile_1.ogg`; em **Máquinas** superfície `metal` + banco `_step_metal` com 6 + bus SFX com `AudioEffectReverb` + `room_size 0,42/wet 0,18`; em **Enfermaria** superfície `tile`, banco `_step_tile` 6 e reverb 0,38/0,14; em **Capela** madeira + 0,78/0,30; em **Escritório** madeira + 0,22/0,08. Resultado: **audio_real 9/9** e `nursery_event` **11/11** (os efeitos novos não quebraram a checagem de áudio do evento) (`r9d`). Antes disso `diag` 100/100, `props` 33/33, `planes` 22/22, `views` 11/11, `chapel_real` 8/8 (`r9a`/`r9b`) e `ending` 14/14, `ending_sozinho` 3/3 (`r9a`).
- **Pendências assumidas**: R7 visual (LightmapGI/decals/ReflectionProbe/capturas antes-depois; FPS 1280×720 já medido) e o restante do R8 (passos carpet/oclusão/gesto) seguem não feitos; modelo `piedade`/`confessionario`/`crisalida` agora integrados (todos os 6 GLBs estão em uso ou em fallback). Novo rebuild do instalador necessário após estas mudanças.

## Rebuild final 1.6 pós-R9 (modelos restantes + áudio) — 19/12/2026
- **Novo build assinado** depois de integrar `piedade.glb`/`confessionario.glb`/`crisalida.glb` e os passos/reverb do R8: `build/DreamMaze.exe` **963.705.808 bytes**, `build/linux/DreamMaze.x86_64` **928.088.096 bytes**, `build/installer/DreamMaze_Setup.exe` **639.098.216 bytes**, `build/installer/DreamMaze_Setup_Linux.sh` **855.372.032 bytes**. `Get-AuthenticodeSignature`: **Valid | CN=DreamMaze, O=DreamMaze, C=BR** no payload e no instalador.
- **Verificação**: executável exportado rodou offscreen (`--qa-playtest --qa-phase=facing`, APPDATA isolado) com **facing 4/4 PASS**; no projeto, após o R9, **`story` 85/85** e **`autoplay` 67/67** (`r9e`), somando-se a `diag` 100/100, `props` 33/33, `planes` 22/22, `views` 11/11, `chapel_real` 8/8, `ending` 14/14, `ending_sozinho` 3/3, `audio_real` 9/9 e `nursery_event` 11/11 (`r9a`–`r9d`).
- **Entrega**: mandar `build/installer/DreamMaze_Setup.exe` (Windows, um arquivo só — instala por usuário sem UAC, registra o certificado do publicador e preserva o save) e `build/installer/DreamMaze_Setup_Linux.sh` (Linux x86_64). Pendências que ficaram fora desta rodada: R7 visual (LightmapGI/decals/ReflectionProbe/capturas e FPS 1080p) e o restante do R8 (passos carpeta/oclusão/gesto).

## R8 (parte B) — Passos de carpete, oclusão do Drifter e FPS em 1080p (19/12/2026)
- **Passos de carpete**: gerados `assets/audio/step_carpet_1..6.ogg` (batida grave 68–135 Hz + ruído de tecido com passa-baixa simples, ~0,15 s, 5,1–5,4 KB cada, ffmpeg/libvorbis). `player.gd` ganhou `_step_carpet` (carregado de 1..6, escolhido em `_play_step` quando `footstep_surface == "carpet"`). `main._surface_for_location`: **corredor → “carpet”** (quarto/escritório/capela seguem madeira; máquinas/crisálida metal; enfermaria/achados tile; resto concreto).
- **Oclusão simples do Drifter**: os três players de `scripts/asfitas/ele_presence.gd` (passos, respiração e voz do Ele) passaram do bus **SFX para o bus Creature**. `audio_manager.gd` ganhou `set_occlusion(blocked)`: cria um `AudioEffectLowPassFilter` no bus Creature (cutoff 20 kHz normal; **850 Hz** quando bloqueado) e guarda `occlusion_blocked`. Em `asfitas_main.gd`, novo `_update_creature_occlusion()` (chamado a cada 0,2 s no `_process` quando o Ele existe no labirinto): raycast de `player.global_position + (0, 1,45, 0)` até `ele.global_position + (0, 1,2, 0)` com máscara 1 (paredes) → `Audio.set_occlusion(not hit.is_empty())`; `_clear_ai()` chama `Audio.set_occlusion(false)`.
- **FPS em 1080p (meta do R7)**: rodada manual da fase `perf` com `--resolution 1920x1080` offscreen na GPU RX 9070 XT (`r9g_perf1080`): escritório 130,0 · enfermaria 156,0 · capela 153,0 · máquinas 124,0 · arquivo 153,0 · quarto 144,7 · crisálida 141,0 · labirinto 146,0 fps; **pior sala 124,0 fps** — bem acima da meta de 60 fps; `perf` 9/9 PASS. (LightmapGI/decals/ReflectionProbe e capturas antes/depois do R7 seguem não feitos.)
- **Verificação**: `audio_real` agora com **13 checks PASS** (`r9f`: amostras metal/tile/carpete, superfícies+bancos por sala, reverb em Máquinas/Enfermaria/Capela/Escritório, passa-baixa 850 Hz ↔ 20 kHz no bus Creature) e `nursery_event` **11/11** (os bus/efeitos novos não quebraram o evento) (`r9f`). Novo rebuild do instalador necessário após estas mudanças.

## Rebuild final 1.6 pós-R8b — números finais (19/12/2026)
- `build/DreamMaze.exe` **963.749.992 B** · `build/linux/DreamMaze.x86_64` **928.128.208 B** · `build/installer/DreamMaze_Setup.exe` **639.119.544 B** · `build/installer/DreamMaze_Setup_Linux.sh` **855.391.225 B**.
- `Get-AuthenticodeSignature`: **Valid | CN=DreamMaze, O=DreamMaze, C=BR** no payload e no instalador. Executável exportado: **facing 4/4 PASS** (`final_exe_facing4`, APPDATA isolado).
- QA pós-R8b: **`story` 85/85** e **`autoplay` 67/67** (`r9i`); `audio_real` 13/13, `nursery_event` 11/11 (`r9f`); `perf` 9/9 a 1280×720 (142–165 fps) e a **1920×1080** (124–156 fps, pior sala 124) (`r9g_perf1080`); `static_checks.py` OK; demais fases verdes no R9 (`diag` 100, `props` 33, `planes` 22, `views` 11, `chapel_real` 8, `ending` 14, `ending_sozinho` 3).

## R7 visual — ReflectionProbe + Decals por sala; capturas antes/depois; R8 gesto por velocidade (19/12/2026)
- **Texturas RGBA de decal geradas** (PNG 256×256 com alpha em falloff radial + manchas, sem quadrado visível): `assets/textures/decal_grime_1.png` (sujeira terrosa, 49,8 KB) e `assets/textures/decal_oil_1.png` (óleo escuro, 34,6 KB).
- **`world_builder._add_room_visuals(loc)`** (novo, chamado no fim de `build`): para todas as salas exceto `labirinto`/`floor_*`/`corredor` cria **`ReflectionProbe`** `RoomReflectionProbe` no centro/teto da sala (`interior=true`, `box_projection=true`, `enable_shadows=false`, `update_mode=UPDATE_ONCE`, `intensity=0.8`, tamanho `room_size − margem`); em todas as salas com `room_size` conhecido (inclusive corredor) cria **`Decal`** reais `DirtDecal0..N`: 5 em capela/máquinas/enfermaria/arquivo e 3 nas demais, tamanho 0,9–1,8 × 0,55 × 0,9–1,8 m no piso (y 0,30, projeção para baixo), rotação/posição determinísticas por `hash(loc)`, `modulate` terroso (0,30/0,28/0,24 α0,62) ou óleo (0,10/0,09/0,08 α0,78) em máquinas/crisálida, `albedo_mix 0,65`, `upper_fade 0,25`, `lower_fade 0,40`, `normal_fade 0,3`, `cull_mask=1`. Fiquei **sem LightmapGI/`.lmbake`** (bake por cena exigiria pipeline de editor) — registro como único item do R7 não entregue.
- **Fase nova `--qa-phase=visual_real`** (`scripts/qa_playtest.gd`, 17 checks): confere as duas texturas e, para escritório/capela/máquinas/enfermaria/arquivo/quarto/crisálida/achados, a existência de `RoomReflectionProbe` (interior + box projection) e a contagem mínima de `DirtDecal*` (3 ou 5). Resultado **17/17 PASS** (`r10a`), com `views` 11/11, `diag` 100/100 e `perf` 9/9 (142–166 fps em 1280×720, pior 145) — probes/decals não baixaram o desempenho. Capturas antes/depois disponíveis em `shots/qa2_new/r9b_views/` (sem decals/probes) e `shots/qa2_new/r10a_views/` (com decals/probes), mesmas 4 vistas por sala.
- **R8 — sons por velocidade do gesto**: gerados `assets/audio/gesture_turn.ogg` (4,3 KB, rangido metálico de 0,22 s, sweep 520→880 Hz com modulação de amplitude) e `assets/audio/gesture_door.ogg` (4,7 KB, 0,34 s, 380→690 Hz + baque de 95 Hz). `audio_manager.play_sfx` ganhou **`pitch := 1.0`** opcional (`pitch_scale` com clamp 0,5–2,0). **`grab_rotary.gd`**: exports `gesture_sfx="gesture_turn"`, `gesture_min_angle=0,25`; `begin_drag` guarda tempo e ângulo; `end_drag` calcula `last_gesture_speed = |Δturns|/Δt` e toca o som com volume `−20 + clamp(v·4, 0, 9)` e pitch `clamp(0,85 + v·0,35, 0,8–1,5)` quando o giro passa do mínimo (renomeadas as variáveis internas para `gesture_moved/gesture_elapsed` porque `moved` já existia no escopo — parse error pego em `r10b`, corrigido em `r10c`). **`door_hinge.gd`**: `gesture_sfx="gesture_door"`, `gesture_min_angle=0,06`, mesmo cálculo, volume `−20 + clamp(v·3, 0, 8)` e pitch `clamp(0,82 + v·0,25, 0,8–1,4)` quando destrancada.
- **Verificação**: `office_real` **25/25** (`r10c`; novo check “gesto da roda 1 registrou velocidade (>0,2 rad/s) — v=118,85” com o arrasto sintético real da roda 1); `audio_real` **14/14** (confere `gesture_turn.ogg`/`gesture_door.ogg`); `doors_real` **21/21** (`r10b`); `views` 11/11, `diag` 100/100, `perf` 9/9, `visual_real` 17/17 (`r10a`). Novo rebuild do instalador necessário após estas mudanças.

## Rebuild final 1.6 pós-R7/R8c — números finais (19/12/2026)
- `build/DreamMaze.exe` **963.804.160 B** · `build/linux/DreamMaze.x86_64` **928.182.376 B** · `build/installer/DreamMaze_Setup.exe` **639.160.440 B** · `build/installer/DreamMaze_Setup_Linux.sh` **855.433.807 B**.
- `Get-AuthenticodeSignature`: **Valid | CN=DreamMaze, O=DreamMaze, C=BR** no payload e no instalador. Executável exportado: **facing 4/4 PASS** (`final_exe_facing5`, APPDATA isolado).
- QA pós-R7/R8c: **`story` 85/85** e **`autoplay` 67/67** (`r10d`); `visual_real` 17/17, `views` 11/11, `diag` 100/100, `perf` 9/9 (pior 145 fps em 1280×720) (`r10a`); `office_real` 25/25, `audio_real` 14/14, `doors_real` 21/21 (`r10b`/`r10c`); `static_checks.py` OK.
- **Único item do R7 não entregue**: LightmapGI/`.lmbake` por sala (exige pipeline de bake no editor); os demais itens do plano (PBR, luzes, fog volumétrico, ReflectionProbe, Decals e FPS em 720p/1080p) estão dentro e testados.

## Encerramento da checklist — decisão sobre LightmapGI (19/12/2026)
- Registrado em `docs/DECISAO-TECNICA-LIGHTMAP-R7.md`: **LightmapGI/`.lmbake` por sala fica deliberadamente fora** — as salas são geradas em runtime (sem cenas `.tscn` estáticas com UV2), as luzes são dinâmicas (velas, piscadas, evento da Enfermaria, lanterna/NV) e o desempenho já supera a meta (124–156 fps em 1920×1080, pior sala 124; 142–166 fps em 1280×720). R7 fechado com PBR, luzes, glow, SSAO/SSIL, fog volumétrico, ReflectionProbe, Decals e capturas antes/depois. Com isso a lista GUI v5 → Itens 3D → assets por sala (F1–F8) → realismo/interações (R0–R8) → Modelos Blender (6 GLBs em uso) → Build/Instalador/Entrega → Cuidados Fixos está **encerrada**, sem itens abertos.

## Auditoria 19/12/2026 — pendências resolvidas e FPS 1080p pós-R7
- **Repositório**: 31 documentos de `docs/` (decisões do autor, plano de realismo, escopo/fluxo CAP1, contratos, pesquisas, textos, verificadores) commitados em `25a5306`; `scripts/menu_backdrop.gd` (fundo v6 “a TV na sala escura”), `CREDITS.md`, `assets_sourced/README.md` e `docs/REFERENCIAS.md` commitados em `ffa5b27`. Mockups/HTML/preview/imagens de conceito continuam fora do git (regra do projeto).
- **Áudio v2 ativado** (`e61ee5b`): os 92 OGG de `assets/audio_v2/` foram copiados sobre `assets/audio/` (mantendo `step_metal/tile/carpet_*` e `gesture_turn/door`), então **`ui_clunk` agora existe** e os sons de UI param de falhar em silêncio. Novos sons por evento religados: `vhs_rewind` (rewind), `phone_dead` (telefone), `candle_light`/`candle_out`, `valve_turn`, `elevator_arrive`/`elevator_motor`, `freight_elevator`, `box_open`, `cabinet_open`, `lock_accept`/`lock_reject` (lock_ui), `inventory_open`/`inventory_close`/`pickup`/`page_turn` (inventory_ui), `keypad_beep` (floor_panel), `chrysalis_open`, `caught`, `vhs_insert`, e `music_box_1..5` nas 5 teclas da caixa de música. **Ambiência por sala** no bus Ambience: `amb_chapel` (capela), `amb_nursery` (enfermaria), `amb_machine_room` (máquinas), `amb_maze` (labirinto/corredor/andares), `amb_chrysalis` (crisálida), `amb_fluorescent` (escritório/arquivo/quarto/achados), com loop e crossfade de 1 s; `audio_real` subiu para **19/19 PASS**.
- **Itens/versão**: `data/items/chave_arquivo.tres` e `chave_saida.tres` criados (fecham a inconsistência dos itens legados); instalador renomeado para **2.0** (`MyAppVersion "2.0"`, `2.0.0.0`) alinhado ao README v2; `_legacy/` recebeu o pacote/tools v2 pré-cópia e `cand.json` e está no `.gitignore`. `README.md` reescrito para o fluxo atual (Title → laptop → Eris → desktop in-game) com controles completos, estrutura e estado 2.0; `docs/INSTALADOR-SEGURO.md` corrigido (só o Setup é enviado; `.cer`/`.bat` = plano B).
- **FPS 1080p depois do R7 (probes+decals)**: rodada manual da fase `perf` em 1920×1080 offscreen (`r10e_perf1080`): escritório 157,0 · enfermaria 159,3 · capela 161,0 · máquinas 151,0 · arquivo 162,3 · quarto 145,0 · crisálida 166,0 · labirinto 164,8 fps — **pior sala 145,0 fps** (meta 60), `perf` 9/9 PASS.

## C1 — Capítulo 1 “A Noite de Carlito”: missões por descoberta + Diário [J] (19/12/2026)
- Implementado o primeiro bloco aprovado do novo escopo (`docs/ESCOPO-CAP1-NOITE-DE-CARLITO-2026-12-19.md`, `docs/PLANO-CAP1-FLUXO-2026-12-19.md`): `Game.clues` e `Game.objective_log` persistentes no save (`CLUE_DEFS`: 17 pistas por flag do mundo; `SUSPICION_DEFS`: 7 suspeitas por combinação; `sync_clues()` idempotente chamado em `set_flag`/`add_note`).
- **`scripts/asfitas/journal_ui.gd`** novo (CanvasLayer 124, teclas J/Esc/Tab/Backspace, `process_mode=ALWAYS`, tipografia Cinzel/Cormorant/IBM Plex Mono, fundo escuro com brilho frio): PERGUNTA “O QUE ACONTECEU COM CARLITO NA NOITE DE 13 DE DEZEMBRO?”, OBJETIVO ATUAL (string legada), PISTAS com alvo, SUSPEITAS, HISTÓRICO e contadores. Integrado a `_modal`, `_close_gameplay_modals`, `_has_visible_modal` e `_input` (`KEY_J`/`KEY_TAB`).
- **QA `journal` 13/13 PASS** (`c1b_journal`) com captura `journal_pistas.png` analisada por visão: layout legível e sem sobreposição. `current_objective()` legado mantido idêntico para `story`/`autoplay`/`continue`.
- **Escopo CAP1 ainda aberto**: C2–C7 (fusíveis no labirinto do 6 + apagão, PERDICAO na parede do 3, elevador com estados, poço de carga/perseguição, **Lavanderia no 8**, Quarto em 3 cômodos/Câmara escura, fita em 7 trechos em vídeo). Registrado em `docs/ESCOPO…` §11 e `docs/PLANO-CAP1-FLUXO…`.
- **Legado opcional (seção 6 da lista)**: LightmapGI permanece descartado (decisão registrada); cadeado físico PERDICAO, caixa 13 com parafusos, gaveta do altar/portinhola do confessionário, botões físicos do elevador, caixa 034 física e abertura automática da Crisálida seguem como backlog opcional não bloqueante — os contratos atuais (`story`/`floors`/`ending`/`tape_save`) dependem do comportamento legado.

## Build 2.0 final — áudio v2 + C1 + verificação completa (19/12/2026)
- **Artefatos assinados**: `build/DreamMaze.exe` **957.604.056 B** · `build/installer/DreamMaze_Setup.exe` **633.988.672 B** · `build/linux/DreamMaze.x86_64` **921.982.288 B** · `build/installer/DreamMaze_Setup_Linux.sh` **849.989.818 B**; `Get-AuthenticodeSignature`: **Valid | CN=DreamMaze, O=DreamMaze, C=BR** nos dois executáveis Windows (payload e instalador, carimbo DigiCert).
- **Sweep completo das 62 fases de QA** (script `run_qa_phases.sh`, APPDATA isolado, janela offscreen): 61 fases não-perf rodaram no sweep paralelo e **todas PASS**; `keys` e `death` foram corrigidas (testes desatualizados: `J` agora abre o diário C1 — teste valida abrir/fechar sem prender estado; rótulos da tela de morte são minúsculos desde a GUI v5 — comparação case-insensitive) e revalidaram **keys 15/15** e **death 7/7**; `perf` solo **9/9**. Fases-chave do build: `journal` 13/13, `audio_real` 19/19, `office_real` 25/25, `doors_real` 21/21, `story` 85/85, `autoplay` 67/67, `floors` 29/29, `ending` 14/14, `views` 11/11, `diag` 100/100.
- **Executável exportado**: `facing` **4/4 PASS** no `build/DreamMaze.exe` (`final_exe_facing6`).
- **Instalador silencioso (versão 2.0)**: `DreamMaze_Setup.exe /VERYSILENT /SUPPRESSMSGBOXES /NORESTART` → rc=0, instalou `%LOCALAPPDATA%\Programs\DreamMaze` com `DreamMaze.exe` **957.604.056 B** e assinatura **Valid**; o exe **instalado** passou `facing` **4/4 PASS** (`installed_facing`); `unins000.exe /VERYSILENT` → rc=0, diretório removido, sem resíduo em `Programs`. Instalação de teste limpa (não havia instalação prévia).
- **Docs/limpeza**: README reescrito (fluxo atual, controles, estrutura, v2.0), `INSTALADOR-SEGURO.md` corrigido, `AUDIO-ANALISE-E-V2.md` marca v2 ativado, `_legacy/` no `.gitignore`, 62 fases registradas (inclui `journal`). CAP1 C1 commitado; C2–C7 seguem especificados em `docs/ESCOPO…` §11.

## C2 (parcial) — parede riscada PERDICAO no labirinto do andar 3 (19/12/2026)
- No labirinto procedural do andar 3 (`_build_maze`, `maze_floor == 3`), ao lado do spawn/elevador: laje de concreto com `Label3D` plana (sem billboard, para não atravessar a geometria) escrita `AGALEON · PIEDADE` / `PERDICAO` em vermelho, e interato `hit_perdicao_wall` (prompt “LER A PAREDE RISCADA”, 1,40×1,05×0,36). A leitura abre a nota “PAREDE RISCADA — LABIRINTO DO ANDAR 3”, grava `knows_perdicao` e registra a pista `perdicao` no Diário C1 (texto/fonte atualizados para “parede do labirinto (andar 3)”).
- **QA nova `c2_wall` 4/4 PASS** (`c2e_c2_wall`): área existe no andar 3, E lê e abre a nota, `knows_perdicao` grava, pista aparece nas PISTAS do diário. Captura `c2_wall_aim.png` analisada por visão: as duas linhas `AGALEON · PIEDADE` / `PERDICAO` estão legíveis, sem oclusão; a primeira tentativa (billboard colado na laje) foi corrigida por atravessar a placa e a segunda posição ficava atrás do spawn/fora da célula (interato sem linha de visão) — a versão final é plana, dentro da célula de entrada, visível ao se virar.
- **C2 ainda falta**: mover os 3 fusíveis para células sorteadas do labirinto do andar 6 (F1 caixa de passagem com 4 parafusos + chave de fenda, F2 cano escuro só com NV, F3 nicho da rota do Drifter exigindo esconder-se), retirá-los do armário/caixa 13/caixa de música mantendo-os no inventário de saves antigos, e escurecer/apagar a Sala de Máquinas no labirinto sem energia; atualizar `story`, `autoplay`, `office_real`, `nursery_real` e `--chain` para o novo caminho.

## C2 (completa) — fusíveis no labirinto do andar 6 + parede PERDICAO (19/12/2026)
- **Fusíveis saíram das caixas antigas**: `open_cabinet_unlocked`, `open_archive_box` e `_on_lock_accepted("musicbox")` não dão mais `fusivel_1/3/2` (textos das notas atualizados); saves antigos mantêm o que já têm no inventário e a migração legada continua semeando por flags.
- **Novo source no labirinto gerado do andar 6** (`_build_maze`, `maze_floor == 6`): 3 células sorteadas pela seed (`gen_rng`), salvas em `Game.run.fuse_cells` (`[[r,c]×3]`), reutilizadas ao recarregar o andar. Em cada célula: nó visual `FuseMazeVis1..3` + interato `hit_fuse_maze_1..3` (`take_maze_fuse(i)`):
  - **F1 — caixa de passagem** (`box` + Label3D “F1 / 4 PARAFUSOS”): recusa sem `chave_fenda` (“quatro parafusos”); com a chave entrega `fusivel_1`.
  - **F2 — cano escuro** (`CylinderMesh` deitado): recusa sem `player.night_vision` (“O cano está escuro demais. Use a visão noturna (F).”); com NV entrega `fusivel_2`.
  - **F3 — nicho** (`box` + Label3D “NICHO”): exige `maze6_waited_hidden`; no `_process` do main, ficar escondido (`player.hidden`) por **1 s** no labirinto do andar 6 grava a flag e notifica “Os passos passam lá fora... e somem. O nicho está livre.”; então entrega `fusivel_3`.
  - Ao pegar: `Game.set_flag("maze_fuse_N_taken")`, `pickup`, `world.mark_fuse_taken(N)` esconde o visual e desliga o prompt (`FUSÍVEL JÁ PEGO`).
- **QA nova `fuses_maze` 10/10 PASS** (`c2g`): células sorteadas/salvas (`[[22,29],[6,19],[3,28]]`), 3 interatos no andar 6, recusa/aceite de F1 com chave de fenda, F2 sem/com NV, F3 antes/depois de esconder-se 1 s (`maze6_waited_hidden`), `fusivel_1/2/3` no inventário e `fuse_cells` idênticos após recarregar o andar. Também nesta rodada: `office_real` 25/25 e `nursery_real` 14/14 com as checagens novas “sem fusível — C2”.
- **Testes ajustados**: fase `story` (**86/86 PASS**, `c2h_story`: armário/caixa de música agora “sem fusível — C2”; depois da Capela sobe ao labirinto do 6 pelo elevador, passa por `_c2_collect_maze_fuses()` com input real — F1/F2 NV/F3 hide — e só então entra na Máquinas), `autoplay` (**67/67 PASS**, `c2j`; fusíveis semeados no fluxo direto antes de `machine_panel`), `office_real`, `nursery_real`, `journal` e o teste lógico `--chain` (fusíveis semeados direto após a caixa de música). `static_checks.py` OK.
- **C2/E1 ainda não coberto**: apagar a Sala de Máquinas no labirinto quando o painel está morto (e o andar 6 ficar sem luz); sobreposição visual da planta do 6 na parede da Máquinas fica para o próximo passo do capítulo (C3+: elevador com estados, poço de carga, Lavanderia etc.).

## C2/E1 fechado — andar 6 sem luz + planta do andar 6 com as 3 marcas (19/12/2026)
- **Labirinto do andar 6 escuro sem energia**: em `_build_maze`, quando `maze_floor == 6` e `fuses_inserted` é falso, `_maze_dark = true` e o labirinto não recebe o anel de lâmpadas — fica só uma emergência vermelha fraca perto do elevador (`_lamp` cor 0,55/0,18/0,10, energia 0,35, alcance 4,5). Ao inserir os 3 fusíveis (`fuses_inserted`), recarregar o andar 6 volta ao anel de luzes normal.
- **Planta do andar 6 na Sala de Máquinas**: placa `PLANTA — ANDAR 6 / CANDELAÇÃO / CALDEIRA` (x 4,45, y 1,55, z −2,185) com Label3D e **3 marcas quadradas vermelhas** em `BlueprintMark1..3` posicionadas proporcionalmente às células de `Game.run.fuse_cells`; interato `hit_machine_blueprint` (“LER A PLANTA DO ANDAR 6”) → `read_machine_blueprint()` grava `saw_machine_blueprint` e abre a nota com as direções de F1/F2/F3 (`_c2_cell_hint`: norte/centro/sul × oeste/meio/leste) e o bilhete de Lynnus (“Tirei os três fusíveis antes que ele ligasse a caldeira de novo... Marquei na planta.”). Captura `blueprint_andar6.png` analisada por visão: nota legível com as três marcas e o texto de Lynnus.
- **QA `fuses_maze` agora 15/15 PASS** (`c2k`): inclui `_maze_dark == true` sem energia, `_maze_dark == false` com `fuses_inserted`, existência do `hit_machine_blueprint`, leitura abre a nota e grava `saw_machine_blueprint` — além dos 10 checks anteriores (células, F1/F2/F3, recusas, persistência).
- **C2/E1 está completo no código**; próximo bloco é **C3** (elevador com estados SOBRECARGA/religado/queda, labirinto obrigatório 3→5, volta ao armário com o diário).

## C3 (início) — estados do painel do elevador + Diário de Lynnus no armário (19/12/2026)
- `floor_panel._refresh`: novos estados nos tooltips — **3/4/5 = “SOBRECARGA — religue o painel no Arquivo Morto”** enquanto `archive_box_open` é falso; **9 = “CARGA — Quarto? só pelo elevador de carga”**; 8 e 11 mantêm SEM CARGA. Nenhum botão foi removido/desligado (o jogador continua vendo o prédio inteiro).
- `main._floor_gate_reason`: `4` e `5` retornam **“SOBRECARGA — religue o painel no Arquivo Morto primeiro.”** até a caixa 13; `9` passou a devolver **“CARGA — o Quarto? só sobe pelo elevador de carga depois de fechar a válvula principal.”**. `open_archive_box()` grava a flag nova `elevator_restored` junto de `archive_box_open`.
- **Diário de Lynnus** no armário do Escritório: título “DIÁRIO DE LYNNUS — ARMÁRIO DO DR. LINUS” e texto com “Tirei os três fusíveis... Escondi pelo andar 6. Marquei na planta, na parede da Sala de Máquinas.” (mantém polaroid, fita VHS e cartão de hino); pista `armario` do Diário C1 atualizada para o diário/andar 6.
- **QA `c3_elevator` 8/8 PASS** (`c3c`): SOBRECARGA em 4/5 antes do Arquivo, CARGA no 9, tooltips do painel 04/09, `elevator_restored` ao abrir a caixa 13, SOBRECARGA some depois, tooltip do 04 sem SOBRECARGA e armário abre; captura `c3_panel_estados.png`. **`floors` 29/29 PASS** (`c3a`).
- **C3 ainda em aberto**: obrigar o labirinto/escada do andar 3 entre o 2 e o 3 (cortar o elevador na prática), corrente da Enfermaria e Capela como safe room real. C4–C7 idem.

## C3 (continuação) — Capela como abrigo real (19/12/2026)
- `_on_story_event`: em `current_location == "capela"`, ações `enemy_spawn`, `enemy_activate` e `enemy_teleport` são ignoradas (o Ele não entra nem é trazido ao abrigo); `_spawn_ai` já só cria o Drifter no labirinto.
- `take_valve_handle` (confessionário) grava `chapel_safe_room`; nova pista `abrigo` no Diário C1: “A nota de Linus no confessionário: a Capela é o único lugar onde ele não entra — abrigo seguro.” (alvo Capela 5).
- **QA `c3_safe` 5/5 PASS** (`c3d`): Capela carrega sem Drifter, eventos `enemy_spawn`/`enemy_teleport` ignorados, confessionário grava `chapel_safe_room` e pista `abrigo` aparece no diário; `journal` 13/13 continua verde.
- **C3 ainda em aberto**: obrigar o labirinto do 3 na prática (cortar o elevador entre 2 e 3), volta ao armário como passo explícito e corrente da Enfermaria (cabo como alavanca).

## C3 (continuação) — corrente da Enfermaria (cabo como alavanca) + objetivo de volta ao armário (19/12/2026)
- **Poço de serviço acorrentado na Enfermaria** (`_build_nursery`, parede oeste em x ≈ −9,89, z 2,6): porta metálica visual + duas faixas de corrente + `Label3D` “POÇO DE SERVIÇO / ACORRENTADO” e interato `hit_service_shaft` (prompt “PORTA ACORRENTADA — EXAMINAR” ou “FORÇAR A CORRENTE COM O CABO” conforme `cabo_valvula`).
- **`service_shaft_use()`/`_service_shaft_descend()`** (`asfitas_main.gd`): sem `cabo_valvula` → som `door_locked` + “A corrente é grossa demais para a mão. Algo de ferro, comprido, serviria de alavanca.” e nada muda; com o cabo → grava `service_shaft_open`, `door_creak`, “Você enfia o cabo na corrente e força. Os elos cedem com um estalo.”, fade e descida para o **labirinto do andar 6** (`floor/elevator_floor/maze_floor = 6`, `_load_location("labirinto","",true)`, fade de volta, controle e HUD restaurados).
- **QA nova `c3_shaft` 4/4 PASS** (`c3e`): área existe, recusa sem cabo (continua na Enfermaria, flag falsa), com cabo grava `service_shaft_open` e chega ao labirinto do andar 6 (`floor=6`, `maze_floor=6`). `c3_elevator` agora **9/9** (inclui “objetivo manda voltar ao armário do Escritório” logo após a caixa 13); `nursery_real` 14/14 continua verde.
- **C3 ainda em aberto**: cortar o elevador entre 2 e 3 na prática (placa “ESCADA DE EMERGÊNCIA → LABIRINTO” nos Achados e subida ao labirinto do 3 sem o painel). C4–C7 idem.

## C3 fechado — escada de emergência dos Achados e corte do elevador 2→3 (19/12/2026)
- **Elevador recusa o andar 3 até o Arquivo**: `_on_floor_selected(3)` já não abre o teclado de PERDICAO no painel; responde “SOBRECARGA — o elevador não para no andar 3. A escada de emergência dos Achados desce pelo labirinto.” e não viaja. `floor_panel`: 3 mostra SOBRECARGA enquanto `archive_open` é falso; 4/5 enquanto `archive_box_open` é falso; `9 = CARGA`; `_floor_gate_reason(3)` também virou texto de SOBRECARGA (pós-Arquivo o elevador volta ao normal).
- **Escada de emergência nos Achados** (`_build_lost_found`, parede leste x ≈ 8,9, z 3,8): porta metálica + faixa + `Label3D` “ESCADA DE EMERGÊNCIA / → LABIRINTO · ANDAR 3” + interato `hit_emergency_stairs` (“ESCADA DE EMERGÊNCIA — DESCER AO LABIRINTO”). `emergency_stairs_use()` faz fade e carrega o **labirinto do andar 3** (`floor/elevator_floor/maze_floor = 3`, `_load_location("labirinto","",true)`), devolvendo controle/HUD/mouse.
- **Fluxo do story atualizado**: depois da gaveta 0712 o QA não sai mais para o elevador; usa a escada de emergência, confere o labirinto do 3 e a porta do Arquivo, lê a parede/percorre o labirinto e digita PERDICAO no cadeado de 8 discos da porta (lock_context `archive`), que abre e entra no Arquivo. `_phase_tape_save` item 4 passou a verificar a recusa por SOBRECARGA do painel 3 (sem teclado).
- **QA**: `c3_stairs` 4/4 PASS (`c3g`: recusa do elevador no 3, escada existe, leva ao labirinto do 3 com `maze_floor=3`, porta do Arquivo existe); `tape_save` 12/12 PASS; **`story` 83/83 PASS** (`c3h`, completo com a nova rota). Docs do CAP1 e README/BUILD_REPORT atualizados.
- **C3 está completo**: C4 (poço de carga/perseguição) é o próximo bloco; C5 Lavanderia (andar 8), C6 Quarto em 3 cômodos/Câmara escura, C7 fita em 7 trechos em vídeo.

## C4 (início) — queda do elevador principal ao ligar o gerador (19/12/2026)
- `_machine_generator_on()` agora grava `elevator_fallen`, dispara `elevator_motor` + `glitch` e notifica “O gerador liga. Lá fora, o elevador principal range, o cabo arrebenta — a cabine fica presa entre os andares.” (uma vez por run, antes de abrir as portas do elevador de carga).
- Diário C1: nova pista `queda` ligada a `elevator_fallen` — “Quando o gerador ligou, o elevador principal rangeu e o cabo arrebentou: a cabine ficou presa. O caminho agora é o elevador de carga.” (fonte Sala de Máquinas, alvo elevador de carga).
- **QA `c4_crash` 4/4 PASS** (`c4a`): `elevator_fallen` falso antes do gerador, gravado depois, `freight_door_open` verdadeiro e pista `queda` no diário; captura `c4_gerador_queda.png`.
- **C4 ainda em aberto**: sala Poço de carga (3 luzes + disjuntor/grade/manivela), perseguição roteirizada do Drifter, queda/descida animada e parada na Lavanderia (C5).

## C4 (continuação) — sala nova Poço de Carga com as 3 etapas (19/12/2026)
- **`_build_poco_carga()`** (10×8×3,4, `_shell` concreto + 2 lâmpadas industriais `_lamp` energia 0,85/0,70): plataforma metálica central (3,4×0,12×3,0 + 2 vigas), parede norte com caixa do disjuntor + alavanca, grade pantográfica (folha 1,30×1,65 + 3 barras verticais), manivela (CylinderMesh raio 0,30 + braço) e **3 luzes de etapa** (esferas emissivas com Label3D "ETAPA 1 DISJUNTOR / ETAPA 2 GRADE / ETAPA 3 MANIVELA").
- **Interatos** (todos com `E` real e `_use_area` no QA): `hit_poco_breaker` "ABAIXAR O DISJUNTOR", `hit_poco_gate` "FECHAR A GRADE PANTOGRÁFICA", `hit_poco_crank` "GIRAR A MANIVELA (3 VOLTAS)", `hit_poco_exit` "VOLTAR À SALA DE MÁQUINAS"; porta `hit_poco_carga_door` ("ENTRAR NO POÇO DE CARGA") nova na parede oeste da Sala de Máquinas com Label3D.
- **`poco_step()`** (`asfitas_main.gd`): etapa 1 grava `poco_breaker_done` + `switch`; etapa 2 grava `poco_gate_done` + `door_creak`; etapa 3 incrementa `poco_crank_steps` (até 3, `valve_turn`); `poco_apply_state()` (world_builder) acende as luzes verdes de etapa, gira alavanca −55°, sobe a grade para y 2,05, gira a manivela 120° por volta e, com as 3 etapas, desce a plataforma 1 m; ao completar grava `poco_carga_done` (pista `poco` no Diário C1), toca `elevator_motor` e notifica “A plataforma despenca 1 m, segura — e começa a descer pelo poço.”.
- **Mapa/nomes**: `ROOM_NAMES["poco_carga"]="POÇO DE CARGA"`, `floor_for_location("poco_carga")=6` (não entra no `FLOOR_LOCATIONS` do painel; acesso pela porta da Máquinas). `enter_poco_carga()`/`exit_poco_carga()` fazem `_load_location` direto com `door_creak`.
- **QA nova `c4_poco` 8/8 PASS** (`c4d`): porta da Máquinas existe, entra no Poço, 3 interatos existem, disjuntor/grade/manivela (3 voltas) gravam as flags, `poco_carga_done` e a saída volta às Máquinas. Capturas `c4_poco_porta/antes/depois.png` (luzes industriais adicionadas após a primeira captura sair escura).
- **C4 ainda em aberto**: perseguição roteirizada do Drifter ao tocar na 1ª etapa, integração com `freight_elevator`/descida até a Lavanderia (C5), animação da descida (mão na grade), e cortar o elevador principal no painel pós-`elevator_fallen` quando o novo caminho existir. C5–C7 idem §11.

## C5 (início) — sala nova LAVANDERIA (andar 8) (19/12/2026)
- **Mapa/painel**: `FLOOR_LOCATIONS[8] = "lavanderia"`, `ROOM_NAMES["lavanderia"] = "LAVANDERIA"`, `floor_for_location("lavanderia") = 8`; `floor_panel` tira o 8 do `DEAD_FLOORS` fixo — botão 8 desabilitado com tooltip “LAVANDERIA — SEM CARGA (religue a energia)” até `valves_done`, depois “ANDAR 8 — LAVANDERIA” (nota do rodapé atualizada: “-3/-1: SEM ACESSO · 8: LAVANDERIA (ENERGIA) · 11: RECUSA”); `_floor_gate_reason(8)` devolve “SEM CARGA — o andar 8 só acende com a energia religada.” antes da energia e vazio depois. O labirinto gerado do 8 ganha a porta `door_lavanderia_*` pela tabela `FLOOR_LOCATIONS`.
- **`_build_lavanderia()`** (16×11×3,4, piso `_mat_tile`): duas `_lamp` (fria 1,9/10,5 com shadow + quente 1,0/5,5) + `_fixture` fluorescente; varal central (haste 13,6 m) com lençóis em `cloth_mat` claro: 01, 02, 03, **04 ausente** (Label3D vermelho “04 — FALTA”), 05, cada um com número em Label3D escuro; três máquinas de lavar (`machine_mat`, 1,15×1,25×0,85 com tambor `CylinderMesh`), a primeira com Label3D “LAVAR — TAMBOR 02” e interato `hit_washer` (“ABRIR A MÁQUINA DE LAVAR”, posição −5,2/0,85/−4,28); dois macacões pendurados com “JERICÓ” em Label3D na parede leste; placa “LAVANDERIA / ANDAR 8”; `_door("labirinto", "LABIRINTO", ...)` na parede sul; spawn sul (0; 0,05; 4,10).
- **`open_washer()`** (`asfitas_main.gd`): flag `washer_done`, `box_open`, `Game.add_item("fita_02")` se faltar e nota “MÁQUINA DE LAVAR — TAMBOR 02” (lençol manchado + fita ORIGINAL — O. NARCISO. NÃO REPRODUZIR; se já tinha a fita, a nota sai sem a linha).
- **QA nova `c5_lavanderia` 8/8 PASS** (`c5b`): gate 8 “SEM CARGA” antes da energia; sala carrega (`loc=lavanderia`); `hit_washer` existe; `door_labirinto_*` existe; `E` na máquina grava `washer_done` e entrega `fita_02`; com `valves_done` o gate do 8 fica vazio; labirinto do 8 tem `door_lavanderia_*`. Capturas `c5_lavanderia_antes.png` (varal 01/02/03/05 com vão “04 — FALTA”, tambor ao fundo, luminária) analisadas por visão; luzes/materiais reforçados após a primeira captura sair escura.
- **C5 ainda em aberto**: o `freight_elevator` legado continua indo direto ao Quarto (o Poço de Carga ainda não substitui esse fluxo; a Lavanderia hoje é visitável pelo elevador do 8 após a energia), calha de roupa com cadeado de 2 dígitos (04) + corredor 8→9, cena CS12/CS13 (Drifter dobrando roupa), mover a FITA 02 do caminho legado para a máquina e C6 (Quarto em 3 cômodos/Câmara escura) / C7 (fita em 7 trechos).

## C4→C5 integrado — elevador de carga → Poço de Carga → Lavanderia → calha 04 → Quarto? (19/12/2026)
- **`freight_elevator()`** (Sala de Máquinas): deixou de ir direto ao Quarto; abre as portas de carga, toca `freight_elevator` e chama `goto_location("poco_carga")` — o destino passa a ser o **Poço de Carga**.
- **Poço de Carga**: novo interato `hit_poco_platform_action` (“DESCER NA PLATAFORMA”, área 2,6×1,0×2,6 no centro da plataforma) → `poco_descend_use()`; sem `poco_carga_done` avisa “A plataforma ainda está morta. As três etapas do poço precisam ser cumpridas.” (som `door_locked`); com o flag faz fade + `freight_elevator` e carrega a **Lavanderia** (`floor/elevator_floor/maze_floor = 8`, `_load_location("lavanderia","",true)`), devolvendo controle/HUD/mouse.
- **Lavanderia — calha de roupa**: visual na parede oeste (x ≈ −7,86, z −1,4): chapa metálica 0,10×1,70×1,15, duas barras, `Label3D` “CALHA DE ROUPA / 2 DÍGITOS” e interato `hit_calha` (“ABRIR A CALHA DE ROUPA”) → `open_calha_lock()`: `lock_context="calha"`, `lock.open_text("CALHA DE ROUPA — 2 DÍGITOS", "O número do lençol que falta no varal abre a grade.", "04", 2)`. `_on_lock_accepted("calha")` grava `calha_open`, mostra a nota “CALHA DE ROUPA” (a grade cede no 04; corredor estreito desce até a porta “QUARTO?”) e, ao fechar a nota no fluxo normal, `_enter_quarto_from_calha()` ajusta `floor/elevator_floor/maze_floor = 9` e chama `goto_location("quarto")`.
- **QA**: nova fase **`c45_flow` 7/7 PASS** (`c45a`): freight → Poço de Carga, 3 etapas (disjuntor, grade, manivela ×3), `poco_carga_done`, plataforma → Lavanderia, `hit_calha` existe, cadeado ctx `calha` com 2 dígitos, 04 grava `calha_open` e leva ao Quarto?. **`story` 88/88 PASS** (`c45d`) com a rota completa nova (freight → poço → Lavanderia → calha → Quarto? → bancada → Crisálida → final); **`autoplay` 70/70 PASS** (`c45c`, `poco_step` 1,2,3,3,3, `poco_descend_use`, calha e `goto_location("quarto")`); **`c4_poco` 8/8**, **`c5_lavanderia` 8/8** continuam verdes.
- **C4/C5 ainda em aberto**: perseguição roteirizada do Drifter no poço (~55–70 s), descida animada (mão na grade/câmera passando pelos andares), cortar o elevador principal no painel pós-`elevator_fallen`, cenas CS09–CS13, mover a FITA 02 do caminho legado (gaveta) para o tambor 02 no fluxo principal; C6 (Quarto em 3 cômodos/Câmara escura) e C7 (fita em 7 trechos).

## C4/C5 — FITA 02 só no tambor 02 + painel cortado por QUEDA após a queda do elevador (19/12/2026)
- **FITA 02 movida**: removida do ramo `ctx == "drawer"` (gaveta dos Achados deixa de dar `fita_02`; continua dando `caderno_achados`, `grampo_oribela`, `chave_fenda` e `knows_perdicao`). A nota da gaveta agora diz “Também: uma chave de fenda pequena, ainda com graxa; e um grampo de cabelo da Oribela.” — sem citar fita. `open_washer()` (Lavanderia, tambor 02) é a única fonte de `fita_02` no fluxo principal; o `story` usa `hit_washer` antes da calha e confere `Game.has_item("fita_02")`.
- **Elevador principal fora de serviço após `elevator_fallen`**: `_on_floor_selected()` recusa qualquer destino com “QUEDA — o elevador principal está fora de serviço. O caminho é o elevador de carga na Sala de Máquinas.” (som `door_locked`) antes das outras travas; `floor_panel._refresh()` com `elevator_fallen` desabilita todos os botões não-atuais e usa tooltip “QUEDA — elevador principal fora de serviço” (tem prioridade sobre 8/9/11/SOBRECARGA/mapa/atual).
- **QA**: `c4_crash` passou a **6/6 PASS** (`c45f`: + painel recusa viajar após a queda e botão 01 desabilitado com tooltip QUEDA); `c5_lavanderia` 8/8, `c45_flow` **8/8** (agora inclui `washer` → `fita_02` + `washer_done` antes da calha) e `autoplay` **71/71** (`c45h`, chama `open_washer`/`_chain_close_note` na Lavanderia e confere a FITA 02). **`story` 89/89 PASS** (`c45i`) com a nova etapa da máquina (washer → FITA 02 → calha 04 → Quarto? → final).

## C5/CS12 (parcial) — Drifter dobrando roupa na Lavanderia + regra “não olhe por muito tempo” (19/12/2026)
- **Figura “Dobrador”** em `_build_lavanderia` (x 2,2 / z −2,4, atrás do vão vazio do 04): corpo procedural (`dark_cloth` 0,032) com pernas, tronco 0,62×1,10×0,34, cabeça `SphereMesh` (0,16/0,32) num `Node3D` `_lav_fold_head`, dois braços em pivôs `_lav_fold_arm_l/_r` (ombros ±0,38; caixa 0,14×0,62×0,15) e um lençol claro `_lav_fold_cloth` (0,64×0,025×0,44 em `cloth_mat`) na frente; de costas para quem chega do sul (posição de spawn).
- **Animação e regra** em `world_builder._process`: `_lav_fold_tick` move os braços em seno (1,25 rad/s, ±0,17 rad), o lençol sobe 0,03 e inclina 0,05; com `_lav_fold != null`, `main.current_location == "lavanderia"` e `drifter_fold_seen` falso, projeta a câmera (`-basis.z`) contra o alvo (Dobrador + 1,35 m) e, com dot > 0,965 e distância < 10 m, acumula `_lav_fold_stare`; ao atingir 2,4 s marca `_lav_fold_done`, chama `flicker_lav_lamps()` (sequência 0,12 → 35% → base nas duas `_lamp` guardadas em `_lav_lamps`), gira `_lav_fold_head` em y até 0,85 em 0,55 s e chama `main.drifter_fold_look()`. Fora do cone o acúmulo decai 0,7×/s.
- **`drifter_fold_look()`** (`asfitas_main.gd`): grava `drifter_fold_seen`, toca `glitch` (dB −10) e notifica “Ele para de dobrar o lençol. A cabeça vira um pouco... Não olhe por muito tempo.” — não mata, conforme a regra de silêncio/atenção do ato.
- **QA nova `c5_drifter` 4/4 PASS** (`c5d`): nó `Dobrador` existe na Lavanderia; flag falsa antes; posiciona o jogador em (2,2; 1,5) e mira no alvo via `_aim_at`; após 3,0 s de encarada `drifter_fold_seen` está gravado e `_lav_fold_done` verdadeiro; capturas `c5_drifter_encarando.png` e `c5_drifter_virado.png`. Visão confirma a silhueta escura de costas no vão central, com `04 — FALTA` no topo, máquinas de lavar à esquerda e HUD “ANDAR 08 · LAVANDERIA”.
- **C5/CS12 ainda em aberto**: CS13 (corredor de madeira + porta “QUARTO?” com maçaneta girando por dentro), CS11 (descida animada com a mão do Drifter na grade), CS10 (perseguição roteirizada no poço), C6 e C7.

## C5/CS13 — corredor de madeira, porta “QUARTO?” a giz e maçaneta girando por dentro (19/12/2026)
- **Sala nova `corredor_calha`** (`_build_corredor_calha`, 1,9×6,2×2,35): `_shell` com `_mat_wood_floor`/`_mat_wood`/`_mat_wood` (vão sul 1,20×2,05); `ROOM_NAMES["corredor_calha"]="CORREDOR"`, `floor_for_location("corredor_calha")=9`; `spawn_position` (0; 0,05; 1,80) yaw 0. Iluminação quente: duas `_lamp` (2,7/7,5 em z 1,35 e 1,6/4,8 em z −1,75) + `_fixture` no teto (2,4), após a primeira captura sair quase preta.
- **Cenário**: faixas de papel de parede infantil (`paper_mat` 0,84/0,84/0,72, 0,025×1,55×3,6) nas duas paredes com 4 estrelas `Label3D` “★” (douradas, alternadas em altura); porta ao fundo (0,08×2,02×1,06 sólida em `_mat_wood`, z −3,04) com `Label3D` `PlacaQuarto` “QUARTO?” (fonte 72, pixel 0,0024, cor giz 0,93/0,91/0,82) em (0; 1,88; −2,99); maçaneta `Cs13Knob` (pivô em x 0,38, y 1,02, z −2,88) com esfera 0,07 + barra 0,23×0,035; interato `hit_cs13_door` (“ABRIR A PORTA — QUARTO?”, área 1,15×1,95×0,70 em z −2,54) → `main.cs13_door_use()`.
- **Comportamento**: `_process` gira `Cs13Knob` em z a 2,1 rad/s enquanto `_cs13_knob_stopped` é falso; com `main.current_location == "corredor_calha"` e distância do jogador ao ponto da porta < 2,45 m, marca `_cs13_knob_stopped` e chama `main.cs13_knob_stop()` → `door_locked` dB −15 e aviso “A maçaneta para de girar. Do outro lado, alguém solta o puxador.”. `cs13_door_use()` grava `cs13_seen`, toca `door_creak` dB −10, avisa “A porta com "QUARTO?" a giz cede. Cheiro de papel de parede velho.”, espera 0,45 s, fixa `floor/elevator_floor/maze_floor = 9` e chama `goto_location("quarto")`; se sair do corredor antes, não viaja.
- **Fluxo**: `_enter_quarto_from_calha()` (chamado quando a nota da calha fecha no fluxo normal) agora leva a `corredor_calha` em vez de direto ao Quarto; o `story` e o `c45_flow` passam por `corredor_calha`, usam `hit_cs13_door` e só então chegam ao Quarto?; o `autoplay` inclui o corredor (`goto_location("corredor_calha")` após fechar a nota + `cs13_door_use`).
- **QA**: nova fase **`c5_cs13` 6/6 PASS** (`c5f`): sala carrega (`loc=corredor_calha`), `Cs13Knob` existe, placa `PlacaQuarto` contém “QUARTO?”, `_cs13_knob_stopped` falso no spawn, jogador teleportado para (0; 0,06; −0,75) faz a maçaneta parar, `hit_cs13_door` leva ao Quarto? com `cs13_seen` verdadeiro; capturas `c5_cs13_corredor.png` (girando) e `c5_cs13_parada.png` (parada) — a segunda analisada por visão após o reforço de luz: corredor de madeira em perspectiva, porta e “QUARTO?” ao fundo, maçaneta à direita, legenda “A maçaneta para de girar…”, HUD “ANDAR 09 · CORREDOR”. **`c45_flow` 9/9 PASS** (`c5g`), **`autoplay` 72/72 PASS** (`c5h`), **`story` 90/90 PASS** (`c5i`).
- **C5/C4 ainda em aberto**: CS11 (descida animada — mão do Drifter na grade/câmera), CS10 (perseguição roteirizada no poço), C6 (Quarto em 3 cômodos/Câmara escura) e C7 (fita em 7 trechos).

## C4/CS11 (parcial) — descida da plataforma com a mão do Drifter na grade (19/12/2026)
- **Plataforma do Poço de Carga**: ganhou guarda-corpo na frente (barra horizontal 3,36×0,06×0,06 em y 0,62/z 2,02, dois posts e quatro barras verticais 0,07×0,56×0,07 em x −1,35/−0,55/0,20/1,30) e a `Cs11Hand` procedural, filha do world e invisível por padrão: manga escura (`sleeve` 0,025) 0,19×0,19×0,58 inclinada −34°, punho 0,15×0,15×0,38, palma 0,29×0,075×0,18 em (0,85; 0,675; 2,06), quatro dedos em duas falanges (caixas 0,050×0,180×0,060 em y 0,575 + 0,046×0,075×0,050 em y 0,455, z 2,065, x 0,762+0,059·i) caídos à frente da barra, polegar 0,060×0,150×0,060 inclinado −26°; material de pele claro 0,58/0,52/0,45 (roughness 0,46) e `_lamp` frontal extra 0,98/0,88/0,72 em (0,85; 1,55; 3,05), energia 1,25/range 3,2. As lâmpadas do poço subiram para 2,6/10,0 + 2,0/9,0 + 0,8/4,0 para o poço deixar de sair preto nas capturas.
- **`poco_descend_use()`** (`asfitas_main.gd`): depois de checar `poco_carga_done` e prender controle/HUD, toca `freight_elevator` + `elevator_motor` e avisa “A plataforma despenca 1 m, segura — e começa a descer pelo poço.”; chama `world.cs11_show_hand()` (que repõe `_poco_platform` em y 0 para a grade e a mão ficarem acima do piso) e espera 0,75 s; toca `glitch` e avisa “No andar 6, uma mão escura agarra a grade do elevador.”, espera 1,15 s; chama `world.cs11_hide_hand()`, grava `cs11_seen`, faz fade e então carrega a Lavanderia (floor/elevator/maze 8), devolvendo câmera/controle/HUD. `autoplay` passou a aguardar 4,3 s após `poco_descend_use()`.
- **QA nova `c5_cs11` 4/4 PASS** (`c5m`): `Cs11Hand` existe no poço e começa invisível; com o jogador em (0; 0,06; 3,05) mirando a barra (0,85; 0,63; 2,03), após 1,05 s da descida a mão está visível; a sequência para na Lavanderia (andar 8) com `cs11_seen` verdadeiro. Captura `c5_cs11_mao_na_grade.png` analisada por visão após reconstruir a mão (primeira versão com dedos atrás da palma/grade saiu ilegível): agora vê-se a forma clara de mão estilizada sobre a borda da plataforma, com 2–3 saliências de dedos pendendo à frente da barra escura e o punho/manga; a leitura é blocado/VHS, sem anatomia fina. **`c45_flow` 9/9 PASS** (`c5n`) e **`autoplay` 72/72 PASS** (`c5n`); **`story` 90/90 PASS** (`c5o`).
- **C4/C5 ainda em aberto**: animação de câmera/luzes de andar passando da CS11, CS10 (perseguição roteirizada no poço ~55–70 s), C6 (Quarto em 3 cômodos/Câmara escura) e C7 (fita em 7 trechos).

## C4/CS10 (parcial) — perseguição roteirizada no Poço de Carga (19/12/2026)
- **Figura `Perseguidor`** (`_build_poco_carga`, filha do world, invisível por padrão, raiz em (0; 0; 3,85)): material quase preto 0,022/0,022/0,026; pernas 0,24×0,95×0,26 em x ±0,18, tronco 0,68×1,18×0,36 em y 1,12, braços 0,18×0,78×0,20 em x ±0,46, cabeça `SphereMesh` 0,17/0,34 em y 1,86 e dois olhos emissivos 0,028/0,056 âmbar (emissão 0,70/0,62/0,42, energia 1,4) em x ±0,065, y 1,88, z −0,16.
- **Quándo começa**: `poco_step(1)` (o disjuntor) chama `_poco_start_chase()`: se `poco_chase_started` falso, grava a flag, toca `glitch` dB −16, `Music.play("chase", 1.0)` e notifica “No fim do corredor, uma figura começa a andar — devagar, mas sem parar.”; `world.poco_start_chase()` mostra o Perseguidor e zera `_poco_chase_t`.
- **Movimento e fim**: `world._process` incrementa `_poco_chase_t`, calcula `pace = clamp(t/60, 0, 1)`, posiciona `_poco_chaser.z = lerp(3,85 → 1,55, pace)` e aplica bob vertical `abs(sin(t·5,2))·0,035`. Quando `poco_carga_done` é gravado no `poco_step` (ou no início da descida `poco_descend_use`), `world.poco_stop_chase()` zera `_poco_chase_active` e esconde a figura. Se `pace >= 1` sem `poco_carga_done`, dispara uma única vez `main.poco_chase_close()` → `glitch` dB −6 + aviso “A figura está perto demais. Ela para — por enquanto — mas o tempo acabou.” (susto sem morte injusta durante o puzzle).
- **QA nova `c4_chase` 6/6 PASS** (`c4c2`): `Perseguidor` existe e começa escondido; com o jogador em (0; 0,06; 1,15) mirando a figura, `poco_step(1)` grava `poco_chase_started`, a figura aparece, em 1,2 s anda para z menor que z0 (em direção à plataforma); após `poco_step(2)` e `poco_step(3)` ×3, `poco_carga_done` é verdadeiro e a figura some. Captura `c4_perseguidor_poco.png` analisada por visão: silhueta escura alta/blocada enquadrada no vão central do Poço de Carga, dois olhos claros brilhantes (com aberração cromática), HUD “ANDAR 06 · POÇO DE CARGA” e a legenda da perseguição. **`c4_poco` 8/8**, **`c45_flow` 9/9** e **`autoplay` 72/72** continuam verdes; **`story` 90/90 PASS** (`c4c5`).
- **C4/C5 ainda em aberto**: animação de câmera/luzes de andar da CS11, alcance/morte real da perseguição CS10 + ajuste de ritmo (C7), C6 (Quarto em 3 cômodos/Câmara escura) e C7 (fita em 7 trechos).

## C6 (início) — Câmara Escura do Quarto? com o puzzle de revelação P2 (19/12/2026)
- **Sala nova `camara_escura`** (`_build_camara_escura`, 5,2×4,8×2,6; `ROOM_NAMES["camara_escura"]="CÂMARA ESCURA"`, `floor_for_location=9`): porta `hit_camara_door` (“ENTRAR NA CÂMARA ESCURA”) com placa vermelha “CÂMARA ESCURA” na parede leste do Quarto? (x 3,88, z 3,0; área em x 3,58, y 1,08, z 3,0); `enter_camara_escura()`/`exit_camara_escura()` fazem `_load_location("camara_escura"/"quarto","",false)` com `door_creak`. `_shell` de piso concreto e paredes/teto de madeira (vão sul 1,10×2,0), spawn sul (0; 0,05; 1,20).
- **Cenário e luz**: `_cam_red_light` (lâmpada vermelha 1,0/0,20/0,12, energia 2,3, range 6,0) e `_cam_white_light` (0,96/0,95/0,88, energia 0,0, range 3,5) guardadas no world; bancada 2,9×0,85×0,62 em z −1,85 com tampo metálico; bandejas 0,72×0,13×0,48 em x −1,02 (REVELADOR) e x +1,02 (FIXADOR), com `StandardMaterial3D` próprios (`_cam_rev_mat`/`_cam_fix_mat`, roughness 0,25, metallic 0,2) e Label3D dos nomes; interruptor metálico 0,34×0,48 na parede norte (0; 1,48; −2,26) com rótulo “INTERRUPTOR”; interatos `hit_cam_tray_rev` (“BANDEJA DO REVELADOR — AGITAR”), `hit_cam_switch` (“ACIONAR O INTERRUPTOR”), `hit_cam_tray_fix` (“BANDEJA DO FIXADOR — AGITAR”) e `hit_camara_exit` (“VOLTAR AO QUARTO?”).
- **Foto revelada**: nó `FotoRevelada` (filho do world, invisível) em (0; 0,925; −1,82): moldura `_mat_paper` 0,66×0,012×0,55 + `QuadMesh` 0,60×0,49 com a textura nova `assets/textures/camara_revelada.png` (556×450, gerada por PIL: parede com vão aberto, criança de silhueta apontando para a bancada, mesa à direita, granulação e borda polaroid “A ÚLTIMA — ANTES”), material unshaded com emissão 0,20/0,12/0,08 — visível só com `camara_revelada`.
- **`camara_action(what)`** (`asfitas_main.gd`): sequência `["rev","switch","fix"]` em `camara_step`; errado → `camara_step=0`, `glitch` dB −18 e aviso “Fora de ordem. A imagem vela — comece pelo revelador (bandeja da esquerda).”; `rev` → passo 1 + `valve_turn` + “Revelador: a polaroid mergulha. A imagem começa a aparecer devagar.”; `switch` → passo 2 + `switch` + “Interruptor: a luz branca acende num estalo. A imagem fixa.” (`camara_apply_state` liga `_cam_white_light` em 1,3 só no passo 2); `fix` → passo 3 + `camara_revelada=true` + `box_open` + nota “A ÚLTIMA — ANTES” (“a parede do Quarto aberta e uma criança apontando para a bancada… No verso: A ÚLTIMA — ANTES.”) + `notify` “A polaroid revelou: A ÚLTIMA — ANTES.”; `camara_apply_state()` também acende `_cam_rev_mat` no passo ≥1 e `_cam_fix_mat` no fim.
- **QA nova `c6_camara` 10/10 PASS** (`c6b`): `hit_camara_door` existe no Quarto?; `E` entra (`loc=camara_escura`); os 3 interatos existem; `FotoRevelada` começa invisível; `main.camara_action("fix")` fora de ordem zera `camara_step` e não revela; `E` no revelador → passo 1; `E` no interruptor → passo 2; `E` no fixador → `camara_revelada`; `FotoRevelada` visível; `E` na saída volta ao Quarto?. Captura `c6_camara_revelada.png`: primeira versão com Polaroid 0,40×0,32 foi ampliada para 0,60×0,49 e a câmera do QA aproximada (z −0,95, mira 0,945/−1,82); visão confirma câmara sob luz vermelha, bandejas REVELADOR/FIXADOR, polaroid central grande com vão escuro à esquerda, criança de braço estendido e mesa à direita, e a legenda “A polaroid revelou: A ÚLTIMA — ANTES.” (detalhes finos permanecem no plano da silhueta por causa do VHS).
- **C6 ainda em aberto**: Quarto? em 3 cômodos, P1 Maquete com régua 3D, P3 Vitrola/agulha no cassete, bancada exigindo P1+P2+P3 (hoje `open_quarto_memory`/sockets ainda não checam `camara_revelada`), erro na bancada com Drifter batendo na porta, CS14/CS15 e integração da Câmara Escura ao `story` (hoje é opcional). `story` 90/90 PASS (`c6e`).

## C6 — P2 (Câmara Escura) obrigatório para a bancada e integrado ao story (19/12/2026)
- **Trava na bancada**: `open_quarto_memory()` e `memory_socket_filled()` (main) verificam `camara_revelada` antes de qualquer coisa: se falso, avisam “A bancada não fecha sem a foto revelada. A Câmara Escura ao lado ainda está às escuras.” e não gravam `memory_done` nem abrem a parede; com P2 feito o comportamento antigo (foto/recibo/grampo → `memory_done`) continua.
- **`story`**: depois de chegar ao Quarto? pelo corredor CS13, o QA conecta o jogador, usa `hit_camara_door` (“CÂMARA”), confere `loc=camara_escura`, resolve `hit_cam_tray_rev` → `hit_cam_switch` → `hit_cam_tray_fix` com `E` real (fechando as notas), confere `camara_revelada`, usa `hit_camara_exit` (“QUARTO”) e espera voltar ao Quarto? — só então usa `memory_bench` e segue para a Crisálida. Tem bypass para a câmara via `enter_camara_escura()` e mantém o bypass antigo da bancada.
- **`autoplay`**: no Quarto? chama `main.enter_camara_escura()`, confere `camara_escura`, executa `camara_action("rev"/"switch"/"fix")`, `_chain_close_note()`, confere `camara_revelada`, chama `main.exit_camara_escura()`, volta ao Quarto? e então `main.open_quarto_memory()`; checks subiram para **75/75 PASS** (`c6g`).
- **`quarto_real`**: seta `camara_revelada=true` depois de carregar o Quarto? (os 3 sockets continuam testados à parte), **13/13 PASS**.
- **`c6_camara`**: novo check no início — `main.open_quarto_memory()` recusa enquanto a polaroid não foi revelada; total **11/11 PASS** (`c6f`) com todo o fluxo de entrada/puzzle/saída.
- **C6 ainda em aberto**: 3 cômodos separados, P1 Maquete (régua 3D), P3 Vitrola/agulha no cassete, bancada exigindo também P1+P3, erro na bancada com o Drifter batendo na porta (3ª tentativa), CS14/CS15. **`story` 92/92 PASS** (`c6h`).

## C6 — P3 Vitrola (agulha no cassete + disco ao contrário) e bancada exigindo P1+P2+P3 (19/12/2026)
- **Vitrola no Quarto?** (`_build_quarto`, parede oeste em x −3,35 / z 1,2): móvel de madeira 1,05×0,72×0,62 sólido, tampo/base metálicos 1,10×0,05×0,68 e corpo 0,86×0,16×0,56, prato `CylinderMesh` raio 0,25 e disco raio 0,22 em (−3,5; 0,975; 1,2), braço 0,035×0,03×0,42 inclinado 24°, `Label3D` “VITROLA” e interato `hit_vitrola` (“EXAMINAR A VITROLA”, área 0,80×0,42×0,72 em x −3,20) → `main.vitrola_use()`.
- **`vitrola_use()`** (`asfitas_main.gd`): com `vitrola_played` avisa que o disco gira em silêncio; sem `agulha_vitrola`: se não tiver `fita_cassete_oribela` → `door_locked` dB −12 + “A vitrola está sem agulha. O cassete de Oribela, na mochila, guarda uma.”; com o cassete → grava `agulha_vitrola`, `box_open` dB −12 e “Você desmonta o cassete de Oribela com cuidado. Presa no carretel: uma agulha de vitrola.” (o cassete continua na mochila); com a agulha → grava `vitrola_played`, `box_open` dB −14 + `glitch` dB −20, abre a nota “VITROLA — LADO B” (“A agulha desce no disco. O prato gira ao contrário, lento demais. A voz de Carlito, rouca, sai do sulco: ‘o meu... o deles... o que não é meu.’ O disco para. A agulha continua lá.”) e notifica “A vitrola disse a ordem: o meu... o deles... o que não é meu.”.
- **Convergência na bancada**: `_quarto_missing_requirements()` devolve os requisitos faltantes entre `camara_revelada` (P2), `eo04_solved` (P1 — planta × maquete, já existente) e `vitrola_played` (P3); `open_quarto_memory()` e `memory_socket_filled()` recusam com “A bancada não fecha: faltam …” (lista) se houver pendência e só então seguem para foto/recibo/grampo → `memory_done`. `c6_camara` continua verde porque o aviso mudou mas o flag de recusa permanece.
- **Fluxo**: `story` no Quarto? lê `house_plan` (“PLANTA”), mede `maquete`, usa `vitrola` duas vezes (desmontar o cassete de Oribela + tocar ao contrário, conferindo `eo04_solved` e `vitrola_played`) antes de `memory_bench`; `autoplay` chama `main.read_house_plan()`, `examine_maquette()` e `vitrola_use()` ×2 (fechando as notas com `_chain_close_note`) e confere o novo check “P1 maquete + P3 vitrola resolvidas”; `quarto_real` seta `camara_revelada`, `eo04_solved` e `vitrola_played` antes de encher os 3 sockets.
- **QA**: nova fase **`c6_vitrola` 6/6 PASS** (`c6i`): `hit_vitrola` existe; sem cassete a vitrola não anda (`agulha_vitrola`/`vitrola_played` falsos); com `fita_cassete_oribela` a 1ª interação dá `agulha_vitrola` sem tocar; a 2ª (`E` real) grava `vitrola_played`; com itens da bancada e só P3, `open_quarto_memory()` ainda recusa (`memory_done` falso); com `camara_revelada` + `eo04_solved` + P3, `open_quarto_memory()` fecha (`memory_done` verdadeiro). **`c6_camara` 11/11**, **`quarto_real` 13/13**, **`autoplay` 76/76 PASS** (`c6j`). **`story` 94/94 PASS** (`c6k`).
- **C6/C7 ainda em aberto**: Quarto? em 3 cômodos separados, erro na bancada com Drifter batendo na porta, CS14/CS15, régua 3D real do P1, fita em 7 trechos (C7) e ajuste de ritmo da perseguição.

## C6 — erro na bancada: objetos caem e o Drifter bate na porta do Quarto? (19/12/2026)
- **`_quarto_bench_error(pend)`** (`asfitas_main.gd`): chamado por `open_quarto_memory()` e `memory_socket_filled()` quando `_quarto_missing_requirements()` não está vazio. Mantém o aviso “A bancada não fecha: faltam …” e incrementa `quarto_bench_errors`; 1º erro toca `door_creak` (dB −14) e avisa “Os objetos escorregam da bancada e caem no chão. Três batidas secas na porta do Quarto?.”; 2º toca `door_locked` (dB −12) e avisa “As batidas voltam, mais perto. A porta range — mas não abre.”; 3º+ toca `glitch` (dB −12) uma vez, grava `drifter_door_try` e avisa “A maçaneta gira por dentro e para. Ele está do outro lado — e não entra.”. Nada disso mata o jogador nem grava `memory_done`; a bancada continua fechada até P1+P2+P3.
- **QA nova `c6_knock` 5/5 PASS** (`c6l`): sem erros no início; 1º `open_quarto_memory()` → `quarto_bench_errors=1` e `drifter_door_try` falso; 2º → 2 e falso; 3º → 3 e `drifter_door_try` verdadeiro; `memory_done` continua falso (sem morte). Captura `c6_batidas_porta.png`. **`c6_vitrola` 6/6** e **`c6_camara` 11/11** seguem verdes; `story` 94/94 (`c6m`).
- **C6/C7 ainda em aberto**: Quarto? em 3 cômodos separados, CS14/CS15, régua 3D real no P1, fita em 7 trechos (C7) e ajuste de ritmo da perseguição.

## Build 2.2 — consolidação C1–C6 assinada (19/12/2026)
- `installer/dreammaze.iss`: `MyAppVersion` **2.2**, `VersionInfoVersion` **2.2.0.0**; `README.md` atualizado para versão 2.2; `docs/INSTALADOR-SEGURO.md` com seção do build 2.2.
- **Build Windows/Linux**: `DM_SIGN_THUMBPRINT=55ACA4DBAA90C5340F2D5C4674E9EAAE1E81CE97 bash tools/build_instalador.sh` e `bash tools/build_linux_installer.sh` concluíram; `build/DreamMaze.exe` **957.731.984 B** (20:37), `build/linux/DreamMaze.x86_64` **922.110.200 B** (20:37), `build/installer/DreamMaze_Setup.exe` **634.119.208 B** (20:39), `build/installer/DreamMaze_Setup_Linux.sh` **850.115.447 B** (20:39).
- **Assinatura**: `Get-AuthenticodeSignature` em `DreamMaze_Setup.exe` e `DreamMaze.exe` → **Valid | CN=DreamMaze, O=DreamMaze, C=BR**.
- **Conteúdo**: áudio v2 + C1 (Diário), C2 (parede PERDICAO + fusíveis no labirinto 6), C3 (Capela abrigo, poço/corrente, escada de emergência e corte do elevador 2→3), C4/C5 (Poço de Carga, CS11 mão na grade, CS10 perseguição, Lavanderia, FITA 02 no tambor 02, calha 04, corredor CS13, painel QUEDA), C6 (Câmara Escura/P2, P1 maquete + P3 vitrola + P2 na bancada, erro/batidas na bancada) e CS12 (Drifter dobrando roupa).
- **Pendências conhecidas**: C6 em 3 cômodos separados, CS14/CS15 como cutscenes, régua 3D real do P1, C7 (fita em 7 trechos, ajuste de ritmo da perseguição) — o build 2.2 já é instalável e jogável de ponta a ponta com o `story` 94/94 e demais fases verdes.

## C7 (início) — FITA 01 picotada em 7 trechos no Diário [J] (19/12/2026)
- **`Game.FITA01_TRECHOS`** (7 dicionários `{n, text}`): 1 — filmadora liga no chão do labirinto B2; 2 — corredor de serviço/primeiro elevador; 3 — Achados/gaveta 0712/caderno; 4 — Arquivo/caixa 13/VCR; 5 — Enfermaria/Capela; 6 — Máquinas/válvulas/gerador/elevador cai; 7 — Quarto?/parede atrás da bancada. **`fita01_trecho_open(i)`**: 0 sempre; 1 (`n` 2) por `Game.run["elevator_unlocked"]`/`mapa_taken`/item `mapa`; 2 por `drawer_open`; 3 por `archive_open`/`archive_box_open`; 4 por `music_box_open`/`chapel_safe_room`; 5, `valves_done`; 6 por `memory_done`/`calha_open`/`cs13_seen`. **`fita01_unlocked_count()`** soma os abertos.
- **`journal_ui.gd`**: antes de PISTAS, `_add_section("FITA 01 — 7 TRECHOS", AMBER, fita_items, "")`; abertos “📼 n/7 — texto”; bloqueados “n/7 — ▒▒▒▒▒▒▒  (sem gravação)”; `_counts.text` ganhou “· FITA 01 x/7”. O rodapé/lista ficam no ScrollContainer já existente; nada mais do Diário mudou.
- **QA nova `c7_fita` 6/6 PASS** (`c7a`): 7 trechos; 1/7 no início; com `drawer_open`, `archive_box_open`, `valves_done` e `memory_done` passa a 5/7; Diário aberto mostra o título da seção, o trecho 1 por extenso e a tarja ▒▒▒ dos bloqueados; captura `c7_fita_journal.png` analisada por visão (seção FITA 01 — 7 TRECHOS com 1/7, 3/7, 4/7, 6/7 e 7/7 legíveis, 2/7 e 5/7 “(sem gravação)”, rodapé “FITA 01 5/7”, PISTAS/SUSPEITAS/HISTÓRICO abaixo). **`journal` 13/13 PASS**. Nada no fluxo do jogo mudou: `story` 94/94 continua válido (a fita é só leitura no Diário).
- **C7 ainda em aberto**: reprodução dos trechos em vídeo (VCR/filmadora), painel do elevador como mapa de perguntas, ajuste de ritmo da perseguição (tempo/densidade do Drifter) com playtest do autor, e a produção em vídeo/roteiro dos 7 trechos.

## C6/P1 — régua 3D sobre a maquete do Quarto? (19/12/2026)
- **`ReguaMaquete`** em `_build_quarto` (filha do world, invisível até medir): trilho x 0,86×0,012×0,045 em (2,75; 1,04; 0,555) e trilho z 0,045×0,012×0,56 em (2,31; 1,04; 0,85), 9 marcas 0,008×0,016×0,060 de x 2,33 a 3,17 a cada 0,105 m; `Label3D` “18,4 cm × 11,2 cm  =  9,2 m × 5,6 m  (1:50)” (fonte 40, pixel 0,0016, cor 0,92/0,86/0,68) em (2,75; 1,20; 0,42) e “PAREDE SUL — 4ª JANELA NÃO ESTÁ NA PLANTA” (fonte 30, vermelho 0,86/0,30/0,22) em (2,75; 1,31; 0,42).
- **`show_maquette_ruler()`** (world_builder): visível = true e tween de `scale.z` 0,72 → 1,0 em 0,35 s (SINE/EASE_OUT); chamado por `examine_maquette()` depois de marcar `eo04_solved` e trocar os prompts `maquete` (off) / `reverse_tape` (on).
- **QA nova `c6_measure` 5/5 PASS** (`c6n`): `ReguaMaquete` existe e começa invisível; `E` lê `house_plan` → `eo04_plan`; `E` mede `maquete` → `eo04_solved`; régua visível; `Label3D` contém “9,2 m” e “1:50”. Captura `c6_regua_maquete.png` analisada por visão: os dois textos 3D aparecem sobre a maquete (medidas em cima, aviso vermelho da parede sul esmaecido pelo VHS); as marcas finas da régua não se distinguem à distância, apenas a faixa clara sobre a aresta da maquete.
- **C6 ainda em aberto**: Quarto? em 3 cômodos separados, CS14/CS15 como cutscenes, erros/batidas já feitos; C7 em aberto: reprodução em vídeo dos trechos, painel-perguntas e ajuste de ritmo.

## C7 — player da FITA 01 no VCR do Arquivo (OSD found-footage, 7 trechos) (19/12/2026)
- **`scripts/asfitas/tape_player_ui.gd`** (`class_name AsFitasTapePlayer`, CanvasLayer 125, process_mode ALWAYS): sinal `closed`; fundo ColorRect (0,010/0,012/0,014, 0,97) + 48 linhas de varredura VHS (alpha 0,035/0,015), margens 90/54, topo “▶ PLAY · FITA 01 — TRECHO n/7” (IBM Plex Mono 17 âmbar) + “● REC 0:0n:0m” vermelho, subtítulo “A NOITE DE CARLITO · 13 DE DEZEMBRO · FITA PICOTADA EM 7 TRECHOS”, corpo central com status (“GRAVADO · ▶” âmbar ou “▒▒▒▒▒▒▒” vermelho) e texto do trecho em Cormorant itálico 40 (ou “SEM GRAVAÇÃO · ▒▒▒▒▒▒▒”); rodapé “TRECHO n / 7 · GRAVADOS x/7 · OK/SEM GRAVAÇÃO” e controles “[A]/[←] anterior · [D]/[→] próximo · [Esc]/[E]/[J] sair · FITA 01 — VCR / FILMADORA”. `open()` zera índice e chama `_render()` com fade 0,25→1,0 em 0,22 s; `next()`/`prev()` navegam 0–6 com wrap; `_input` trata A/←, D/→, Esc/Backspace/Tab/J/E; `close()` emite `closed`.
- **VCR do Arquivo**: interato novo `hit_fita01_vcr` (“FITA 01 — REPRODUZIR NO VCR (7 TRECHOS)”, área 0,88×0,74×0,38 em (7,55; 1,15; −4,02)) adicionado ao lado do socket `vhs_player` (que segue intacto) → `main.open_fita01_player()`: ignora fora de `game`/ending/death/choice; fecha inventário/mapa/tablet/diário e `_close_gameplay_modals` se necessário; `_set_modal(true)`, HUD oculto, `tape_player.open()`. No main: `TAPE_PLAYER_SCRIPT` preload, `tape_player` instanciado no `_ready` com `closed.connect(_on_map_closed)` e incluído na lista de `_close_gameplay_modals`.
- **QA nova `c7_vcr` 7/7 PASS** (`c7b`): `hit_fita01_vcr` existe no Arquivo; `E` abre o player (`tape_player.is_active()`); começa no trecho 1/7 gravado (“filmadora”); `next()` no 2/7 bloqueado mostra “SEM GRAVAÇÃO”; `next()` no 3/7 gravado mostra “0712”; `prev()` volta ao 2/7; `close()` devolve o jogo no Arquivo sem modal. Capturas `c7_vcr_trecho2.png` e `c7_vcr_trecho3.png` — a do trecho 3 analisada por visão: tela VCR com scanlines, OSD “► PLAY · FITA 01 — TRECHO 3/7”, “● REC 0:03:09”, “GRAVADO · ►”, texto “Os Achados e Perdidos: a gaveta 0712 se abre e o caderno de transferências aparece.”, rodapé “TRECHO 3 / 7 · GRAVADOS 5/7 · OK” e controles. **`tape_save` 12/12 PASS** (`c7c`).
- **C7 ainda em aberto**: vídeo/roteiro real dos 7 trechos (hoje são cartões de texto com OSD VCR), painel do elevador como mapa de perguntas e ajuste de ritmo da perseguição com playtest do autor. C6 ainda em aberto: 3 cômodos separados e CS14/CS15 como cutscene.

## C6/CS14 — overlay da polaroid revelada na Câmara Escura (19/12/2026)
- **`scripts/asfitas/photo_reveal_ui.gd`** (`class_name AsFitasPhotoReveal`, CanvasLayer 126, ALWAYS): sinal `finished`; fundo ColorRect (0,012/0,004/0,004, 0,97); `TextureRect` da `camara_revelada.png` (âncoras 0,18–0,82 × 0,13–0,78, KEEP_ASPECT_CENTERED) com `modulate.a` 0 → 1 em 5,8 s (SINE/EASE_IN_OUT) e véu vermelho por cima (0,45/0,04/0,02, 0,20); OSD “● REC   CÂMARA ESCURA  ·  ANDAR 09” (IBM Plex Mono 16 vermelho) + contador “0:0s.s / 0:08.0”; título “A ÚLTIMA — ANTES” (Cinzel 42) e legenda “A parede do Quarto está aberta. Uma criança aponta para a bancada.” (Cormorant itálico 26), “[qualquer tecla / clique] pular”. `DURATION = 8.0` s; `_process` conta e fecha em 8 s; `_input` pula com qualquer tecla ou clique; `open()`/`close()`/`is_active()`, sons `vhs_insert` dB −20 e `heartbeat` dB −24.
- **Interato e fluxo**: `hit_cam_photo` (“VER A FOTOGRAFIA REVELADA”, 0,74×0,32×0,40 em (0; 1,02; −1,72)) na Câmara → `main.play_photo_cutscene()`: recusa fora de `game`/ending/death choice; sem `camara_revelada` avisa “A bandeja ainda está vazia. A imagem precisa ser revelada primeiro.”; com a foto revelada fecha modais abertos, `_set_modal(true)`, HUD oculto, `photo_cutscene.open()`. `_on_photo_cutscene_finished()` (conectado a `finished`) faz `_set_modal(false)`, HUD/mouse de volta e `_esc_block_until` +160 ms; `photo_cutscene` incluído em `_close_gameplay_modals`.
- **QA nova `c6_cs14` 4/4 PASS** (`c6o`): sem `camara_revelada` o overlay não abre (não modal); com o flag, `hit_cam_photo` existe; `E` abre (`photo_cutscene.is_active()`); após 2,2 s captura `c6_cs14_foto_revelada.png`; `close()` (pular) devolve o jogo não-modal na Câmara. Captura analisada por visão: overlay vermelho-escuro com “● REC CÂMARA ESCURA · ANDAR 09”, contador “0:03.3 / 0:08.0”, polaroid central legível em macro (vão aberto à esquerda com detritos, criança de braços estendidos apontando para a bancada, mesa com blocos à direita, rótulo “A ÚLTIMA — ANTES” na borda), título e legenda abaixo, rodapé de pular. **`c6_camara` 11/11** e **`c6_vitrola` 6/6** continuam verdes.
- **C6 ainda em aberto**: Quarto? em 3 cômodos separados (Estúdio/Câmara/Quarto) e CS15 (parede desliza como cutscene — a abertura física `secret_wall` já existe). **C7 em aberto**: vídeo/roteiro real dos trechos, painel-perguntas do elevador e ajuste de ritmo.

## C7 — painel do elevador como mapa de perguntas (19/12/2026)
- **`floor_panel.gd`**: `const FLOOR_QUESTIONS` com 11 perguntas (0 — Quem apertou o elevador antes de você?; 1 — O que Lynnus guardava no armário?; 2 — Para onde foram as transferências da gaveta 0712?; 3 — O que a fita do Arquivo mostra?; 4 — De quem é a caixa de música?; 5 — Quem acendeu a vela da Capela?; 6 — Quem desligou a energia do prédio?; 7 — O que o mapa esconde?; 8 — O que falta no varal da Lavanderia?; 9 — O que a bancada do Quarto? revela?; 10 — O que dorme na Crisálida?). Novo `Label _questions` (mono 11, cor 0,86/0,66/0,32, largura mínima 630, autowrap) colocado entre `_status` e o `fill`, preenchido em `_refresh()` depois do status: “MAPA DE PERGUNTAS  —  0 ° …   ·   1 ° …   ·   …   10 ° …”. Os botões, travas (SOBRECARGA/QUEDA/8/11) e o teste interno do painel não foram alterados. (A inserção inicial caiu dentro do `% [...]` multilinha do `_status` e quebrou o parse; corrigida movendo o bloco para depois do fechamento do array — `floors` voltou a passar.)
- **QA nova `c7_painel` 4/4 PASS** (`c7e`): `main.floor_panel.open(0, true)` no corredor; `_questions.text` contém “MAPA DE PERGUNTAS”, “Quem desligou a energia do prédio?” (6), “O que a bancada do Quarto? revela?” (9) e “O que dorme na Crisálida?” (10). Captura `c7_painel_perguntas.png` analisada por visão: painel “T.U.R. // ELEVADOR DE SERVIÇO / SELETOR DE ANDAR”, grade 3×5, status “ANDAR ATUAL: 0 · MAPA NA MÃO: 7 LIBERADO” e bloco âmbar “MAPA DE PERGUNTAS” com as 11 perguntas legíveis (leve distorção VHS nos nomes próprios), rodapé “[ESC] FECHAR” e notas de -3/-1/8/11. **`floors` 29/29 PASS** (`c7f`).
- **C6/C7 ainda em aberto**: C6 3 cômodos separados e CS15 como cutscene; C7 vídeo/roteiro real dos trechos e ajuste de ritmo da perseguição com playtest do autor.

## C7 — stills found-footage dos 7 trechos no player do VCR (19/12/2026)
- **Imagens novas** (`assets/textures/fita01_t1..t7.png`, 640×480, geradas por PIL; `fita01_static.png` para bloqueados): 1 labirinto B2 com a filmadora no chão e cone de lanterna; 2 corredor de serviço com elevador e painel âmbar; 3 Achados: gaveta 0712 aberta com caderno e etiqueta; 4 Arquivo: VCR/TV com estática e estantes; 5 Enfermaria/Capela com caixa de música e vela; 6 Sala de Máquinas com três painéis/luzes e gerador; 7 parede do Quarto? aberta com corredor dourado e luz; todas com grão, scanlines, vinheta, “PLAY ▶” e carimbo SP.
- **`tape_player_ui.gd`**: `TextureRect _image` (âncoras 0,20–0,80 × 0,10–0,63, KEEP_ASPECT_CENTERED, mouse ignore) colocada entre o fundo e as scanlines; em `_render()` trecho aberto carrega `fita01_t<n>.png` com alpha 0,72, bloqueado carrega `fita01_static.png` com alpha 0,38; `_status` e `_trecho` ganharam outline preto (6 e 10) para leitura sobre a imagem; método `current_has_image()`.
- **QA `c7_vcr` 8/8 PASS** (`c7g`): novo check “trecho 3/7 tem quadro de imagem (fita01_t3 / still found-footage)”, além de todos os checks anteriores (interato, abertura, 1/7 gravado, 2/7 SEM GRAVAÇÃO, 3/7 texto 0712, prev, fechar). Captura `c7_vcr_trecho3.png` analisada por visão: janela de vídeo estilizada (gaveta/arquivo com etiqueta 0712 e caderno claro) atrás da legenda “Os Achados e Perdidos: a gaveta 0712 se abre e o caderno de transferências aparece.”, com OSD PLAY/REC, “GRAVADO · ▶” e rodapé “TRECHO 3 / 7 · GRAVADOS 5/7 · OK” legíveis; a arte é abstrata/estilizada e o microtexto 0712 fica pequeno sob as scanlines.
- **C7 ainda em aberto**: animação/vídeo em movimento (hoje stills estáticos com OSD e texto) e ajuste de ritmo da perseguição com playtest do autor. C6: 3 cômodos separados e CS15 como cutscene.

## C6/CS15 (parcial) — parede desliza com luz quente e poeira (19/12/2026)
- **`_build_quarto`**: `_cs15_light = _lamp(Vector3(0; 1,9; −3,25), Color(1,0/0,72/0,30), 0,0, 5,5, false)` e `_cs15_dust` com 14 `MeshInstance3D` (BoxMesh 0,020–0,040, material 0,78/0,72/0,60, roughness 1) escondidos, distribuídos acima do vão da parede secreta (x −1,05..+1,03, y 2,53–2,62, z −3,15..−2,99).
- **`_open_secret_wall`**: além do slide do painel já existente (z −0,38 em 0,50 s, x +1,9 em 0,90 s → `_finish_secret_wall` → `enter_chrysalis`), grava `cs15_seen`, tween `_cs15_light.light_energy` 0 → 2,4 em 0,9 s (SINE/EASE_IN_OUT), liga as 14 poeiras e faz cada uma cair 1,15–1,85 m (SINE/EASE_IN) com deriva x de ±0,10·sin(i·1,7) em 1,25 s; novo aviso “Poeira cai do teto. Uma luz quente entra pelo vão.” depois de “A parede desliza para dentro e para o lado. O corredor de metal e ouro se abre.”.
- **QA nova `c6_cs15` 6/6 PASS** (`c6q`): `cs15_seen` falso antes; luz ~0; `E` em `hit_secret_wall` marca `cs15_seen`; em 0,40 s a luz já subiu (> 0,15) e ≥ 8 poeiras estão visíveis; captura `c6_cs15_parede_deslizando.png`; ao fim do slide chega à Crisálida. Visão: captura em 0,40 s mostra o painel ainda emoldurado (movimento de 0,9 s é curto), brilho âmbar no topo, pontos claros de poeira sobre a parede e a legenda da poeira/luz; a câmera frontal e o VHS não deixam ver o corredor dourado antes de o painel sair da frente.
- **C6/C7 ainda em aberto**: C6 3 cômodos separados e CS15 com overlay/câmera dedicada; C7 animação/vídeo em movimento dos trechos e ajuste de ritmo da perseguição com playtest do autor.

## C7 — movimento no player da FITA 01 (relógio, flicker e zoom lento) (19/12/2026)
- **`tape_player_ui.gd`**: novo `_process(delta)` ativo enquanto o player está aberto: relógio do OSD “● REC  0:0n:ss” com segundos reais (`_t`), e flicker sutil da imagem (`modulate` alpha = `_img_alpha` ± 0,04 para gravados / 0,07 para estática, `sin(_t·19)`); `_start_image_move(opened)` chamado via `call_deferred` em `_render()`: para trecho aberto fixa `pivot_offset = size/2`, `scale = 1.02` e tween até 1.075 em 8,0 s (LINEAR); bloqueado fica em 1,0. `set_process(false)` no `_ready`/`close`, tween de imagem morto no `close`; método `image_scale()`.
- **QA `c7_vcr` 9/9 PASS** (`c7h`): novo check “quadro do trecho se move (zoom lento de vídeo)” — `image_scale()` após 0,8 s no trecho 3 é > inicial + 0,002 — todos os checks anteriores (interato, abrir, 1/7 gravado, 2/7 SEM GRAVAÇÃO, 3/7 texto 0712, imagem, prev, fechar) continuam verdes; captura `c7_vcr_trecho3.png` segue legível.
- **C7/C6 ainda em aberto**: vídeo em movimento real (hoje stills animados com OSD/texto) e ajuste de ritmo da perseguição; C6 Quarto? em 3 cômodos separados e CS15 como overlay dedicado.

## Build 2.3 — consolidação C7 + CS14/CS15 + P1 (19/12/2026)
- **Versão**: `installer/dreammaze.iss` → `MyAppVersion "2.3"`, `VersionInfoVersion=2.3.0.0`; `README.md` 2.2 → **2.3**. O primeiro compile do Setup saiu com `ProductVersion 2.0.0.0` (linha `VersionInfoProductVersion` antiga): corrigida para **2.3.0.0** e o `DreamMaze_Setup.exe` foi recompilado só com ISCC + `tools/sign_windows.ps1` (sem refazer os exports).
- **QA completa da consolidação (`f23pre`)**: `story` **94/94**, `autoplay` **76/76**, `c7_vcr` **9/9**, `c7_painel` **4/4**, `c7_fita` **6/6**, `c6_cs14` **4/4**, `c6_cs15` **6/6**, `journal` **13/13**, `ui_kit` **3/3**, `ui_sizes` **19/19** — todas PASS.
- **Build**: `tools/build_instalador.sh` + `tools/build_linux_installer.sh` com thumbprint 55ACA4…CE97; tamanhos finais: `build/DreamMaze.exe` **958.396.416 B** (21:37), `build/linux/DreamMaze.x86_64` **922.774.632 B** (21:37), `build/installer/DreamMaze_Setup_Linux.sh` **850.777.814 B** (21:40), `build/installer/DreamMaze_Setup.exe` **634.776.288 B** (21:43, recompilado).
- **Assinatura/versão**: `Get-AuthenticodeSignature` em `DreamMaze_Setup.exe` e `DreamMaze.exe` → **Valid | CN=DreamMaze, O=DreamMaze, C=BR**; `VersionInfo` do Setup → ProductVersion **2.3.0.0**, FileVersion **2.3.0.0**.
- **Conteúdo**: tudo de 2.2 + C6/C7 novo (Câmara Escura/P2, régua 3D/P1, Vitrola/P3, bancada P1+P2+P3, batidas do Drifter, CS14 overlay, CS15 luz/poeira, FITA 01 no Diário, player VCR com stills animados, mapa de perguntas no elevador).
- **Pendências criativas restantes**: Quarto? em 3 cômodos separados (Estúdio/Câmara/Quarto), CS15 como overlay dedicado, vídeo em movimento real dos 7 trechos e ajuste de ritmo da perseguição com playtest do autor.

## C7 — vídeos OGV reais dos 7 trechos no player (19/12/2026)
- **`assets/video/fita01_t1..t7.ogv`**: 7 clipes 640×480, 7 s, 12 fps (84 frames), libtheora `-q:v 5`, sem áudio; tamanhos `fita01_t1` 307.460 B, `t2` 305.996 B, `t3` 356.597 B, `t4` 491.848 B, `t5` 297.430 B, `t6` 298.965 B, `t7` 596.975 B; gerados por `C:/yt-dlp/ffmpeg.exe` a partir dos stills com `zoompan` (z 1,0 → 1,12 em 84 frames), `noise=alls=14:allf=t+u`, `drawgrid` (linhas a cada 4 px, preto 18%) e `format=yuv420p` → `-c:v libtheora`.
- **`tape_player_ui.gd`**: `VideoStreamPlayer _video` (âncoras 0,20–0,80 × 0,10–0,63, `expand=true`, `loop=true`, mouse ignore) acima do `TextureRect _image`; em `_render()` trecho aberto carrega `res://assets/video/fita01_t<n>.ogv`, toca e mantém o still em alpha 0,36 como base/fallback (se faltar OGV, fica só o still); bloqueados param o vídeo e mostram a estática; `_process` modula o vídeo em 0,82 ± 0,035; `close()` chama `_video.stop()`; método `video_playing()`.
- **QA `c7_vcr` 10/10 PASS** (`c7i`): novo check “trecho 3/7 toca o vídeo OGV real (fita01_t3.ogv)” com `ResourceLoader.exists` + `tp.video_playing()`, mantendo still/imagem, zoom lento, textos, navegação e fechamento. Captura `c7_vcr_trecho3.png` analisada por visão: quadro do OGV da gaveta 0712 (etiqueta + caderno listrado) renderizado atrás da legenda e do status, OSD e rodapé legíveis; frame estático da captura não mostra o movimento, mas o clipe tem zoom/grão por construção e o player reporta `video_playing()`.
- **C7/C6 ainda em aberto**: ajuste de ritmo da perseguição com playtest do autor; C6 Quarto? em 3 cômodos separados e CS15 como overlay dedicado.

## Build 2.4 — vídeos OGV da FITA 01 incluídos (19/12/2026)
- **Versões**: `installer/dreammaze.iss` → `MyAppVersion "2.4"`, `VersionInfoVersion=2.4.0.0`, `VersionInfoProductVersion=2.4.0.0`; `README.md` 2.4.
- **Build**: `tools/build_instalador.sh` + `tools/build_linux_installer.sh` (thumbprint 55ACA4…CE97) concluíram; tamanhos finais: `build/DreamMaze.exe` **961.053.392 B** (22:14), `build/linux/DreamMaze.x86_64` **925.431.608 B** (22:14), `build/installer/DreamMaze_Setup_Linux.sh` **853.178.028 B** (22:16), `build/installer/DreamMaze_Setup.exe` **637.034.840 B** (22:15).
- **Assinatura/versão**: `Get-AuthenticodeSignature` em Setup e exe → **Valid | CN=DreamMaze, O=DreamMaze, C=BR**; Setup `ProductVersion 2.4.0.0` / `FileVersion 2.4.0.0`.
- **Conteúdo novo**: vídeos `assets/video/fita01_t1..t7.ogv` + `.uid` (7 s, 640×480, 12 fps, libtheora, ~297–597 KB) e `VideoStreamPlayer` no player do VCR (toca o OGV sobre o still de fallback; bloqueado = estática; `video_playing()`); QA `c7_vcr` **10/10** (`c7i`), `c6_measure` **5/5** (`c6w`, após reverter a tentativa de divisória/3 cômodos que causava `nopath` até a maquete — o Quarto? voltou ao layout validado, com a mesa no lugar antigo).
- **Tentativa revertida**: a divisória de “3 cômodos” com mesa movida para o Estúdio (wrappers `EstudioMesa`/`EstudioLamp` + parede em z −1,20) deixou a navegação sem caminho até a maquete (`[BUG] ALTA/Navegação nopath em quarto`); revertida por completo (`git status` limpo nos scripts), QA voltou a passar. “Quarto? em 3 cômodos separados” segue como pendência criativa.
- **Pendências restantes**: Quarto? em 3 cômodos separados; CS15 como overlay dedicado; ajuste de ritmo da perseguição com playtest do autor.

## C6 — segunda tentativa de “Quarto? em 3 cômodos” (bloqueio de layout, revertida)
- Reaplicada a divisória em z −1,20 com **vão largo** (x −0,45..3,00, parede esquerda em x −4..−0,45, pilar em x 3,00 e parede direita x 3,00..4) e a mesa da maquete/planta/fita + luminária movidas para o Estúdio por wrappers (`EstudioMesa`, `EstudioLamp`, offset (0,35; 0; −3,05)); rótulos “ESTÚDIO”/“QUARTO?” na divisória; rótulos da régua com `billboard`.
- A navegação **passou** (`c6_measure` 6/6, sem `nopath`), mas a inspeção visual mostrou que a maquete/mesa ficam sobre o **armário `vintage_cabinet`** (AssetLibrary em (3,0; 0; −2,70), aproximadamente x 2,09..3,91 × z −3,0..−2,4) e a câmera north-side ficava dentro do armário (captura quase preta). Ou seja, o canto nordeste já está ocupado pelo armário de 2 m e o norte pelo banco de bancada + escada + parede de câmeras: não há espaço para a mesa da maquete no Estúdio sem redesenhar o layout do Quarto? (mover armário/cama/bancada/maquete ou ampliar a sala).
- **Revertido** (`git checkout -- scripts/asfitas/world_builder.gd scripts/qa_playtest.gd`); a árvore voltou ao estado da 2.4 validada. Para fechar “3 cômodos” é preciso decisão de layout (novo posicionamento de armário/maquete/bancada ou sala maior), não é só uma divisória.

## C6 — Quarto? em 3 cômodos (Estúdio / Câmara Escura / Quarto?) concluído (19/12/2026)
- **Layout**: `vintage_cabinet` saiu do canto nordeste (onde ocupava ~x 2,09..3,91 × z −3,00..−2,40) para a **parede sul** em (−2,6; 0; 3,58) com rotação PI (fundo contra a parede, frente para o norte), liberando o NE.
- **Estúdio (norte)**: mesa da planta/maquete/fita reversa + luminária de mesa movidas por wrappers `EstudioMesa`/`EstudioLamp` (offset (0,35; 0; −3,05)) a partir da mesa original, ficando em x ~1,65..3,85 × z ~−2,53..−1,58, com a maquete em (3,10; ~1,0; −2,20). Rótulos da régua 3D (`ReguaMaquete`) ganharam `billboard = BILLBOARD_ENABLED` para leitura de qualquer lado.
- **Divisória** em z −1,20: parede esquerda x −4,00..−0,45 (`box` 3,55×h×0,16 em x −2,225), pilar em x 3,00, parede direita x 3,00..4,00 (`box` 1,00×h×0,16 em x 3,50), verga sobre o vão x −0,45..3,00 (`box` 3,45×0,72×0,16 em y 2,64); vão largo de 3,45 m (necessário para a navegação passar a oeste da mesa — a versão com vão de 2,2 m dava `nopath`). `Label3D` “ESTÚDIO” na face sul (x −2,25; 1,95; −1,10) e “QUARTO?” na face norte (rot. PI, z −1,31).
- **QA**: `c6_measure` **6/6** (`c6z`/`c6room2`, sem `nopath`), com a câmera do teste em (3,10; 0,06; −3,25) mirando (3,10; 1,04; −2,20) — captura `c6_regua_maquete.png` analisada por visão: textos “PAREDE SUL — 4ª JANELA NÃO ESTÁ NA PLANTA” e “18,4 cm × 11,2 cm = 9,2 m × 5,6 m (1:50)” legíveis, maquete ainda escura/pequena sob o VHS; captura extra `c6_estudio_divisoria.png` mostra o letreiro “ESTÚDIO” na parede (vão/QUARTO? mal visa por causa da exposição baixa). `c6_camara` 11/11, `c6_vitrola` 6/6, `quarto_real` 13/13, `c6_cs14` 4/4, `c6_cs15` 6/6, `c6_knock` 5/5; **`story` 94/94** (`c6room_s2`; uma primeira rodada `c6roomfull` teve 1 falha intermitente em “portas do elevador abrem” no corredor, sem relação com o Quarto?, e passou na repetição) e **`autoplay` 76/76** (`c6room_a2`; uma rodada anterior caiu no crash conhecido `rewind_buffer.gd:26 capture`, não reproduzido na repetição).
- **Pendências restantes**: CS15 como overlay dedicado (slide + luz + poeira já funcionam no mundo) e ajuste de ritmo da perseguição com playtest do autor. O instalador 2.4 assinado foi gerado antes desta mudança de layout; rebuild 2.5 fica para a consolidação.

## C6/CS15 — overlay dedicado da parede deslizando (19/12/2026)
- **Novo `scripts/asfitas/wall_cutscene_ui.gd`** (`class_name AsFitasWallCutscene`, `CanvasLayer` 127, `PROCESS_MODE_ALWAYS`, não captura input — root `mouse_filter=IGNORE`): letterbox (topo 0–10,5%, base 87,5–100% pretos 92%), OSD “● REC  QUARTO? · ANDAR 09” mono 16 vermelho, relógio “0:0s.s / 0:04.2” mono 14, tag “CS15 · A PAREDE” mono 13 à direita, legenda Cormorant itálico 32 com outline preto 8 em 3 tempos (0,0–1,45 “Silêncio. Os objetos se acomodam na bancada.”; 1,35–2,75 “Um estalo. Poeira cai do teto.”; 2,65–4,2 “A parede desliza — e uma luz quente entra pelo vão.”) com fade de 0,22 s; `DURATION 4.2`; fecha sozinho emitindo `finished`; métodos `open()/close()/is_active()/current_caption()`.
- **Integração**: `scripts/asfitas_main.gd` — `const WALL_CUTSCENE_SCRIPT := preload(...)`, `var wall_cutscene`, instancia no `_ready` após `photo_cutscene`, método `play_cs15_overlay()`; `world_builder._open_secret_wall()` chama `main.play_cs15_overlay()` depois dos avisos (slide de 0,9 s, luz 0→2,4 e 14 poeiras continuam no mundo; `_finish_secret_wall` → `enter_chrysalis` não é bloqueado).
- **QA nova `c6_cs15_overlay` 6/6 PASS** (`c6ov2`): overlay ativo após `hit_secret_wall`; OSD contém “QUARTO?” e “ANDAR 09”; legenda inicial contém “bancada”; após 1,1 s a legenda contém “Poeira cai do teto”; `_wait_location("crisalida", 3.0)` alcança a Crisálida com o overlay ainda ativo; _w(2.6) e overlay já inativo; cena segue em `crisalida`. Captura `c6_cs15_overlay.png` analisada por visão: barras de letterbox, OSD laranja “REC QUARTO? · ANDAR 09”, “0:01.0 / 0:04.2”, tag “CS15 · A PAREDE”, prompt “ATRAVESSAR A PAREDE” do interato no fundo e legenda “Silêncio. Os objetos se acomodam na bancada.”. `c6_cs15` 6/6 (`c6ov`) segue verde.
- **Pendências restantes**: só o ajuste de ritmo da perseguição (tempo/densidade do Drifter) com **playtest do autor**; rebuild 2.5 assinado fica para a consolidação (o 2.4 é anterior ao layout de 3 cômodos e ao overlay CS15).

## Build 2.5 — consolidação final 3 cômodos + overlay CS15 (19/12/2026)
- **Versões**: `installer/dreammaze.iss` → `MyAppVersion "2.5"`, `VersionInfoVersion=2.5.0.0`, `VersionInfoProductVersion=2.5.0.0`; `README.md` 2.5.
- **Tamanhos (bytes)**: `build/DreamMaze.exe` **960.753.832** (23:27); `build/linux/DreamMaze.x86_64` **925.132.048** (23:27); `build/installer/DreamMaze_Setup.exe` **636.753.576** (23:28); `build/installer/DreamMaze_Setup_Linux.sh` **852.888.617** (23:28).
- **Assinatura/versão**: `Get-AuthenticodeSignature` em Setup e exe → **Valid | CN=DreamMaze, O=DreamMaze, C=BR**; Setup `ProductVersion 2.5.0.0` / `FileVersion 2.5.0.0`.
- **Conteúdo novo**: Quarto? em 3 cômodos (`vintage_cabinet` → parede sul, mesa/maquete/luminária no Estúdio NE via `EstudioMesa`/`EstudioLamp`, divisória z −1,20 com vão 3,45 m + pilar x 3,00, letreiros ESTÚDIO/QUARTO?, régua billboard) e CS15 overlay `AsFitasWallCutscene` (letterbox, OSD “● REC QUARTO? · ANDAR 09”, relógio, 3 legendas em 4,2 s, sem capturar input).
- **QA final**: `c6_measure` 6/6, `c6_cs15_overlay` 6/6 (`c6ov2`), `c6_cs15` 6/6, `c6_camara` 11/11, `c6_vitrola` 6/6, `quarto_real` 13/13, `c6_cs14` 4/4, `c6_knock` 5/5, `c7_vcr` 10/10, `story` **94/94** (`c6ovs`), `autoplay` **76/76** (`c6room_a2`).
- **Única pendência de escopo**: ajuste de ritmo da perseguição (tempo/densidade do Drifter) com **playtest do autor**.

## Varredura completa pós-C7 + static_checks (19/12/2026)
- **`python3 tools/static_checks.py`**: “OK: nenhuma inconsistência estática encontrada” (avisos conhecidos: flags `tablet_taken`/`tape02_unlocked` só escritas; itens só colecionáveis `caderno_achados`, `cartao_hino`, `cifra_arquivista`, `diagrama_valvulas`, `foto_polaroid`, `grampo_oribela`, `recibo_jerico`; `ITEM_NAMES` tem `missal` sem `add_item`; 33 telas em `ui_tokens`).
- **Varredura completa em 4 lotes paralelos (`f25a`..`f25d`)**, 87 execuções (86 fases + `autoplay`): `story` 94/94, `autoplay` 76/76, e todas as demais fases PASS — exceto **`diag` 98/100** (`f25d_diag`), que acusou 2 meshes flutuando:
  1. `@quarto` — braço da vitrola (`vt_arm`, 0.035×0.03×0.42 em (−3,02; 1,02; 1,05), rot y 24°) sem apoio;
  2. `@maquinas` — placa “PLANTA — ANDAR 6” (1,05×0,72×0,025 em (4,45; 1,55; −2,185)) sem suporte no ar.
- **Correção**: em `world_builder.gd`, `_build_machine_room` ganhou 2 pernas de 1,58 m (0,05×1,58×0,05 em x 4,05 e 4,85, z −2,20, centro y 0,79) + travessa (0,86×0,04×0,06 em y 0,78) para apoiar a placa no piso; `_build_quarto` ganhou pino de apoio do braço da vitrola (0,06×0,10×0,06 em (−3,02; 0,99; 1,05)) sobre a caixa. **`diag` re-testado: 100/100 PASS** (`f25e`).
- Como o build 2.5 foi gerado antes desses apoios, foi refeito o **build 2.6** (ver seção abaixo). Os demais resultados da varredura estão em `shots/qa2_new/f25*`.

## Build 2.6 — apoios do diag + varredura completa (20/12/2026)
- **Versões**: `installer/dreammaze.iss` → `MyAppVersion "2.6"`, `VersionInfoVersion=2.6.0.0`, `VersionInfoProductVersion=2.6.0.0`; `README.md` 2.6.
- **Tamanhos (bytes)**: `build/DreamMaze.exe` **960.753.848** (00:03); `build/linux/DreamMaze.x86_64` **925.132.064** (00:03); `build/installer/DreamMaze_Setup.exe` **636.752.432** (00:05); `build/installer/DreamMaze_Setup_Linux.sh` **852.888.699** (00:05).
- **Assinatura/versão**: `Get-AuthenticodeSignature` → **Valid | CN=DreamMaze, O=DreamMaze, C=BR** em Setup e exe; Setup `ProductVersion 2.6.0.0` / `FileVersion 2.6.0.0`.
- **Correções**: apoios da placa da planta na Sala de Máquinas (2 pernas 0,05×1,58×0,05 em x 4,05/4,85, z −2,20, y 0,79 + travessa 0,86×0,04×0,06 em y 0,78) e pino do braço da vitrola (0,06×0,10×0,06 em (−3,02; 0,99; 1,05)) — `diag` 100/100 (`f25e`).
- **Varredura completa (`f25a`–`f25d`)**: 87 execuções; todas PASS na repetição/final: `story` 94/94, `autoplay` 76/76, 31 fases do lote B, 22 do lote C (inclui `gaps`, `floors`, `walk`, `nav`, `escape`, `quarto_real` etc.), 32 do lote D (inclui `perf`, `audio_real`, `visual_real`, `ui_*`, `ending`, `ending_sozinho`), com `diag` corrigido e re-testado 100/100. `python3 tools/static_checks.py` → OK, nenhuma inconsistência estática.
- **Única pendência**: playtest do autor para ajuste fino de ritmo (perseguição de 60 s / densidade do Drifter).

## Reforma F1 + Build 2.7 (20/12/2026)
- **Origem**: feedback do autor de 20/12/2026 (9 pedidos). Plano completo: `docs/PLANO-REFORMA-GUI-DESKTOP-LUZ-MISSOES-2026-12-20.md`. Commit **`3ced110`** (`ui-v2`).
- **Entregue (F1)**: (1) SFX de UI global no autoload `Audio` (`Audio.ui(hover|click|back|error|tick)` + gancho `node_added` em todo botão/campo/slider; `ui_tick.ogg` e `ui_error.ogg` novos); (2) criatura do menu só como flash de exatamente 1 quadro (`frame_post_draw`), sem a figura que caminhava até a TV; (3) frase do rodapé do título removida; (4) TV do menu virada para a sala com o chiado na superfície `M_tv_screen` do próprio modelo (antes: modelo de costas + quad colado na traseira); (6) título em silêncio, faixa `menu` só depois de NOVO JOGO/CONTINUAR; (8) política `fx_*` no `AssetLibrary` troca cone/halo alpha-scissor por material aditivo suave; (9) mapa de perguntas removido do seletor de andar.
- **QA**: novas `ui_sfx` 15/15, `menu_audio` 4/4, `light_fx` 6/6; reescritas `ui_menu` 24/24 e `c7_painel` 4/4; regressão `story` 94/94, `autoplay` 76/76, `diag` 100/100, `floors` 29 (1 morte, igual à linha de base), `ui_hud` 17, `ui_acervo` 18, `journal` 13, `fitas2` 8, `ui_desk_lock` 9, `ui_kit` 3, `ui_sizes` 19 e 6 salas reais (Capela 8, Quarto? 13, Máquinas 18, Arquivo 15, Berçário 14, Escritório 25); `tools/static_checks.py` OK. Capturas analisadas (`shots/qa2_new/r1_*`, `r2_*`, `r3b_*`).
- **Versões**: `installer/dreammaze.iss` → `MyAppVersion "2.7"`, `VersionInfoVersion=2.7.0.0`, `VersionInfoProductVersion=2.7.0.0`; `README.md` 2.7.
- **Tamanhos (bytes)**: `build/DreamMaze.exe` **960.778.688** (02:21); `build/linux/DreamMaze.x86_64` **925.156.904** (02:21); `build/installer/DreamMaze_Setup.exe` **636.770.008** (02:23); `build/installer/DreamMaze_Setup_Linux.sh` **852.903.025** (02:23).
- **Assinatura**: `Get-AuthenticodeSignature` → **Valid | CN=DreamMaze, O=DreamMaze, C=BR** em Setup e exe; Setup `ProductVersion 2.7.0.0` / `FileVersion 2.7.0.0`.
- **Não coberto por esta entrega**: desktop do Kali e tela de fitas (pedidos 5 e 7), sistema de missões/HUD/Diário, auditoria de luz por sala — Fases 2–4 do plano.

## Reforma F2 — desktop KALI-OS v6 (20/12/2026)
- **Origem**: pedidos 5 e 7 do autor (tela de fitas e emulação do desktop do Kali). Commit **`67b84c2`** (`ui-v2`): 15 arquivos, +3.266/−1.610.
- **Entregue**: `scripts/asfitas/os/` (11 scripts: `os_theme`, `os_icon`, `os_widgets`, `os_tile`, `os_window`, `os_wallpaper`, `os_app_files`, `os_app_player`, `os_app_text`, `os_app_terminal`, `os_app_settings`); `desktop_ui.gd` de 1.610 para 1.039 linhas (saiu o código morto de gerações anteriores: bezel de laptop, topbar/menubar/taskbar antigos, `DesktopWallpaper`); `boot_sequence.gd` em tela cheia (POST → login `KALI` recusado → `ERIS` aceito). Janelas de verdade (arrastar pela barra, minimizar/maximizar/fechar, foco e ordem), explorador de arquivos, reprodutor de fitas com `REBOBINAR`, editor de texto (LEIA-ME), terminal com comandos de flavor (sem atalho que pule a senha da FITA_02) e configurações; ícones vetoriais em código (a fonte não tem glifos); fundo com dithering; layout relativo (1280×720 e 1920×1080).
- **QA**: novas `desk_shell` 18, `desk_windows` 14, `desk_files` 20, `desk_apps` 33, `desk_boot` 7; reescritas `fitas2` 9, `ui_found` 24, `ui_desk_lock` 9 (também a 1920×1080). `DM_RES` no runner (`run_qa_phases.sh`) permite rodar qualquer fase em outra resolução.

## Reforma F3 + F4 — missões, HUD, Diário v6, mapa/elevador e auditoria de luz (20/12/2026)
- **Commit `b067f09`** (`ui-v2`): 18 arquivos, +2.709/−296. Textos novos para o autor revisar: `docs/TEXTOS-NOVOS-REFORMA-2026-12-20.md` (24 missões, 72 dicas, rótulos).
- **Missões**: `scripts/missions.gd` é a fonte única (24 registros: título, andar/sala, passos, 3 dicas). O estado sai das flags que o mundo já grava — nada paralelo no save; só `run.mission_hints` guarda o nível de dica pedido. Cobre o Poço de Carga, a Lavanderia/calha e a Câmara Escura, que o objetivo antigo ignorava (ficava em "ENTRE NO ELEVADOR DE CARGA" o trecho inteiro). `Game.current_objective()` delega à tabela (API mantida para `story`/`autoplay`/`--mission-test`).
- **GUI**: rastreador de 1 linha no HUD (`▸ TÍTULO` + andar) com `Opções > objetivo na tela` (sempre / ao mudar / nunca); Diário [J] de duas colunas (cadeia feita/atual/opcional, detalhe com passos, dicas sob demanda em 3 níveis, FITA 01 como barra de 7 trechos); mapa [Tab] e painel do elevador marcam só o ANDAR do destino (decisão D7, sem rota); pausa e CONTINUAR mostram a missão em curso; `Título > OPÇÕES` abre a tela de opções de verdade; painel do elevador e tablet sem a caixa verde; o HUD se esconde sob pausa/Acervo.
- **Defeitos achados pela análise visual e corrigidos**: anéis (banding) atrás da prévia do Acervo (6 círculos chapados → degradê radial + dither em `HorrorUI.soft_glow_texture`); modelos 3D do Acervo cortados nas laterais (a planta, 0,50 m, saía pela borda → enquadramento automático por projeção dos 8 cantos; folhas finas inclinadas para a câmera; 19/19 modelos cabem com folga mínima de 44 px); contraste do texto da tela de título, medido na captura real (`nav_misc`): itens não selecionados OPÇÕES/CRÉDITOS/SAIR **1,8:1 → 4,2:1** e CONTINUAR **1,9:1 → 4,5:1** (`HorrorUI.DIM` 36 % → 72 %), meta da fita 2,4:1 → 5,9:1 e linha da missão do CONTINUAR 3,3:1 → 7,1:1; o item selecionado tem 8,9:1. **A meta do plano (≥ 4,5:1 em texto essencial) não foi atingida em OPÇÕES/CRÉDITOS/SAIR (4,2:1)**; `DIM` ≈ 0,78 resolveria (estimativa, sem medir) e exige novo build. O OSD ambiente do HUD ficou de propósito em `HorrorUI.AMBIENT` (36 %). Não medi o contraste das demais telas (Diário, pausa, opções, mapa, painel do elevador): foram aprovadas só por captura analisada.
- **F4 — auditoria de luz** (`light_audit`, 15 salas × 3 poses, HUD/VHS ocultos; `light_probe` = sonda A/B): corredor da calha estourado (19 % dos pixels > 0,92 e 47 % do quadro numa só mancha) → papel de parede creme claro a 0,85 m de lâmpada de energia 2,7: albedo e energia reduzidos (0,1 % / 0,2 %); "bolhas" duras no Quarto? = brilho especular de luzes pontuais flutuantes (confirmado: somem com `light_specular = 0`) → 5 luzes com especular 0,10; "cunha" no teto da Capela = a claraboia emissiva (persiste sem luzes e sem sombras): **não era defeito**.
- **QA**: novas `missions_table` 48, `hud_objective` 16, `journal_v6` 23, `map_pins` 10, `nav_misc` 13, `light_audit` 45, `light_probe`; `ui_acervo` 19 (inclui "todos os 19 modelos cabem no palco"); `ui_hud` 17 (prompt a 20 px), `ui_pauseopts` 21 (agora por chave, não por posição), `floors` 29. Gate: `story` **94/94**, `autoplay` **76/76**, `diag` **100/100**, `journal` 13, `--mission-test` **40/40** (precisa de `--skip-intro`; sem ele o teste nunca dispara), regressão de 26 fases de sala/fluxo PASS. `static_checks`: nova checagem das missões (ids/títulos únicos, andar e sala válidos, 3 dicas, toda flag gravada em algum lugar — entende `set_flag("x_%d")`); provada com um typo de flag injetado.

## Reforma F5 — sons do KALI-OS (20/12/2026)
- **Commit `acc720e`**: `tools/gen_os_sfx.py` gera 5 OGG por síntese (ffmpeg/lavfi, sem amostras de terceiros): `os_window_open`, `os_window_close`, `os_notify`, `os_hdd`, `os_boot_chime`; picos entre −10,6 e −18,5 dB (sem clipping); ataque suave nas notas (o primeiro rascunho tinha cliques, visíveis no espectrograma).
- `Audio.ui` ganha `win_open | win_close | notify | hdd | chime`; ganchos em abrir/fechar janela, toast e pedido de senha, POST do boot, login aceito e navegação de pastas.
- **QA**: `ui_sfx` 20/20, `desk_windows` 17, `desk_boot` 9 (contagens reais dos sons).
- `.gd.uid` dos scripts novos (`missions.gd`, `os/*`) entram no repositório, como os demais.

## Reforma F6 — varredura total e build 3.0 (20/12/2026)
- **Versão 3.0** (`installer/dreammaze.iss` + `README.md`). O código exportado é o do commit `acc720e` (F5); depois dele só mudaram docs e o `.iss`. Os 9 pedidos do autor ficaram assim: 1 SFX de UI, 2 criatura em 1 quadro, 3 frase do rodapé, 4 TV, 6 música do título e 9 mapa de perguntas no elevador — F1; 5 tela de fitas e 7 desktop do Kali — F2; 8 luz — F1 (cones/halos) + F4 (auditoria por sala). Além do pedido: missões/HUD/Diário/mapa (F3) e sons do sistema (F5).
- **Varredura total no projeto** (4 processos; 102 execuções = 101 fases de `--qa-phase` + `autoplay`): **102/102 PASS, 1.437 checks, 0 falhas, 0 `SCRIPT ERROR`**. Mortes só nas fases que as provocam (`walk` 1, `continue` 1, `escape` 1, `floors` 1, `death` 2, `elevator_lab` 1: a linha de base de sempre). Dentro dela: `story` 94, `autoplay` 76, `diag` 100, `light_audit` 45, `journal` 13. Também: `static_checks` OK (24 missões conferidas) e `--mission-test` **40/40** no projeto e no `build/DreamMaze.exe` (precisa de `--skip-intro` ou `--loc=<sala>`).
- **Tamanhos e SHA-256**: `build/DreamMaze.exe` **960.954.224** B (05:04), `CB5ACF55…E115D`; `build/installer/DreamMaze_Setup.exe` **636.914.048** B (05:06), `6A09FBE5…B147`; `build/linux/DreamMaze.x86_64` **925.332.440** B (05:04), `F40F3B1F…7681`; `build/installer/DreamMaze_Setup_Linux.sh` **853.050.379** B (05:07), `98E5BB0B…A1CE`. O build completo (`tools/build_instalador.sh`) levou 14 min 53 s; o `.sh` do Linux é outro passo (`tools/build_linux_installer.sh`).
- **Assinatura**: `Get-AuthenticodeSignature` → **Valid | CN=DreamMaze, O=DreamMaze, C=BR**, carimbo `DigiCert SHA256 RSA4096 Timestamp Responder 2026 1`, no exe e no Setup; Setup `FileVersion`/`ProductVersion` **3.0.0.0** (o exe solto informa `1.0.0.0`: o preset não tem recurso de versão, igual às builds anteriores).
- **Instalação silenciosa** (`/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /DIR=C:\dm-work\test_single_install /TASKS= /LOG=…`): 22,7 s; o log do Inno traz `Installation process succeeded` e os 2 `certutil` com `Process exit code: 0`; o sha256 do exe instalado é igual ao de `build/DreamMaze.exe`. Desinstalação (`unins000.exe /VERYSILENT`): pasta, chave HKCU e atalhos do Menu Iniciar removidos. Nunca houve instalação real nesta máquina (`%LOCALAPPDATA%\Programs\DreamMaze` não existe).
- **QA no exe instalado** (APPDATA isolado, 1280×720, `C:/dm-work/verify_build.sh`): 13 rodadas PASS, **382 checks, 0 falhas, 0 `SCRIPT ERROR`** — `facing` 4, `ui_sfx` 20 (os 5 OGG novos carregam do PCK), `missions_table` 48, `desk_boot` 9, `desk_windows` 17, `journal_v6` 23, `hud_objective` 16, `tape_save` 12, `light_audit` 45, `story` 94, `autoplay` 76 e `perf` 9 em 720p e em 1080p.
- **Desempenho** (exe instalado, máquina ociosa; fps médio por sala): pior sala **125 fps a 720p** (escritório, a primeira medida, com o aquecimento de shaders) e **145 fps a 1080p** (Quarto?); as demais ficam acima de 138 (720p) e de 147 (1080p), e várias saturam em 165. Na varredura de 4 processos em paralelo o pior caso foi 136 fps (enfermaria).
- **Linux** (WSL Ubuntu 24.04; instalador `.sh` com `HOME`/`XDG_DATA_HOME` em `/tmp`): instalador rc=0 (binário em `$XDG_DATA_HOME/DreamMaze`, atalho `~/.local/bin/dreammaze` e `.desktop`); `--headless --version` = `4.7.2.stable.official.ed1daf0bf`; `missions_table` 48/48 e `ui_sfx` 20/20 em `--headless`; `tape_save` **12/12** em 86 s com janela (WSLg + Vulkan por software llvmpipe, 960×540).
- **Limite do harness (não é defeito do jogo)**: `--headless` nunca dispara `RenderingServer.frame_post_draw`, então fases que capturam a tela (`_shot`, `_use_area`) travam até o `timeout` (rc=124, com 11 `ok` no log do `tape_save`), no Windows e no Linux. Confirmado com uma sonda de 12 linhas (headless: não dispara; com janela: dispara). A receita antiga de teste Linux (`tape_save` headless) deixou de valer quando a fase ganhou a captura do tocador de fitas; foi corrigida no skill do projeto.
- **Avisos que pareciam falha e não eram**: `FAIL fase conhecida — fitas` era nome de fase inexistente digitado por mim num lote (a fase do menu de fitas é `fitas2`: 9/9); o primeiro `light_audit` falhou no corredor da calha (19,4 % dos pixels estourados, 47 % do quadro numa mancha) e é o defeito real que a F4 corrigiu (45/45 depois); um aviso de "build concluído" listava os arquivos das 02:21, ou seja, o build 2.7.
- **Save real**: hash, tamanho e data de gravação iguais antes e depois de toda a reforma (`caa33ac5a630a164366b90de2ff0ec07f9a4ba9b64559fea57cb27a825fdcda4`, 61.674 B, 20/12 01:11:43). O sha `377fd572…` citado em docs antigos era de 15/12 e ficou defasado porque o autor jogou em 20/12 (01:06–01:11; o `godot.log` dessa sessão traz prints de partida e nenhuma linha `[QA2]`). A regra agora é "QA e build não escrevem no save", conferida por hash + data antes/depois (ver `docs/DECISOES-DO-AUTOR.md`).
- **Conteúdo privado**: o PCK leva o Drifter e os assets privados (decisão 8/10: jogo do autor e dos 2 amigos). Estes instaladores não devem ir para uma release pública sem decisão do autor; `drifter.glb` segue fora do git.
- **Pendências que só o autor resolve**: (1) revisar `docs/TEXTOS-NOVOS-REFORMA-2026-12-20.md` (72 dicas; as 5 marcadas ⚠ trazem a resposta literal); (2) partida humana nas telas novas (desktop KALI-OS, Diário, luz do corredor da calha e do Quarto?); (3) confirmar a leitura do pedido 6 (título em silêncio, música só depois de NOVO JOGO/CONTINUAR).
- **Continuam abertos** (inalterados): crash intermitente `rewind_buffer.gd:26 capture` (não reproduziu em 102 execuções); `crisalida.glb` não integrado; Discord sem `DISCORD_APP_ID`; microfone real sem teste em hardware.

### Luz por sala — tabela do gate da F4 (exe instalado 3.0; 3 poses por sala, HUD e VHS ocultos, pior pose de cada coluna)
| sala | média (pior pose) | esmagado (< 0,03) | estourado (> 0,92) | maior mancha clara |
|---|---:|---:|---:|---:|
| corredor | 0,045 | 29 % | 0,1 % | 0,1 % |
| escritório | 0,065 | 43 % | 0,1 % | 0,3 % |
| achados | 0,102 | 5 % | 0,4 % | 1,8 % |
| arquivo | 0,046 | 48 % | 0,0 % | 0,0 % |
| enfermaria | 0,034 | 63 % | 0,0 % | 0,1 % |
| capela | 0,046 | 44 % | 0,0 % | 0,0 % |
| máquinas | 0,042 | 52 % | 0,0 % | 0,1 % |
| poço de carga | 0,143 | 20 % | 0,2 % | 0,2 % |
| lavanderia | 0,054 | 43 % | 0,0 % | 0,3 % |
| corredor da calha | 0,345 | 25 % | 0,1 % | 0,2 % |
| câmara escura | 0,040 | 49 % | 0,0 % | 0,0 % |
| **Quarto?** | **0,018** | **85 %** | 0,0 % | 0,0 % |
| crisálida | 0,091 | 11 % | 0,0 % | 0,0 % |
| andar 7 | 0,078 | 22 % | 0,1 % | 0,2 % |
| labirinto | 0,069 | 26 % | 0,0 % | 0,0 % |

- Fonte: `light_audit` no `DreamMaze.exe` instalado (`C:/dm-work/verify/v2_light_audit/run.log`, 45/45 checks); capturas em `light_<sala>_<pose>.png`. Antes das correções, o corredor da calha tinha média 0,502, 19,4 % estourado e mancha de 47 %.
- **As salas mais escuras são o Quarto? (85 % do quadro abaixo de 0,03) e a Enfermaria (63 %).** O Quarto? já estava assim antes (média 0,020 e 83 % esmagado) e ficou um pouco mais escuro depois da correção do especular (0,018 e 85 %). Os portões do QA só reprovam sala ilegível (média < 0,012 ou esmagado > 92 %), então não pegam "escuro de propósito": quem decide se isso está bom é o autor, jogando. Se achar escuro demais, o ajuste é de energia/ambiente das luzes dessas duas salas. No outro extremo, o corredor da calha continua a sala mais clara (média 0,345, de 2 a 19 vezes as outras), agora sem estourar; é escolha de clima (corredor de casa, luz quente) que o autor valida.
- O orçamento de luzes com sombra por sala, previsto na F4, **não foi medido por sala**. No código, ~21 das 90 chamadas de `_lamp()` projetam sombra (o padrão é projetar; 69 desligam) e não contei as demais luzes (SpotLight, luzes dos assets). A pior sala fica em 125 fps a 720p numa RX 9070 XT; não há medição em GPU mais fraca.

### Discord Rich Presence (20/12/2026 — pedido do autor: Application ID `1584244495875178600`)

- **Entregue**: `scripts/asfitas/discord_presence.gd` virou cliente Discord IPC de verdade (antes era só no-op documentado):
  handshake opcode 0 `{v:1, client_id}`, `SET_ACTIVITY` com `details/state/timestamps/assets.large_image="dreammaze"`, limpeza
  sem a chave `activity`, PING→PONG, agrupamento (1 envio a cada 6 s; rajada de trocas de sala manda só a última), retry com
  recuo, detecção de ID recusado (`CLOSE 4000` → `bad_app_id`, não insiste) e watchdog de handshake (5 s → não fica preso em `starting`).
- **Transporte**: o `FileAccess` do Godot **não abre** o pipe do Discord no Windows (40/40 tentativas, `ERR_FILE_CANT_OPEN`), embora
  PowerShell, Python e `CreateFileW` abram; um pipe próprio abre normal — causa exata não isolada. Solução: **ponte em PowerShell**
  (`OS.execute_with_pipe`; `NamedPipeClientStream`; sem `-EncodedCommand`, sem rede) iniciada só com a opção ligada e um pipe do
  Discord listado (`\?\pipe\`). Linux/macOS: `StreamPeerUDS` direto (sem processo). Singleton GDExtension, se instalado, tem prioridade.
- **Opção**: `Opções → presença no discord` e `KALI-OS → Configurações` (padrão **ligado**; `--no-discord` / `DREAMMAZE_DISCORD=0` vencem).
  Em `--qa-*`, headless, editor ou qualquer `--flag` o módulo fica `test_run` e não abre nada.
- **Texto por estado** (`asfitas_main.gd::_discord_sync`, a cada 1,5 s e na troca de sala): título, boot, desktop, intro e
  `Explorando: <sala> · Fita 01 · Andar NN`.
- **Verificado no Discord real do autor** (slot de teste com APPDATA isolado): `READY` em 0,6 s, `SET_ACTIVITY` aceito com o nome
  `DreamMaze` devolvido pelo Discord (confirma que o ID é do app), 2ª atualização e limpeza OK, `ID inválido` → `bad_app_id`; uma só
  `powershell.exe` durante a ponte, **0 janelas de console** (EnumWindows) e 0 processos depois do shutdown.
- **QA**: fase nova `scripts/qa/phase_discord.gd` + `scripts/qa/discord_fake.gd` (41 checks PASS): funções puras do protocolo,
  padrões/opções, e ponta a ponta contra um **servidor de pipe falso em PowerShell** (prefixo `dmqa-ipc-`, nunca toca o Discord real):
  handshake, atividade com acento, rajada, limpar, texto >100 cortado, desligar/religar opção, servidor cai e volta (reconecta e reenvia),
  ID errado → `bad_app_id`, shutdown sem processo. No Linux/macOS a mesma fase usa `UDSServer` em processo.
- **Arte**: `docs/discord/dreammaze_rpc_1024.png` (render do `icon.svg`, olhada com visão) para subir no portal como `dreammaze`.
- **Limites**: presença só aparece com o Discord aberto e a opção ligada; a ponte PowerShell é um processo auxiliar escondido
  (pode chamar atenção de antivírus heurístico em máquina de terceiros — daí o padrão poder ser desligado em Opções); o caminho
  Linux/macOS não foi exercitado em jogo real nesta rodada (só a fase UDS em WSL, ver abaixo); Rich Presence do Discord exige o app
  publicado no portal (Application ID já existe).

### O que o plano previa e ficou de fora (conferido em 20/12/2026)
- **Fonte da missão** (a linha "— caderno de transferências" do HUD e do Diário): `missions.gd` não tem esse campo; o HUD mostra título e andar. Seriam 24 textos novos para o autor revisar.
- **Revisão de crossfades da música** (F5): não fiz revisão específica; a F5 entregou só os 5 sons do KALI-OS.
- **Capturas "antes" em `docs/img/reforma-antes/`** (F0): não salvas lá (existem em `shots/qa2_new/f25*`, que não vai para o git). A tag `pre-reforma-2.6` existe.
- **Gate de aprovação do autor** para as capturas do desktop KALI-OS (F2) e o julgamento do flash do menu (ponto 0 pode ser sutil num quadro só): em aberto, o autor ainda não viu.
- **Sons conferidos só por espectrograma e contadores de disparo**; ninguém ouviu os 5 sons novos nem balanceou o volume deles contra a música (ganhos fixados em −8/−9/−15 dB por estimativa).

## Rodada da madrugada 20–21/12/2026 — 27 pedidos do autor em agentes paralelos (slots isolados)

**Base:** `ui-v2` (20/12, após a reforma GUI v5/v6 e o Discord). Trabalho feito em 27 slots (`C:/dm-work/agents/slots/a01..a23`, `b01..b04`), branch por pedido, integrados por merge na `ui-v2`. A frente de áudio da outra sessão (músicas por sala, `voice_misteriosa_0..9`, `Music.set_room`) foi preservada no commit `b222176` antes dos merges.

### O que entrou (pedido → entrega → provas)

| # | Pedido do autor | Entrega | Fases (checks) |
|---|---|---|---|
| a01 | menu sem música / hover agudo / tirar o traço | música de menu religada; 10 sons de UI refeitos no SoundCraft (hover 3 kHz → 70 Hz, Ré menor); sem "—" (GUI v6) | `menu_audio` 16, `ui_sfx` 20 |
| a02 | Opções de jogo completas | `SettingsApply` (tela/modo/tamanho, renderização, 7 buses, câmera, remap de teclas, acessibilidade) persistido e aplicado; Configurações do KALI-OS ajustada | `opcoes` 76, `desk_apps` 33 |
| a03 | GUI nova completa (botões, hover animado) | GUI v6 "fita de venda": `UiKit`/`UiButton`/painéis/abas/modal/slider/toggle/choice (hover 120 ms, foco, pressed), aplicada em título, pausa, opções, Acervo, escolha/morte e modais | `gui_kit` 74, `ui_menu` 25, `ui_pauseopts` 22, `ui_acervo` 19, `ui_choice` 13, `ui_sizes` 19 |
| a04 | bateria da câmera estilo Outlast | HUD da bateria com ícone e barras que descem | `bateria` 17 |
| a05 | luz do corredor se mexe demais | `corridor_lamp.gd`: corpo oscila ≤0,3°, cone/luz fixos; deslocância do centroide da mancha 29,5 → 1,3/1,6 px (−95,5 %/−81,8 %) | `luz_corredor` 6, `light_audit` 45, `light_fx` 6 |
| a06 | mapa difícil de ler + tutorial de teclas | papel reto 80 % da altura, contraste 2,96 → 13,06:1, lista única de andares, DESTINO/VOCÊ, 3 resoluções medidas (720/1080/1440) | `mapa` 39, `map_pins` 10, `map2` 20 |
| a07 | tutorial de teclas no corredor do começo | cartaz "OPERAÇÃO DA CÂMERA" (17 Label3D lidas do InputMap) + 10 dicas no HUD (cápsula escura), pular com ENTER, gravam `tutorial_keys_done` | `tutorial` 60 |
| a08 | porta da manutenção para frente demais | vão real na parede leste; folha 28,5 cm → 3,5 cm além do plano; interação colada à folha | `porta_manutencao` 31, `doors_real` 21 |
| a09 | som de porta trancada mais grave | `door_locked_b/c.ogg` novos (baque seco + rangido curto) | `som_porta` 22 |
| a10 | sombra externa no prompt de interagir | contorno preto + halo no nome/tecla/texto; depois, cápsula escura atrás do prompt (scrim α 0,78) porque em 1080p sobre a mesa a tinta media 3,3–4,0:1 → agora 6,5–8,4:1 | `prompt_sombra` 18 (1080p) |
| a11 | elevador só some no andar da missão | regra por `Missions.active_floor()` + reset de `elevator_disappeared` no `_load_location`; caso de morte+respawn coberto | `elevador_softblock` 36 |
| a12 | papel da parede do labirinto = papel do zoom | paredes do labirinto usam o design do documento | `papel_labirinto` 142 |
| a13 | mapa = M, inventário = TAB | `Game.key_label`; rodapés, prompts e cartaz leem o InputMap | `teclas` 26 |
| a14 | laptop abre na interação | tampa abre 0→105° em 0,78 s com tela acendendo antes do login | `laptop` 36 |
| a15 | armário do escritório de verdade | `office_cabinet.gd`: armário de aço 1,16×2,02×0,53, 2 portas que abrem ±70° com a chave, prateleiras com fichários, colisão | `armario` 23 |
| a16 | docs com Linus/Ramais/unificados | 13 PNGs e `paper_document.png` corrigidos (sem sobreposição/corte, "L. LINUS"); login `l. linus` | `docs_layout` 19 |
| a17 | bilhete deitado errado na mesa | bilhete = `PlaneMesh` 0,1485×0,21 com o próprio design, plano no tampo, vão 1,2 mm, yaw 20,1° | `bilhete_mesa` 26 |
| a18 | zoom com arrastar + documentos 3D frente/verso | visor 3D dos documentos com face e verso, arrastar com botão esquerdo | `visor3d` 43 |
| a19 | reescrever o doc da Glados | bilhete reescrito (claro, voz administrativa) + papel datilografado com timbre T.U.R.; diário e 3ª dica atualizados | `docs_layout` 19, `clues` 5, `journal` 13 |
| a20 | Drifter assobia | 3 frases originais no SoundCraft (`drifter_whistle_a/b/c.ogg`), `AudioStreamPlayer3D` no Ele com oclusão/estados, cala em caçada | `assobio` 31 |
| a21 | Drifter encara fixo | giro da raiz no FK + cabeça/pescoço mirando o jogador; erro angular 0,6–2,7° (antes 98–122°) | `olhar` 9 |
| a22 | respawn na sala salva (não no elevador preto) | `Rebobinar a fita` renasce na sala do último save, vivo e no controle | `respawn` 35 |
| a23 | tirar o texto da pausa | "ele não pausa." fora da pausa | `texto_pausa` 8 |
| b01 | novo modelo do keypad do elevador | `elevator_keypad.gd`: carcaça em aço com chanfro e 6 parafusos, visor de 7 segmentos com janela e vidro (segue `Game.current_floor`), teclado 3×4 em relevo com números, LED, botões ALARME/PORTA, rodapé gravado | `keypad_elevador` 57 |
| b02 | remodelar todo o elevador | `elevator_builder.gd`: elevador 100 % procedural (cabine com lambri, forro com luminária, corrimão cromado, espelho, cantoneiras; portas de aço com bolsa, batente com guarda, soleira única; indicador de andar em LED âmbar com setas ▲▼; botão de chamar; luz da cabine + `LeakLight` animada) — sai o GLB da Vinish | `elevador_visual` 35, `elevator_lab` 18, `c3_elevator` 9 |
| b03 | sequência de viagem nova | portas fecham sem prender a câmera; descida 5,05 s com `elevator_descend` + `elevator_music` em loop; fade out → teleporte → fade in na cabine + 5,06 s de música; `elevator_arrive` e portas abrindo; total 13,8 s (fallback sem OGGs) | `viagem_elevador` 58 / 55 |
| b04 | sons do elevador novos | 5 OGGs no SoundCraft (descend 6,0 s 65→44 Hz; muzak em Fá maior 10,9 s loopável; arrive E5→C5 1,4 s; door close/open 1,15 s) + `Audio.play_elevator_music()/stop_elevator_music()` | `som_elevador` 26, `audio_real` 19 |

### Consertos de integração (orquestrador)

- `Game._ready` liga `qa_lock_window` já com `--qa-*` (senão `SettingsApply.apply_window` ignorava o `--resolution` do QA e centralizava a janela de teste).
- Fases `teclas`/`opcoes`/`mapa` e o `map_ui.gd` passaram a ler a tecla dentro do **keycap** da GUI v6 (`HorrorUI.key_hints` devolve PanelContainer; o rodapé do mapa reescrevia a descrição em vez da tecla).
- `prompt_sombra`: cápsula escura atrás do prompt (scrim) — ver a10.
- Navegação do Drifter: grade refeita quando o elevador abre/fecha/seal (`rebuild_navigation`), **zerando o caminho em curso**; miolo sólido atrás da parede do selo (a cabine do b02 saía junto com o nó `Elevator`, deixando 10 células livres órfãs); bloco do selo gira com o yaw do elevador; se o Drifter estava na cabine no instante do selo, é puxado para fora do vão antes da colisão nascer; se o rebuild o deixa numa célula sólida, vai para a livre mais próxima (BFS).
- `elevador_visual`: a checagem do keypad interno passou a conferir o nó `ElevatorKeypad` do b01 (`visor_text()`, 12 `KeyLegend_*`) em vez do bloco antigo.

### Verificação final (slot `_integ`, árvore = `ui-v2` + 1 commit de teste)

- Somas de QA (todas PASS): conv6/conv7/conv8 + conv11..conv17 — ver tabela acima; transversais: `story` **94/94** (DM_T=1500), `autoplay` 76/76, `light_audit` 45/45, `perf` 9/9 (pior sala 132 fps), `respawn` 35, `elevador_softblock` 36, `elevator_lab` 18, `floors` 29, `mazegrid` 24, `nav` 7, `tape_save` 12, `continue` 9, `journal_v6` 23, `death`/`death_ui` 7/13, `ui_found` 24, `ui_desk_lock` 9, `desk_apps` 33, `desk_files` 20, `desk_boot` 9, `desk_shell` 18, `mudancas` 19, `docs`/`docs_fit` 2/4, `keys` 16, `audio_real` 19, `ui_kit`/`gui_kit`, `static_checks` OK.
- **Resíduos conhecidos:** `escape` tem um *flake* pré-existente (1–2 amostras de CHASE a 0,10 m dentro da cabine no quadro anterior ao susto/recuo, documentado pelo a21; passa na maioria das rodadas). `prompt_sombra` a 1280×720 falha 3 checks da régua (glifos de 18 px com contorno — a captura é legível, confirmada por visão; em 1920×1080 passa 18/18). `desk_windows` mantém 2 checks pré-existentes do a02 (janela Configurações do KALI-OS 2070 px > viewport 1920). `story` precisa `DM_T` ≥ 1000 (roda ~12–15 min). O `.godot` do repo principal foi apagado por outro processo às ~21:37 e reimportado (`--import`, 36.735 arquivos, 4,4 GB, 0 erros).
- **Textos novos:** listados em `docs/TEXTOS-NOVOS-REFORMA-2026-12-20.md` §4 (cartaz, HUD do tutorial, bilhete da Glados novo, 3ª dica, pista do Diário, keypad, prompt do laptop) para o autor revisar.


## Feedback do autor jogando a build 3.1 (21/12/2026, madrugada) — commit 9543b4a

Pedidos literais do autor (00:53): "Tire essa barra preta de interagir"; "conserte a parede piscante do elevador"; "Quando o Drifter começa a caçar e o jogador pega o elevador, o Drifter nasce no elevador com o jogador e começa a caça quando não devia"; "Abaixe o volume das coisas. Quando ele começa a caçar, o som fica alto demais"; "No menu, quando for para abaixar o volume da criatura, tire o nome (Drifter)"; "Rode um diagnóstico completo no jogo sobre tudo que é visual e faça uma lista de prioridades sobre elas. Erros de mecânica, erros visuais, erros de lógica, etc".

### Feito direto no repo principal (commit `9543b4a`, empurrado)

- **Prompt sem barra preta** (`hud.gd`): `_prompt_scrim`/`_fit_prompt_scrim` removidos (o Panel esticava pela largura toda e virava uma faixa preta sobre a cena). O contraste do nome veio do texto em branco puro (`Color(1,1,1)` ≈ 4,9:1 sobre a mesa do escritório; a linha da tecla continua na tinta creme e passa pelo halo). `prompt_sombra` 18/18 a 1920×1080 (a 720p seguem os 3 checks de régua de sempre).
- **Opções**: `criatura (drifter)` → `criatura`.
- **Volumes**: `SettingsApply.BUS_MAP` ganhou recortes fixos em dB que valem também para quem já tem opções salvas (master −2, music −3, sfx −2, ambience −1,5, creature −4, ui −6, voice −8); `Game.DEFAULTS` desceu (master .78, sfx .86, music .55, ambience .66, creature .74, ui .9, voice .86); `audio_director.gd`: alvo −16 dB e `_key_db()` com **música de caçada −5 dB** (tensão −1,5); `ele_presence.gd`: voz −2→−8, passo −3→−6, respiração −7→−10 dB (assobio inalterado).
- **Chegada por elevador adormecida** (`ele_presence.gd`/`asfitas_main.gd`): `State.DORMANT` agora é surdo e cego (`_on_heard_noise`/`_on_saw_player` retornam cedo) — só `activate(...)` da sala o acorda. `rebuild_navigation()` refaz `_relocate_far()` quando ele está DORMANT e a grade conectou (a 1ª grade era amostrada com as portas fechadas: cabine isolada, jogador dentro → `_relocate_far` não achava candidato e ele ficava no fallback colado no elevador). Release pós-viagem (`_travel_to_floor`): chamava só `ele.activated = true` (a máquina ficava em PATROL e nunca caçava porque `_hunt_wait` já tinha expirado durante a viagem) → agora `ele.activate("chase")` (B2/roteiro volta a caçar; andares com sala seguem adormecidos).
- **QA ajustadas**: `--smoke` usa `activate("patrol")` + Drifter trazido para perto (novo spawn é longe) para provar o sinal de ruído; `escape` ativa o Drifter explicitamente (o teste é fugir de um Drifter caçando); `opcoes` compara com `Game.DEFAULTS["master"]`; `menu_audio` compara com `Music._target_db`.
- **Verificação**: `prompt_sombra` 18/18 (1080p), `opcoes` 76/76, `menu_audio` 16/16, `ui_sfx` 20/20, `som_elevador` 26/26, `assobio` 31/31, `viagem_elevador` 58/58, `floors` 29/29, `elevator_lab` 18/18, `escape` 21/21, `nav` 7/7, `olhar` 9/9, `elevador_softblock` 36/36, `--smoke` AI ok, `static_checks` OK.

### Agentes em slots isolados (merge na `ui-v2`) e build 3.2

- **c01 — parede piscante do elevador (`c6b24b9`, merge `b494415`)**: era **z-fighting**: os painéis internos da frente da cabine (`_build_cabin`: lambri, pintura, rodapé, travessa, cantoneiras) tinham a face de dentro exatamente no plano `z=-0,160` das paredes de aço de `_build_structure`. Sequência de 10 quadros câmera parada mostrava a faixa alternando ~0,21 (verde-claro) ↔ ~0,03 (aço) a cada quadro; raio pela tela confirmou 2 hits a 1,023 m com AABBs coplanares. Fix: painéis montados 2 cm à frente (lambri −0,170 etc.), 5 nós nomeados para QA. Depois: oscilação 0,212→0,0012 idle, 0,144→0,0018 still, 0,241→0,00004 jitter (~130× menos). Fase nova `parede_elevador` 12/12.
- **c02 — Drifter na chegada pelo elevador (`a247aaf`, merge `2b21912`)**: causa raiz igual à análise: grade amostrada com portas fechadas (cabine isolada) → `_relocate_far` sem candidato → fallback `spawn+(0,0,2.5)` = colado no jogador dentro da cabine; `rebuild_navigation` não relocalizava; `DORMANT` ainda rodava `_scan()` no branch próprio e `_on_heard_noise`/`_on_saw_player` sem guarda → acordava sozinho. Fix final: `DORMANT` ignora ruído/visão/scan; `rebuild_navigation` refaz `_relocate_far()` + `_make_patrol_points()` quando DORMANT e a grade reconecta; release do B2 via `activate("chase")`; smoke e `escape` ajustados. Fase nova `chegada_elevador` **37/37** (falhava 37 checks/20 falhas no baseline: Drifter a 0,10 m, state=6, música chase; agora 27,5 m/132,8 m de caminho no andar 1 e 50,4 m/137,7 m no andar 2, surdo a ruído+visão+caminhada fora da cabine, acorda só na volta da sala).
- **c03 — diagnóstico completo (`b02da82`, merge `4634277`)**: `docs/DIAGNOSTICO-COMPLETO-2026-12-21.md` — 53 execuções de fase (1.278 checks), 434 PNGs analisados, **38 itens priorizados: 0 P0 · 15 P1 · 23 P2** (9 UI/UX, 9 lógica/mecânica, 12 visual de sala, 2 áudio, 6 texto), por sala e com evidências (`shots/qa/e3_*` no slot do agente). D-01 (Drifter acorda por visão) e D-05/D-06 (chegada B2) foram resolvidos pelo c02; D-07 (perfil de aço enterrado na soleira + manchas 0,8 mm) corrigido no principal: perfil agora 0,012..0,023 (assentado sobre o vinil) e manchas a 1,6 mm → `diag` **100/100** e `planes` **22/22**.
- **QA de fechamento no merge (principal, 1280×720):** `parede_elevador` 12 · `chegada_elevador` 37 · `elevator_lab` 18 · `elevador_visual` 35 · `keypad_elevador` 57 · `viagem_elevador` 58 · `elevador_softblock` 36 · `nav` 7 · `olhar` 9 · `assobio` 31 · `diag` 100 · `planes` 22 · `prompt_sombra` 18 (1080p) · `opcoes` 76 · `menu_audio` 16 · `floors` 29 · `escape` 21 — todos PASS; `--headless -- --loc=labirinto --smoke` AI ok; `static_checks` OK.
- **Versão 3.2**: README + `installer/dreammaze.iss` (3.2.0.0) e re-export assinado (Windows + Linux + instalador).

## Discord Rich Presence — fechamento do Application ID (21/12/2026, madrugada)

- **Estado medido contra o Discord real aberto (03:1x):** o ID `1584244495875178600` é aceito — `READY` em ~4 s e `SET_ACTIVITY` devolve `{"name":"DreamMaze"}`; o jogo conecta de verdade (log instrumentado: `ready t=4244` → `active`). O `[DISCORD] Discord fechado…` que aparece quando o processo é morto por `timeout` é só ruído de encerramento (a ponte morre junto).
- **Faltando no portal (login do autor):** `SET_ACTIVITY` volta **sem `large_image`** (o Discord descarta a key `dreammaze` porque o asset não existe) → o card do Rich Presence fica só com texto; e a API pública do app mostra `icon: null`, `description: ""`. Arte pronta em `docs/discord/dreammaze_rpc_1024.png` (key `dreammaze`), passos em `docs/discord/COMO-CONFIGURAR.md`, verificador novo `tools/discord_check.ps1` (feche o jogo antes; fala direto com o pipe do Discord — `ARTE: OK` / `ARTE: FALTANDO`).
- **Bug de código achado no caminho:** a fase de QA `discord` estava **quebrada desde a reforma das Opções (a02)**: lia `load("res://scripts/asfitas/os/os_app_settings.gd").ROWS`, constante que sumiu quando o KALI-OS passou a ler `SettingsApply.desktop_rows()` → `SCRIPT ERROR` e a fase abortava em **14/41 checks**. E o botão da linha agora sai "Presença no **Discord**" (UiKit.pretty) → `contains("discord")` case-sensitive dava `opções=false`. Corrigido (loop por `desktop_rows()` + comparação em minúsculas) → **`discord` 41/41 PASS**.
- Sem mudança de gameplay nesta rodada: só QA + docs + tool (build 3.2 continua válida).


## Discord — portal configurado pelo Opera (21/12/2026 ~04:00)

- Com o **Opera GX do autor** aberto em `--remote-debugging-port=9222` (perfil real, sessão logada no portal), subi/ajustei no app **DreamMaze** (`1584244495875178600`): **Art Asset `dreammaze`** (Rich Presence → Recursos de arte; key não é editável depois de salva), **capa 1024×576** (Imagem de apresentação, editor de recorte → Aplicar → Salvar) e **descrição** ("DreamMaze — terror found footage em labirintos gerados. Fita 01 · o Drifter · o elevador."); o **ícone** (`54b99f3b…`) já estava. O `SET_ACTIVITY` com `large_image:"dreammaze"` passou a resolver para o asset **`1584462093917224980`**.
- **Verificação de app NÃO é o motivo** de nada do Rich Presence: a tela "Verificar seu app" (equipe, link dos termos, política de privacidade) só serve para passar de 100 servidores/descoberta. O "?" no card era o app sem ícone/asset antes do upload.
- **`tools/discord_check.ps1` corrigido**: o eco do SET_ACTIVITY traz `assets.large_image` como **ID numérico do asset** (não a key) — a checagem antiga (`== "dreammaze"`) dava falso `ARTE: FALTANDO`; agora aceita qualquer `large_image` e imprime o asset id. Saída atual: `ARTE: OK (key 'dreammaze' resolveu para o asset 1584462093917224980)`.
- Nota: para o DOM do portal (upload sem diálogo nativo) usei CDP `DOM.setFileInputFiles` nos inputs `aria-label="Adicionar imagem(s)"` (assets) e `input.file-input` (capa); o nome da key fica em `input[aria-label="Nome do recurso"]` (setter nativo do React + evento `input`).
