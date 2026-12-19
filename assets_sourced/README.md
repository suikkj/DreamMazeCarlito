# Assets de terceiros — starter pack

> **Atualização 2026-12-06:** este README está defasado quanto à integração.
> Poly Haven e as portas tevy/vinish já são usados via `AssetLibrary`; o PSX
> Soviet Bunker continua só no teste `scripts/test/corridor_bunker_test.gd`.
> O plano ativo é `docs/PLANO-ARTE-SALAS.md`.

Baixados em 04/12/2026 para a próxima etapa de arte do DreamMaze. Nenhum
destes arquivos foi integrado ao jogo ainda.

## tevy.dev — CC0 1.0

- `tevy/double-door-office-safe.glb` — <https://tevy.dev/models/double-door-office-safe>
- `tevy/steel-security-door.glb` — <https://tevy.dev/models/steel-security-door>
- `tevy/interior-door-wall-2-m.glb` — <https://tevy.dev/models/interior-door-wall-2-m>
- `tevy/hotel-corridor-door-wall.glb` — <https://tevy.dev/models/hotel-corridor-door-wall>

CC0: uso pessoal/comercial, modificação e redistribuição, sem crédito.

## Vinish.dev — CC BY 4.0

- `vinish/panel-door.glb` — <https://vinish.dev/free-3d-models/doors>
- `vinish/steel-security-door.glb` — <https://vinish.dev/free-3d-models/doors>
- `vinish/fire-exit-doors.glb` — <https://vinish.dev/free-3d-models/doors>
- `vinish/vault-door.glb` — <https://vinish.dev/free-3d-models/doors>

**Crédito obrigatório** se usados no jogo:

