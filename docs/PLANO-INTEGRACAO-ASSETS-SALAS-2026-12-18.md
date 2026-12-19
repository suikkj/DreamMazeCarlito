# Plano de integração de assets por sala — DreamMaze Cap. 1

**Data:** 18/12/2026 · **Escopo:** análise completa das 10 salas + elevador + andar 7 e
plano de implementação para aplicar os assets já baixados nos lugares atuais,
deixando as salas **mais integradas e menos feitas à mão**.

> **Status:** análise + plano. **Nada em `scripts/` foi alterado nesta etapa.**
> Todas as medidas de assets deste documento foram verificadas no Godot 4.7.2
> nesta rodada: 99 GLBs candidatos copiados para um projeto descartável,
> `--import` sem erro e `check.gd` → **`CHECK_OK 151/151`** (todos carregam via
> `load()`, com triângulos e AABB em metros). O render dessa verificação está em
> `docs/img/pesquisa-assets-candidatos-plano.png` (1600×720, 16 candidatos em
> cena; a leitura visual automática expirou — conferir a imagem).
>
> **Fontes de verdade usadas:** `scripts/asfitas/world_builder.gd` (linhas
> citadas = estado atual), `scripts/asset_library.gd`, `docs/ROTEIRO-CAP1.md`
> (cenas 6.2–6.11 + fichas da §7), `docs/AUDIT-SALAS.md`,
> `docs/PLANO-ARTE-SALAS.md`, `docs/DIAGNOSTICO-18-12.md`, `docs/MECANICAS-v2.md`,
> `docs/PESQUISA-ASSETS-HORROR-2026-12-18.md` e `...-LOTE2-2026-12-18.md`,
> `assets_sourced/_manifest_research_2026-12-18.json` (33 entradas).

---

## 0. Resumo executivo (o que fazer, em ordem)

1. **Criar o `AssetLibrary` v2** (§3): registrar os packs novos (Isberg Labs, Cordatix,
   Oxygen, Lowbit, Vuena, Poly Haven lote 1), com **filtro Nearest para PSX**,
   ancoragem (chão/parede/teto), encaixe por altura **ou largura**, colisão AABB
   automática e helper para nós do GLB do Oxygen. Sem isso, nada dos lotes 1–2
   é acessível por `prop()` (hoje `MODELS` só aponta para 11 pastas Poly Haven +
   Mint + tevy/vinish).
2. **Aposentar os móveis feitos à mão** que têm GLB equivalente nos packs: os
   **13 berços** da Enfermaria (≈117 `box()`), os **6 bancos** da Capela, o
   **balcão e a arara de roupas** dos Achados, as **caldeiras/passarela/válvulas**
   das Máquinas, a **cama/armário/mesa** do Quarto, o **armário de aço** do
   Escritório, os **fichários** do Arquivo, o **extintor/banco/lâmpada** do
   Corredor e — a mudança mais transversal — a **folha das portas** de `_door()`
   (hoje 13 `box()` por porta), usando as portas tevy/vinish que já estão no
   `AssetLibrary` sem uso.
3. **Manter como custom (justificado):** estátua de Agaleon e Piedade,
   confessionário, crisálida central, maquete, caixa 13 com lacre, escada do
   Quarto, parede secreta, sino da Capela, móbile, caixa de música (tecla),
   estátua/"Ele" final. Estes não têm asset bom nos packs e são o "hero" da cena.
4. **Ordem de ataque (uma sala por vez, com aprovação antes da próxima):**
   **F0** pipeline → **F1** Corredor + Achados e Perdidos → **F2** Capela →
   **F3** Enfermaria → **F4** Sala de Máquinas → **F5** Escritório → **F6** Arquivo
   Morto → **F7** Quarto? + Crisálida → **F8** Labirinto, elevador e andar 7.
5. **Gates de QA em toda fase:** `--headless --import` sem erro, `diag 86/86`,
   `static_checks.py` 0 problemas, `story/autoplay`, capturas 1280×720 e
   1920×1080 (entry/left/right), nenhum `interact()` removido ou com ID trocado,
   nenhum objeto flutuando/sobreposto (o `diag` confere), `--audit` sem regressão.

---

## 1. O mapa do jogo hoje (medido no código)

| Sala | Função no `world_builder.gd` | Tamanho (L×P×A) | Spawn (z) | Interatos (código / runtime) | GLBs via `prop()` hoje | `box()` no bloco | Prioridade |
|---|---|---|---|---|---|---|---:|---|
| Corredor de Pedra | `_build_corridor` L1394–1592 | 4,4 × 24,0 × 3,2 | 10,6 | 1 + quadro do mapa + elevador | `wooden_crate` ×3 | 36 chamadas (loops) | F1 |
| Labirinto (hub B2 + 10 gerados) | `_build_maze` L1623–1852 | grade 16×12, célula 4 m, h 3,3 | calculado | 2 (`radio_scene`, `shadow_scene`) + portas/elevadores | `wooden_chair`, `radio`, `cardboard_box_01` ×2 | 6 (paredes em loop) | F8 |
| Escritório do Dr. Linus | `_build_office` L2514–2739 + `_dress_office_shell` L2396 | 8,6 × 7,4 × 3,2 | 2,35 | 8 + armário (`cabinet`) | mesa, 2 poltronas, luminária, relógio, fichário, prancheta, papelaria, bloco, estante, livros ×6 | 26 + 27 no dress | F5 |
| Achados e Perdidos | `_build_lost_found` L2091–2213 | 18,0 × 12,0 × 3,4 | 2,8 | 8 | `steel_shelves` ×N, caixas, fichários, livros, cadeira | 21 (balcão, mochila, arara, lanterna, gaveta…) | **F1** |
| Arquivo Morto | `_build_archive` L2740–2853 | 20,0 × 14,0 × 3,8 | 5,65 | 8 | `steel_shelves` ×12, caixas, TV (`television_02`) | 19 (móvel da TV, mesas, suportes de ficha, caixa 13…) | F6 |
| Capela de Agaleon | `_build_chapel` L2214–2377 | 12,0 × 10,0 × 4,2 | 3,9 | 6 chamadas → 9 runtime (3 velas) | `wooden_chair` ×4 | 27 (bancos, altar, estátua, confessionário, sino…) | **F2** |
| Enfermaria / Berçário | `_build_nursery` L2914–3019 | 20,0 × 10,0 × 3,4 | 3,65 | 5 | `old_bed_frame` ×4 | 25 → **~117 em runtime** (13 berços em loop) | **F3** |
| Sala de Máquinas | `_build_machine_room` L3020–3126 + `_dress_machine_shell` L3145 | 18,0 × 14,0 × 4,4 | 5,65 | 3 chamadas → 5 runtime (3 válvulas) | **nenhum** (tudo `box()`/`CylinderMesh`) | 13 + 16 + helpers (~150 peças) | F4 |
| Quarto? | `_build_quarto` L3390–3542 | 8,0 × 8,0 × 3,0 | 2,65 | 5 | **nenhum** | 38 (cama, armário, bancada, mesa, escada, parede…) | F7 |
| Crisálida | `_build_chrysalis` L3543–3619 | 12,0 × 12,0 × 5,0 | 5,0 | 2 | **nenhum** | 12 (+ pods) | F7 |
| Elevador (global) | `_elevator` L925–1121 | cabine atrás da porta | — | painel + portas | `vinish/elevator_doors.glb` ✅ | 21 | F8 |
| Andar 7 (Depósito) | `_build_floor7` L396–454 | 10 × 10 × 3,2 | 3,65 | 1 (`parcel_034`) | `cardboard_box_01`, `wooden_crate` | 9 | F8 |
| Andares 1–10/`floor_n` | `_build_floor` L375–395 | 10×10 padrão | — | 0 | 3 props | 0 | — |

**Leitura rápida:** o jogo tem **10 salas de verdade**; três delas (Máquinas,
Quarto?, Crisálida) têm **zero GLBs** — são 100% geometria procedural. As outras
usam um núcleo pequeno de chaves Poly Haven que se repete. Dos 38 nomes em
`AssetLibrary.MODELS`, **21 nunca são chamados** por `prop()` — inclusive
`steel_door`, `panel_door`, `vault_door`, `fire_exit`, `office_safe`,
`interior_door_wall`, `hotel_door_wall`, `steel_shelves`? (usado), `barrel`,
`crt`, `old_bed`, `vintage_radio_transceiver`, `wall_clock`, `vintage_cabinet`,
`desk`, `binder`, `cabinet`, `desk_lamp`, `camcorder`. Ou seja: **as portas
tevy/vinish e o cofre são carregados pelo `AssetLibrary` e nunca aparecem no
jogo** porque `_door()` desenha a folha com `box()` (L455–521).

---

## 2. Diagnóstico transversal — por que ainda parece "feito à mão"

| # | Sintoma | Evidência | Consequência |
|---|---|---|---|
| 1 | Todos os props passam por `prop()` → `AssetLibrary.place_fit()`, que **só conhece 38 chaves antigas** | `asset_library.gd` L7–48; `world_builder.gd` L198–203 | 0% dos lotes 1–2 (Poly Haven novo, Isberg, Cordatix, Oxygen, Lowbit, Vuena) está acessível |
| 2 | `place_fit` só escala **por altura** (`height / size.y`) e centra em XZ | `asset_library.gd` L159–164 | não dá para encaixar por largura (balcão 4,2 m, estante 4 m), nem ancorar em parede/teto |
| 3 | `_door()` desenha moldura + folha + almofadas + dobradiças + puxador com ~13 `box()` | L466–504 | 7 portas de sala + portas do labirinto são 100% procedurais; `panel_door`/`steel_door`/`vault_door`/`fire_exit` dormem no limbo |
| 4 | `_metal_cabinet()` = ~35 `box()` | L1220–1281 | o armário do Escritório é o objeto mais "caixa" da sala |
| 5 | Enfermaria: **13 berços × 9 `box()`** em loop | L2951–2963 | é o maior bloco procedural do jogo; existe `asy_bed_crib` (2.600 tris) |
| 6 | Capela: 6 bancos, altar, estátua (box+esfera+prisma), confessionário, janela, carpete — todos `box()` | L2234–2374 | existe `asy_pew` (430 tris), `asy_altar`, `asy_candelabra`, `asy_harmonium` |
| 7 | Máquinas: 3 caldeiras (`_machine_tank`: ~18 cilindros/caixas cada), passarela + 23 ripas + 10 postes, 3 válvulas (`_machine_valve`), painel de fusíveis (`_machine_fuse_panel` ~40 peças), elevador de carga (13 caixas) | L3028–3388 | existem `mrf_lab_containment_tank`, `mrf_st_catwalk_4m`, `mrf_st_railing_4m`, `mrf_gp_valve_wheel`, `mrf_gp_breaker_panel`, `mrf_gp_freight_lift`/`elevator_car` |
| 8 | Quarto?: cama, armário, bancada, mesa, luminária, câmeras antigas (5 caixas), fotos = 38 `box()` | L3410–3538 | existem `asy_mattress_floor`, `vintage_cabinet`, `WoodenTable_01`, `ash_writing_desk`, `asy_camera_bellows`, `Camera_01` |
| 9 | Achados: balcão, arara de roupas, gaveta, mochila, lanterna = 21 `box()` | L2110–2200 | existem `lab_reception_desk` (4,10 m), `asy_gown_rail`, `asy_screen_folding`, `hanging_coat` |
| 10 | Arquivo: 4 suportes de ficha, mesa de leitura, mesa de cripto, móvel da TV, gaveta = `box()` | L2750–2850 | existem `asy_card_index` (fichário de fichas!), `mrf_lab_bench_island`/`bench_2m`, `mrf_lab_terminal_desk`, `oxygen Recorder` |
| 11 | Corredor: lâmpada pendurada, banco quebrado, extintor, porta de manutenção, tubulações = procedurais | L1436–1589 | existem `mrf_an_swinging_lamp`, `ash_bench`, `SM_Prop_FireExtinguisher_01`, `steel_door`, `SM_Env_PipeRun_01` |
| 12 | Materiais: PBR ambientCG na casca, PSX dos packs novos usaria o mesmo PBR se não houver **Nearest** | `asset_library.gd` L215 (`NEAREST_WITH_MIPMAPS_ANISOTROPIC` nos PBR) | sem filtro/texture nearest os GLBs PS1 ficam "lavados" — regra do `PLANO-ARTE-SALAS` §3 |

