# Plano de arte — salas do Capítulo 1

**Data:** 2026-12-06
**Estado:** diagnóstico e mapa de assets. **Nada em `world_builder.gd` foi refeito
nesta etapa.**
**Regra:** não reconstruir as oito salas antes de uma sala-piloto aprovada.

## 1. Por que o corredor e o labirinto funcionam

O corredor e o labirinto **não usam o PSX Soviet Bunker no build principal**.
O `world_builder.gd` constrói os dois com `box()`, materiais PBR, pilastras,
vigas, tubulação, ralos, poças, praticáveis, luzes práticas e props. O PSX
aparece apenas em `scripts/test/corridor_bunker_test.gd`.

O que os faz funcionar é a **camada de detalhe e composição**: escala correta,
saliências, juntas, rodapés, tubulação, luzes em zonas, sujeira no chão e props
com contato físico. As salas usam a mesma base de `box()`, mas param no volume
principal; por isso leem como caixas vazias.

O pack PSX é um **candidato a linguagem**, não a explicação do que já está
aprovado. Se for adotado nas salas, precisa de um teste real de escala, pivô,
filtro e colisão antes de virar regra.

## 2. Inventário verificado

| Pack | Conteúdo | Licença | Uso |
|---|---|---|---|
| `assets_sourced/psx_bunker` | 63 GLBs: 16 módulos de ambiente, 47 props; 3.856 tris; atlas único; escala em metros | CC0 1.0 | **candidato a clutter/teste A/B; não integrado no jogo** |
| `assets_sourced/psx_decals` | 8 decals 256²: sangue, mão, trinca, ferrugem, vazamento, pichação, bueiro, pneu | uso no jogo permitido; **não redistribuir as texturas isoladas** | sujeira e leitura de superfície |
| `assets_sourced/polyhaven` | 22 modelos 1K CC0: mesa, luminária, cama, poltrona, armário, TV, rádio, relógio, estantes, livros, papéis | CC0 | **hero props** e close-ups |
| `assets_sourced/tevy` | portas/cofre em GLB | CC0 | portas e cofre |
| `assets_sourced/vinish` | elevator, panel, vault, fire exit, security | CC BY 4.0 | portas; exige crédito em `CREDITS.md` |
| `assets_sourced/ambientcg` | Concrete034, MetalPlates006, PaintedPlaster017, WoodFloor051 | CC0 | PBR de piso/parede |
| `~/Documents/GodotAssets/starters/LESED_*` | shader PSX, CRT, camcorder, skyboxes; Scarecrow animado | grátis para o jogo; **proibido redistribuir os arquivos** | shader/CRT; **não copiar para o repo**; Scarecrow não é o “Ele” |
| `Downloads/World That Doesn't Exist`, `YourHappyPlace`, `Hawkins Lab` | mundo Minecraft / jogo UE / mapa Minecraft | não são packs de props | não usar como asset; só referência |

Também há kits de horror em `~/Documents/GodotAssets/starters/`:
**REEBOO PSX Horror Kit** (12 texturas PSX, 4 sons, shaders; sample, sem
redistribuição), **Leckie PSX Horror Starter** (13 modelos low-poly e uma sala;
licença do pacote não localizada, verificar antes de usar) e **LESED** (shaders,
CRT, skyboxes e Scarecrow; sem redistribuição). Não foram renderizados modelo a
modelo; entram como candidatos, não como conteúdo aprovado.

O pack PSX tem estas peças úteis para interiores:
`FileCabinet_01`, `LockerMetal_01`, `ShelfMetal_01`, `TableWood_01`,
`Chair_01`, `Armchair_01`, `Sofa_01`, `Cot_01`, `Bookshelf_01`,
`Footlocker_01`, `CrateWood_01`, `CrateAmmo_01`, `CartonBox_01`,
`BarrelBlue/Rust/Steel_01`, `PalletWood_01`, `Radio_01`, `Papers_01`,
`LampHanging_01`, `PipeRun_01`, `PipeRunH_01`, `PipeValve_01`,
`FuseBox_01`, `WallVent_01`, `Poster_01`, `MapBoard_01`, `WallClock_01`,
`DoorFrame_01`, `DoorMetal_01`, `LadderMetal_01`, `FloorDrain_01`,
`FirstAidBox_01`, `PreserveJar_01`, `Toolbox_01`, `FireExtinguisher_01`,
`Dustbin_01` e `GasCylinder_01`.

