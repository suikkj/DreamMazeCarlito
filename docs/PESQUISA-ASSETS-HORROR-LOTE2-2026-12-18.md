# Pesquisa de assets de terror — Lote 2 (Isberg Labs, Cordatix Sampler Box, Sketchfab/Fab)

**Data:** 18/12/2026
**Continuação de:** `docs/PESQUISA-ASSETS-HORROR-2026-12-18.md` (lote 1: Poly Haven, PSX Labs,
Police Station, Cordatix Office, Oxygen3D, Lowbit Lab, Vuena, 198/198 no Godot).
**Manifesto:** `assets_sourced/_manifest_research_2026-12-18.json` (21 → 33 entradas).
**Escopo deste lote:** baixar, validar e registrar (1) os demais packs **grátis** da Isberg Labs,
(2) os uploads restantes do **Cordatix Sampler Box**, (3) tentar uma vez o Sketchfab e registrar
Fab/Quixel e packs pagos como bloqueados. Nada foi integrado ao jogo e nada em `scripts/`, `tools/`,
`data/` ou `assets/textures/` foi tocado.

---

## 1. Resumo

- **5 novos packs Isberg Labs** baixados (fluxo itch.io sem login), testados (`testzip()`) e
  extraídos só com modelos + licença/README/catálogo: **713 GLBs + 100 glTF (com 100 `.bin` e 217
  PNG de textura)** em `assets_sourced/isberg_labs/<slug>/` — **551,3 MB** extraídos de
  **770,9 MB** de zips.
- **7 uploads novos do Cordatix Sampler Box** (dos 8 pedidos; 1 já existia) salvos em
  `assets_sourced/cordatix/_zips/` — **62,9 MB** de zips, todos com `testzip() == None`.
- **Total novo em `assets_sourced/`:** 12 entradas no manifesto, **614,2 MB** (585,7 MiB).
- **Godot 4.7.2:** `CHECK_OK 52/52` — 52 amostras (10–12 por pack novo), todas carregam via
  `load()`, com triângulos e AABB medidos em `check_report.json`.
- **Bloqueado (não baixado):** 23 packs **pagos** da Isberg; 4 packs grátis da Isberg que exigem
  **claim/login** em conta itch.io (`psx-woods-pack`, `psx-jungle-pack`, `psx-coast-pack`,
  `psx-orbiton-pack`); **Sketchfab** (login — tentado 1× no navegador, sem sessão);
  **Fab/Quixel** (conta Epic — não tentado, conforme combinado).

---

## 2. Isberg Labs — packs grátis baixados neste lote

Fonte: <https://isberg.itch.io/>. Fluxo itch.io sem login (csrf → `/download_url` → página
assinada → `data-upload_id` → `/file/<id>?…&bypass_quarantine=true` → URL Cloudflare → stream).
Todos passaram `zipfile.ZipFile(...).testzip() == None`.

**Licença (idêntica nos `LICENSE.txt` dos 4 packs de ambiente e no de armas):** "Free. You may use
these assets in free and commercial games, films, renders and other projects, modified or
unmodified, with no credit required (credit is appreciated). You may NOT resell, redistribute,
re-upload or share the assets themselves, on their own or in another asset pack, template or
library, whether free or paid."
Ou seja: **uso comercial ok, sem crédito obrigatório; NÃO revender/redistribuir os arquivos**.