---

## 3. `AssetLibrary` v2 — proposta técnica (F0, sem implementar ainda)

**Princípios:** uma chave = um GLB; nada de path solto no `world_builder`. Manter
`place_fit()` e `prop()` como estão para não quebrar as chamadas atuais; adicionar
o resto por baixo.

```gdscript
# assinatura proposta (o que existe hoje vira caso particular)
AssetLibrary.place(key, pos, yaw, {
  "fit": "height" | "width" | "native",   # height = comportamento atual
  "size": 1.10,                            # altura/largura-alvo em metros
  "anchor": "floor" | "ceiling" | "wall" | "center",
  "collide": true,                         # AABB box auto (como hoje)
  "label": "…", "nearest": true,           # nearest=true p/ packs PSX/PS1
  "node": "Office_Table",                  # só p/ chaves oxygen_* (nó do GLB)
  "y": 0.0, "pitch": 0.0, "roll": 0.0,
}).into(world_builder)                     # devolve Node3D holder
```

**Blocos de trabalho da F0**
1. **Tabela de chaves nova** (`MODELS_V2` ou expansão de `MODELS` sem tocar nas
   antigas) — ver Apêndice A (60 chaves propostas, todas com caminho real e
   tamanho medido).
2. **`nearest`**: aplicar `texture_filter = TEXTURE_FILTER_NEAREST` nos materiais
   dos GLBs PSX (via `material_override` ou passeio recursivo em `MeshInstance3D`
   → `get_active_material(0)` clonado). Só packs Isberg/Cordatix/PSX/`lowbit`/
   `vuena_psx`; Poly Haven/tevy/vinish continuam PBR.
3. **`anchor`/`fit`**: generalizar `place_prop`/`place_fit`; `width` divide pela
   AABB.x; `wall` = centro em XZ, Y = centro da AABB (não apoia no chão);
   `ceiling` = topo alinhado a `pos.y`.
4. **`oxygen_*`**: instanciar `Backrooms_Vol2_1k.glb` uma vez, achar o nó pelo
   nome (`AssetLibrary.find_node`), duplicar e reparentar; descartar o resto.
   Nomes úteis: `Telephone`, `VHS_Tape`, `VHS_Mini_Tape`, `Recorder`,
   `CRT_Monitor`/`ON_CRT_Monitor`, `Office_Table`, `Broken_Office_Table`,
   `Filing_Cabinet`, `Office_Chair`/`Broken_Office_Chair_1/2`, `Cardboard_1-4`,
   `Drawer_1-4`, `Printer`, `Computer_Case`, `Keyboard`, `Water_Cooler`,
   `Wall_CCTV_Camera`, `Quadro_CCTV_Monitor`.
5. **Portas (`_door()` v2)**: novo helper `_door_leaf(kind, at, yaw)` que
   instancia `panel_door` (madeira, salas escritorio/capela/quarto) ou
   `steel_door`/`vinish_steel_door` (metálicas: arquivo, achados, enfermaria,
   máquinas, labirinto), posiciona o pivô na dobradiça e escuta `interact`
   existente. Moldura de parede continua `box()` (é arquitetura). **Não** trocar
   o ID do interato (`door_<target>_<label>`), nem o `_door_use`.
6. **Helpers de decoração**: `_wall_decal(tex, pos, yaw, size)` (quad
   Alpha Scissor 0,004 m à frente da parede), `_lean_prop` (encostar item na
   parede sem flutuar), `_label_tag` (etiqueta de papel com Special Elite já
   existente no `_plaque`).
7. **Proveniência/CREDITS**: cada chave nova entra no `CREDITS.md` com URL e
   licença; packs "no-resale" (Isberg/Cordatix) ficam em `assets_sourced/`
   (repo privado) e **não** vão para builds públicas como arquivo cru.

**Testes da F0:** `--headless --import` limpo; cena de prova (asset zoo) com
1 GLB de cada pack carregado pelo novo `place()`; `diag` continua 86/86 nas salas
intocadas; `static_checks` 0.

---

## 4. Plano por sala

> **Legenda das tabelas:** *Hoje* = o que o código faz (linha); *Asset* = chave
> nova proposta (Apêndice A) + tamanho medido; *Onde/Como* = posição/escala/pivô;
> *Colisão* = `col` (AABB auto) ou manual; *Obs* = ajustes de interato/QA.

### 4.1 CORREDOR DE PEDRA — tutorial / prólogo (F1)

**Estado atual (L1394–1592).** w 4,4 × d 24 × h 3,2; spawn (0; 0,05; 10,6) yaw 0;
casca de pedra com pilastras, vigas, blocos salientes, 2 tubos no teto, 2 ralos,
7 poças, 4 práticas de teto + lâmpada industrial pendurada no fim (z −7,8) +
luz de porta/elevador; parede do fundo com vão real 2,5×2,62 para o elevador
(`_elevator`, Vinish, aprovado); quadro do mapa em (−1,99; 1,82; −7,0) só se
não tem o item; 3 placas (`MAPA DO LABIRINTO`, `MANUTENÇÃO`, `EXTINTOR`);
porta da manutenção (8 `box()` em L1514–1520) com `interact("maintenance_door")`;
extintor (cilindro + 5 `box()`); corrimão contínuo (cilindro + 7 brackets);
eletroduto; banco quebrado (8 `box()` em L1584–1589); 3 `wooden_crate` com
colisão; papéis no chão.
**Necessidades.** Ensinar a andar/olhar/interagir/câmera/mapa; pedra úmida,
lâmpada industrial balançando, escuridão atrás; elevador morto até pegar o mapa
(`-3`); nunca ser saída real. **Narrativa:** primeira lição de silêncio; câmera
erguida; "Ainda funciona, velha."

| Hoje (feito à mão) | Asset | Onde / Como | Colisão | Obs |
|---|---|---|---|---|
| Lâmpada pendurada = fio + cúpula + bulbo `box()` + `_lamp` (L1470–1474) | `mrf_an_swinging_lamp` (430 tris, 0,99×2,97×0,99) | `(0, 0, −7.8)`, yaw 0; altura ~2,97 → topo no teto (h 3,2); manter `_lamp(0, 2,15, −7.8)` e animar balanço `rotation.z = sin(t·0,9)·2°` no holder | nocol | O comentário já diz "balançando devagar": o tween de 6 s no holder dá o movimento |
| Porta da manutenção = 8 `box()` (L1514–1520) | `steel_door` (tevy steel-security-door-final, já no `MODELS`, sem uso) | `_door_leaf("steel", vec3(maint_x, 0, maint_z), −PI/2)` → pivô na dobradiça; altura-alvo 2,12 | col (AABB do asset + `_collision_box` atual) | Manter `interact("maintenance_door")`, prompt e placa `MANUTENÇÃO`; a chapa `0.08` da parede vira o batente |
| Extintor = cilindro + 5 `box()` (L1544–1563) | `psx_bunker SM_Prop_FireExtinguisher_01` (336 triângulos no pack inteiro) | `(w/2−0.22, 0.55, 4.3)` junto à parede, yaw −PI/2; escala ~0,62 m | nocol | Manter placa `EXTINTOR` |
| Banco quebrado = 8 `box()` (L1584–1589) | `ash_bench` (6.204 tris, 1,80×0,87×0,63) ou `asy_cell_bench` (PS1) | `(−1.45, 0, −9.1)`, yaw ~0,05; escala por largura 1,2 m (0,67×) → 0,58 alto; encostar na parede oeste | col | Aceitar banco inteiro (a "perna a menos" era detalhe inventado); manter `papers` em volta |
| Tubulação do teto = 2 `CylinderMesh` (L1436–1449) | `psx_bunker SM_Env_PipeRun_01` (módulo 4 m) ×5 por lado + braçadeiras `box()` existentes | y = h−0,34, x = ±1,62, z −10…+10 em passos de 4 m | nocol | Opcional: `mrf_st_ceiling_pipes_4x4` (4×4 m) para o teto |
| Fios = 3 `box()` (L1507–1508) + eletroduto (L1581) | `psx_bunker SM_Env_CableRun_01` ×3 + `SM_Env_PipeRunH_01` (curto) | mesmo eixo | nocol | Baixo custo; opcional deixar os boxes |
| Ralos = 2× (1 caixa + 5 ripas) (L1451–1454) | `psx_bunker SM_Env_FloorDrain_01` ×2 | `(0.92, 0.012, −4.0)` e `(0.92, 0.012, 5.0)` | nocol | Manter poças `PlaneMesh` |
| — (a incluir) | `barrel` (Poly Haven, chave existente nunca usada) + `psx_bunker SM_Prop_CartonBox_01` | canto (−1,5; 8,6) e (1,45; 2,2) fora do eixo | col | Quebra a linha de caixas; não bloquear >1,6 m do eixo |

**Gaps:** nenhum crítico. **Passos:** (1) `_door_leaf` v2 → porta manutenção;
(2) trocar lâmpada e animar; (3) trocar extintor, banco, ralos, tubos;
(4) conferir `maintenance_door` (AABB/prompt), chão livre ≥1,6 m, `diag`.

---

### 4.2 ACHADOS E PERDIDOS — primeiro item / primeira perseguição (**F1**, piloto)

**Estado atual (L2091–2213).** w 18 × d 12 × h 3,4; spawn (0; 0,05; **2,8**);
porta ao labirinto em (−4,4; 0; d/2). `steel_shelves` (Poly Haven) em linhas com
colisão; caixas de papelão, fichários, livros e cadeira via `prop()`; **balcão de
atendimento = `box()` 4,2×0,95×0,72 + tampo 4,3×0,08×0,86 em z 4,4**; gaveta
0,9×0,22×0,62; mochila = 0,36×0,36×0,26 + 6 `box()` de alças/tiras/etiqueta;
lanterna de mesa = 0,24×0,05×0,24 + haste; arara + roupas = 0,45×0,80×0,04 +
varão 1,30; 8 interatos: `doc_mochila_tag`, `doc_mochila_diario`, `bell`,
`ledger`, `ticket_lamp`, `drawer`, `teddy`, `lost_shadow`; docs `prateleiras`.
**Necessidades.** Depósito comprido com prateleiras até o teto; centenas de
objetos perdidos com etiqueta (óculos, relógios, carteiras, sapatos, urso,
aliança, vidro de remédio…); mesa de atendimento com caderno; **biombo**;
balcão com sino; roupas penduradas; luz única com metade dos reatores queimados;
primeira perseguição (sino toca sozinho, luz pisca, "Ele" na porta a 12 m);
porta do Arquivo com fechadura de letras `PERDICAO`; puzzle `0712`.
**Atenção de layout (AUDIT):** o balcão em z 4,4 fica **atrás** do spawn (2,8)
se o spawn olha para −z — o focal não é visto na entrada. Este plano corrige
junto: mover balcão para z ≈ 3,3–3,6 (ou girar spawn para +z e reposicionar a
porta).

