# AUDIT — 10 SALAS DO CAPÍTULO 1

> **Estado:** Milestone 1 da GOAL; auditoria e correções P0. **Não é um atestado de
> que o capítulo está jogável.** A verificação visual automática das capturas
> pós-correção falhou por timeout; onde não houve leitura visual, o item fica
> marcado **NÃO VERIFICADO**.

## 1. Escopo e método

Salas: `corredor`, `labirinto`, `escritorio`, `achados`, `capela`, `arquivo`,
`enfermaria`, `maquinas`, `quarto`, `crisalida`.

- 40 capturas: **1280×720** em `entry`, `left` e `right`; **1920×1080** em
  `entry`, por sala, em `shots/audit/evidence/`.
- 10 capturas **devlight** em 1280×720 em `shots/audit/devlight/`.
- `--audit` mede AABB, número de corpos de colisão e distância ao spawn de cada
  holder de prop; saída em `shots/audit/audit_rooms/<sala>.log`.
- As capturas usam `--look=entry|left|right`; a pose `left/right` gira no ponto
  de spawn. Não é um walk test, não prova input, colisão do jogador, Area3D ou
  navegação.
- `--chain` e `--smoke` chamam handlers; continuam a não provar gameplay.

## 2. O que foi corrigido nesta passagem

1. **Props que desapareciam em silêncio.** `world_builder.gd` pedia oito chaves
   que não existiam em `AssetLibrary.MODELS`. `place_fit()` retornava `null` sem
   aviso:
   `metal_office_desk`, `desk_lamp_arm_01`, `binder_notebook`,
   `wooden_bookshelf_worn`, `vintage_radio_transceiver`, `television_02`,
   `old_bed_frame`, `cardboard_box_01`.
   Foram adicionados aliases para os GLTF existentes e `push_warning` para chave
   ausente/altura zero em `scripts/asset_library.gd`.
   A captura do Escritório mudou 18,2 (diferença média absoluta) em relação à
   versão anterior; a mudança é consistente com o aparecimento da mesa, estante,
   abajur, binder e rádio, mas **não foi confirmada visualmente**.
2. **Portas no centro da sala.** `_door()` usa `at := Vector3.ZERO` por padrão.
   Capela, Arquivo, Enfermaria, Máquinas e Quarto chamavam sem `at`, criando a
   porta no eixo da sala. As chamadas agora passam
   `Vector3(0, 0, d * 0.5), PI`, no vão da parede sul.
3. **Capela/travessia.** O spawn passou para `d*0.5 - 1.4` (z=3,6) e os bancos
   foram para z=0,2/1,2/2,0; a luz principal subiu de 1,7 para 2,4 e foi criada
   uma luz baixa no altar. O `--audit` mede a porta a 1,29 m do spawn; a
   distância aos bancos diretos não é medida pelo script.
4. **Crisálida/travessia.** Os pods 2, 3 e 4 (sul) foram removidos para abrir
   um vão de entrada; o grupo restante recebeu colisão (`bodies=9`) e o
   `--audit` mede `dist_spawn=2.500`. A crisálida central e o “Ele” final
   continuam com `bodies=0`; a captura pós-fix mede luminância média 12,7
   (1280 entry) e 12,3 (1920 entry), ainda escura.
5. **Arquivo/spawn.** A última fileira de estantes passou de z=4,8 para z=4,0;
   o `--audit` pós-correção mede a estante mais próxima a **1,386 m** do spawn
   (antes 0,639 m). A caixa 13 continua no chão.
6. **Escritório.** `cba653a` e `36da760`: telefone/rádio foi para uma mesa
   lateral, calendário/foto ganharam caixas de papel, cadeira e cabinet ganharam
   colisão, a lâmpada foi pousada no tampo, o laptop ganhou teclado/moldura e o
   Ele dormente ficou invisível. A tela do laptop e a massa escura da direita
   **não** foram confirmadas visualmente.
7. **QA.** Foi adicionado `--look=entry|left|right|desk`, `--audit`, `--noai` e
   `tools/audit_capture.sh` (capturas 1280/1920; restaura `project.godot` por
   `trap`).

## 3. Evidência por sala