| Pack (slug) | URL | Zip (MB) | GLBs | Extraído (MB) | Arquivos extraídos | Pasta final |
|---|---|---:|---:|---:|---|---|
| **PSX Asylum Pack: Ashgrove County** (`psx-asylum-pack`) | <https://isberg.itch.io/psx-asylum-pack> | 110,3 | 140 | 48,1 | 140 GLB + `LICENSE.txt`, `README.md`, `CATALOG.md`, `catalog.csv`, `blender_assets.cats.txt` + `shaders/godot/psx_asylum_parallax.gdshader` | `assets_sourced/isberg_labs/psx_asylum_pack/PSX_Asylum_Pack/` |
| **PSX Military Base Pack: HALVERN Army Research Station** (`psx-military-base-pack`) | <https://isberg.itch.io/psx-military-base-pack> | 231,6 | 500 | 153,2 | 500 GLB + `LICENSE.txt`, `README.md`, `CATALOG.md`, `catalog.csv`, `blender_assets.cats.txt`, `gameplay.json` | `assets_sourced/isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/` |
| **Ashveil PS2 Fog Town Pack** (`ashveil-ps2-fog-town-pack`) | <https://isberg.itch.io/ashveil-ps2-fog-town-pack> | 186,4 | 50 | 136,4 | 50 GLB + `LICENSE.txt`, `README.md`, `CATALOG.md`, `catalog.csv`, `blender_assets.cats.txt` | `assets_sourced/isberg_labs/ashveil_ps2_fog_town_pack/Ashveil_PS2_Fog_Town_Pack/` |
| **PS2 Arcade Pack: Nova Zone** (`ps2-arcade-pack`) | <https://isberg.itch.io/ps2-arcade-pack> | 235,3 | 100 glTF¹ | 209,4 | 100 `.gltf` + 100 `.bin` + 217 PNG (`textures/arcade/`) + `LICENSE.txt`, `README.md`, `CATALOG.md`, `catalog.csv`, `blender_assets.cats.txt`, `art_data.json`, `props.json` | `assets_sourced/isberg_labs/ps2_arcade_pack/PS2_Arcade_Pack/` |
| **PSX Weapons Pack** (`psx-weapons-pack`) | <https://isberg.itch.io/psx-weapons-pack> | 7,3 | 23 | 4,2 | 23 GLB + `LICENSE.txt`, `README.txt`, `catalog.csv` | `assets_sourced/isberg_labs/psx_weapons_pack/PSX_Weapons_Pack/` |
| **Total** | | **770,9** | **713 GLB + 100 glTF** | **551,3** | | |

¹ O PS2 Arcade Pack não tem GLB: são 100 `.gltf` + `.bin` + PNGs externos (as texturas são
referenciadas por `uri: "../textures/arcade/<nome>.png"`). Por isso as **217 PNG de textura
(165,2 MB) foram extraídas junto** — sem elas os `.gltf` não abrem. `previews/` (PNGs/GIFs),
`.blend` e arquivos de showcase **não** foram extraídos em nenhum dos 5 packs.

**O que cada pack traz (do README interno):**

- **Asylum (Ashgrove County, 140 props, 140.210 tris, 91 animados):** asilo vitoriano inventado
  (1868) — 6 portas (cela de ferro com escotilha, porta acolchoada, portas duplas de enfermaria,
  grade, janela de observação), 13 camas/algemas (cama de ferro limpa/suja/restraint, cadeira de
  contenção, maca), 30 itens médicos (mesa de necrotério + gavetas, cadeira de exame, autoclave,
  cadeira ECT), 17 sala do dia/enfermaria/banho, 20 aparições/assombrados (mãos na parede,
  retrato que olha, figura no espelho), 20 escritório/capela (mesa do superintendente, cofre de
  ferro, órgão, altar), 10 serviços/externo, azulejos, paredes/pisos/tetos 2×2 m e 4 m.
  `shaders/godot/psx_asylum_parallax.gdshader` acompanha os 16 "parallax horror interiors".
- **Military Base (HALVERN, Site H-7, 500 props, 363.548 tris, 359 animados, 320 com gameplay):**
  base do Exército da Guerra Fria (1958–74, abandonada em 1987) — 90 estrutura (paredes de bloco,
  esmalte de laboratório, azulejo, concreto, 13 paredes com porta: simples, dupla, corta-fogo,
  **blast door**, vidro, vão; pisos, tetos, escadas, passarela), 90 exterior (fachadas, hangar,
  quonset, portões, guarita, torre, veículos destruídos), 85 laboratório (cuba de contenção, mesa
  de autópsia, cadeira de contenção, câmara de isolamento, reator, mainframe), 80 militar
  (beliches, armários, mesa de aço, cofre de parede), 80 gameplay (keypad, cartão, alavancas,
  escotilha secreta, elevador), 75 anomalias/criaturas. `gameplay.json` traz a fiação interativa.
- **Ashveil (PS2, 50 peças, 163.275 tris, 23 animadas):** cidade lacustre inventada — 20 módulos
  em grade de 4 m (rua, fachadas, paredes internas, pisos, teto, escada, "rust world") + 30 props
  (rua, casa, **hospital**: cama, cabine de remédios, arquivo, CRT, mesa de escrita, telefone
  público, armários). Estilo PS2 (texturas 64–2048 px com filtro bilinear, normal maps).