| Hoje (feito à mão) | Asset | Onde / Como | Colisão | Obs |
|---|---|---|---|---|
| Balcão 4,2×0,95×0,72 + tampo (L2157–2158) | `lab_reception_desk` (Isberg Labs, 550 tris, **4,10×1,20×1,88**) | escala 1,0 em `(0, 0, 3.6)`; profundidade 1,88 → frente em z≈2,66 (reposicionar os 4 interatos do balcão: `ledger`, `ticket_lamp`, `bell`, `drawer` na nova face) | col (AABB asset) | Maior ganho da sala: vira "balcão de recepção" de verdade |
| Gaveta com cadeado (2 `box()` L2182–2183) | manter malha própria (abre/fecha) + `mrf_gp_chain_padlock` (cadeado) | cadeado no frontal da gaveta (x 2,1; y 1,12; z frente) | col (já) | Interato `drawer` e estado intocados |
| Sino (`interact bell` em 1,35;1,0;4,4) | conferir mesh atual (diag exige mesh a ≤18 cm); opcional `mrf_gp_alarm_button`? **não** — sino de balcão não existe nos packs → manter custom | ajustar y para o novo tampo do balcão (~1,05) | — | Não trocar por botão de alarme |
| Arara + roupas (L2191–2192, 3 `box()`) | `asy_gown_rail` (asylum, arara de aventais com armação) + `cordatix hanging_coat` (casaco pendurado, 1 no corredor ao lado) | `asy_gown_rail` em (−7,2; 0; 1,6) yaw 90°; substitui a arara | col (AABB do asset) | Manter corredor lateral livre |
| Mochila (≈7 `box()` L2131–2140) | `mrf_gp_item_storage_box`? (mochila não existe nos packs) → **manter custom** e vestir com `cordatix`? | manter em (5,22; 2,4; −0,9) com interatos `doc_mochila_tag`/`doc_mochila_diario` | col | Hero prop interativo: justificado |
| Lanterna de mesa (L2177–2178) | `vintage_flashlight` (Poly Haven novo, 10.562 tris, 0,31 m) | `(0,55; 1,05; frente do balcão)` deitada; manter `_lamp` quente no ponto e `interact("ticket_lamp")` | nocol | A "lanterna de mesa" vira lanterna de época real |
| Biombo (não existe) | `asy_screen_folding` (1,46×1,78×0,34, 1.026 tris) | `(−2,2; 0; 0,8)` yaw 20° entre as prateleiras | col | Roteiro pede biombo |
| Malas/encomendas/prateleiras | `asy_trunk_patient` ×2, `asy_laundry_basket`, `psx_bunker SM_Prop_CrateWood_01/CartonBox_01`, `SM_Prop_Dustbin_01`, `psx_bunker SM_Prop_Papers_01` | ao pé das `steel_shelves` (x ±6,8; z −1,2 e −4,6) | col p/ caixas grandes | Manter `steel_shelves` (Poly Haven) como estão |
| Urso (`teddy` em 4,2;0,35;−4,8) | `lowbit teddy_bear.glb` (CC0, PS1) escala 0,38 m | `(4,2; 0,0; −4,8)` | nocol | Interato `teddy`/etiqueta C-09 inalterados |
| Decals | `cordatix decal_notice_evacuation`, `decal_damp_rising`, `decal_scratches_wall` (quads 0,004 m à frente) | parede sul (perto da porta) e parede leste | nocol | `_wall_decal` |

**Gaps:** mochila e sino (custom, ok); cadeado pode ser asset. **Passos:**
(1) F0 + `lab_reception_desk`; (2) decidir layout (balcão/spawn) e mover
interatos; (3) arara, biombo, malas, urso, lanterna; (4) decals; (5) `diag` +
captura 1280/1920 entry/left/right; **aprovação do usuário** antes da F2.

---

### 4.3 CAPELA DE AGALEON — sala segura / item (**F2**)

**Estado atual (L2214–2377).** w 12 × d 10 × h 4,2; spawn (0; 0,05; 3,9);
porta ao labirinto no vão sul; paredes de pedra `box()`; **altar = 3,0×0,92×1,0 +
tampo 3,2×0,10×1,15** (z −3,55); **estátua de Agaleon = bloco 0,75×1,70×0,55 +
esfera (cabeça) + `PrismMesh` dourado (triângulo)** em (0, −3,5); **6 bancos =
2×0,10×0,42 + 2,5×0,55×0,10 (encosto) em x ±2,35, z 0,2/1,2/2,0**; 4
`wooden_chair`; confessionário = 1,5×2,25×0,9 + painel 0,62×1,5×0,05;
3 velas (base `box()` + `CylinderMesh` + chama `_fixture`); sino = 3 cilindros +
esfera + caixa (bronze) em (4,70; 2,10; 3,70); missal (4 `box()`), cartão de
hino (`box()`), janela falsa (`box()`), carpete (`box()`), `doc_wall
quarta_palavra`, `doc_flat pedido_piedade`; 9 interatos runtime (`agaleon`,
`missal`, `hymn_card`, `confessional`, 3 velas, `chapel_bell`); 5 `_lamp` + 2
`_fixture` + 6 velas-luz.
**Necessidades (roteiro 6.7/6.6).** Capela escavada na rocha; azulejo branco com
veios de ouro doente; bancos de madeira; altar de pedra; estátua de Agaleon
(homem de olhos fechados, mãos sobre o peito, segurando um triângulo); teto alto;
claraboia falsa pintada; eco e água pingando; mural (Agaleon selando o ninho /
Piedade / Perdição); missal aberto no altar; confessionário de madeira com
cortina rasgada (cabo de válvula + nota do Linus); velas votivas rotuladas
`AGALEON → PIEDADE → PERDIÇÃO` (acender na ordem → compartimento → chave de
fenda); sino (toca uma vez, "Ele" recua 30 s); estátua menor da Piedade (mulher
com criança sem rosto). Selo de Agaleon na porta → "Ele" não entra.

| Hoje (feito à mão) | Asset | Onde / Como | Colisão | Obs |
|---|---|---|---|---|
| 6 bancos = caixas (L2371–2374) | `asy_pew` (430 tris, 2,00×1,02×0,65) | 2 por fileira × 3 fileiras: x ±2,35, z 0,2 / 1,2 / 2,0, yaw 0 (frente para o altar); nave central 2,7 m livre | col (AABB) | Substitui 24 caixas por 6 GLBs |
| Altar = 2 caixas (L2235–2236) | `asy_altar` (964 tris, 1,73×1,77×0,80) + manter bloco base como degrau | `(0, 0, −3.55)`; escala 0,62 → 1,10 m alto / 1,07 m largo (ou 0,85 se a captura pedir mais presença); bloco 3,0×0,92 vira degrau/plataforma | col | Reavaliar o tampo (missal, cartão, pedido de piedade) na nova altura — reposicionar 3 interatos |
| Estátua de Agaleon (bloco+esfera+prisma) | **GAP — modelar no Blender 5.0** (hero). Interim: manter o bloco, trocar só a cabeça por `asy_phrenology_bust`? **não** — deixar como está até o modelo | (0, 0, −3,5) em cima do altar | col do interato | Brief: pedra clara com veios, 1,7 m, olhos fechados, mãos sobre o peito, triângulo de ouro doente no colo |
| Velas = base `box()` + cilindro | `cordatix candle` / `candle__lit` (186 tris, 0,07×0,20×0,07) sobre `asy_candelabra` (0,67×0,67×0,20) ou suportes de metal existentes | mesmas 3 posições (x −1,15 / 0 / 1,15; z −3,10), y do topo do altar; trocar malha quando `flame.visible` | nocol | Manter labels `_sign`/Label3D e os 3 interatos/chamas `_fixture` |
| Confessionário = 2 caixas | **GAP — modelar** (corpo de madeira, cortina rasgada, grade). Interim: manter caixa, adicionar `cordatix hanging_coat`? não; adicionar moldura/frisos com `_mat_wood` | (−4,60; 0; −1,80) | col (já) | Interato `confessional` inalterado |
| Missal sobre o altar (4 `box()`) | manter (é o objeto interativo) + `asy_ledger_stand` (0,64×1,01×0,49) como suporte/leitor | `(−0,66, 0, −3,48)` em cima do altar; ajustar y | nocol | Interato `missal` |
| Pia/órgão (não existe) | `asy_harmonium` (934 tris, 1,41×1,43×0,51) opcional no canto nordeste | `(4,6; 0; −3,6)` yaw −90° | col | Dá "capela" de verdade sem Inventar; remover se poluir |
| Arandelas/candelabros (não existe) | `asy_gas_sconce` ×2 na parede norte + `asy_candelabra` sobre o altar | y ≈ 2,2; x ±3,2 | nocol | Opcional; luz continua dos `_lamp` |
| Sino (custom, ok) | manter (é narrativo e funcionou depois do fix) | (4,70; 2,10; 3,70) | nocol | Não substituir |
| Janela falsa `box()` (L2354) | manter (pintura/claraboia) ou `ash_mod_facade_window`? **não** | — | — | Roteiro: claraboia pintada |
| Carpete `box()` (L2370) | manter ou remover (piso de pedra) | — | — | — |
| Decals | `cordatix decal_damp_rising` ×2, `decal_crack_branch` | paredes laterais | nocol | — |

**Gaps:** estátua de Agaleon, estátua da Piedade (mulher + criança), confessionário
(3 peças de modelagem — prioridade máxima de Blender do capítulo). **Passos:**
(1) pews + altar + reposicionar 5 interatos do altar; (2) velas/candelabras;
(3) harmonium/sconces opcionais; (4) decals; (5) `diag` + capturas; aprovação.

---

### 4.4 ENFERMARIA / BERÇÁRIO — horror / item (**F3**)

**Estado atual (L2914–3019).** w 20 × d 10 × h 3,4; spawn (0; 0,05; 3,65);
parede sul com vão p/ labirinto; **4 `old_bed_frame` em x −7/−3,6/0/3,6, z −3,2
(sem colisão) + 4 "biombos" = caixa de vidro 1,35×1,7×0,06**; **13 berços
construídos com 9 `box()` cada** (base, colchão, 2 grades laterais, 2 travessas,
5 ripas → 117 caixas) em x = −7,2 + (i%7)·2,4, z −0,2 (7) e 1,6 (6);
**cortina/vidro de observação = caixa de vidro 5,4×2,4×0,10 em (5,4; 1,2; −4,88)
+ cabeçalho 5,5×0,12×0,35**; vulto atrás em (5,4; 0; −4,55); mesa da caixa de
música = 1,6×0,75×0,8 + caixa 0,56×0,20×0,40 + 5 teclas 0,055×0,025×0,09;
posto = 3,0×0,95×0,7 + tampo; `med_sheet` quad; `_nursery_mobile` (custom:
haste, braço, cruzeta, fios, 5 cartões com 2 e 5 — gira 24 s); `doc_wall
etiqueta_berco`; 5 interatos (`music_box`, `nursery_mobile`, `med_chart`,
`nursery_bear`, `nursery_shadow`).
**Necessidades (roteiro 6.8).** Corredor de hospital, azulejo verde-claro, camas
de ferro com nomes e marcas de unhas, biombos, posto de enfermagem, berçário com
13 berços de metal e móbile de papel (12 vazios, o 13º com feto de musgo — não
gráfico), urso C-09 numa cama, caixa de música de 5 teclas (toca 3-1-4-2-5; o
móbile dá 2-5), quadro de medicação (C-13 riscado, C-12 com flor), porta de
observação com vidro escuro e "Ele" atrás; pegar o fusível → luz apaga → set
piece "não olhe"; saída p/ Máquinas.