## 3. Decisão de linguagem

**Proposta recomendada: híbrida — casca PBR, props GLB.** O corredor e o
labirinto aprovados usam `box()` + PBR + camada de detalhe; a casca das salas
pode seguir essa linguagem, mas **mobília e objetos não podem continuar sendo
caixas**. Onde houver GLB bom (Poly Haven/tevy/PSX), o prop é o modelo; `box()`
fica para parede, piso, teto, rodapé e estrutura, nunca para cama, mesa, sofá ou
armário. O PSX Bunker entra como opção de clutter/teste A/B; não é base até
provar escala, pivô, filtro Nearest e colisão. O `assets_sourced/README.md`
está defasado: o `AssetLibrary` já usa Poly Haven e as portas tevy/vinish; o
PSX, porém, só existe no teste `corridor_bunker_test.gd`.

Poly Haven entra onde o jogador chega perto: mesa do escritório, cama do quarto,
poltrona, TV, rádio, livros e luminária. Não repetir Poly Haven de 20k tris como
mobília de fundo: densidade alta em tudo vira ruído. O `AssetLibrary.place_fit`
atual foi feito para Poly Haven; o suporte a GLB PSX com filtro Nearest
**ainda não foi provado**.

- PSX: opção de clutter e de teste A/B depois de validar o pipeline; não é a
  base do corredor nem do labirinto atuais.
- **Casca:** PBR/box com pilastras, rodapés, juntas, tubulação, luzes e props
  com contato; a estrutura pode ser box, a mobília não.
- **Props:** GLB real (Poly Haven/tevy/PSX) em vez de `box()` para cama, mesa,
  armário, sofá, prateleira e caixa interativa.
- Poly Haven: 1–3 hero props por sala, com PBR 1K e luz dedicada.
- LESED/REEBOO/Leckie: apenas shader/CRT se necessário; arquivos fora do
  repositório e sem redistribuição.
- Não usar o Scarecrow como “Ele”; o canon é silhueta preta com olhos vermelhos.

## 4. Mapa por sala

> **Nota:** os nomes PSX abaixo são **opções de apoio** para o teste A/B. A
> casca recomendada é PBR; nenhum PSX está integrado no jogo. Não aprovar uma
> sala só porque o nome do modelo está nesta lista.

### Escritório
- **Hero:** `metal_office_desk` + `desk_lamp_arm_01` + `binder_notebook` +
  `clipboard`.
- **Apoio:** `FileCabinet_01` (PSX), `LockerMetal_01`, `ShelfMetal_01`,
  `television_02`, `vintage_radio_transceiver`, `wall_clock`,
  `stationery_supplies`, `office_notepads`.
- **Casca:** rodapé/trim PSX, `Poster_01`, `WallVent_01`; decal de vazamento e
  ferrugem.
- **Remover:** caixas de roupa empilhadas; a mesa do telefone é um `box` e
  deve virar mesa GLB. A gaveta e o telefone continuam interativos.
- **Leitura:** arquivo administrativo da T.U.R., mesa central, arquivos nas
  paredes, chão livre.

### Achados e Perdidos
- **Hero:** balcão de atendimento com `Clipboard` e `binder_notebook`.
- **Apoio:** `steel_shelves` (Poly Haven) ou `ShelfMetal_01` (PSX),
  `FileCabinet_01`, `CrateWood_01`, `CartonBox_01`, `Dustbin_01`,
  `Papers_01`, `Radio_01`.