- **PS2 Arcade (Nova Zone, 100 peças, 397.131 tris, 67 animadas):** fliperama inventado de 1992
  (shopping, 1996) — 13 cabinets de vídeo (inclui `arc_cab_cryptcrawler`, `arc_cab_lethalbadge`),
  pinball, 15 jogos de resgate, mesas (sinuca, pebolim, dardos), novidades, balcão de prêmios,
  lanchonete, 11 placas/luzes, 4 móveis, `arc_security_cam`, `arc_door_exit`, `arc_payphone`.
- **PSX Weapons (23 GLBs, ~0,3–0,4 MB cada):** 10 pistolas, 5 espingardas, 2 rifles, 3 SMGs,
  3 facas/itens (`lighter_flip`), para mão em 1ª pessoa; textura embutida (256–512 px).

### 2.1 Amostra verificada no Godot 4.7.2 (`CHECK_OK 52/52`)

Projeto descartável em `C:/Users/lucas/AppData/Local/hermes/profiles/gamedev/cache/scratch/godot_asset_check/`
(`check.gd` percorre `res://models`, faz `load()`, instancia, soma triângulos e mescla AABB).
Para o `ps2_arcade_pack`, a pasta `textures/arcade/` foi copiada para o projeto scratch porque os
`.gltf` referenciam `../textures/arcade/*.png`. O relatório anterior (198/198) foi preservado em
`check_report_prev_198.json`; `check_report.json` agora tem as 52 amostras novas.

| Pack | Amostras | Carregam | Tris (soma) | Exemplos |
|---|---:|---:|---:|---|
| `psx_asylum_pack` | 10 | 10 | 12.419 | `asy_bed_restraint`, `asy_restraint_chair`, `asy_safe_iron`, `asy_desk_superintendent`, `asy_morgue_drawers`, `asy_hatch_eyes`, `asy_ceiling_plaster_2x2`, `asy_floor_boards_2x2`, `asy_facade_entrance_4m` |
| `psx_military_base_pack` | 12 | 12 | 16.362 | `mrf_st_wall_lab_door_4m` (4,0×4,0 m), `mrf_st_wall_concrete_blast_door_4m`, `mrf_gp_keypad_door_4m`, `mrf_lab_restraint_chair`, `mrf_lab_autopsy_table`, `mrf_lab_containment_tank`, `mrf_mil_locker_row`, `mrf_mil_desk_steel`, `mrf_ex_hangar_door_6m` |
| `ashveil_ps2_fog_town_pack` | 10 | 10 | 35.592 | `ash_hospital_bed`, `ash_writing_desk`, `ash_mod_wall_ward_doors`, `ash_lockers`, `ash_file_cabinet`, `ash_medicine_cabinet`, `ash_crt_tv`, `ash_payphone` |
| `ps2_arcade_pack` | 10 | 10 | 30.226 | `arc_cab_cryptcrawler`, `arc_cab_lethalbadge`, `arc_security_cam`, `arc_door_exit`, `arc_payphone`, `arc_jukebox_cd`, `arc_snack_table`, `arc_vending_snack` |
| `psx_weapons_pack` | 10 | 10 | 9.846 | `knife_combat`, `lighter_flip`, `pistol_service`, `revolver_magnum`, `rifle_bolt_scoped`, `shotgun_pump_police`, `crossbow_rifle_scoped` |
| **Total** | **52** | **52** | **104.445** | `CHECK_OK 52/52` (exit 0) |

Notas de escala lidas do AABB: paredes modulares 4,0 m de largura (Asylum/Military/Ashveil/Arcade);
`mrf_ex_hangar_door_6m` tem 19,1 × 8,15 × 6,8 m (peça composta com folhas/vãos, não é 1 módulo);
`asy_ceiling_plaster_2x2` 2,0×0,45×2,0 m; `ash_hospital_bed` 0,99×1,19×2,18 m.

---

## 3. Cordatix Sampler Box — uploads restantes