| Hoje (feito à mão) | Asset | Onde / Como | Colisão | Obs |
|---|---|---|---|---|
| **13 berços × 9 `box()`** (L2951–2963) | `asy_bed_crib` (2.600 tris, 1,09×1,05×2,07) | yaw 90° (comprimento 2,07 em X), 2 fileiras z −0,45 e z 1,45; 7 + 6 em x −7,2…+7,2 passo 2,4 → cabem 13 sem sobreposição | col (AABB) | 13×2,6k = 33,8k tris; troca 117 caixas por 13 GLBs; **manter** `etiqueta_berco` no berço (4,8; z 1,45) e o móbile em (4,8; −0,45) — ajustar âncora do móbile para a grade nova |
| 4 camas `old_bed_frame` sem colisão (L2947–2948) | `asy_bed_iron` (1.916 tris, 0,97×1,17×2,00) ×4 (ou `ash_hospital_bed` 5.402 tris p/ a cama do urso) | mesmas posições (−7/−3,6/0/3,6; z −3,2), yaw 0 | **col** (P0 do AUDIT) | Nomes das pacientes: `Label3D`/plaquinha nas grades |
| Biombos = caixa de vidro 1,35×1,7×0,06 (L2949) | `asy_screen_folding` (1.026 tris, 1,46×1,78×0,34) ×4 | x+1,2 de cada cama, z −3,2, yaw ~85° | col | Substitui 4 caixas de vidro |
| Cortina/vidro de observação = 2 caixas (L2965–2966) | `fac_wall_window_obs` (Cordatix facility, 240 tris, 2,0×3,0×0,19) ×3 | x 2,7 / 4,7 / 6,7; esquerda na parede norte (z −4,9), yaw 0; escala y 0,94 (h 2,8) | col (StaticBody fino) | Reposicionar `nursery_shadow` (5,4; 1,0; −4,4) continua válido; vulto atrás do vidro |
| Posto de enfermagem = 2 caixas (L2982–2983) | `mrf_lab_bench_2m` ou `lab_bench_sink` (Isberg) escalado p/ 3,0 m de largura (fit width) | `(−6,2; 0; 3,4)`; tampo ~0,95 | col | `med_chart`/prancheta: ajustar y do quad (hoje 1,0475) ao novo tampo |
| Caixa de música: mesa 1,6×0,75×0,8 + caixa (L2968–2969) | mesa → `cordatix table_kitchen` (190 tris, 1,10×0,76×0,70) escala x 1,45; caixa → `asy_music_box` (asylum) no lugar da caixa 0,56×0,20×0,40 | `(6,8; 0; 1,4)`; 5 teclas continuam `box()` (estado) sobre a caixa | col na mesa | Interato `music_box` no mesmo ponto |
| Urso (`nursery_bear` em −1,6;0,35;−3,2) | `lowbit teddy_bear.glb` (CC0) escala 0,36 — colocar sobre a cama de `old_bed`/`asy_bed_iron` | em cima da cama (x −1,6? a cama mais próxima é 0/−3,6 — mover urso p/ cima da cama x 0 ou −3,6, z −3,2, y ≈ tampo da cama 0,55) | nocol | Ajustar `interact("nursery_bear")` para o novo ponto |
| Brinquedos (não existe) | `asy_rocking_horse` (cavalo de balanço — roteiro), `asy_pram` (carrinho), `lowbit teddy_bear` extra, `psx_bunker SM_Prop_Dustbin_01` | chão, canto leste e entre camas | nocol | Barato e narrativo |
| Móbile | **manter** (custom, cartões 2/5) | reancorar na grade do berço em (4,8; −0,45) | — | Justificado: é puzzle |
| Decals | `cordatix decal_scratches_wall`, `decal_damp_rising` | paredes de azulejo | nocol | — |

**Gaps:** feto de musgo (não gráfico) no 13º berço — opcional massa escura custom
ou `mrf_lab_specimen_fridge`? não; manter vazio (o roteiro diz que a câmera só
mostra). **Passos:** (1) berços → 13 GLBs + colisão; (2) camas → `asy_bed_iron`
com colisão; (3) biombos, janela de observação, posto, mesa/caixa de música;
(4) urso/brinquedos; (5) reancorar móbile/etiqueta; (6) `diag` + captura.

---

### 4.5 SALA DE MÁQUINAS — puzzle / perseguição (**F4**)

**Estado atual (L3020–3388).** w 18 × d 14 × h 4,4; spawn (0; 0,05; 5,65);
casca `_shell` + `_dress_machine_shell` (4 pilastras, 3 vigas, rodapé metálico,
juntas, **2 tubos de teto `_machine_cyl` + 5 ramais**, guarda-corpo (10 postes +
4 travessões) + **23 ripas de gradil**, ralo central + 5 ripas, 3 manchas de óleo,
ventilação oeste (1 caixa + 6 ripas), leito de cabos (1 + 5)); **3 caldeiras
`_machine_tank`** (x −6/−2,8/5,4; z −3,8; cada uma: base, cilindro 2,6 m, 5 cintas,
flange, ombro cônico, domo esfera, chaminé, porta, manômetro, placa + colisão
2,2×2,6×2,0); **passarela = 1 caixa 13×0,12×1,6 em y 2,45 + 5 postes**;
**painel de fusíveis `_machine_fuse_panel`** (armário, porta aberta, 3 barras de
cobre, 3×3 fusíveis, 3 LEDs, 3 cabos, placa); **3 válvulas `_machine_valve`**
(pedestal, coluna, volante toro colorido + 3 raios, etiqueta, tubo);
**elevador de carga = 13 caixas (grade, montantes, ripas, faixa de perigo) em
ez = −d/2+0,18**; 4 planos de vapor; 14 `_lamp` + 7 `_fixture`.
**Necessidades (roteiro 6.9).** Coração da estação: caldeiras, pistões, canos,
vapor, válvulas, gerador, painel elétrico, passarela de metal, fosso; som
ensurdecedor; luz vermelha de emergência + sódio; chão vibra; painel com 3 slots
de fusível + diagrama apagado; válvulas C→A→B + cabo de válvula (Capela); fechar
vapor antes do 3º fusível; elevador de carga (grade, poço) → Quarto?;
perseguição com esconderijos (atrás das caldeiras, embaixo da passarela,
armário de ferramentas).

| Hoje (feito à mão) | Asset | Onde / Como | Colisão | Obs |
|---|---|---|---|---|
| 3 caldeiras `_machine_tank` (~18 peças cada) | `mrf_lab_containment_tank` (1.736 tris, 1,59×2,85×1,99) ×3 — alternativa hero: `mrf_lab_bioreactor`/`mrf_lab_reactor_core` | x −6 / −2,8 / 5,4, z −3,8; escala ~1,2 → 3,4 m alto / 2,4 m diâm.; manter `_sign` do nome na frente (y≈2,5 reajustado) | **manter** `StaticBody3D` atual (2,2×2,6×2,0) ou AABB do asset | Mantém o esconderijo atrás da caldeira; remover `_machine_tank` após validar |
| Passarela (1 caixa + 5 postes) + gradil (23 ripas) + guarda-corpo (10 postes + 4 réguas) | `mrf_st_catwalk_4m` (582 tris, 4,0×1,32×1,31) ×3 + `mrf_st_railing_4m` (346 tris, 4,0×1,12×0,14) ×3 | deck em y 2,45 (medir topo do deck após import e compensar y); módulos em x −7…+5, z 1,6; corrimãos nas duas bordas | **manter caixa colisora** 13×0,12×1,6 (o mesh pode não ter colisão de piso) | Atualizar o poste fora da plataforma (já corrigido) — some junto |
| 3 válvulas `_machine_valve` (~12 peças cada) | `mrf_gp_valve_wheel` (1.414 tris, 1,5×1,04×0,46) escala 0,8 (1,2 m) — recoloração da roda por material_override: C vermelho, A azul, B amarelo | (−6,5; −1,5), (−3,8; −1,5), (−1,1; −1,5); manter `_sign` A/B/C e `interact("valve_X")` | col (AABB) | Se a recoloração for custosa, manter roda toro colorida sobre o asset |
| Painel de fusíveis `_machine_fuse_panel` (~40 peças) | `mrf_gp_breaker_panel` (600 tris, 0,51×1,98×0,22) como armário (escala 1,0) + 3 slots com `fac_fuse_cartridge` (48 tris, 0,13×0,03×0,03) ou `mrf_gp_fuse` | `(7,5; 0,75; −2,6)`; manter a porta aberta como caixa fina ou remover; manter LEDs e `interact("fuse_panel")` | col | O puzzle depende só do interato e dos 3 slots; o 3×3 visual vira 3 slots reais |
| Bancada do maquinista (2 caixas) | `cordatix cold_steel_table` (196 tris, 1,80×0,97×0,75) escala x 0,83 → 1,5 m | `(6,9; 0; 0,9)`; doc `caderno_maquinista` na nova altura (0,78) | col | Manter `_lamp` |
| Elevador de carga (13 caixas) | `mrf_gp_elevator_landing_4m` (784 tris, 4,0×4,0×1,16) como portal + `mrf_gp_elevator_car` (2.038 tris, 2,37×2,9×2,3) como cabine atrás da parede (z −d/2−1,0) | portal centrado em (0; 0; −6,82) yaw 0; cabine atrás; manter `_sign("CARGA")` e `interact("freight")` | manter colisões atuais do vão | Se a cabine não couber atrás, usar `mrf_gp_freight_lift` (1.288 tris, 2,44×6,78×2,29) escala 0,65 |
| Cenário de apoio | `mrf_lab_waste_barrel_rad`, `barrel` (Poly Haven), `psx_bunker SM_Prop_Toolbox_01`, `mrf_mil_locker_single` (armário de ferramentas), `psx_bunker SM_Env_PipeValve_01`, `SM_Env_PipeRun_01` (tubos de teto), `SM_Env_FuseBox_01` (parede), `gas_cylinder_rack` (facility) | cantos: leste/sudoeste/noroeste; fora da rota das válvulas | col nos grandes | O leito de cabos e a ventilação podem virar `mrf_st_ceiling_pipes_4x4`/decal |
| Gesso/vapor/óleo | manter `PlaneMesh` | — | nocol | — |

**Gaps:** pistões animados e poço/fosso (fora do escopo); "armário de ferramentas"
HideSpot é mecânica futura (`HideSpot` já existe? ver MECANICAS §3 — depende de
M0-AI; cenário pode ser previsto com `mrf_mil_locker_single`). **Passos:**
(1) caldeiras; (2) passarela+corrimãos; (3) válvulas; (4) painel; (5) bancada;
(6) elevador de carga; (7) props; (8) `diag`+capturas (a sala é escura: medir
luminância como no AUDIT).

---

### 4.6 ESCRITÓRIO DO DR. LINUS — sala segura / lore (**F5**)