- **Identidade:** volumes de encomendas empilhados pordata, etiquetas e fita
  adesiva; balcão com sino e caderno.
- **Remover:** prateleiras vazias e caixas em linha.

### Capela
- **Problema:** não há banco, altar, castiçal ou confessionário no pack. A
  estátua atual é esfera + prisma; o ponto mais fraco.
- **Hero:** estátua de Agaleon modelada (não `SphereMesh`), altar em pedra com
  painel entalhado.
- **Apoio:** `wooden_chair` em fileiras como bancos provisórios? **Não**: vira
  fila de cadeiras. Modelar bancos de madeira em Blender ou comprar um pack de
  igreja; usar `LampHanging_01`/`PipeValve` só na sacristia.
- **Decisão pendente:** sem asset de igreja, a Capela não fica boa só com o
  pack atual. É a sala que exige modelagem própria ou asset novo.

### Enfermaria
- **Apoio:** `Cot_01` (PSX) para as 13 camas, `FirstAidBox_01`,
  `PreserveJar_01`, `FileCabinet_01`, `ShelfMetal_01`, `Radio_01`,
  `Papers_01`; `old_bed_frame` (Poly Haven) só na cama hero.
- **Identidade:** cortinas de observação, biombos, luz fria quebrada, névoa
  baixa; o berçário precisa de berços modelados, não caixas.
- **Gap:** falta berço, monitor e soro; modelar 2–3 peças ou comprar pack
  hospitalar.

### Sala de Máquinas
- **Hero:** caldeira/turbina central (modelar ou kit industrial).
- **Apoio:** `PipeRun_01`, `PipeRunH_01`, `PipeValve_01`, `FuseBox_01`,
  `LadderMetal_01`, `GasCylinder_01`, `Barrel*`, `Toolbox_01`,
  `LockerMetal_01`, `FloorDrain_01`.
- **Identidade:** vapor, chão molhado, válvulas C/A/B legíveis, passarela.
- **Remover:** caixas gigantes que viram corredor de blocos.

### Arquivo Morto
- **Hero:** `metal_office_desk`/mesa de leitura + cifra.
- **Apoio:** `FileCabinet_01` (PSX), `steel_shelves` (Poly Haven),
  `book_encyclopedia_set_01`, `binder_notebook`, `clipboard`, `Papers_01`,
  `MapBoard_01`, `Poster_01`.
- **Identidade:** corredores de estantes com caixas, fichas C-12/C-13 em
  suportes, gaveta `GAVETA 03` com luz própria; decal de umidade.
- **Remover:** caixa 13 no chão; ela precisa de mesa/pallet e silhueta.

### Quarto?
- **Hero:** `old_bed_frame` (Poly Haven), `maquete` custom, `house_plan`.
- **Apoio:** `armchair`, `vintage_cabinet`, `modern_wooden_cabinet`,
  `vintage_radio_transceiver`, `wall_clock`, `potted_plant_01`,
  `binder_notebook`, `table`/`Chair_01` PSX.
- **Identidade:** casa de madeira, mas com objetos de uma vida interrompida;
  escada que termina no teto; parede secreta em madeira.
- **Remover:** retângulos de cama/armário atuais (substituir pelos GLBs) e a
  parede secreta metálica.

### Crisálida
- **Sem asset adequado no pack.** É a sala do hero prop orgânico; manter a
  geometria custom e usar PSX só no perímetro: `PipeRun`, `CableRun`,
  `LampHanging`, `FloorDrain`. Não encher de caixas.

### Andar 7 — Depósito
- **Hero:** caixa `034` (modelada; é justificável ser `box`), `Footlocker_01`.
- **Apoio:** `PalletWood_01`, `CrateWood_01`, `CrateAmmo_01`,
  `CartonBox_01`, `Barrel*`, `ShelfMetal_01`, `FireExtinguisher_01`,
  `Dustbin_01`, `LadderMetal_01`, `LampHanging_01`.