Fonte: <https://cordatix.itch.io/cordatix-sampler-box>. Nomes conferidos na página de download
antes de salvar (`<strong title="…">`). **Licença Cordatix** (igual em todos os `LICENSE.txt`):
"Use in unlimited personal and commercial projects. Edit freely. Do not resell or redistribute the
assets themselves. Credit appreciated but not required." O sampler de SFX tem licença própria
equivalente: uso em projetos comerciais/não comerciais, edição livre, crédito não obrigatório
("Sounds by Cordatix" apreciado); proibido vender/compartilhar/redistribuir os sons como biblioteca
ou pack, e proibido usar para treinar IA.

| upload_id | Nome na página | Arquivo salvo em `assets_sourced/cordatix/_zips/` | MB | Conteúdo (entradas do zip) |
|---:|---|---|---:|---|
| 21513868 | PSX Horror Sound Library Free Sampler v1.0 (WAV and OGG) | `cordatix_psx_horror_sfx_v1.0.zip` | 40,9 | 405 entradas: 158 WAV + 158 OGG (24 tipos de som, 316 arquivos; clean 44 kHz e PSX 22 kHz ADPCM) + 84 `.tres` + README/LICENSE/CREDITS/sounds.csv |
| 21423043 | Cordatix PSX Facility Free Sampler v1.0 - Godot (start here) | `cordatix_psx_facility_v1.0_godot.zip` | 1,6 | 499 entradas: projeto Godot (1 GLB, 39 `.tscn`, 18 `.gd`, 6 `.gdshader`, 176 `.tres`) |
| 20069191 | Liminal PSX Anomalies Free Sampler v1.1 | `cordatix_liminal_psx_anomalies_v1.1.zip` | 3,2 | 665 entradas: 35 GLB + 35 FBX + 33 OBJ + 1 `.blend` + projeto Godot (41 `.tscn`) |
| 20075114 | Liminal PSX Parking Anomalies Free Sampler v1.1 | `cordatix_liminal_psx_parking_anomalies_v1.1.zip` | 4,9 | 1075 entradas: 57 GLB + 57 FBX + 55 OBJ + 1 `.blend` + projeto Godot (59 `.tscn`) |
| 19952433 | Liminal PSX Textures - Free Sampler v1.1 | `cordatix_liminal_psx_textures_v1.1.zip` | 0,8 | 91 entradas: 12 texturas (14 PNG, 64 cores ou menos) + demo Godot |
| 20403307 | PSX Bystanders NPC Pack Free Sampler v1.1 - Godot | `cordatix_psx_bystanders_v1.1_godot.zip` | 1,5 | 165 entradas: projeto Godot (4 GLB, 17 `.tscn`, 13 `.gd`; 2 NPCs, 36 clipes a 30 fps) |
| 20403309 | PSX Bystanders NPC Pack Free Sampler v1.1 - Models | `cordatix_psx_bystanders_v1.1_models.zip` | 9,9 | 61 entradas: 4 GLB + 14 FBX + 4 `.blend` + 4 OBJ |
| **Total novo** | | **7 zips** | **62,9** | todos `testzip() == None` |

- **Pulado (já existia):** upload `21168590` (Cordatix PSX Horror Free Sampler v2.2 - Godot) →
  `cordatix_psx_horror_v2.2_godot.zip`, já presente do lote 1.
- **Já presentes do lote 1:** `cordatix_psx_horror_v2.2_models.zip` (138 GLBs),
  `cordatix_psx_facility_v1.0_models.zip` (56 GLBs), `cordatix_psx_horror_v2.2_godot.zip`.
- Os zips foram salvos **sem extrair** (como no lote 1); o `testzip()` foi rodado em todos.

---

## 4. Bloqueado (não baixado) e por quê

### 4.1 Isberg Labs — packs grátis que exigem login/claim no itch.io

A página `/purchase` diz "This asset pack is free… No thanks, just take me to the downloads", mas a
página assinada de download responde: *"Claim this asset pack to your itch.io account to download
— Log in or create a free itch.io account…"* e não expõe `data-upload_id`. Sem login não há arquivo.

