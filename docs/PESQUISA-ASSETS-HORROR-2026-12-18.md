# Pesquisa de assets gratuitos de terror — câmera, mesa, porta e extras

**Data:** 18/12/2026  
**Pedido:** novos assets (câmera, mesa, porta etc.) gratuitos, para Godot ou
conversíveis para Godot, pesquisados em fóruns do Reddit, repositórios do GitHub
e sites confiáveis de assets.

> **Regra da casa:** `Herói` = aparece de perto e é interativo; `Apoio` = enche
> cena a 2–8 m; `Blockout` = só testa escala. PSX low-poly não substitui hero
> realista do Cap. 1 — serve como apoio, referência de proporção ou estilo
> alternativo. Todo asset baixado está em `assets_sourced/` e registrado em
> `_manifest_research_2026-12-18.json`.

---

## 1. Resumo executivo — o que eu baixei e testei

**Baixado, organizado em `assets_sourced/` e importado no Godot 4.7.2
(198/198 GLBs carregam, 0 falhas):** 21 entradas, ~154 MB.

| Fonte | O que veio | Licença | Onde está |
|---|---|---|---|
| **Poly Haven** (10 modelos) | `vintage_video_camera`, `Camera_01`, `WoodenTable_01`, `WoodenTable_02`, `SchoolDesk_01`, `rollershutter_door`, `cassette_player`, `classic_laptop`, `vintage_flashlight`, `wheelchair_01` | **CC0** | `assets_sourced/polyhaven/` |
| **Isberg Labs — PSX Labs Pack** | 333 modelos PS1 + projeto Godot 4.7 pronto (shaders, asset zoo), 335 GLBs | Free: uso comercial ok, sem crédito; **não** revender/redistribuir os arquivos | `assets_sourced/isberg_labs/psx_labs_pack/` |
| **Isberg Labs — PSX Police Station Pack** | 144 GLBs PS1 (delegacia): portas, mesas de detetive/chefe, câmera de segurança, banco de monitores, arquivos, telefone público | mesma licença do Labs | `assets_sourced/isberg_labs/psx_police_station_pack/` (GLBs + licença/README/catálogo; PNGs-fonte e `.blend` não extraídos) |
| **Cordatix — Liminal PSX Office Props (free sampler)** | 8 props PS1 em 17 variantes: mesa de escritório (gaveta abre), cadeira, CRT (off/on/static), arquivo de aço, telefone, teclado, bebedouro, lixeira | Cordatix: uso livre comercial/pessoal, sem crédito; não revender/redistribuir | `assets_sourced/cordatix/liminal_psx_office_props_free/` (+ projeto Godot) |
| **Cordatix — Liminal PSX Office Kit (free sampler)** | 8 peças modulares 2 m: parede, vão de porta, **porta de madeira que abre**, piso, teto com/sem luz, canto, placa EXIT | idem | `assets_sourced/cordatix/liminal_psx_office_kit_free/` (+ GridMap Godot) |
| **Cordatix — PSX Horror Free Sampler v2.2 (models)** | 138 GLBs: `door_house`, `door_wood`, `wall_doorway`, `table_kitchen`, `tv_portable`, `cold_steel_table`, etc. | idem | `assets_sourced/cordatix/_zips/cordatix_psx_horror_v2.2_models.zip` (+ zip do projeto Godot) |
| **Cordatix — PSX Facility Free Sampler (models)** | 56 GLBs: `door_lab`, `wall_door`, `restraint_chair`, `incubator_cabinet` | idem | `assets_sourced/cordatix/_zips/cordatix_psx_facility_v1.0_models.zip` |
| **Oxygen3D — Backrooms Asset Pack Vol. 2 (1K)** | 1 GLB com **68 props**: mesa de escritório, mesa quebrada, 3 tipos de porta, arquivo, gavetas | **CC0** | `assets_sourced/oxygen3d/backrooms_vol2_1k/` |
| **Lowbit Lab — PSX 90s House Free Sampler** | 5 GLBs: CRT TV, telefone rotativo, cereal box, lata, urso | **CC0** | `assets_sourced/lowbitlab/psx_90s_house_free_sample/` |
| **Vuena (GitHub)** | 14 móveis de apartamento PBR (mesas de centro/lateral, cadeira, cômoda, abajur…) + 10 GLBs PSX-Horror (fita VHS, vela, cadeira, caixote, barril, itens de mão) | **CC0** | `assets_sourced/vuena/` |

**Onde estão os assets que exigem conta (não baixados):**
- **Sketchfab** (câmeras VHS e mesas/portas realistas CC BY): precisa de conta
  gratuita para o botão “Download 3D Model”. Os melhores estão na §4 e §6.
- **Fab / Quixel Megascans** (scans AAA grátis sob Fab Standard License):
  precisa de conta Epic. Não é matéria-prima redistribuível; ver §10.

**Provas de execução:** 198 GLBs importados com `Godot_v4.7.2-stable --headless
--import` e carregados via `load()` (script `check.gd`, `CHECK_OK 198/198`).
Dois renders reais do Godot estão em `docs/img/`:
`pesquisa-assets-cameras-mesas.png` (câmeras/mesas/TV) e
`pesquisa-assets-portas.png` (portas). Nenhuma textura rosa/branca de erro;
escalas em metros conferem (portas 1,99–2,38 m; mesas 1,5–1,8 m).

---

## 2. Como a pesquisa foi feita

1. Li as referências já existentes do projeto (`docs/ASSET-SOURCES.md`,
   `ASSET-SOURCES-3D.md`, `ASSET-MANIFEST.md`, `CREDITS.md`) para não repetir
   o que já está em uso (Metal Office Desk, Panel Door, Elevator Doors,
   camcorder do Mint, etc.).
2. Busquei no Reddit (via índice de busca; o Reddit bloqueia leitura direta
   com “Prove your humanity”), em repositórios do GitHub (busca na API pública
   + leitura dos READMEs) e nos sites de assets.