**Estado atual (L2514–2739 + dress L2396–2513).** w 8,6 × d 7,4 × h 3,2; spawn
(0; 0,05; 2,35); 15 `prop()`: `metal_office_desk` (0; −0,3), `armchair` (0; −1,18)
e (3,1; −2,45), `desk_lamp_arm_01`, `wall_clock` (raw), `binder_notebook`,
`clipboard`, `stationery`, `notepads`, `wooden_bookshelf_worn` (−3,9; 0),
`bookshelf` (3,95; −1,15), `books` ×6; **`_metal_cabinet` = ~35 `box()`** (onde
está `main.open_cabinet()`); **laptop = 4 caixas (tela/moldura/teclado/base)**;
**mesa do telefone = 2 caixas + pernas (4 pernas)**; quadro de cortiça (4
`_wall_paper`), calendário e foto (caixas + `_wall_paper`); `_dress_office_shell`:
rodapé, lambril, pilastras, vigas, tubo grande, **grade de ventilação = 6
`box()`**, juntas, eletroduto, tomada/interruptor, janela falsa (4 caixas),
tapete + 4 bordas, **lixeira = `CylinderMesh`**, caixas de arquivo, livros nas
prateleiras; 8 interatos + `cabinet`; 13 docs; 7 `_lamp` + 2 `_fixture`.
**Necessidades (roteiro 6.4).** Escritório de cientista dos anos 80/90 intocado:
sofá de couro rachado, estante com pastas, quadro de cortiça, mesa de madeira no
centro, laptop antigo, telefone de discar, luminária de braço, armário de metal
baixo, janela falsa com persiana; bilhete da Glados (mesa), login do laptop
(`linus` / `PIEDADE2004`), nota amarela (`POEOERR`), partitura (3-1-4), cartão
de hino (ordem das velas), telefone (discagem: 1313 / 0), quadro de cortiça
(pista do ano), calendário 5912/5913 com 12/07, foto do peixe
("Piedade — 1998–2004"); armário abre com chave do Arquivo: fusível I, Polaroid
"A ÚLTIMA — ANTES", fita VHS sem etiqueta; saída → Achados.

| Hoje (feito à mão) | Asset | Onde / Como | Colisão | Obs |
|---|---|---|---|---|
| `_metal_cabinet` ~35 `box()` (L1220–1281) | `ash_lockers` (4.610 tris, 1,16×1,88×0,52) — armário de aço alto; alternativa `mrf_mil_locker_single` | mesma posição/yaw do armário atual (ler `interact("cabinet")`); escala 0,88 → 1,02 m larg. × 1,65 alto | col (AABB) | Manter `interact("cabinet")` e `_plaque("ARMÁRIO")` no topo/frente novo; `open_cabinet()` só abre |
| Laptop = 4 `box()` (L2549–2553) | `classic_laptop` (Poly Haven novo, **14.450 tris**, 0,65×0,54×0,49) | `(−0,15; 0,79; −0,32)` yaw ~0,08; escala 0,9 (0,585 m) | nocol | Manter `interact("laptop")` e o `Area3D`; tirar as caixas da tela/teclado |
| Telefone = rádio placeholder + mesa 2 `box()` + 4 pernas | `cordatix desk_phone` (184 tris, 0,22×0,12×0,22; PS1) sobre `side_table_tall_01` (Poly Haven CC0 — **baixar**, ou `vuena ap_side_table` 0,45×0,55×0,45 escala 1,15) | mesa em `(1,75; 0; 1,30)`; telefone sobre o tampo (~y 0,75) yaw −20° | col na mesa | Manter `interact("phone")` e `interact` da lista de ramais (`ramais` doc_flat ajusta y) |
| Lixeira = `CylinderMesh` (L2493–2502) | `cordatix trash_can` (office props, 0,3 m) ou `psx_bunker SM_Prop_Dustbin_01` | `(3,75; 0; 2,85)` | nocol | — |
| Ventilação = 6 `box()` (L2438–2439) | `psx_bunker SM_Env_WallVent_01` | `(−2,7; 2,62; −d/2+0,125)` | nocol | — |
| Tubo grande do teto = cilindro + 3 braçadeiras (L2424–2436) | `psx_bunker SM_Env_PipeRunH_01` (4 m) ×2 | z −d/2+0,36, y h−0,38 | nocol | Opcional |
| — (a incluir, narrativa "homem que amava câmeras") | `Camera_01` (26.987 tris, 0,26 m) sobre a mesa + `vintage_video_camera` (18.682 tris, 0,13 m) na estante + `cassette_player` (4.830 tris) + `vintage_flashlight` | câmera fotográfica em (0,78; 0,792; −0,62) yaw 25°; filmadora na prateleira a y 1,30; toca-fitas ao lado do rádio | nocol | Heróis de perto — bons para a temática de fitas; vigiar orçamento (≈45k tris) |
| — (a incluir) | `vuena ap_book_stack`, `ap_mug`, `ap_table_lamp`? (já tem `desk_lamp`), `modern`… | prateleiras e mesa | nocol | Opcional |
| Sofá | manter as 2 `armchair` (aprovadas) — ou 1 `ash_armchair` (3.363 tris) | — | col (já) | — |
| Laptop tela/`_wall_paper`/cortiça | manter | — | — | São arte 2D/já aprovados |

**Gaps:** telefone realista de mesa (o `desk_phone` é PS1; aceitável a 1 m; se
incomodar, modelar um de mesa anos 80). **Passos:** (1) armário; (2) laptop;
(3) telefone+mesa; (4) lixeira/ventilação; (5) câmeras/toca-fitas; (6) `diag` +
capituras + conferir foco da tela do laptop.

---

### 4.7 ARQUIVO MORTO — lore central / fita (**F6**)

**Estado atual (L2740–2853).** w 20 × d 14 × h 3,8; spawn (0; 0,05; 5,65);
`steel_shelves` em 12 posições (loop) com colisão; caixas e fichários nas
estantes; `television_02` em (7,7; −4,4; y 1,30); **móvel da TV = 2 caixas
2,3×1,3×0,9 + tampo**; **mesa de leitura = 2 caixas 2,8×0,82×1,0 (x 7,2; z 0)**;
**mesa de cripto = 2 caixas 1,5×0,95×1,1 (x 0; z 0)**; painel de documentos =
2,2×2,1×0,06; **4 suportes de ficha = 4 caixas 0,8×0,05×0,55 (x 5,8/3,5/1,35/−3,6;
z −4,8)**; **caixa 13** (interato 1,7×1,2×1,4 em −8,2; −5,0) + **caixa de efeitos
pessoais** (0,45×0,32×0,35 em −5,15; −5,3, chão) + **gaveta da mesa** (1,3×0,26×0,08)
+ `vhs_player` (interato em 6,6; 1,41; −4,3); 8 interatos; 6 docs (`ficha_c11`,
`ficha_c01`, `log_lynnus`, `analise_jerico`, `diario_carlito`, `_desk_paper`);
placas `GAVETA 03` e `13`; 5 `_lamp` + 1 `_fixture`.
**Necessidades (roteiro 6.6).** Arquivo morto vertical: corredores de estantes
compactas, gavetas de fichas, caixas de documentos, mesa de leitura, projetor de
microfilme, **tocador de fitas VHS + TV de tubo**; fluorescente com uma fileira
queimada; lore: C-13 Carlito, C-12 Oribela, C-01 "Ele"/o primeiro guia;
`PERDICAO` na porta; **caixa 13** selada com selo de cera (abre com chave de
fenda → chave do armário, fusível 3, recibo de Jericó); tocador: FITA 01/02/03;
manual de criptografia (Vigenère) + gaveta 03; saída p/ Capela (ou labirinto).

| Hoje (feito à mão) | Asset | Onde / Como | Colisão | Obs |
|---|---|---|---|---|
| 4 suportes de ficha = caixas 0,8×0,05×0,55 | `asy_card_index` (1.978 tris, 0,82×1,28×0,55) ×4 — fichário de fichas! | mesmas posições (x 5,8/3,5/1,35/−3,6; z −4,8) — **os docs `ficha_c11/c01/c13/c12` passam a ficar no topo** (y ≈ 1,35 em vez de 1,4765) | col (AABB) | Recalcular os 4 `doc_flat` e os 4 interatos (`ficha_c13`, `ficha_c12` + os docs) |
| Mesa de leitura = 2 caixas 2,8×0,82×1,0 | `WoodenTable_01` (Poly Haven novo, 952 tris, 1,80×0,55×0,66) ×2 lado a lado (escala 1,12 → 2,0 m cada, tampo 0,74) ou `mrf_lab_bench_island` | `(7,2; 0; 0)` — duas mesas de 2,0 m em z 0; docs `log_lynnus`/`analise_jerico` no tampo (~y 0,76) | col | Ajustar y dos dois docs e da placa GAVETA 03 |
| Mesa de cripto = 2 caixas 1,5×0,95×1,1 | `ash_writing_desk`? (1,39×1,41×0,80 — tem estante) **não**; usar `cordatix cold_steel_table` (1,8×0,97×0,75) escala 0,84 → 1,5 m ou `WoodenTable_01` | `(0; 0; 0)`; `crypto_table` e `crypto_drawer` ajustados ao novo tampo (~0,75) e à gaveta sob o tampo | col | — |
| Móvel da TV = 2 caixas + tampo | `mrf_lab_terminal_desk` (964 tris, 1,5×1,16×0,87) escala 1,4 → 2,1 m de largura | `(7,25; 0; −4,4)`; TV `television_02` em cima (y ≈ 0,87) | col | — |
| `vhs_player` (interato sem GLB dedicado) | `oxygen Recorder` (nó do Backrooms GLB) + `oxygen VHS_Tape` na mesa + `cordatix data_cassette` | Recorder ao lado da TV (7,9; 0,88; −4,35) yaw −15° | nocol | Manter o interato `vhs_player` no mesmo ponto (recalcular box em volta do Recorder) |
| Mesa do arquivista/cadeira (não existe) | `wooden_chair` (Poly Haven) ou `mrf_mil_office_chair` (636 tris) | junto à mesa de leitura (7,2; 0; 1,0) | col | Opcional |
| Caixa 13 (custom, hero) | **manter** malha custom + lacre de cera; opcional base `fac_containment_crate` (Cordatix facility, 1,0×?) | — | col (já) | Interato `box13` e abertura intactos |
| Caixa de efeitos pessoais (2 caixas) | `cordatix`? usar `psx_bunker SM_Prop_Footlocker_01`? — manter (é simples e o doc está em cima) | — | col | — |
| Suportes de documentos na parede (`archive_docs` painel 2,2×2,1) | manter (molduras/papéis) | — | — | — |
| Microfilme (não existe) | **GAP opcional** — modelar ou pular (não é puzzle) | — | — | — |
| Decals | `cordatix decal_damp_rising` ×3, `decal_water_stain_wall` | paredes entre estantes | nocol | — |

**Gaps:** projetor de microfilme, cadeira de leitura (opcional). **Passos:**
(1) card_index ×4 + docs; (2) mesas; (3) móvel da TV + Recorder + VHS; (4) props
e decals; (5) `diag` + capturas.

---

### 4.8 QUARTO? — clímax / revelação (**F7**)

**Estado atual (L3390–3542).** w 8 × d 8 × h 3,0; spawn (0; 0,05; 2,65); paredes
`_mat_wood`; **escada = 8 degraus + 2 longarinas** (−3,3…+ …; z −2,1; termina no
teto); **bancada de revelação = 2 caixas 3,4×0,9×0,75 + tampo + 3 cubas**;
**mesa da maquete = 2 caixas 2,2×0,78×0,95 + tampo**; planta (quad com textura) +
**maquete (9 `box()` + telhado `PrismMesh`)**; **fita reversa = corpo 0,52×0,14×0,36
+ etiqueta + 2 carretéis + fita dourada**; **luminária = base + haste + cúpula
(3 peças)**; **cama = 3 caixas + cabeceira 1,36×0,78×0,10**; **armário = 1,4×2,2×0,6
+ painel**; **parede de câmeras = 5 caixas 0,45×0,30×0,25**; 4 fotos (caixas);
**parede secreta = painel 2,4×2,2×0,12 + 3 frisos**; 5 interatos
(`memory_bench`, `house_plan`, `maquete`, `reverse_tape`, `secret_wall`); doc
`recibo_jerico`; luz vermelha de darkroom + 4 `_lamp`.
**Necessidades (roteiro 6.10).** Casa doméstica que não é casa: papel de parede
florido, carpete bege; **escada que sobe e termina no teto**; estúdio antigo do
Carlito: bancada de conserto, parede de câmeras antigas, rolos de filme
pendurados, mesa de revelação com cubas, luz vermelha, colchão no canto, cozinha
pequena, parede de fotos; bancada com 3 slots `MEU / DELES / O QUE NÃO É MEU`
(objetos vêm do inventário); erro → "Ele" fala e se aproxima; acerto → parede
secreta abre → corredor de metal; forma alegre no reflexo; fita da Oribela
(escolha).