> "Panel Door", "Steel Security Door", "Fire Exit Doors" and "Vault Door" by
> vinish.dev (https://vinish.dev/free-3d-models/doors), CC BY 4.0.

## Mint.gg — CC0

- `mint/camcorder.glb` — camcorder de mão usado no HUD em primeira pessoa;
  <https://mint.gg/free-3d-models> (modelo gratuito CC0). Texturas difusa/normal/ORM
  acompanham o GLB.

## Poly Haven — CC0

- `polyhaven/metal_office_desk/` — <https://polyhaven.com/a/metal_office_desk>
- `polyhaven/wooden_bookshelf_worn/` — <https://polyhaven.com/a/wooden_bookshelf_worn>
- `polyhaven/modern_wooden_cabinet/` — <https://polyhaven.com/a/modern_wooden_cabinet>
- `polyhaven/office_notepads/` — papéis soltos
- `polyhaven/binder_notebook/` — fichário
- `polyhaven/book_encyclopedia_set_01/` — livros
- `polyhaven/clipboard/` — prancheta
- `polyhaven/stationery_supplies/` — material de escritório
- `polyhaven/cardboard_box_01/` — caixa de papelão
- `polyhaven/desk_lamp_arm_01/` — luminária de mesa
- `polyhaven/wall_clock/` — relógio
- `polyhaven/vintage_radio_transceiver/` — rádio/gravador
- `polyhaven/security_camera_01/` — câmera de segurança
- `polyhaven/television_02/` — TV/CRT
- `polyhaven/potted_plant_01/` — planta

Modelos de Ulan Cabanilla e Patrik Pangerl; CC0. Os arquivos são glTF 1K com
texturas e `.bin` relativos; abra o `.gltf` no Godot ou no Blender, não mova
apenas o `.gltf` sem a pasta `textures/`.

## Como importar

1. No Godot, arraste o `.glb`/`.gltf` para o FileSystem.
2. Para colisão, adicione `StaticBody3D` + `CollisionShape3D` (ou renomeie o nó
   para `...-colonly` antes de importar).
3. Portas Vinish têm as folhas e maçanetas como nós separados; gire a folha no
   eixo Y a partir da dobradiça.
4. O cofre tevy tem as portas como nós separados; a versão `double-door` está
   aberta, então use-a como cofre aberto ou anime as duas folhas para fechar.
5. Mantenha a escala em metros; o corredor do DreamMaze usa 4 m por célula e
   3,1 m de altura.

## PSX Soviet Bunker — CC0 (juggypuggy)

`psx_bunker/GLB/` — 63 modelos low-poly de bunker soviético (paredes modulares,
piso, teto, porta, canos, props) compartilhando **um atlas 1024² e um material**
(3.856 triângulos no pack inteiro). O GLB já traz a textura embutida e filtro
nearest. Baixado de <https://juggypuggy.itch.io/low-poly-psx-bunker-pack>
(original: `juggypuggy.itch.io/low-poly-psx-bunker-pack`), CC0 1.0.

Módulos usados no teste: parede 4,0 × 2,6 × 0,12 m com a **face visível no plano
z=0 local e o corpo para −z** — por isso a parede esquerda usa yaw +90 e a
direita yaw −90, e a face fica exatamente em ±largura/2. Piso e teto são 4 × 4 m
centrados; a porta tem 1,04 × 2,14 m.

## PSX Surfaces 05 — decals (the_Atr0city, amostra grátis)

`psx_decals/decal_256/` — 8 decals 256² (sangue, mão de sangue, trinca, ferrugem,
vazamento, pichação, bueiro, marca de pneu). Licença: uso pessoal e comercial
ilimitado, edição permitida, **proibido revender/redistribuir as texturas
isoladas ou como pack**. Crédito opcional: "Textures by the_Atr0city".
Baixado de <https://the-atr0city.itch.io/psx-surfaces-decals-free-sampler>.

---

## Pesquisa de 18/12/2026 — novos candidatos (nada integrado ao jogo ainda)

Relatório: `docs/PESQUISA-ASSETS-HORROR-2026-12-18.md`. Manifesto
(URL/origem/licença/bytes): `_manifest_research_2026-12-18.json`.
Verificação: 198 GLBs importados/carregados no Godot 4.7.2; renders em
`docs/img/pesquisa-assets-cameras-mesas.png` e `docs/img/pesquisa-assets-portas.png`.

### Poly Haven — CC0 1.0 (glTF 1K + texturas)

- `polyhaven/vintage_video_camera/` — filmadora vintage (18.682 tris) — <https://polyhaven.com/a/vintage_video_camera>
- `polyhaven/Camera_01/` — câmera fotográfica vintage (26.987 tris) — <https://polyhaven.com/a/Camera_01>
- `polyhaven/WoodenTable_01/` — mesa rústica 1,80 m (952 tris) — <https://polyhaven.com/a/WoodenTable_01>
- `polyhaven/WoodenTable_02/` — mesinha redonda (1.514 tris) — <https://polyhaven.com/a/WoodenTable_02>
- `polyhaven/SchoolDesk_01/` — carteira escolar (4.162 tris) — <https://polyhaven.com/a/SchoolDesk_01>
- `polyhaven/rollershutter_door/` — porta de enrolar 3,08 × 2,40 m, 2 variantes (1.104 tris) — <https://polyhaven.com/a/rollershutter_door>
- `polyhaven/cassette_player/` — toca-fitas (4.830 tris) — <https://polyhaven.com/a/cassette_player>
- `polyhaven/classic_laptop/` — laptop bege aberto (14.450 tris) — <https://polyhaven.com/a/classic_laptop>
- `polyhaven/vintage_flashlight/` — lanterna retrô (10.562 tris) — <https://polyhaven.com/a/vintage_flashlight>
- `polyhaven/wheelchair_01/` — cadeira de rodas (40.252 tris) — <https://polyhaven.com/a/wheelchair_01>

### Isberg Labs — "Free": uso comercial ok, sem crédito; NÃO revender/redistribuir os arquivos

- `isberg_labs/psx_labs_pack/PSX_Labs_Pack/` — PSX Labs Pack (Blackpine Research Station):
  335 GLBs + projeto Godot 4.7 — <https://isberg.itch.io/psx-labs-pack>
- `isberg_labs/psx_police_station_pack/PSX_Police_Station_Pack/` — PSX Police Station Pack:
  144 GLBs (portas, mesas de detetive/chefe, câmera de segurança, CFTV, arquivos) —
  <https://isberg.itch.io/psx-police-station-pack>

Licença em `LICENSE.txt` de cada pack: "Free. Use the assets in free and commercial
games... no credit required (credit is appreciated). Please don't resell, re-upload
or share the assets themselves...".

### Cordatix — licença Cordatix: uso livre comercial/pessoal, sem crédito; NÃO revender/redistribuir

- `cordatix/liminal_psx_office_props_free/` — <https://cordatix.itch.io/liminal-psx-office-props-free>
- `cordatix/liminal_psx_office_kit_free/` — <https://cordatix.itch.io/liminal-psx-office-kit-free>
- `cordatix/_zips/cordatix_psx_horror_v2.2_models.zip` (138 GLBs),
  `cordatix_psx_facility_v1.0_models.zip` (56 GLBs), `cordatix_psx_horror_v2.2_godot.zip`
  — <https://cordatix.itch.io/cordatix-sampler-box>

> "Use in unlimited personal and commercial projects. Edit freely. Do not resell or
> redistribute the assets themselves. Credit appreciated but not required."

### Oxygen3D — CC0 1.0

- `oxygen3d/backrooms_vol2_1k/Backrooms_Vol2_1k.glb` — 68 props (mesa de escritório,
  mesa quebrada, 3 portas, arquivo) — <https://oxygen3d.itch.io/game-ready-backrooms-asset-pack-vol-2>

### Lowbit Lab — CC0 1.0

- `lowbitlab/psx_90s_house_free_sample/` — 5 GLBs (CRT TV, telefone rotativo, cereal box,
  lata, urso) — <https://lowbitlab.itch.io/free-psx-90s-house-sampler>

### Vuena — CC0 1.0 (GitHub)

- `vuena/apartment_props_cc0/` — 14 móveis PBR — <https://github.com/Vuena/free-apartment-props-cc0>
- `vuena/mega_starter_cc0_psx_horror/` — 10 GLBs PSX-Horror (fita VHS, vela, cadeira,
  caixote, itens de mão) — <https://github.com/Vuena/free-game-assets-mega-starter-cc0>


---

## Lote 2 — 18/12/2026 (Isberg Labs grátis + Cordatix Sampler Box restante)

Relatório: `docs/PESQUISA-ASSETS-HORROR-LOTE2-2026-12-18.md`. Manifesto atualizado
(33 entradas, +614,2 MB). Verificação Godot 4.7.2: `CHECK_OK 52/52` amostras novas.

### Isberg Labs — "Free": uso comercial ok, sem crédito; NÃO revender/redistribuir os arquivos

- `isberg_labs/psx_asylum_pack/PSX_Asylum_Pack/` — 140 GLBs (asilo Ashgrove County: celas,
  portas de ferro/acolchoadas, necrotério, cadeira de contenção, capela) + `.gdshader` parallax —
  <https://isberg.itch.io/psx-asylum-pack> (zip 110,3 MB)
- `isberg_labs/psx_military_base_pack/PSX_Military_Base_Pack/` — 500 GLBs (HALVERN Army Research
  Station: laboratório, portas/blast door, armários, mesas, anomalias) + `gameplay.json` —
  <https://isberg.itch.io/psx-military-base-pack> (zip 231,6 MB)
- `isberg_labs/ashveil_ps2_fog_town_pack/Ashveil_PS2_Fog_Town_Pack/` — 50 GLBs PS2 (Ashveil: 20
  módulos 4 m + 30 props, hospital, CRT, armários) — <https://isberg.itch.io/ashveil-ps2-fog-town-pack>
  (zip 186,4 MB)
- `isberg_labs/ps2_arcade_pack/PS2_Arcade_Pack/` — 100 `.gltf` + 100 `.bin` + 217 PNG de textura
  (Nova Zone: fliperama PS2, 13 cabinets, lanchonete, placas) — <https://isberg.itch.io/ps2-arcade-pack>
  (zip 235,3 MB)
- `isberg_labs/psx_weapons_pack/PSX_Weapons_Pack/` — 23 GLBs (armas 1ª pessoa: pistolas,
  espingardas, rifles, facas, isqueiro) — <https://isberg.itch.io/psx-weapons-pack> (zip 7,3 MB)

> Bloqueados: 23 packs pagos (psx-bunker, psx-horror, psx-survival-horror-kit, psx-underground,
> psx-prison, psx-gas-station, psx-mall-kit, psx-island-labs, psx-offshore, psx-skyscraper,
> thornwick-labyrinth, illicit-spaces, ps2-casino etc.) e 4 grátis que exigem claim/login
> (psx-woods-pack, psx-jungle-pack, psx-coast-pack, psx-orbiton-pack).

### Cordatix — licença Cordatix: uso livre comercial/pessoal, sem crédito; NÃO revender/redistribuir

- `cordatix/_zips/cordatix_psx_horror_sfx_v1.0.zip` — PSX Horror Sound Library Free Sampler v1.0
  (158 WAV + 158 OGG, 24 tipos; licença própria: sem crédito obrigatório, proibido redistribuir
  os sons ou usar para treinar IA) — upload 21513868
- `cordatix/_zips/cordatix_psx_facility_v1.0_godot.zip` — PSX Facility v1.0 - Godot (upload 21423043)
- `cordatix/_zips/cordatix_liminal_psx_anomalies_v1.1.zip` — Liminal PSX Anomalies v1.1 (35 GLBs; upload 20069191)
- `cordatix/_zips/cordatix_liminal_psx_parking_anomalies_v1.1.zip` — Liminal PSX Parking Anomalies v1.1 (57 GLBs; upload 20075114)
- `cordatix/_zips/cordatix_liminal_psx_textures_v1.1.zip` — Liminal PSX Textures v1.1 (12 texturas; upload 19952433)
- `cordatix/_zips/cordatix_psx_bystanders_v1.1_godot.zip` — PSX Bystanders NPC v1.1 - Godot (upload 20403307)
- `cordatix/_zips/cordatix_psx_bystanders_v1.1_models.zip` — PSX Bystanders NPC v1.1 - Models (4 GLBs; upload 20403309)

Todos de <https://cordatix.itch.io/cordatix-sampler-box>. `cordatix_psx_horror_v2.2_godot.zip` já existia.

### Bloqueado por login (não baixado)

- **Sketchfab** — CC BY, exige conta: Panasonic M5 VHS Camcorder, Sony Handycam Scan, VHS-C
  Camcorder, PSX VHS (DEMO), Old Wooden Desk, Antique Desk, Old White Wooden Door, Old door
  (Aartee) — URLs em `docs/PESQUISA-ASSETS-HORROR-LOTE2-2026-12-18.md` §4.3.
- **Fab / Quixel Megascans** — exige conta Epic; não tentado.