| Sala | Capturas | Achados objetivos | Estado |
|---|---|---|---|
| Corredor | 4 + devlight | Elevador no eixo; caixas laterais com colisão; mapa/placa; `Elevator` tem AABB de 12,07 m de profundidade, a confirmar (pode ser eixo/caixa do asset). Sem prop faltante detectado. | Parcial; captura visual antiga aprovada, pós-alias não revista |
| Labirinto | 4 + devlight | Portas em z=12,5 com hit areas em z=12,26; caixas/rádio/cadeira sem colisão (`bodies=0`), provavelmente cenário; a topologia radial **não** está implementada. | Parcial; mapa A/B pendente |
| Escritório | 4 + devlight | Mesa (`1,98×0,78×0,94 m`, 1 corpo), cadeira agora com colisão em `(0;0,7)`, estante/armário/armchair/cabinet com colisão; `calendar` e `fish_photo` ganharam caixas de papel simples (sem arte legível); telefone é um rádio placeholder sobre mesa lateral em `(1,75;1,30)`; o laptop tem base, teclado e moldura, mas a tela não foi confirmada visualmente; o Ele foi escondido enquanto DORMANT e o `--noai` existe. A massa escura pós-fix não foi identificada de forma confiável. | **Parcial; sem sign-off visual** |
| Achados e Perdidos | 4 + devlight | Prateleiras com colisão; balcão/gaveta e sino existem; `teddy` tem só `hit_`, sem mesh; o balcão/`drawer` fica em z=4,4, **atrás** do spawn z=2,8 (focal não é visto na entrada). | **Falha de layout** |
| Capela | 4 + devlight | Porta mudou para z=5; missal/altar/velas existem no código; `chapel_bell` tem só `hit_`, sem mesh; spawn z=3,6, porta a 1,29 m e banco da frente em z=2,0 (folga geométrica ≈1,39 m); captura pós-correção não lida visualmente. | **Não verificado visualmente** |
| Arquivo Morto | 4 + devlight | Porta no vão sul; 12 estantes com colisão; caixa 13 está no **chão** (`min_y=0`, corpo=1), não numa mesa de consulta; estante em (-1,0;4,0) fica a **1,386 m** do spawn (corrigida de 0,639 m); TV/binder via alias; `archive_docs`/fichas têm só `hit_`. | **P0 de caixa 13; P1 de mesa** |
| Enfermaria | 4 + devlight | Porta no vão sul; quatro camas `old_bed_frame` com **0 corpos** de colisão; 13 berços são caixas com colisão; `nursery_bear` tem só `hit_`, sem mesh; caixa de música existe em mesa. | **Falhas de colisão/prop** |
| Sala de Máquinas | 4 + devlight | Porta no vão sul; caldeiras/válvulas/painel são `box()` com colisão; o elevador de carga é uma grade visual, sem cabine/colisão; nenhuma prop de asset listada (por isso o `--audit` mostra poucos props). | **Estrutura incompleta** |
| Quarto? | 4 + devlight | Porta no vão sul; escada com colisão; bancada e memória; parede secreta é `box(..., false)` → **sem colisão**; câmeras/fotos são caixas sem colisão. | **Falhas de colisão** |
| Crisálida | 4 + devlight | Vão sul aberto com a remoção dos pods 2/3/4; grupo restante com **9 corpos** e `dist_spawn=2.500`; crisálida central e “Ele” final com **0 corpos**; o “Ele” é caixa + esfera com `_skin_material` (não é silhueta preta chapada); captura de entrada pós-fix tem luminância média 12,7 (1280) e 12,3 (1920), muito escura. | **Parcial; P0 de arte e colisão central** |

## 4. Captura visual: limite explícito

- Foram lidas duas folhas de contacto **antes** das correções:
  - Capela: banco cortando o primeiro plano, ambiente subexposto e ausência de
    altar/velas/sino legíveis; a porta central visível era a `_door` default no
    eixo.
  - Escritório: sem mesa/laptop reconhecíveis, objetos em forma de cápsula,
    telefone/calendário/foto não identificáveis.
- `vision_analyze` deu timeout nas imagens pós-correção de 840/1024/512/384 px.
  Por isso **não** há aprovação visual pós-fix. As imagens em
  `shots/audit/evidence/` são evidência para o usuário, não um veredicto do
  agente.
- A leitura numérica de luminância confirma cenas muito escuras em Capela
  (≈13–15/255), Crisálida entry (≈4), Quarto (≈9–12) e Máquinas (≈15–18).

## 5. Gate desta passagem

```
EDITOR_RC=0
SMOKE_RC=0
FLOW_RC=0
CHAIN_RC=0
GATE_RC=1            # rg sem FITA 04/MORTES/SEED %/— Kali em scripts scenes project.godot
git diff --check=0   # após remover a linha em branco final
project.godot       # limpo após as capturas
```

`--chain` continua sem exercitar input real, colisão, foco, Area3D, navegação ou
perseguição; não foi promovido a prova de gameplay.

## 6. Pendências e decisão

- **P0:** colisão de camas/parede secreta; crisálida central e “Ele” sem corpos;
  caixa 13 no chão; telefone é
  rádio placeholder; `teddy`/`nursery_bear`/`chapel_bell`/`calendar` e
  `fish_photo` ainda sem arte legível; elevador de carga sem cabine; “Ele”
  final com cabeça de pele.
- **P1:** balcão dos Achados atrás do spawn; luz/leitura da Capela e Crisálida;
  escala da cadeira da Capela; mapa A/B; tela do laptop e massa escura do
  Escritório sem confirmação visual.
- **Topologia:** o labirinto em uso continua o hub de 32×25 m. A proposta radial
  em `data/labyrinth_layout.json` **não** foi integrada; o usuário precisa
  escolher **A** (manter o hub e os `_maze_entry_for` atuais) ou **B** (adotar a
  planta radial e reescrever o 3D/mapa). Não implementar B antes da resposta.
  **Assunção de trabalho desta rodada: A**, porque a GOAL pede as 10 salas
  montadas e o hub é a geometria atual; B fica parado até uma decisão explícita.
- **Próximo passo do GOAL:** montar assets por sala (focal, três zonas, clusters,
  colisão, passagem ≥1,0 m, luz prática), uma sala por commit, com before/after
  e `--chain`. Começar por Escritório e Capela.