| Hoje (feito à mão) | Asset | Onde / Como | Colisão | Obs |
|---|---|---|---|---|
| Cama = 3 caixas + cabeceira | `asy_mattress_floor` (asylum, colchão no chão) + `vuena ap_pillow_square` (0,46×0,46×0,12) — ou `old_bed_frame` (Poly Haven, chave existente) para "cama" | (−2,8; 0; 0,7) — colchão no chão (roteiro: "colchão no canto") yaw 10°; travesseiro em cima | col (AABB do colchão) | Escolher 1: colchão (mais fiel ao estúdio) ou cama |
| Armário = 2 caixas | `vintage_cabinet` (Poly Haven, chave existente sem uso) escala p/ 2,2 m ou `modern_wooden_cabinet` | mesma posição do armário atual | col | — |
| Mesa da maquete = 2 caixas | `WoodenTable_01` (952 tris, 1,80×0,55×0,66) escala 1,2 → 2,16 m de largura, tampo 0,79 | `(2,4; 0; 1,0)`; planta (quad 0,96×0,70) e maquete no tampo (ajustar y 0,86 e 0,84) | col | — |
| Bancada de revelação = 2 caixas + 3 cubas | `mrf_lab_bench_sink` (existente no pack mrf lab; medir) escalado p/ 3,4 m de largura (fit width) ou `mrf_lab_bench_island`; cubas → `mrf_lab_dissection_tray` ×3 | `(0; 0; −2,5)`; doc `recibo_jerico` em (1,42; ~0,96; −2,35) ajustado ao tampo | col | Se o bench não tiver 3,4 m, duas peças |
| Parede de câmeras antigas = 5 caixas 0,45×0,30×0,25 | `asy_camera_bellows` (800 tris, 0,76×1,87×0,73 — câmera de fole em tripé) + `vintage_video_camera` + `Camera_01` sobre `psx_bunker SM_Prop_ShelfMetal_01` | canto noroeste: fole em (−3,4; 0; −3,5); prateleira na parede z −3,86 com as duas câmeras | col no tripé/prateleira | Homenagem ao Carlito fotógrafo; orçamento ~47k tris se as duas câmeras entrarem (aceitável) |
| Fita reversa = 4 `box()` + 2 cilindros | `oxygen VHS_Tape` (nó) escala ~2,4 (0,45 m) como corpo + manter a etiqueta/interato | `(2,85; 0,88; 1,05)` sobre a mesa | nocol | Interato `reverse_tape` (enabled após `eo04_solved`) intacto |
| Luminária = 3 peças | `vuena ap_table_lamp` (0,30×0,50×0,30) | `(2,0; 0,80; 0,65)` | nocol | — |
| Paredes `_mat_wood` (roteiro: papel de parede florido) | `ash_mod_wall_parlor` (Ashveil, 4 m mod. de parede de sala) em 2 panos (parede leste e norte) escala 0,88 (h 3,0) | encostado nas paredes internas (z ±...), só como revestimento | nocol | **Testar em captura**: se o PS2 destoar do PBR, manter `_mat_wood` |
| Parede secreta / escada / maquete / cubas | **manter custom** (narrativa/puzzle) | — | col (já) | Justificados |

**Gaps:** rolos de filme pendurados (opcional `cordatix`? não existe → fio +
cartuchos `fac_data_cassette`/cilindros pequenos); cozinha pequena (fora de
escopo). **Passos:** (1) cama/colchão, armário, mesa; (2) bancada+cubas;
(3) câmeras; (4) fita/luminária; (5) wallpaper A/B; (6) `diag`+capturas.

---

### 4.9 CRISÁLIDA — clímax (**F7**, junto com o Quarto)

**Estado atual (L3543–3619).** w 12 × d 12 × h 5,0; spawn (0; 0,05; 5,0);
**crisálida central = caixa 1,2×2,5×1,2 + tampa/painel 1,0×2,16×0,02 + pés**;
**piso de grade = 5,0×0,06×8,0**; **vão de entrada = 2 batentes 0,14×2,4×0,2 +
verga 1,54×0,16×0,22**; pods restantes em grupo (com 9 corpos de colisão);
2 interatos (`chrysalis_door` em 0;1,2;5,62 e `chrysalis` em 0;1,3;1,1);
`doc_wall aviso_crisalida`; 6 `_lamp`; 19 `box()`.
**Necessidades (roteiro 6.11).** Catedral de metal e ouro doente; chão é grade
sobre fosso; crisálida de musgo preto e ouro do tamanho de um homem pendurada
por cabos; ao redor **12 crisálidas menores, vazias, abertas**; ar quente;
fluido e respiração; luz dourada doente; "Ele" diante da crisálida, de costas;
finais (fechar os olhos vs filmar); cutscenes `open_chrysalis` /
`open_chrysalis_door`.

| Hoje (feito à mão) | Asset | Onde / Como | Colisão | Obs |
|---|---|---|---|---|
| Crisálida central (custom) | **manter** (hero; `_skin_material` + `open_chrysalis`) — GAP de arte: "musgo preto e ouro" ainda é caixa | — | col | Prioridade de modelagem no Blender (junto com estátuas da Capela) |
| 12 crisálidas menores | candidato: `mrf_lab_stasis_tubes_row` (military lab) / `mrf_lab_cryo_pod` — PSX, testar em captura; senão manter pods | em anel ao redor da central, raio ~3,2 m | col (já 9 corpos) | Só trocar se o PS2 não destoar da luz dourada |
| Fios/cabos das crisálidas | `psx_bunker SM_Env_CableRun_01` ×4 descendo do teto até a central | radiais, y 3,5→1,5 | nocol | Barato; dá "pendurada por cabos" |
| Grade do piso (caixa 5×0,06×8) | manter (é piso custom, walkable) ou `mrf_st_floor_grate_trench_2x2` ×10 por cima | — | manter colisão | — |
| Paredes/perímetro | `psx_bunker SM_Env_PipeRun_01` ×4 + `mrf_st_ceiling_pipes_4x4` no teto; `asy_gas_sconce` dourado? (não há) → manter `_lamp` | perímetro, y alto | nocol | Não encher de caixas (PLANO-ARTE §Crisálida) |
| Vão de entrada | manter (batentes são arquitetura) | — | col | — |

**Gaps:** crisálida central (hero) e eventualmente o "Ele" final (cabeça de
pele no AUDIT foi corrigida). **Passos:** captura de referência → decidir
stasis_tubes → cabos/perímetro → `diag` (cuidado: `diag` valida 11 salas).

---

### 4.10 ELEVADOR, ANDAR 7 (DEPÓSITO) E ANDARES GENÉRICOS — (F8)

- **`_elevator` (L925–1121):** `vinish/elevator_doors.glb` (aprovado) + 21
  `box()` de cabine/soleira/luzes. Opcional: vestir a cabine com
  `mrf_gp_elevator_car` atrás das portas (sem tocar em portas, display
  `_relabel_floor_display`, `open/close_elevator`, `seal_elevator`); **baixo
  ganho, alto risco** → só depois de F8. **Recomendação: não mexer.**
- **`_build_floor7` (L396–454; w 10×d 10×h 3,2):** interato `parcel_034` (caixa
  034 hero), placas `ANDAR 7 · DEPÓSITO`, `034`, `SAÍDA PELO ELEVADOR`; props
  `cardboard_box_01` + `wooden_crate`; **mesa de apoio = 2 caixas + caixas de
  arquivo**; 9 `box()`. **Aplicar:** mesa → `WoodenTable_01` (1,80 m) ou
  `cordatix cold_steel_table`; adicionar `psx_bunker SM_Prop_PalletWood_01` ×2,
  `SM_Prop_Footlocker_01`, `mrf_mil_ration_crates` ×2, `psx_bunker
  SM_Prop_CrateWood_01`, `SM_Prop_FireExtinguisher_01`; manter caixa 034 custom
  (hero) e a rota do elevador livre (PLANO-ARTE).
- **`_build_floor(n)` (andas genéricos):** só 3 props e placa; se um dia forem
  jogáveis, usar o mesmo kit do depósito. Não é sala do Cap. 1 → sem trabalho.

---

## 5. Fases, entregáveis e critérios de aceite

| Fase | Conteúdo | Entregáveis | Aceite |
|---|---|---|---|
| **F0** | `AssetLibrary` v2 (chaves, nearest, fit/anchor, oxygen nodes, `_door_leaf`, `_wall_decal`), Apêndice A aplicado em `asset_library.gd` | diff em `scripts/asset_library.gd` + `CREDITS.md`; cena de prova (zoo) fora do build; `--headless --import` ok | 60 chaves carregam; cena de prova com 1 GLB de cada pack; `diag 86/86`; `static_checks` 0 |
| **F1** | Corredor (lâmpada, extintor, banco, tubos, ralos, porta manutenção) + Achados (balcão, arara, biombo, urso, lanterna, malas, decals, layout balcão/spawn) | diff em `world_builder.gd` (`_build_corridor`, `_build_lost_found`, `_door`) | `diag`, autoplay/story, capturas 1280/1920 (`entry/left/right`), `maintenance_door`/`drawer`/`bell`/`ledger`/`teddy` respondem, chão ≥1,6 m, **aprovação do usuário** |
| **F2** | Capela (pews, altar, velas/candelabras, harmonium, decals; interatos do altar reposicionados) | `_build_chapel` + `_build_*` helpers | Puzzle das velas intacto (3 velas + ordem), `missal`/`hymn_card`/`pedido_piedade`/`quarta_palavra` acessíveis; capturas; aprovação |
| **F3** | Enfermaria (13 berços, camas, biombos, janela de observação, posto, mesa/caixa de música, urso/brinquedos) | `_build_nursery` | `diag` (sem interato no ar/sobreposto); `nursery_mobile` gira; `music_box`, `med_chart`, `nursery_bear`, `nursery_shadow` ok; colisão em todas as camas; capturas; aprovação |
| **F4** | Máquinas (caldeiras, passarela/guarda-corpo, válvulas, painel, bancada, elevador de carga, props) | `_build_machine_room`, `_dress_machine_shell`, remover `_machine_tank/_valve/_fuse_panel` | Puzzle C-A-B + fusíveis + cabo intacto; `freight` acessível; luminância não regride (AUDIT media 15–18); capturas; aprovação |
| **F5** | Escritório (armário, laptop, telefone+mesa, lixeira, ventilação, câmeras/toca-fitas) | `_build_office`, `_dress_office_shell`, `_metal_cabinet` | `cabinet`, `laptop`, `phone`, `partitura`, `corkboard`, `calendar`, `fish_photo`, `note_poeoerr`, `glados_note` ok; capturas; aprovação |
| **F6** | Arquivo (card_index ×4, mesas, móvel TV + Recorder + VHS, props, decals) | `_build_archive` | `ficha_c11/c12/c13/c01`, `crypto_table/drawer`, `vhs_player`, `archive_docs`, `box13` acessíveis; `diag`; capturas; aprovação |
| **F7** | Quarto? (colchão/cama, armário, mesa, bancada+cubas, câmeras, fita, luminária, wallpaper A/B) + Crisálida (stasis_tubes A/B, cabos, perímetro) | `_build_quarto`, `_build_chrysalis` | `memory_bench`, `house_plan`, `maquete`, `reverse_tape`, `secret_wall`, `chrysalis`, `chrysalis_door` ok; cutscenes finais (`--qa ending/ending_sozinho`); capturas; aprovação |
| **F8** | Labirinto (dressing determinístico por seed), andar 7, elevador (avaliar) | `_build_maze`, `_build_floor7` | `--maze-test` (raios/colisões), `map2`, `nav`; nenhum prop bloqueando celulação; capturas; aprovação |