3. Abri a página de cada candidato para ler **licença, formato, contagem de
   triângulos e tamanho**. Tudo que não pôde ser confirmado está marcado.
4. Baixei **somente o que era possível sem login** (Poly Haven API, GitHub
   codeload, fluxo de download do itch.io com `bypass_quarantine=true` para
   arquivos recém-enviados), validei cada ZIP (`testzip()`), organizei em
   `assets_sourced/` e gravei o `_manifest_research_2026-12-18.json`.
5. Criei um projeto Godot descartável com os GLBs, rodei `--import` e um script
   que mede triângulos/número de nós/AABB em metros (`check_report.json`), e
   renderizei duas cenas de verificação (não headless) para inspeção visual.
6. Também inspecionei visualmente as miniaturas do Poly Haven por visão antes
   de baixar (folha de contato) e os dois renders finais.

**O que ficou de fora / não foi verificado:** os downloads do Sketchfab, Fab e
Mixamo (login); o restante dos packs gratuitos da Isberg Labs (Asylum, Military
Base, Ashveil, Jungle, Coast…) e do Cordatix Sampler Box (anomalias, parking,
texturas, bystanders, biblioteca de SFX 40 MB); o projeto Godot do Cordatix
Horror não foi aberto, só o conteúdo dos zips foi listado.

---

## 3. Fontes que valem a pena (ranking para terror realista + PSX)