| Pack | URL | Motivo |
|---|---|---|
| PSX Woods Pack | <https://isberg.itch.io/psx-woods-pack> | grátis, exige conta itch.io para "claim" |
| PSX Jungle Pack: The Overgrown Temple | <https://isberg.itch.io/psx-jungle-pack> | idem |
| PSX Coast Pack: Greywater Harbor | <https://isberg.itch.io/psx-coast-pack> | idem |
| PSX Atompunk Pack: ORBITON | <https://isberg.itch.io/psx-orbiton-pack> | idem |

### 4.2 Isberg Labs — packs pagos (preço > US$ 0; `/purchase` não oferece download grátis)

Confirmados pagos (23 slugs; não baixados):

| Pack pago (slug) | URL |
|---|---|
| PSX Bunker Pack (US$ 4, citado no relatório) | <https://isberg.itch.io/psx-bunker-pack> |
| PSX Horror Pack (US$ 5, citado no relatório) | <https://isberg.itch.io/psx-horror-pack> |
| PSX Survival Horror Kit: Greyhaven (US$ 5, citado no relatório) | <https://isberg.itch.io/psx-survival-horror-kit> |
| PSX Underground Pack | <https://isberg.itch.io/psx-underground> |
| PSX Prison Pack: Saltmarrow State Penitentiary | <https://isberg.itch.io/psx-prison-pack> |
| PSX Gas Station Pack | <https://isberg.itch.io/psx-gas-station-pack> |
| PSX Mall Kit | <https://isberg.itch.io/psx-mall-kit> |
| PSX Island Labs Pack: Marrow Key | <https://isberg.itch.io/psx-island-labs> |
| PSX Offshore Pack: Thornback Alpha | <https://isberg.itch.io/psx-offshore-pack> |
| PSX Skyscraper Pack: Aldmere Tower | <https://isberg.itch.io/psx-skyscraper> |
| PSX Maze Pack: The Thornwick Labyrinth | <https://isberg.itch.io/thornwick-labyrinth-psx-maze-pack> |
| Liminal Asset Pack: Illicit Spaces (Godot 4 + GLB) | <https://isberg.itch.io/illicit-spaces-asset-pack> |
| PS2 Casino Pack: The Sunspur | <https://isberg.itch.io/ps2-casino-pack> |
| Demais pagos (10): `fogbound-bestiary`, `kestrel-psx-field-operative`, `psx-dino-pack-classic`, `psx-dino-pack-exotic`, `psx-dino-pack-nightmare`, `psx-horror-enemies-crawlspace`, `psx-horror-enemies-parish`, `psx-horror-enemies-residents`, `psx-horror-enemies-ward`, `psx-relay-fps-pack` | `https://isberg.itch.io/<slug>` |

(Não confundir: `psx-bunker-pack` da Isberg é pago; o `psx_bunker/` CC0 já em `assets_sourced/` é
o "Low Poly PSX Bunker Pack" do juggypuggy, outro autor.)

### 4.3 Sketchfab — exige conta (login)