**Regras de ouro para todas as fases** (do `PLANO-ARTE-SALAS` + `DIAGNOSTICO`):
1. **Uma sala por vez**, piloto aprovado antes da próxima; nunca refazer 8 salas
   de uma vez.
2. Não remover/renomear `interact()`; se o móvel mudar de lugar, mover a caixa
   do interato junto (o `diag` pega "interato no ar" / "inalcançável" /
   "sobreposto").
3. Todo prop sólido com colisão (AABB ou `StaticBody3D`); nada de flutuar
   (o `diag` pega mesh solto no ar / enterrado / fora da sala).
4. Escala em metros; `fit: width` quando o alvo é a largura (balcão 4,1 m,
   estante 4 m, bench 3,4 m); `fit: height` para o resto.
5. PSX com `nearest`; PBR (Poly Haven/tevy/vinish/ambientCG) sem nearest.
6. Capturas **antes/depois** em 1280×720 e 1920×1080 (`entry/left/right`) +
   `--audit` sem regressão; luminância conferida nas salas escuras.
7. Assets "no-resale" (Isberg/Cordatix) não saem do repo privado como arquivo
   cru; créditos em `CREDITS.md` para CC BY (Vinish).

---

## 6. Orçamento e o que ainda falta

**Triângulos adicionados (estimativa com os valores medidos):** Corredor ≈ 8k;
Achados ≈ 9k; Capela ≈ 8k; Enfermaria ≈ 50k (berços 33,8k + camas 7,7k + biombos
4,1k); Máquinas ≈ 17k; Escritório ≈ 50–65k (as duas câmeras somam 45,6k);
Arquivo ≈ 16k; Quarto ≈ 50–60k (câmeras de novo); Crisálida ≈ 5–15k. Total
≈ 200–250k tris espalhados por 10 cenas fechadas — dentro do orçamento de
cena única do Godot 4.7 (não há streaming simultâneo de todas as salas).

**Gaps para modelar no Blender 5.0 (ordem de prioridade):**
1. **Estátua de Agaleon** (pedra + veios, 1,7 m, olhos fechados, mãos no peito,
   triângulo no colo) — Capela.
2. **Crisálida central** ("musgo preto e ouro doente", 2,4 m, pendurada por
   cabos, com tampa que abre) — Crisálida.
3. **Confessionário** (madeira, cortina rasgada, grade, banco interno) — Capela.
4. **Estátua da Piedade** (mulher, criança sem rosto) — Capela (opcional se o
   altar já estiver cheio).
5. Mochila escolar (Achados), sino de balcão fino (Achados), telefone de mesa
   anos 80 (Escritório, opcional), parede secreta/painel (Quarto, custom já ok).

**Baixar em seguida (Poly Haven CC0, sem login):** `side_table_tall_01`,
`round_wooden_table_01`, `small_wooden_table_01` e `≥ sofas`? — para mesa lateral
do telefone, cantos do Arquivo/Enfermaria e encostos do corredor; via
`api.polyhaven.com/files/<id>` (mesmo fluxo do lote 1). **Sketchfab (login) e
Fab (Epic)** continuam pendentes — não são necessários para este plano.

**Não usar neste plano:** `psx_weapons_pack` (o capítulo não tem combate;
só o `lighter_flip` serve — isqueiro das velas, opcional), `ps2_arcade_pack` e
`ashveil` exterior/estradas (nada a ver com o prédio), `psx_bunker` como
substituto das salas (ele é referência de detalhe; já aprovado só no teste),
props "anômalos" da Isberg (`mrf_an_*` exceto `swinging_lamp`, `mrf_an_numbers_radio`,
`mrf_an_tv_stare` etc.) — o capítulo é realista-psicológico, não sobrenatural
escancarado; o "Ele" é ausência, não poltergeist.

---

## 7. Riscos e armadilhas

| Risco | Detalhe | Mitigação |
|---|---|---|
| **Módulos de 2 m/4 m não encaixam na casca** | Isberg/Ashveil/MRF são kits modulares de 2 m/4 m; a casca do jogo é `box()` com vãos de 1,28–1,32 m e alturas 3,0–4,4 m | usar módulos **só como mobiliário/revestimento**, nunca como parede estrutural; exceção testada: `fac_wall_window_obs`/`asy_*_2m` como aplique |
| **PS1 destoa do PBR** | móveis PS1 (2k–5k tris) ao lado de Poly Haven (7k–27k) e luz PBR | `nearest` + escala correta + luz dedicada; avaliar em captura; se destoar, preferir o asset realista (Poly Haven) na sala segura e PS1 nas salas de horror/abandono |
| **Interatos fora do lugar** | Os `interact` têm caixa própria; trocar móvel sem mover a caixa = prompt no ar ou sobreposto | tabela de cada sala já diz o que reposicionar; `diag 86/86` + `static_checks.py` como gate |
| **Nomes de nó/anim dos GLBs** | Isberg traz animações nomeadas (`open`, `run` em alguns GLBs) | não depender delas no primeiro passe; animar por Transform |
| **Recoloração de válvulas** | `mrf_gp_valve_wheel` é metal; C/A/B depende de cor | material_override na roda (buscar MeshInstance cujo material tem o metal) ou toro colorido por cima |
| **`_machine_tank` some com colisões** | a colisão da caldeira é um `StaticBody3D` manual (2,2×2,6×2,0) | manter o corpo; trocar só a malha |
| **Elevador e `seal_elevator`** | 21 caixas + display do andar + regra de "porta que some" | **não tocar** em F8 (baixo ganho) |
| **Orçamento de repo** | assets_sourced já tem ~739 MB no manifesto | não copiar GLBs para `assets/`; `AssetLibrary` lê de `assets_sourced/` como hoje (verificado: chaves atuais apontam para `res://assets_sourced/...`) |

---

## 8. Decisões que dependem do usuário

1. **Piloto:** confirmar **Achados e Perdidos** (recomendado: maior ganho e
   prova o pipeline de balcão/mesa larga + layout) ou **Capela** (pior sala,
   exige Blender).
2. **Layout dos Achados:** mover o balcão para a frente do spawn (z≈3,6) ou
   girar o spawn para +z e reposicionar a porta — escolher na planta.
3. **Fidelidade ao roteiro do Quarto?:** aceitar revestimento `ash_mod_wall_parlor`
   (papel de parede PS2) para as paredes em vez de `_mat_wood`, se ficar bom em
   captura.
4. **Quarto? — cama ou colchão:** `asy_mattress_floor` (fiel ao estúdio do
   roteiro) ou `old_bed_frame` (mais "quarto").
5. **Confirmar que portas de sala** podem ganhar folha `panel_door`/`steel_door`
   (Vinish é CC BY → crédito já no `CREDITS.md`), mantendo a moldura procedural.

---

## Apêndice A — Chaves propostas para o `AssetLibrary` v2 (medidas no Godot)

> Tamanhos = AABB em metros medida pelo `check.gd` (L×A×P conforme eixo do GLB);
> tris = soma de superfícies. Caminhos relativos a `assets_sourced/` (o
> `AssetLibrary` usa `res://assets_sourced/...`).

### A.1 Isberg Labs — Asylum (`isberg_labs/psx_asylum_pack/props/asylum/`) — Free (uso comercial, sem crédito; não revender)

| chave | arquivo | tris | L×A×P (m) | uso proposto |
|---|---|---:|---|---|
| `asy_pew` | `asy_pew.glb` | 430 | 2,00×1,02×0,65 | Capela — bancos |
| `asy_altar` | `asy_altar.glb` | 964 | 1,73×1,77×0,80 | Capela — altar |
| `asy_candelabra` | `asy_candelabra.glb` | 1.505 | 0,67×0,67×0,20 | Capela — velas |
| `asy_harmonium` | `asy_harmonium.glb` | 934 | 1,41×1,43×0,51 | Capela — opcional |
| `asy_ledger_stand` | `asy_ledger_stand.glb` | 428 | 0,64×1,01×0,49 | Capela — missal |
| `asy_bed_crib` | `asy_bed_crib.glb` | 2.600 | 1,09×1,05×2,07 | Enfermaria — 13 berços |
| `asy_bed_iron` | `asy_bed_iron.glb` | 1.916 | 0,97×1,17×2,00 | Enfermaria — camas |
| `asy_screen_folding` | `asy_screen_folding.glb` | 1.026 | 1,46×1,78×0,34 | Enfermaria/Achados — biombo |
| `asy_card_index` | `asy_card_index.glb` | 1.978 | 0,82×1,28×0,55 | Arquivo — fichário de fichas |
| `asy_gown_rail` | `asy_gown_rail.glb` | — | — | Achados — arara |
| `asy_trunk_patient` | `asy_trunk_patient.glb` | — | — | Achados/Quarto — mala |
| `asy_music_box` | `asy_music_box.glb` | — | — | Enfermaria — caixa de música |
| `asy_rocking_horse` | `asy_rocking_horse.glb` | — | — | Enfermaria — brinquedo |
| `asy_pram` | `asy_pram.glb` | — | — | Achados — carrinho |
| `asy_camera_bellows` | `asy_camera_bellows.glb` | 800 | 0,76×1,87×0,73 | Quarto — câmera de fole |
| `asy_safe_iron` | `asy_safe_iron.glb` | 968 | 0,72×1,05×0,78 | (reserva) cofre |
| `asy_typewriter` | `asy_typewriter.glb` | 1.848 | 0,48×0,36×0,32 | Escritório/Arquivo — máquina |
| `asy_medical_cabinet_glass` | `…glb` | 1.278 | 0,74×0,89×0,27 | Enfermaria — armário de remédios |
| `asy_mattress_floor` | `…glb` | — | — | Quarto — colchão no chão |
| `asy_gas_sconce` / `asy_gasolier` | — | — | — | Capela — arandelas/candelabro (opcional) |
| `asy_wall_observation_4m` | — | — | — | Enfermaria — alternativa à janela de observação |

### A.2 Isberg Labs — Military Base (`isberg_labs/psx_military_base_pack/props/mrf_*/`) — Free