- **Identidade:** depósito de encomendas, pallets, fita, umidade; a caixa
  fica fora do eixo do elevador e o caminho fica livre.

## 5. Correções transversais

1. **Casca:** onde a sala ainda é caixa lisa, aplicar módulos PSX
   (`SM_Env_Wall/Floor/Ceiling`) ou PBR ambientCG com rodapé; não deixar paredes
   de 0,18 m sem trim.
2. **Props:** todo prop sólido precisa de `StaticBody3D`/AABB; colisão de
   cama, pods e parede secreta continua P0.
3. **Placas:** reduzir `_sign` a 1–2 por sala, calcular o offset `inward` da
   face real como em `_map_board`, dimensionar pelo texto e nunca deixar placa
   flutuando. Preferir stencil/decal na parede.
4. **Portas:** usar `DoorFrame_01`/`DoorMetal_01` PSX ou tevy/vinish, mantendo
   `interact()` e `_door_use()`; não substituir a folha sem manter a dobradiça.
5. **Decals:** `Decal` ou quad com Alpha Scissor + Nearest; só usar os decals
   PSX em paredes de 0,2 m com profundidade controlada.
6. **Luz:** uma luz prática por zona, uma cor de contraste, uma área de sombra;
   o devlight não é a iluminação final.
7. **Composição:** toda sala precisa de um hero visível na entrada, um
   midground e clutter de borda; proibido objeto interativo em cima do spawn.

## 6. Piloto: escolha do usuário

Não vou refazer as oito salas de uma vez. O erro atual foi exatamente esse:
geometria procedural em massa sem uma referência aprovada. Mas o piloto também
não deve ser escolhido só porque é o mais fácil. Há três opções:

- **Escritório (menor risco):** tem mais assets adequados (`metal_office_desk`,
  arquivos, luminária, TV, rádio, relógio). Prova rápido se a densidade, a
  escala e a substituição dos `box` funcionam. Não prova o problema das salas
  sem asset.
- **Capela (pior sala):** é a que mais precisa de modelagem própria — bancos,
  altar, castiçal, confessionário e estátua. O pack PSX não tem igreja. É o
  piloto que realmente diz se o método resolve as salas fracas, mas exige
  Blender 5.0 (instalado) ou um pack novo.
- **Enfermaria (meio-termo):** tem `Cot_01` e `old_bed_frame`, mas faltam
  berços, biombos, soro e monitores; também exige modelagem ou pack novo.

**Recomendação:** se a prioridade é ter uma sala boa rapidamente, começar pelo
**Escritório** com um spike A/B de 6 PSX + 6 Poly Haven, sem tocar no shell;
se a prioridade é provar que as salas mais feias podem ser salvas, começar pela
**Capela**. Não começar pelas duas ao mesmo tempo.

O piloto deve:
1. Reutilizar `_place`/`AssetLibrary.place_fit` e a escala do pack PSX.
2. Aplicar filtro Nearest no atlas PSX e colisão em todo prop sólido.
3. Reduzir `_sign` a 1–2 por sala; usar decal/stencil na face real da parede.
4. Manter `interact()`, `--audit`, `--chain` e os testes existentes.
5. Ser capturado em `entry/left/right` e comparado com o antes; o usuário
   aprova ou rejeita antes da próxima sala.

**Não fazer as oito salas de uma vez.**

**Status 2026-12-06:** o Escritório foi executado como **candidato** PBR
(commit `179e228`), usando o corredor PBR aprovado como referência. A sala
ainda lê como caixa; o telefone é modelado e o tampo escuro é uma lâmina.
As placas físicas (`_plaque`/`_sign`, incluindo o armário `ARMÁRIO`) estão
no mesmo candidato; a Enfermaria não tem nomes de berço para converter.
Não replicar nas outras salas antes da aprovação do usuário. Capela continua
exigindo modelagem própria no Blender; Enfermaria é a opção intermediária.