Tentado **uma vez** com o navegador (`browser_exec`, perfil novo — `browser.use_real_profile` não
estava disponível: "your default browser is not a supported Chromium browser… Using a fresh browser
without the user's logins"). A página do Panasonic M5 abriu com botões **LOGIN / SIGN UP** e
"Download 3D Model" (sem sessão). Nenhuma credencial foi tentada e nenhum login foi pedido.

| Modelo | Autor | Licença (relatório §4.2/§5.3/§6.3) | URL |
|---|---|---|---|
| Panasonic M5 VHS Camcorder \| Game Ready Model | kennethtzh | CC BY | <https://sketchfab.com/3d-models/panasonic-m5-vhs-camcorder-game-ready-model-2d60a254516b4b639a0097520c4b0db6> |
| Sony Handycam Scan [4K/8K] | WaffleGuy | CC BY | <https://sketchfab.com/3d-models/sony-handycam-scan-4k8k-59d40f38d26a4e3db4c43270529e3659> |
| VHS-C Camcorder | creativecipher | conferir na página | <https://sketchfab.com/3d-models/vhs-c-camcorder-8992638e1de941349e49c197086b00df> |
| PSX VHS (DEMO) | RunBun Studios | CC BY | <https://sketchfab.com/3d-models/psx-vhs-demo-362aa8fe5eb345a8864ffb5111789709> |
| Old Wooden Desk | Dmitriy Korotkov | CC BY | <https://sketchfab.com/3d-models/old-wooden-desk-c92290d214a84ea58951bdb6b79261c2> |
| Antique Desk | Matthew Collings | CC BY | <https://sketchfab.com/3d-models/antique-desk-c491f647da5947978ba8113951ee2efc> |
| Old White Wooden Door | meipal | CC BY | <https://sketchfab.com/3d-models/old-white-wooden-door-4f1081eff81447afac0f2383ae84a69e> |
| Old door | Aartee | CC BY | <https://sketchfab.com/3d-models/old-door-7fe791fdca274d3791cfe41f806d7438> |

Também no relatório principal (mesma situação de login): "Antique Office Desk" (Mkky),
"Office Door" (Jérémy Faivre), "Old doors pack" (sergeilihandristov), "Door-Pack-Free"
(ClearMeshStudio), "Door - Wooden - Old" (Mehdi Shahsavan), "Desk Wooden Office" e "Wooden Table".

### 4.4 Fab / Quixel Megascans — exige conta Epic

Não tentado (conforme combinado). Requer conta Epic e a Fab Standard License permite uso no jogo,
mas não redistribuir os arquivos crus. <https://www.fab.com/sellers/Quixel%20Megascans>

---

## 5. Problemas encontrados / observações

- **`ps2_arcade_pack` é glTF + texturas externas** (não GLB): as 217 PNG de `textures/arcade/`
  (165,2 MB) foram extraídas porque são referenciadas pelos `.gltf`. Para o teste no Godot a pasta
  também foi copiada para o projeto scratch (`textures/arcade/`).
- **Windows/Python:** no primeiro download o `os.replace()` do `.part` falhou com
  `PermissionError [WinError 32]` porque o `ZipFile` ainda estava aberto; corrigido fechando o zip
  antes do rename. O zip de SFX (40.909.114 bytes) ficou completo, passou `testzip()` e foi
  renomeado de `.part` para `cordatix_psx_horror_sfx_v1.0.zip`.
- **`.gdshader.uid`:** apareceram arquivos `.uid` de 20 bytes ao lado dos shaders
  (`psx_asylum_pack/.../psx_asylum_parallax.gdshader.uid` e no polícia do lote 1) às 14:25 — são
  metadados gerados pelo Godot (provavelmente editor aberto no projeto) e não entram na contagem
  de modelos; o Asylum ficou com 48.143.332 bytes (20 a mais que a extração pura).
- **Docs e shaders:** `psx_asylum_pack` e `psx_military_base_pack` trazem `.gdshader`/`gameplay.json`
  além de `CATALOG.md`/`catalog.csv`; foram mantidos por serem pequenos e úteis para consulta.
  `previews/` (PNGs/GIFs) e `.blend`/showcase ficaram de fora.
- **Nada foi commitado.** Apenas `assets_sourced/`, `docs/` e a skill de sourcing foram tocados.
- **Skills:** `game-asset-sourcing / references/horror-asset-sources.md` (addendum "Dec 2026")
  recebeu a lista confirmada dos packs grátis da Isberg (com tamanhos) e a observação de que o
  download em lote funcionou e que Woods/Jungle/Coast/Orbiton exigem claim.

---

## 6. Arquivos gerados/alterados neste lote

- `docs/PESQUISA-ASSETS-HORROR-LOTE2-2026-12-18.md` — este relatório.
- `assets_sourced/isberg_labs/{psx_asylum_pack, psx_military_base_pack, ashveil_ps2_fog_town_pack, ps2_arcade_pack, psx_weapons_pack}/`.
- `assets_sourced/cordatix/_zips/` — 7 zips novos listados na §3.
- `assets_sourced/_manifest_research_2026-12-18.json` — 12 entradas novas (21 → 33; total 775,4 MB).
- `assets_sourced/README.md` e `CREDITS.md` — seção "Lote 2 — 18/12/2026" no fim.
- Scratch (fora do repo): `…/cache/scratch/godot_asset_check/` com `check_report.json` (52 itens) e
  `check_report_prev_198.json`; `dl_itch2.py`, `dl_cordatix2.py`, `extract_isberg.py`,
  `setup_check2.py`, `isberg_status.json`, `isberg_uploads.json`, `isberg_extract_report.json`,
  `cordatix2_dl.json`.