| chave | arquivo | tris | L×A×P (m) | uso proposto |
|---|---|---:|---|---|
| `mrf_an_swinging_lamp` | `mrf_an_swinging_lamp.glb` | 430 | 0,99×2,97×0,99 | Corredor — lâmpada balançando |
| `mrf_lab_containment_tank` | `…glb` | 1.736 | 1,59×2,85×1,99 | Máquinas — 3 caldeiras |
| `mrf_st_catwalk_4m` | `…glb` | 582 | 4,00×1,32×1,31 | Máquinas — passarela |
| `mrf_st_railing_4m` | `…glb` | 346 | 4,00×1,12×0,14 | Máquinas — guarda-corpo |
| `mrf_gp_valve_wheel` | `…glb` | 1.414 | 1,50×1,04×0,46 | Máquinas — válvulas C/A/B |
| `mrf_gp_breaker_panel` | `…glb` | 600 | 0,51×1,98×0,22 | Máquinas — painel |
| `mrf_gp_fuse_box` | `…glb` | 1.040 | 0,35×1,86×0,18 | (reserva) painel |
| `mrf_gp_freight_lift` | `…glb` | 1.288 | 2,44×6,78×2,29 | Máquinas — elevador de carga (alt.) |
| `mrf_gp_elevator_car` | `…glb` | 2.038 | 2,37×2,90×2,30 | Máquinas/Elevador — cabine |
| `mrf_gp_elevator_landing_4m` | `…glb` | 784 | 4,00×4,00×1,16 | Máquinas — portal do elevador de carga |
| `mrf_mil_generator` | `…glb` | 1.462 | 2,30×2,07×1,27 | Máquinas — gerador (a incluir) |
| `mrf_gp_keypad_door_4m` | `…glb` | 1.346 | 4,00×4,00×1,06 | (reserva) porta com teclado |
| `mrf_gp_door_barricade` | `…glb` | 308 | 1,51×2,19×0,69 | (reserva) porta barricada |
| `mrf_gp_secret_bookshelf_4m` | `…glb` | 1.964 | 4,00×4,00×1,53 | (reserva) parede secreta de estante |
| `mrf_lab_bench_2m` / `mrf_lab_bench_island` | — | — | — | Enfermaria/Arquivo/Quarto — balcões |
| `mrf_lab_terminal_desk` | `…glb` | 964 | 1,50×1,16×0,87 | Arquivo — móvel da TV |
| `mrf_lab_surgical_lamp` | `…glb` | 1.132 | 1,17×1,17×0,67 | Enfermaria (opcional) |
| `mrf_lab_incubator` | `…glb` | 1.577 | 0,72×1,80×0,88 | (reserva) berçário |
| `mrf_lab_restraint_chair` | `…glb` | 1.070 | 1,16×1,99×1,05 | (reserva) |
| `mrf_mil_locker_row` / `mrf_mil_locker_single` | `…glb` | 3.290 / — | 1,67×2,00×0,55 | (reserva) vestiário / ferramentas |
| `mrf_mil_filing_cabinet` | `…glb` | 1.528 | 0,47×1,51×0,72 | Arquivo (alternativa ao card_index) |
| `mrf_gp_security_monitors` | `…glb` | 1.608 | 1,84×1,65×1,22 | (reserva) CFTV |
| `mrf_lab_stasis_tubes_row` / `mrf_lab_cryo_pod` | — | — | — | Crisálida — candidato a crisálidas menores |

### A.3 Ashveil (`isberg_labs/ashveil_ps2_fog_town_pack/props/ashveil/`) — Free

| chave | arquivo | tris | L×A×P (m) | uso proposto |
|---|---|---:|---|---|
| `ash_bench` | `ash_bench.glb` | 6.204 | 1,80×0,87×0,63 | Corredor — banco |
| `ash_hospital_bed` | `ash_hospital_bed.glb` | 5.422 | 0,99×1,19×2,18 | Enfermaria (alt.) |
| `ash_gurney` | `ash_gurney.glb` | 5.702 | 2,08×1,03×0,71 | Enfermaria/Arquivo — maca |
| `ash_lockers` | `ash_lockers.glb` | 4.610 | 1,16×1,88×0,52 | Escritório — armário de aço |
| `ash_armchair` | `ash_armchair.glb` | 3.363 | 0,83×1,11×0,86 | (opcional) |
| `ash_writing_desk` | `ash_writing_desk.glb` | 4.516 | 1,39×1,41×0,80 | (opcional) mesa |
| `ash_wheelchair` | `ash_wheelchair.glb` | 4.948 | 0,68×0,94×0,94 | Enfermaria — cadeira de rodas |
| `ash_grandfather_clock` | `…glb` | 5.394 | 0,56×2,19×0,33 | (reserva) |
| `ash_mod_wall_parlor` | `…glb` | — | 4,0×3,4 (mod.) | Quarto — revestimento A/B |
| `ash_mod_wall_parlor_door` | `…glb` | 2.598 | 4,00×3,40×0,49 | (reserva) |

### A.4 Cordatix (zips em `cordatix/_zips/`; extrair os GLBs usados para `cordatix/_extract/`) — licença Cordatix (uso livre, sem crédito; não revender/redistribuir)

| chave | zip → arquivo | tris | L×A×P (m) | uso proposto |
|---|---|---:|---|---|
| `cor_candle` / `cor_candle_lit` | horror → `candle.glb` / `candle__lit.glb` | 186 | 0,07×0,20×0,07 | Capela — velas |
| `cor_hanging_coat` | horror → `hanging_coat.glb` | — | — | Achados — casaco |
| `cor_light_bulb` | horror → `light_bulb.glb` | 162 | 0,07×0,70×0,07 | (opcional) |
| `cor_key` / `cor_note_written` | horror | 132 / 22 | 0,10×0,01×0,03 / 0,21×0,15 | (opcional) miniaturas |
| `cor_decal_*` | horror → `decal_blood_handprint`, `decal_crack_branch`, `decal_damp_rising`, `decal_notice_evacuation`, `decal_scratches_wall`, `decal_water_stain_wall`, `decal_writing_let_me_out` | — | quads | decals das salas |
| `fac_wall_window_obs` | facility → `wall_window_obs.glb` | 240 | 2,00×3,00×0,19 | Enfermaria — janela de observação |
| `fac_fuse_cartridge` | facility → `fuse_cartridge.glb` | 48 | 0,13×0,03×0,03 | Máquinas — fusíveis |
| `fac_data_cassette` | facility → `data_cassette.glb` | 28 | 0,10×0,01×0,06 | Arquivo — fitas |
| `fac_containment_crate` | facility → `containment_crate*.glb` | — | — | (reserva) caixa 13 |
| `fac_cryo_dewar` | facility → `cryo_dewar.glb` | 512 | 0,64×1,34×0,51 | (reserva) |
| `desk_phone` | office props → `desk_phone.glb` | 184 | 0,22×0,12×0,22 | Escritório — telefone |
| `trash_can` | office props → `trash_can.glb` | — | — | Escritório — lixeira |

### A.5 Oxygen3D (nós do `oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb`; CC0) — `oxygen_node("Nome")`

`Telephone`, `VHS_Tape`, `VHS_Mini_Tape`, `Recorder`, `CRT_Monitor`,
`ON_CRT_Monitor`, `Office_Table`, `Broken_Office_Table`, `Filing_Cabinet`,
`Office_Chair`, `Broken_Office_Chair_1`, `Broken_Office_Chair_2`,
`Cardboard_1..4`, `Drawer_1..4`, `Printer`, `Computer_Case`, `Keyboard`,
`Water_Cooler`, `Wall_CCTV_Camera`, `Quadro_CCTV_Monitor`, `Crumpled_Paper`,
`Stack_Of_Paper`, `Paper`, `Trash_Can`.

### A.6 Poly Haven — lote 1 e candidatos (CC0; `polyhaven/<id>/<id>.gltf`)

| chave | id | tris | L×A×P (m) | uso proposto |
|---|---|---:|---|---|
| `classic_laptop` | `classic_laptop` | 14.450 | 0,65×0,54×0,49 | Escritório — laptop do Dr. Linus |
| `camera_01` | `Camera_01` | 26.987 | 0,21×0,08×0,26 | Escritório/Quarto — câmera fotográfica |
| `vintage_video_camera` | `vintage_video_camera` | 18.682 | 0,07×0,14×0,13 | Escritório/Quarto — filmadora antiga |
| `wooden_table_01` | `WoodenTable_01` | 952 | 1,80×0,55×0,66 | Arquivo/Quarto/Andar 7 — mesa |
| `wooden_table_02` | `WoodenTable_02` | 1.514 | 0,30×0,42×0,30 | (reserva) mesinha |
| `school_desk_01` | `SchoolDesk_01` | 4.162 | 0,71×0,88×0,55 | (reserva) |
| `rollershutter_door` | `rollershutter_door` | 1.104 | 3,08×2,40×0,30 | (reserva) portão externo |
| `cassette_player` | `cassette_player` | 4.830 | 0,13×0,24×0,05 | Escritório — toca-fitas |
| `vintage_flashlight` | `vintage_flashlight` | 10.562 | 0,10×0,14×0,31 | Achados — lanterna de mesa |
| `wheelchair_01` | `wheelchair_01` | 40.252 | 0,82×1,10×1,09 | Enfermaria (alt. ao ash_wheelchair) |
| **a baixar** | `side_table_tall_01`, `small_wooden_table_01`, `round_wooden_table_01/02` | — | — | Escritório (mesa do telefone), cantos |

### A.7 Outros já no repo (usar sem baixar)

`coalizão` já existente: `psx_bunker` — `SM_Env_PipeRun_01`, `SM_Env_PipeRunH_01`,
`SM_Env_PipeValve_01`, `SM_Env_CableRun_01`, `SM_Env_FloorDrain_01`,
`SM_Env_WallVent_01`, `SM_Env_FuseBox_01`, `SM_Env_LadderMetal_01`,
`SM_Prop_FireExtinguisher_01`, `SM_Prop_LampHanging_01`, `SM_Prop_CartonBox_01`,
`SM_Prop_CrateWood_01`, `SM_Prop_PalletWood_01`, `SM_Prop_Footlocker_01`,
`SM_Prop_Dustbin_01`, `SM_Prop_Toolbox_01`, `SM_Prop_Papers_01`,
`SM_Prop_ShelfMetal_01` (CC0; filtro Nearest do pack já usado no teste do
bunker — validar no primeiro uso em sala). `lowbitlab/psx_90s_house_free_sample`:
`teddy_bear`, `crt_tv`, `rotary_phone` (CC0). `vuena/apartment_props_cc0`:
`ap_pillow_square`, `ap_side_table`, `ap_table_lamp`, `ap_mug`, `ap_book_stack`,
`ap_kettle` (CC0). `tevy`/`vinish`: portas (`panel-door`, `steel-security-door`,
`fire-exit-doors`, `vault-door`, `double-door-office-safe`) e `mint/camcorder`
(CC0/CC BY já creditados).

---

## Apêndice B — Evidência desta rodada

- **99 GLBs candidatos** copiados para o projeto de verificação
  (`…/scratch/godot_asset_check/models/plan_*.glb`), `Godot_v4.7.2-stable
  --headless --import` sem erro, `check.gd` → **`CHECK_OK 151/151`**
  (99 novos + 52 anteriores); todos com tris e AABB medidos (valores nas
  tabelas acima). Pacotes cobertos: Asylum (23), Military Base (35), Ashveil
  (20), Cordatix horror/facility (25), Oxygen/Lowbit/Vuena/psx_bunker (não
  re-medidos aqui).
- **Render de verificação**: `docs/img/pesquisa-assets-candidatos-plano.png`
  (1600×720, cena de prova com 16 candidatos: estante secreta 4 m,
  elevador de carga, gerador, tanque de contenção, altar, janela de observação,
  banco, berço, cama hospitalar, maca, volante de válvula, incubadora, mesa de
  escrita, TV portátil). **Nota:** a leitura visual automática (`vision`)
  expirou nesta rodada (timeout do serviço) — a imagem está no repo para o
  usuário inspecionar; não há veredicto visual registrado.
- **Contagem de código**: extração automática de `world_builder.gd` por função
  (interatos, `prop()`, `box()`, dimensões, spawns, docs, placas, lâmpadas) em
  18/12/2026; `AssetLibrary` lido inteiro (240 linhas).

*Fim do plano. Nada implementado — próximo passo: aprovar o piloto (F1) e o
`AssetLibrary` v2 (F0).*