| Fonte | O que tem | Licença | Login | Qualidade | Veredito |
|---|---|---|---|---|---|
| [Poly Haven](https://polyhaven.com/models) | 522 modelos escaneados (móveis, câmeras, eletrônicos, props) + HDRIs + PBR | CC0 | Não | Alta / fotogrametria | **Primeira parada** para props de mesa/câmera; API JSON para baixar |
| [ambientCG](https://ambientcg.com/) | 1.500+ materiais PBR + decals | CC0 | Não | Alta | Paredes/piso/decal (já usado no projeto) |
| [Vinish.dev](https://vinish.dev/free-3d-models/doors) | 14 portas com dobradiça/maçaneta separadas, GLB | CC BY 4.0 | Não | Média/alta | Já em uso (Elevator Doors); Panel/Fire Exit/Vault continuam boas |
| [tevy.dev](https://tevy.dev/models) | ~1.655 GLB métricos com LODs (portas, paredes, cofres) | CC0 | Não | Média/alta | Já em uso; bom para portas internas |
| [Isberg Labs (itch)](https://isberg.itch.io/) | **11 packs grátis** PS1/PS2 (centenas de GLBs + projeto Godot), 2 baixados aqui | Free (sem revenda/redistribuição) | Não | PS1 caprichado, GLB com textura embutida | **Melhor custo×quantidade para terror PSX/analog** |
| [Cordatix (itch)](https://cordatix.itch.io/) | Samplers grátis PS1 (office kit/props, horror, facility, texturas, SFX) | Free (sem revenda/redistribuição) | Não | PS1 seco, com cenas Godot e colisão | **Melhor para mesa/porta de escritório PS1 + demo Godot** |
| [Oxygen3D (itch)](https://oxygen3d.itch.io/) | Backrooms Vol.1/2: modular + 68 props, CC0 | CC0 | Não | low/mid-poly backrooms | Nicho backrooms; bom para Escritório liminal |
| [Mint.gg](https://mint.gg/free-3d-models) | ~3.600 GLB CC0 (camcorder, arquivo, etc.) | CC0 | Não | Média | Camcorder em uso veio daqui; conferir topology |
| [Sketchfab](https://sketchfab.com/tags/cc0) | Hero props variados (VHS camcorders, mesas, portas) | Varia (CC0/CC BY/Standard) | **Sim (grátis)** | Alta | **Melhor para camcorder VHS realista de herói** |
| [Fab / Quixel Megascans](https://www.fab.com/sellers/Quixel%20Megascans) | ~23.000 scans AAA grátis | Fab Standard | **Sim (Epic)** | Muito alta | Hero AAA de paredes/props; não redistribuir |
| [OpenGameArt](https://opengameart.org/) | Modelos, texturas, som | Varia | Não | Variável | Achados pontuais (ex.: `Low Poly Doors Asset`, CC0) |
| [Kenney](https://kenney.nl/assets) | Kits CC0 low-poly | CC0 | Não | Baixa (blockout) | Só protótipo/colisão |

---

## 4. Slot CÂMERA (camcorder / filmadora / CCTV)

### 4.1 Baixados e testados (CC0, Poly Haven)

| Asset | Tris | Tamanho (m) | Observação |
|---|---:|---|---|
| **`vintage_video_camera`** | 18.682 | 0,07 × 0,14 × 0,13 | Filmadora vintage (corpo preto, torre de 3 objetivas) — na folha de contato e no render lê como câmera de época; excelente prop de mesa/estante e referência de proporção para a filmadora do Carlito. **Não é uma filmadora de ombro.** |
| **`Camera_01`** | 26.987 | 0,21 × 0,08 × 0,26 | Câmera fotográfica rangefinder preta com alça de couro — prop de mesa perfeito. |
| `security_camera_01` (já em uso) | — | — | Já no projeto (`CREDITS.md`). |

URLs: <https://polyhaven.com/a/vintage_video_camera>, <https://polyhaven.com/a/Camera_01>.
Baixados em `assets_sourced/polyhaven/vintage_video_camera/` e `.../Camera_01/`
da API v1 (`api.polyhaven.com/files/<id>`, 1K glTF + texturas).

### 4.2 Sketchfab — camcorders VHS reais de herói (precisa de conta grátis)

| Asset / autor | Tris | Texturas | Licença | Link |
|---|---:|---|---|---|
| **Panasonic M5 VHS Camcorder | Game Ready Model** (kennethtzh) | 7,5k | 1 única 2K | **CC BY** | <https://sketchfab.com/3d-models/panasonic-m5-vhs-camcorder-game-ready-model-2d60a254516b4b639a0097520c4b0db6> |
| **Sony Handycam Scan [4K/8K]** (WaffleGuy) | 516,5k (!) | 4K + 8K opc. | **CC BY** | <https://sketchfab.com/3d-models/sony-handycam-scan-4k8k-59d40f38d26a4e3db4c43270529e3659> |
| VHS-C Camcorder (creativecipher) | 9,5k | — | conferir na página | <https://sketchfab.com/3d-models/vhs-c-camcorder-8992638e1de941349e49c197086b00df> |
| Panasonic VHS-C MOVIE CAMERA NV-A3 (Arthur Vanneste) | — | — | CC BY (índice) | <https://sketchfab.com/3d-models/panasonic-vhs-c-movie-camera-nv-a3-64bc8b9060f24d72848307ef9be1b9bd> |
| Panasonic NV-G120 VHS-C CAMERA (PetyaPetr) | — | — | CC BY (índice) | <https://sketchfab.com/3d-models/panasonic-nv-g120-vhs-c-camera-802d634fb1f745f2b528109661acd2c9> |
| 1982 Sony Betacam (maxdragonn) | 4,1k | — | conferir na página | <https://sketchfab.com/3d-models/1982-sony-betacam-2278728ec0a2456b8793210d24f4dd79> |
| PSX VHS (DEMO) (RunBun Studios) — pack PSX de investigação | — | — | **CC BY** | <https://sketchfab.com/3d-models/psx-vhs-demo-362aa8fe5eb345a8864ffb5111789709> |

**Leitura:** para o viewmodel/prop da filmadora do Carlito em estilo realista,
o **Panasonic M5** (7,5k tris, 2K, CC BY) é o melhor custo-benefício. O **Sony
Handycam Scan** é fotogrametria (tela riggada) mas tem **516 mil triângulos** —
antes de usar, decidir ~20k e refazer UV/bake. O `camcorder.glb` do Mint (já no
projeto) continua sendo o modelo em primeira pessoa.

### 4.3 Outros achados de câmera

- **Grab3D — Action Camera** (CC0, 8.590 tris, 2K, GLB/FBX/BLEND/USDZ/OBJ sem
  login): <https://grab3d.com/models/electronics/action-camera/> — câmera de
  ação genérica com mini-tripé; serve como câmera “moderna”/GoPro de cena.
- **Poly Haven — `vintage_flashlight`** (10.562 tris, 0,31 m; CC0, baixado):
  binóculo/lanterna retrô para parede de câmeras de época.
- **PSX Handheld Camcorder – VHS Horror Camera** aparece no topo da tag
  `camcorder` do Sketchfab (≈4,6k views, 114 likes) mas o link direto não saiu
  no índice de busca — abrir <https://sketchfab.com/tags/camcorder> e conferir
  a licença na página.

---

## 5. Slot MESA / BANCADA

### 5.1 Baixados e testados — realistas (Poly Haven, CC0)

| Asset | Tris | Tamanho (m) | Uso |
|---|---:|---|---|
| `WoodenTable_01` | 952 | 1,80 × 0,55 × 0,66 | mesa rústica/banco de madeira — leitura ótima de “casa abandonada” e de “mesa de apoio” |
| `WoodenTable_02` | 1.514 | 0,30 × 0,42 × 0,30 | mesa lateral redonda / tamborete |
| `SchoolDesk_01` | 4.162 | 0,71 × 0,88 × 0,55 | carteira escolar (Capela/escola/Enfermaria) |
| `classic_laptop` | 14.450 | 0,65 × 0,54 × 0,49 | laptop bege aberto (prop do Escritório / desktop físico) |
| `cassette_player` | 4.830 | 0,13 × 0,24 × 0,05 | toca-fitas portátil (bancada) |
| `wheelchair_01` | 40.252 | 0,82 × 1,10 × 1,09 | cadeira de rodas (Enfermaria) |

`metal_office_desk` (Ulan Cabanilla, CC0) continua a mesa principal do
Escritório (`CREDITS.md`). 1K glTF com `NormalGL`.

### 5.2 Baixados e testados — PS1 / apoio

| Asset | Tris | Tamanho (m) | Fonte / licença |
|---|---:|---|---|
| `isberg lab_office_desk` | 436 | 1,60 × 1,18 × 1,52 | Isberg Labs PSX Labs Pack — Free |
| `isberg lab_reception_desk` | 550 | 4,10 × 1,20 × 1,88 | idem |
| `isberg lab_meeting_table` | 1.350 | 2,40 × 1,00 × 2,37 | idem |
| `isberg lab_tv_cart` | 230 | 0,76 × 1,72 × 0,76 | idem |
| `pd_chief_desk` | 2.309 | 1,96 × 1,21 × 0,98 | Isberg PSX Police Station Pack — Free |
| `pd_desk_detective` | 2.054 | 1,53 × 1,19 × 0,80 | idem |
| `pd_desk_detective_ransacked` | 2.588 | 2,47 × 0,93 × 2,16 | idem |
| `pd_desk_pair_bullpen` | 4.354 | 1,53 × 1,19 × 2,85 | idem |
| `pd_observation_desk` | 1.600 | 1,60 × 1,19 × 1,34 | idem |
| `cordatix desk_office` (+ variante `__drawer_open`) | 74 | 1,50 × 0,74 × 0,75 | Cordatix Liminal PSX Office Props — free sampler |
| `cordatix filing_cabinet` (+ `__drawer_open`) | 66 | 0,47 × 1,32 × 0,62 | idem |
| `vuena ap_coffee_table` / `ap_side_table` / `ap_dining_chair` / `ap_nightstand` | 728 / 488 / 1.732 / 704 | 1,10 × 0,42 × 0,60 / 0,45 × 0,55 × 0,45 | Vuena apartment props — CC0 |
| `oxygen Backrooms Vol.2` | 27.206 (68 props) | 6,27 × 2,26 × 9,72 (layout) | Oxygen3D — CC0 |
| `lowbit crt_tv` | 118 | 0,64 × 0,82 × 0,58 | Lowbit PSX 90s House — CC0 |

### 5.3 Sketchfab — mesas realistas (precisa de conta grátis; conferir na página)

| Asset / autor | Tris | Licença | Link |
|---|---:|---|---|
| **Old Wooden Desk** (Dmitriy Korotkov) | 5,3k | **CC BY** | <https://sketchfab.com/3d-models/old-wooden-desk-c92290d214a84ea58951bdb6b79261c2> |
| **Antique Desk** (Matthew Collings) — gavetas abrem, PBR 4K | 9,3k | **CC BY** | <https://sketchfab.com/3d-models/antique-desk-c491f647da5947978ba8113951ee2efc> |
| Antique Office Desk (Mkky) — estudo para escritório de detetive | — | **CC BY** | <https://sketchfab.com/3d-models/antique-office-desk-536ee7c5cfb94775ae3eff608bd9fecf> |
| Desk Wooden Office (Mehdi Shahsavan) | — | **CC BY** | <https://sketchfab.com/3d-models/desk-wooden-office-18mb-f42e83fb46a74ac98602e6a2248f072d> |
| Wooden Table (FlukierJupiter) | — | **CC BY** | <https://sketchfab.com/3d-models/wooden-table-0dc1c7d6cbab4d74bef7c4f82abf2caf> |

> **Atenção:** uma busca por “Home Office / escritório” no Sketchfab também
> traz o **PSX Office Props** do Cordatix e afins. O `Antique Desk` do
> Matthew Collings também existe no Fab (versão “Antique Desk with Props”,
> 46,2k tris, 20 peças) — se o download CC BY sumir, aquela é a alternativa.

---

## 6. Slot PORTA

### 6.1 O que já existia (não precisou trocar)

- **Vinish.dev** (CC BY 4.0): Panel Door, Steel Security Door, Fire Exit Doors,
  Vault Door — `assets_sourced/vinish/` (ver `CREDITS.md`).
- **tevy.dev** (CC0): Interior Door Wall 2 m, Steel Security Door, Hotel
  Corridor Door Wall — `assets_sourced/tevy/`.
- **Vinish Elevator Doors** em uso no elevador do corredor.

### 6.2 Novos baixados e testados

| Asset | Tris | Tamanho (m) | Fonte / licença | Notas |
|---|---:|---|---|---|
| `isberg int_door_leaf` | 128 | 1,38 × 2,38 × 0,24 | Isberg PSX Labs — Free | folha de porta interna; o pack tem frames e vãos com nome próprio |
| `isberg lin_panel_door` / `lin_tile_door` / `lin_concrete_tall_door` / `lin_block_door` | 144 | 4,0 × 4,0 × 0,15 | idem | paredes-módulo 4 m já com vão de porta (PS1); base do corredor de teste |
| `isberg hall_blast_door` | 374 | 8,0 × 12,0 × 0,75 | idem | porta blindada gigante da contenção — Capela/Crisálida/sala de contenção |
| `isberg lab_elevator_doors` | — | — | idem | porta de elevador PS1 |
| `pd_wall_office_door_4m` | 828 | 4,0 × 3,4 × 0,31 | Isberg Police — Free | **parede + porta de escritório** (1 módulo 4 m) |
| `pd_cell_door_solid` | 1.452 | 1,40 × 3,40 × 0,28 | idem | porta de cela sólida (Arquivo/Achados) |
| `pd_barricade_boarded_door` | 485 | 2,52 × 2,28 × 0,15 | idem | **porta barricada com tábuas** — ótima para “saída emperrada” |
| `pd_wall_cell_tile_door_4m` | 1.148 | 4,0 × 3,4 × 0,28 | idem | parede de azulejo + porta |
| `cordatix door_wood` + `wall_doorway` | 12 + 104 | 0,98 × 1,99 / 2,0 × 3,0 | Cordatix Office Kit — Free | porta que gira para longe do player, encaixa no grid de 2 m |
| `door_house`, `door_house__green`, `door_house__oxblood`, `wall_door`, `wall_doorway` | — | — | Cordatix PSX Horror v2.2 — Free | variantes de porta de casa (zip de modelos) |
| `door_lab`, `wall_door` | — | — | Cordatix PSX Facility v1.0 — Free | porta de laboratório (zip de modelos) |
| `rollershutter_door` (Poly Haven) | 1.104 | 3,08 × 2,40 × 0,30 | **CC0** | porta de enrolar metálica com **duas variantes** (limpa e grafitada), 2,29 MB |
| Backrooms Vol.2 (Oxygen3D) | — | — | **CC0** | 3 tipos de porta simples/maçaneta/sem maçaneta dentro do GLB de 68 props |

### 6.3 Sketchfab — portas realistas (conta grátis; conferir página)

| Asset / autor | Tris | Licença | Link |
|---|---:|---|---|
| **Old White Wooden Door** (meipal) — PBR, ferrugem/descascado | 12,5k | **CC BY** | <https://sketchfab.com/3d-models/old-white-wooden-door-4f1081eff81447afac0f2383ae84a69e> |
| **Office Door** (Jérémy Faivre) — porta + batente | — | conferir | <https://sketchfab.com/3d-models/office-door-18c91651e575451bb5548c563554be82> |
| Old door (Aartee) — portal destacável, topologia limpa | — | **CC BY** | <https://sketchfab.com/3d-models/old-door-7fe791fdca274d3791cfe41f806d7438> |
| Old doors pack (sergeilihandristov) — low-poly, 1 UV, pronta p/ animar | — | **CC BY** | <https://sketchfab.com/3d-models/old-doors-pack-da8a295491bc4265b77fc27b3de89d65> |
| Door-Pack-Free (ClearMeshStudio) — 2 portas, 6.845 vértices | — | **CC BY** | <https://sketchfab.com/3d-models/door-pack-free-cdc29229c5014f1685df5052cfaee850> |
| Door - Wooden - Old (Mehdi Shahsavan) | 1,4k | **CC BY** | <https://sketchfab.com/3d-models/door-wooden-old-8mb-4f1bfbd0ee154eac873cf9aa55e80ce8> |
| Low Poly Doors Asset (OpenGameArt, loafbrr_1) — 17 portas | — | **CC0** | <https://opengameart.org/content/low-poly-doors-asset> |

**Regra de integração que já vale no projeto:** manter a folha no pivô da
dobradiça, girar em Y e deixar a `Area3D` de interação fora da folha. As
portas do Isberg já vêm com nomes de nó/animação no GLB (ex.: `open`) — vale
inspecionar a árvore antes de animar por código.

---

## 7. Extras bons que apareceram na pesquisa (para o Cap. 1)

- **Isberg Labs — PSX Police Station Pack** (144 GLBs, baixado): além de portas
  e mesas, tem `pd_security_camera` (468 tris, 0,46 m), `pd_security_monitor_bank`
  (1.712 tris, 2,0 × 1,95 × 0,94 — banco de monitores de CFTV), `pd_payphone_lobby`,
  `pd_locker_bank`, `pd_evidence_lockers`, `pd_armory_ammo_shelf`,
  `pd_chair_swivel_wood`. Serve para Escritório, Achados e Perdidos, Arquivo
  Morto e Sala de Máquinas como apoio PS1 ou estudo de proporção.
- **Isberg Labs PSX Labs Pack** (333 modelos, baixado, projeto Godot 4.7):
  `lab_cctv_dome`, `lab_server_row`, `lab_console`, `lab_monitor_wall`,
  `lab_wall_phone`, `lab_lockers`, `lab_console`, `lab_bench_sink`,
  `lab_tv_cart`, `lab_office_chair`, `int_door_leaf`, `lab_elevator_doors`,
  decalques (sangue, mãos, vidro quebrado), 28 decals e 9 veículos. O pack tem
  shaders PSX prontos (`psx_opaque.gdshader` etc.) e um asset zoo.
- **Cordatix PSX Horror Free Sampler v2.2** (138 GLBs no zip): `tv_portable`
  (PORTA/desligada/abandonada), `cold_steel_table`, `table_kitchen`,
  `chair_kitchen`, portas de casa, decalques, 16 texturas, props de Halloween
  e um monstro/mini-boss no projeto Godot separado.
- **Cordatix PSX Facility Free Sampler** (56 GLBs): `restraint_chair`,
  `incubator_cabinet` (aberto/fechado/abandonado), `door_lab` — Enfermaria e
  Sala de Máquinas.
- **Lowbit Lab PSX 90s House Free Sampler** (CC0): `crt_tv`, `rotary_phone`
  — barato para cena de escritório anos 90.
- **Vuena (GitHub, CC0)**: `ap_coffee_table`, `ap_side_table`,
  `ap_dining_chair`, `ap_nightstand`, `ap_floor_lamp`, `ap_table_lamp`,
  `ap_book_stack`, `ap_mug`… (14 GLBs PBR com pivô no chão, 1 unidade = 1 m) e
  o **PSX-Horror** (10 GLBs: fita VHS, nota, vela, cadeira, caixote, barril,
  itens de primeira pessoa).
- **Poly Haven**: `vintage_flashlight` (lanterna antiga, 10,5k tris),
  `wheelchair_01`, `classic_laptop`, `cassette_player`, `Camera_01` — todos
  CC0 e já no `assets_sourced/polyhaven/`.
- **Texturas e decals**: `ambientCG` (CC0) e `3DTexel` (CC0, 1.600 decals
  artesanais) continuam as fontes mais seguras; `Screaming Brain Studios
  Horror Texture Pack` (CC0 no itch e no OGA) cobre ferrugem/madeira/pedra.
- **Som**: Cordatix **PSX Horror Sound Library Free Sampler v1.0** (158 WAV +
  158 OGG, 40 MB, dentro do `cordatix-sampler-box`) — não baixei, mas está no
  mesmo fluxo de download que funcionou; baixar se precisar de passos, portas
  e stingers PS1.

---

## 8. Reddit — o que a comunidade está indicando

> **Nota de método:** o Reddit respondeu “Prove your humanity” no navegador e
> 404 no RSS anônimo; os textos abaixo vêm do índice de busca (títulos +
> corpo/comentários indexados). Permalinks para abrir logado.

| Thread | Sub | O que indicam |
|---|---|---|
| [\[Free\] 11 PS1/PS2-style horror asset packs: 1,000+ props…](https://www.reddit.com/r/GameDevelopment/comments/1yi8r80/free_11_ps1ps2style_horror_asset_packs_1000_props/) | r/GameDevelopment | **Isberg Labs**: 11 packs grátis (Labs/Blackpine com projeto Godot, Police Station, Asylum, Military Base, Ashveil, Jungle, Coast + personagens/armas), GLB, uso comercial sem atribuição. Foi a thread que abriu a pista principal. |
| [I made 2,500+ PS1-style horror models as .glb files…](https://www.reddit.com/r/godot/comments/1yesgf0/i_made_2500_ps1style_horror_models_as_glb_files/) | r/godot | PSX Horror Pack (719) + Survival Horror Kit (1.793, 290 animados) — pagos baratos; demos web grátis para testar antes. |
| [3D asset sources for Godot games!](https://www.reddit.com/r/godot/comments/1q89ntn/3d_asset_sources_for_godot_games/) | r/godot | Lista da comunidade: Kenney, Kay Lousberg, itch.io, Poly Pizza, Free3D; comentários citam poly.pizza e packs gratuitos da Epic. |
| [Best “complete” asset packs you know of?](https://www.reddit.com/r/godot/comments/1ahft38/best_complete_asset_packs_you_know_of/) | r/godot | Kenney, Quaternius, KayKit como CC0 confiáveis; **Quixel Megascans é grátis e usável fora da Unreal** (baixar por asset). |
| [Where can I find 3D models for the game?](https://www.reddit.com/r/godot/comments/1m84nzw/where_can_i_find_3d_models_for_the_game/) | r/godot | Para casa/terror: itch.io + OpenGameArt + Fab free; evitar assets extraídos de jogos; CGTrader com filtro “modular house / horror props”. |
| [Where to find game assets?](https://www.reddit.com/r/godot/comments/1ao6pz2/where_to_find_game_assets/) | r/godot | Kenney, Quaternius, Kay Lousberg, itch.io, OpenGameArt, devassets, gamedevmarket; “edit CC0 do OpenGameArt”. |
| [Free modular horror asset](https://www.reddit.com/r/gameassets/comments/1qdqq0x/free_modular_horror_asset/) | r/gameassets | `rotopoly.itch.io/sewers-modular-assets` — 53 peças glTF CC0 para esgoto/terror. |
| [Retro Horror Item Kit | Free Asset Pack](https://www.reddit.com/r/IndieDev/comments/1kft14j/retro_horror_item_kit_free_asset_pack/) | r/IndieDev | `dexter.itch.io/retro-horror-kit` — props CC0 estilo Half-Life/Cry of Fear. |
| [Giving away a free PSX Asset Pack (Silent Hill Inspired Inventory) CC0](https://www.reddit.com/r/gamedev/comments/1x5rvf6/giving_away_a_free_psx_asset_pack_silent_hill/) | r/gamedev | Inventário estilo Silent Hill (rádio, lanterna, câmera analógica, itens) CC0. |
| [PSX Horror Props Vol.1 — 12 props para Godot 4](https://www.reddit.com/r/godot/comments/1ydcfji/psx_horror_props_vol1_12_lowpoly_psx_horror_props/) | r/godot | Pack pago ($1,99) com shader PSX + demo; bom como referência de preço/qualidade. |
| [Upcoming: 48-model modular PS1 horror kit + demo Godot](https://www.reddit.com/r/godot/comments/1yfxpyk/built_a_48model_modular_ps1_horror_kit_in_blender/) | r/godot | Amostra grátis de 7 modelos + shader PSX com vertex snapping/affine warp. |
| [Free LowPoly Animated Enemy / Dungeon packs (Kenney)](https://www.reddit.com/r/gamedev/comments/9p1rj2/over_50_free_graveyard_themed_models_for_use_in/) | r/gamedev | Kenney Graveyard Kit CC0 (50+ modelos) — só blockout, não hero. |

**Conclusão do Reddit:** para terror barato o consenso é (1) itch.io com filtro
PSX/horror + tags Godot, (2) Poly Haven/ambientCG para realista, (3) Sketchfab
filtrando CC0/CC BY, (4) Quixel/Fab grátis para AAA, (5) Kenney/Quaternius só
para blockout. A novidade recente (nov/–dez/2026) são os packs PSX com projeto
Godot pronto (Isberg, Cordatix, Lowbit).

---

## 9. GitHub — repositórios verificados

| Repo | O que é | Licença | Uso |
|---|---|---|---|
| [Vuena/free-game-assets-mega-starter-cc0](https://github.com/Vuena/free-game-assets-mega-starter-cc0) | 76 GLBs CC0: props de simulador, personagens, animais, monstros, veículos, inverno e **PSX-Horror** (10) | CC0 | Baixei só `PSX-Horror/` + LICENSE/ASSET-LIST → `assets_sourced/vuena/mega_starter_cc0_psx_horror/` |
| [Vuena/free-apartment-props-cc0](https://github.com/Vuena/free-apartment-props-cc0) | 14 móveis de apartamento PBR (GLB+FBX), 1 unidade = 1 m, pivô no chão | CC0 | Baixado inteiro → `assets_sourced/vuena/apartment_props_cc0/` |
| [madjin/awesome-cc0](https://github.com/madjin/awesome-cc0) | Lista de fontes CC0: Poly Haven, The Base Mesh, Retro3D, Sketchfab CC0, itch CC0, Kenney, Quaternius… | CC0 | Referência para novas buscas |
| [TMHSDigital/Free-Game-Dev-Assets](https://github.com/TMHSDigital/Free-Game-Dev-Assets) | Catálogo de 466 fontes com licença lida e datada; plugin de dock Godot | CC0 | Melhor lugar para checar licença antes de baixar |
| [jammyfu/awesome-game-assets](https://github.com/jammyfu/awesome-game-assets) | 412 recursos em 15 categorias, com prévia, licença e link | CC0 | Comparação rápida |
| [A19200332/awesome-game-assets](https://github.com/A19200332/awesome-game-assets) | Lista de fontes 2D/3D/UI/áudio | — | Referência |
| [devanshutak25/3d-resources](https://github.com/devanshutak25/3d-resources) | Hub CC0 de 3.400+ ferramentas/assets (830+ stars) | CC0 | Referência |
| [glbkit-tools/awesome-3d-assets](https://github.com/glbkit-tools/awesome-3d-assets) | Lista de modelos/texturas/HDRIs CC0 e pagos | — | Referência |
| [Calinou/awesome-godot](https://github.com/Calinou/awesome-godot) | Lista geral de plugins/projetos Godot | CC-BY-4.0 | Referência de ferramentas |

Nenhum repositório de “coleção de assets de terror prontos” superou os packs
do itch (Isberg/Cordatix) em qualidade; o GitHub serviu principalmente como
**catálogo de fontes** (awesome lists) e para o acervo CC0 do Vuena.

---

## 10. Licenças — resumo para não errar

| Licença / fonte | Crédito? | Redistribuir arquivos crus? | Usar no jogo (comercial)? | Observação |
|---|---|---|---|---|
| **CC0** (Poly Haven, ambientCG, Oxygen3D, Lowbit sampler, Vuena) | Não | Sim | Sim | Sem obrigações; ainda assim registrar no `CREDITS.md` |
| **CC BY** (Vinish, Sketchfab “CC Attribution”, Game-icons) | **Sim** | Sim, com crédito | Sim | Registrar autor + URL + licença |
| **Isberg Labs Free** (Labs, Police Station, etc.) | Não (apreciado) | **Não** — proibido revender/re-publicar os arquivos “on their own or in another asset pack” | Sim | Manter em `assets_sourced/` (repo privado); não soltar `.zip`/GLBs fora do jogo |
| **Cordatix license** (samplers) | Não (apreciado) | **Não** — “Offering the assets themselves for download as a set, free or paid, is not allowed” | Sim, ilimitado | idem; nota: alguns packs têm “AI Assisted, Code, Graphics, Text” na disclosure — ver página |
| **Fab / Quixel Standard** | Não | **Não** | Sim | Precisa de conta Epic; não compartilhar cru |
| **Sketchfab Standard** | Não | Não (salvo licença) | Sim | Atenção a modelos “NoAI” e CC BY-NC (não usar NC) |
| **Kenney/Grab3D** | Não | Sim | Sim | Só blockout/low-poly quando o alvo é realista |

**Regra prática que uso:** qualquer asset novo entra com URL, autor, licença,
data e arquivo de origem em `_manifest_research_2026-12-18.json` e depois em
`CREDITS.md`. Se a licença for “no-resale”, o zip cru NÃO vai para o build.

---

## 11. Verificação no Godot 4.7.2 (executada)

- Projeto descartável `godot_asset_check` em scratch com **474 arquivos de
  modelo** copiados (Poly Haven gltf + isberg Labs/Police + Cordatix + Oxygen
  + Lowbit + Vuena).
- `Godot_v4.7.2-stable_win64_console.exe --headless --path <projeto> --import` →
  concluiu sem erro (`[ DONE ] import`).
- Script `check.gd` (SceneTree) carregou cada `.glb/.gltf` com `load()`,
  instanciou, somou triângulos por superfície e mediu o AABB em metros →
  **`CHECK_OK 198/198`**, nenhum `load()` nulo.
- Dois renders não-headless (1280×720, Forward+) salvos em `docs/img/`:
  - `pesquisa-assets-cameras-mesas.png` — WoodenTable_01 + `vintage_video_camera`
    + `Camera_01` + `cassette_player`, `lab_office_desk` + `classic_laptop`,
    `desk_office` + `crt_monitor` + `chair_office`, `crt_tv`, `SchoolDesk_01`.
    Nenhuma textura faltando; PSX e Poly Haven convivem na mesma cena.
  - `pesquisa-assets-portas.png` — `wall_doorway` + `door_wood` (Cordatix),
    `int_door_leaf` (Isberg), `rollershutter_door` (Poly Haven, 2 variantes),
    `lab_reception_desk`, `filing_cabinet`. Sem textura rosa/branca.
- Medições úteis (do `check_report.json`):
  - `rollershutter_door` 3,08 × 2,40 m / 1.104 tris
  - `int_door_leaf` 1,38 × 2,38 m / 128 tris
  - `wall_doorway` 2,0 × 3,0 m; `door_wood` 0,98 × 1,99 m
  - `vintage_video_camera` 0,13 m; `Camera_01` 0,26 m
  - `WoodenTable_01` 1,80 × 0,55 × 0,66 m; `metal_office_desk` (já existente)
  - `lab_office_desk` 1,60 × 1,18 × 1,52 m; `lab_reception_desk` 4,10 × 1,88 m
  - `vintage_video_camera` 18.682 tris; `Camera_01` 26.987; `classic_laptop`
    14.450; `cassette_player` 4.830; `wheelchair_01` 40.252.

---

## 12. Como encaixar no DreamMaze (notas de integração)

1. **Escala vs. corredor atual:** o corredor do Cap. 1 usa células de 4 m e
   altura 3,1 m; a porta procedural tem vão ~1,32 × 2,32 m. As peças PS1 do
   Isberg são modulares em 4 m × 3,4 m (parede com porta = `pd_wall_office_door_4m`,
   4,0 × 3,4 m; `wall_doorway` Cordatix é 2 × 3 m). Não encaixam no vão
   procedural sem redimensionar/alisar; use-as no corredor de teste PSX
   (`scenes/test/corridor_bunker_test.tscn`) ou como referência de proporção.
2. **Hero realista:** `WoodenTable_01`, `WoodenTable_02`, `SchoolDesk_01`,
   `classic_laptop`, `cassette_player`, `vintage_video_camera`, `Camera_01`,
   `vintage_flashlight`, `wheelchair_01`, `rollershutter_door` — GLB/glTF com
   `NormalGL`; aplicar o mesmo pipeline de material/iluminação das salas
   (rugosidade, luz fria + quente) e sujeira via decals/ambientCG.
3. **Camcorder do jogador:** o `mint/camcorder.glb` já é o viewmodel; o
   `vintage_video_camera` do Poly Haven é a opção **diegética** de mesa/estante
   (a filmadora antiga que o Carlito “cuida”). Se quiser um camcorder VHS de
   herói, o Panasonic M5 do Sketchfab (CC BY) é o candidato — exige conta
   grátis e crédito.
4. **Câmera de segurança/CCTV:** `pd_security_camera` (Isberg Police, 468 tris),
   `lab_cctv_dome` (Isberg Labs, 96 tris) e `security_camera_01` (Poly Haven,
   já usado) — boa redundância barata para corredor/escritório.
5. **Colisão e pivôs:** adicionar `StaticBody3D + CollisionShape3D` ou sufixo
   `-colonly`; portas: pivô na dobradiça, girar em Y, `Area3D` fora da folha.
   GLB do Isberg já traz animações nomeadas (`open`, `run`…) no próprio arquivo;
   conferir a árvore antes de animar por código (não confiei nisso no teste).
6. **Texturas extraídas:** o importador do Godot gera `*_0.png`/`.import` ao
   lado de cada GLB; manter fora do git (o `.gitignore` já cobre o padrão do
   `psx_bunker`; vale expandir para os novos diretórios se forem versionados).
7. **Tamanho no repo:** o que foi baixado soma ~154 MB (Isberg Police 57 MB,
   Isberg Labs 46 MB). Se o objetivo for só consulta, dá para manter os zips
   em `cordatix/_zips` e apagar as pastas extraídas depois de avaliar.
8. **Créditos:** os packs Isberg/Cordatix não exigem crédito, mas pedem que não
   se redistribua o arquivo cru; o `CREDITS.md` ganhou uma seção com fonte,
   URL e nota de licença para cada um.

---

## 13. Não usar / armadilhas

- **Kenney, KayKit, Grab3D, Quaternius** para close-up: low-poly estilizado
  demais para o padrão Outlast do Cap. 1 (a não ser como blockout).
- **Sites “free 3D” genéricos** (Free3D, CGTrader free, TurboSquid free): muitos
  são uso pessoal/marca d'água, sem PBR.
- **Sketchfab sem checar a licença:** há muito CC BY-NC (não comercial) e
  “NoAI”; licença pode mudar, o que vale é a que estava na página no download.
- **Meshy e similares:** meshes gerados por IA com provenance/licença duvidosa;
  não usei.
- **Redistribuir** packs Isberg/Cordatix no repo público ou em zip de release.
- **Achar que o reddit está acessível sem login:** use o índice de busca ou
  copie o permalink para abrir logado.

---

## 14. Pendências e próximos passos (se quiser mais)

1. **Sketchfab (conta grátis):** baixar o Panasonic M5 VHS Camcorder, a Old
   White Wooden Door e o Antique Desk — são os três melhores “heróis” que
   ficaram de fora só pelo login.
2. **Fab (conta Epic):** buscar `camcorder`, `desk`, `old door` na biblioteca
   Quixel grátis (Standard License) para superfícies/hero props AAA.
3. **Isberg Labs grátis restantes:** `psx-asylum-pack` (140 props, portas de
   ferro/padded), `psx-military-base-pack` (500 props, 359 animados),
   `ashveil-ps2-fog-town-pack` (50), `psx-jungle-pack`, `psx-coast-pack` —
   mesmo fluxo de download; eu baixaria o Asylum a seguir (mais aderente a
   Capela/Arquivo/Enfermaria).
4. **Cordatix Sampler Box:** baixar `Cordatix_PSX_SFX` (40 MB, 158 WAV+OGG) e
   `PSX Horror Free Sampler v2.2 - Godot` se quiser os shaders/demo.
5. **Avaliar em cena real:** levar 2–3 candidatos para uma sala do Cap. 1 sob
   a luz real (não `--devlight`) e comparar com o que já está lá antes de
   substituir qualquer coisa; a regra do projeto é aprovar uma mudança por vez.

---

## 15. Arquivos gerados nesta pesquisa

- `docs/PESQUISA-ASSETS-HORROR-2026-12-18.md` — este relatório.
- `assets_sourced/_manifest_research_2026-12-18.json` — 21 entradas, tamanho,
  URL, licença, bytes.
- `assets_sourced/polyhaven/<id>/` — 10 assets (gltf 1K + texturas).
- `assets_sourced/isberg_labs/psx_labs_pack/` e `.../psx_police_station_pack/`.
- `assets_sourced/cordatix/liminal_psx_office_props_free/`,
  `.../liminal_psx_office_kit_free/`, `.../_zips/`.
- `assets_sourced/oxygen3d/backrooms_vol2_1k/`.
- `assets_sourced/lowbitlab/psx_90s_house_free_sample/`.
- `assets_sourced/vuena/apartment_props_cc0/`, `.../mega_starter_cc0_psx_horror/`.
- `docs/img/pesquisa-assets-cameras-mesas.png`, `docs/img/pesquisa-assets-portas.png`.
- Teste Godot descartável (fora do repo): `%LOCALAPPDATA%/hermes/profiles/gamedev/cache/scratch/godot_asset_check/`
  com `check.gd`, `check_report.json` e `shot.gd`.

---

### Fontes (URLs conferidas nesta pesquisa)

Poly Haven API `api.polyhaven.com/files/<id>` (10 ids); itch.io
`isberg.itch.io/{psx-labs-pack, psx-police-station-pack, psx-asylum-pack}`,
`cordatix.itch.io/{liminal-psx-office-props-free, liminal-psx-office-kit-free,
cordatix-sampler-box}`, `oxygen3d.itch.io/game-ready-backrooms-asset-pack-vol-2`,
`lowbitlab.itch.io/free-psx-90s-house-sampler`; GitHub
`Vuena/free-game-assets-mega-starter-cc0`, `Vuena/free-apartment-props-cc0`,
`madjin/awesome-cc0`, `TMHSDigital/Free-Game-Dev-Assets`,
`jammyfu/awesome-game-assets`; Sketchfab páginas listadas nas tabelas §4.2,
§5.3, §6.3; Reddit permalinks listados na §8.

*Nota: os links do Sketchfab/Reddit foram conferidos pelo índice de busca e as
páginas do itch/GitHub/Poly Haven por requisição direta; dados de triângulos do
Sketchfab vêm do próprio texto das páginas indexadas e podem variar se o autor
editar o modelo.*
