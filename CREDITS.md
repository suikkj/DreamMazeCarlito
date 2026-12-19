# Créditos de assets

## Em uso no jogo

### Poly Haven — CC0

- Metal Office Desk — Ulan Cabanilla — <https://polyhaven.com/a/metal_office_desk>
- Wooden Bookshelf Worn — Ulan Cabanilla — <https://polyhaven.com/a/wooden_bookshelf_worn>
- Modern Wooden Cabinet — Patrik Pangerl — <https://polyhaven.com/a/modern_wooden_cabinet>
- Office Notepads — <https://polyhaven.com/a/office_notepads>
- Binder Notebook — <https://polyhaven.com/a/binder_notebook>
- Book Encyclopedia Set 01 — <https://polyhaven.com/a/book_encyclopedia_set_01>
- Clipboard — <https://polyhaven.com/a/clipboard>
- Stationery Supplies — <https://polyhaven.com/a/stationery_supplies>
- Cardboard Box 01 — <https://polyhaven.com/a/cardboard_box_01>
- Desk Lamp Arm 01 — <https://polyhaven.com/a/desk_lamp_arm_01>
- Wall Clock — <https://polyhaven.com/a/wall_clock>
- Vintage Radio Transceiver — <https://polyhaven.com/a/vintage_radio_transceiver>
- Security Camera 01 — <https://polyhaven.com/a/security_camera_01>
- Television 02 — <https://polyhaven.com/a/television_02>
- Potted Plant 01 — <https://polyhaven.com/a/potted_plant_01>
- ArmChair 01 — <https://polyhaven.com/a/ArmChair_01>
- Wooden Chair 01 — <https://polyhaven.com/a/WoodenChair_01>
- Old Bed Frame — <https://polyhaven.com/a/old_bed_frame>
- Barrel 01 — <https://polyhaven.com/a/Barrel_01>
- Wooden Crate 01 — <https://polyhaven.com/a/wooden_crate_01>
- Vintage Cabinet 01 — <https://polyhaven.com/a/vintage_cabinet_01>
- Steel Frame Shelves 01 — <https://polyhaven.com/a/steel_frame_shelves_01>

### ambientCG — CC0

- Concrete034 — <https://ambientcg.com/view?id=Concrete034>
- PaintedPlaster017 — <https://ambientcg.com/view?id=PaintedPlaster017>
- WoodFloor051 — <https://ambientcg.com/view?id=WoodFloor051>
- MetalPlates006 — <https://ambientcg.com/view?id=MetalPlates006>
- Tiles074 — <https://ambientcg.com/view?id=Tiles074>

Texturas 2K (Color, NormalGL, Roughness, Metalness/AO quando disponíveis),
copiadas para `assets/textures/2k/` para uso direto no Godot.

### Vinish.dev — CC BY 4.0

> "Panel Door" and "Fire Exit Doors" by vinish.dev
> (<https://vinish.dev/free-3d-models/doors>), CC BY 4.0.
> Alterações: materiais PBR próprios aplicados no Godot.

> "Elevator Doors" by Vinish, <https://vinish.dev/free-3d-models/doors>,
> CC BY 4.0. Usado com alterações: albedo escurecido e rugosidade ajustada no
> Godot para integrar ao corredor; portas têm abertura animada na sequência do
> mapa.

Também incluídos no starter pack, mas não usados no Capítulo 1: "Steel
Security Door" e "Vault Door", do mesmo autor e licença.

### Mint.gg — CC0

- Camcorder (modelo de mão em primeira pessoa) — <https://mint.gg/free-3d-models> — CC0.
  Arquivo: `assets_sourced/mint/camcorder.glb`; o corpo é recolorido com plástico
  escuro no Godot e a tela quebrada do GLB não é usada.

### OpenGameArt — CC0

- **FPS Arms (rigged only)** — por **para**, <https://opengameart.org/content/fps-arms-rigged-only>, CC0 1.0.
  Modelo de braços/mãos em primeira pessoa; pose estática extraída da cena de teste
  e exportada como `assets_sourced/oga/fps_arms_viewmodel.glb`. Pele aplicada com
  material próprio para remover o checker de UV do GLB. **O viewmodel fica
  desligado por padrão** porque a pose não fecha uma pegada de filmadora; só
  aparece com `--showhands`, para inspeção.
- **Low Poly Arms Rigged** — avaliado como alternativa; não é usado no viewmodel
  atual. CC0.

### Innerscene — CC0

- Mãos estilizadas de biblioteca (`hand_grip`, `hand_open`), CC0 1.0.
  Foram avaliadas como alternativa; a build atual usa os braços do FPS Arms.
  <https://www.innerscene.com/tools/library/3d-parts/tag/people>

### tevy.dev — CC0

- Double-Door Office Safe — <https://tevy.dev/models/double-door-office-safe>
  — **não usado**: o cofre foi removido; o Escritório usa um armário construído
  em geometria própria.
- Interior Door Wall 2 m — <https://tevy.dev/models/interior-door-wall-2-m>

Os GLBs originais usam meshopt + KTX2/Basis, que o Godot 4.7 não importa
diretamente. As versões `*-final.glb` foram descomprimidas e têm as imagens KTX2
removidas; a geometria permanece e recebe material PBR do jogo. Os originais
foram mantidos em `assets_sourced/tevy/` para proveniência.

Também disponíveis, mas não usados: Steel Security Door e Hotel Corridor Door
Wall, do mesmo autor e licença.

### Game-icons.net — CC BY 3.0

Ícones usados no HUD e no terminal:

- `video-camera.png`, `photo-camera.png`, `entry-door.png`, `exit-door.png`,
  `open-book.png`, `files.png`, `keyboard.png`, `power-button.png`,
  `hazard-sign.png`, `calendar.png`.

> Icons by Delapouite, Lorc and contributors — <https://game-icons.net> — CC BY 3.0

### Referências de GUI (não copiadas)

Os packs abaixo foram usados como referência de direção visual; nenhum asset
deles foi redistribuído no repositório:

- **DEAD CHANNEL — VHS & CRT Horror UI** — Nite Critter FX —
  <https://nitecritterfx.itch.io/dead-channel-ui>
- **VHS UI Free** — heyheythere — página removida (404); restou apenas o
  **PSX Horror UI Free** abaixo e o pack pago <https://heyheythere.itch.io/vhs-ui>
- **PSX Horror UI Free** — <https://godotengine.org/asset-library/asset/5560>

## Corredor de teste PSX (`scenes/test/corridor_bunker_test.tscn`)

- **PSX Soviet Bunker Pack** — juggypuggy — **CC0 1.0**, sem crédito obrigatório —
  <https://juggypuggy.itch.io/low-poly-psx-bunker-pack>
- **PSX Surfaces 05 — Decals (free sampler)** — the_Atr0city — uso comercial
  livre, proibida a redistribuição das texturas como pack; crédito opcional
  "Textures by the_Atr0city" — <https://the-atr0city.itch.io/psx-surfaces-decals-free-sampler>

## Starter pack em `assets_sourced/` (não todo integrado)

Os modelos listados acima estão em `assets_sourced/`; os que não aparecem no
jogo ficam disponíveis para as próximas salas. Consulte também
`docs/ASSET-MANIFEST.md` e `docs/GUI-REFERENCES.md`.

---

## Pesquisa de 18/12/2026 — novos candidatos (nada integrado ao jogo ainda)

Detalhes, URLs e tris: `docs/PESQUISA-ASSETS-HORROR-2026-12-18.md` e
`assets_sourced/README.md`. Manifesto: `assets_sourced/_manifest_research_2026-12-18.json`.

- **Poly Haven** — CC0 1.0: `vintage_video_camera`, `Camera_01`, `WoodenTable_01`,
  `WoodenTable_02`, `SchoolDesk_01`, `rollershutter_door`, `cassette_player`,
  `classic_laptop`, `vintage_flashlight`, `wheelchair_01`. Cada um em
  `assets_sourced/polyhaven/<id>/`, autor conforme a página
  `https://polyhaven.com/a/<id>` (Poly Haven, contribuidores variados).
- **Isberg Labs** — PSX Labs Pack (<https://isberg.itch.io/psx-labs-pack>) e PSX
  Police Station Pack (<https://isberg.itch.io/psx-police-station-pack>):
  licença “Free” do autor (c) 2026 isberglabs — uso livre em jogos/filmes/renders,
  sem crédito obrigatório; **proibido** revender, redistribuir ou re-publicar os
  arquivos. `assets_sourced/isberg_labs/`.
- **Cordatix** — Liminal PSX Office Props/Kit (free samplers) e PSX Horror/Facility
  samplers (<https://cordatix.itch.io/>): licença Cordatix (c) 2026 — uso livre
  em projetos comerciais/pessoais, sem crédito obrigatório; **proibido** revender
  ou redistribuir os assets como conjunto. `assets_sourced/cordatix/`.
- **Oxygen3D** — Backrooms Asset Pack Vol. 2 — CC0 1.0 —
  <https://oxygen3d.itch.io/game-ready-backrooms-asset-pack-vol-2>.
- **Lowbit Lab** — PSX 90s House Free Sampler — CC0 1.0 —
  <https://lowbitlab.itch.io/free-psx-90s-house-sampler>.
- **Vuena** — free-apartment-props-cc0 e free-game-assets-mega-starter-cc0 —
  CC0 1.0 — <https://github.com/Vuena>.
- **Sketchfab (não baixados; crédito obrigatório se usados)** — candidatos CC BY:
  “Panasonic M5 VHS Camcorder” por kennethtzh; “Sony Handycam Scan [4K/8K]” por
  WaffleGuy; “Old Wooden Desk” por Dmitriy Korotkov; “Antique Desk” por Matthew
  Collings; “Old White Wooden Door” por meipal; “PSX VHS (DEMO)” por RunBun Studios.
  Conferir licença na página antes de baixar/atribuir.


---

## Lote 2 — 18/12/2026 (Isberg Labs grátis + Cordatix Sampler Box restante)

Detalhes: `docs/PESQUISA-ASSETS-HORROR-LOTE2-2026-12-18.md`. Manifesto:
`assets_sourced/_manifest_research_2026-12-18.json`. Nada integrado ao jogo ainda.

- **Isberg Labs** — licença "Free" do autor (c) 2026 isberglabs: uso comercial livre, sem crédito
  obrigatório; **proibido** revender/redistribuir/re-upload dos arquivos. Packs novos em
  `assets_sourced/isberg_labs/`:
  - PSX Asylum Pack: Ashgrove County (140 GLBs) — <https://isberg.itch.io/psx-asylum-pack>
  - PSX Military Base Pack: HALVERN Army Research Station (500 GLBs) —
    <https://isberg.itch.io/psx-military-base-pack>
  - Ashveil PS2 Fog Town Pack (50 GLBs) — <https://isberg.itch.io/ashveil-ps2-fog-town-pack>
  - PS2 Arcade Pack: Nova Zone (100 glTF + 217 texturas PNG) — <https://isberg.itch.io/ps2-arcade-pack>
  - PSX Weapons Pack (23 GLBs) — <https://isberg.itch.io/psx-weapons-pack>
- **Cordatix** — licença Cordatix (c) 2026 Cordatix: uso livre em projetos comerciais/pessoais,
  sem crédito obrigatório ("Credit appreciated"); **proibido** revender/redistribuir os assets como
  conjunto. Novos zips em `assets_sourced/cordatix/_zips/`: PSX Horror Sound Library Free Sampler
  v1.0 (WAV+OGG; crédito opcional "Sounds by Cordatix"; proibido redistribuir os sons ou treinar
  IA), PSX Facility v1.0 Godot, Liminal PSX Anomalies v1.1, Liminal PSX Parking Anomalies v1.1,
  Liminal PSX Textures v1.1, PSX Bystanders v1.1 Godot e Models —
  <https://cordatix.itch.io/cordatix-sampler-box>.
- **Bloqueados (não baixados):** packs pagos da Isberg (23) e 4 packs grátis que exigem conta
  itch.io para claim (`psx-woods-pack`, `psx-jungle-pack`, `psx-coast-pack`, `psx-orbiton-pack`);
  Sketchfab (conta grátis; CC BY — crédito obrigatório se usados: Panasonic M5 VHS Camcorder,
  Sony Handycam Scan, Old Wooden Desk, Antique Desk, Old White Wooden Door, PSX VHS DEMO, VHS-C
  Camcorder, Old door/Aartee); Fab/Quixel Megascans (conta Epic, Fab Standard License, sem
  redistribuir arquivos crus).


## Fonte OSD da UI found footage (v3) — 18/12/2026

- **VCR OSD Mono 1.001** — Riciery Leal — <https://www.dafont.com/vcr-osd-mono.font>
  (grátis para uso comercial, confirmado pelo autor na página da fonte). Arquivo:
  `assets/fonts/VCR_OSD_MONO_1.001.ttf` (fallback: `Oswald.ttf` se o TTF faltar).
  Usada nos OSDs da UI v3 (`scripts/asfitas/found_footage_theme.gd`).

## Fontes/pacotes de assets só para import (notas de 18/12/2026)

- `assets_sourced/oxygen3d/backrooms_vol2_1k/_originais/` guarda `.blend/.fbx/.obj`.
- `assets_sourced/cordatix/_extract/` contém os GLBs extraídos dos zips para o jogo.
- `.gdignore` em `shots/`, `build/`, diretórios `Blender/FBX/OBJ` dos packs: impede o
  Godot de tentar importar capturas de QA e fontes que exigem Blender/FBX2glTF
  (o importador de `.blend` sem Blender abortava a fila de import inteira).


## Música (áudio v2)
- Samples: **VSCO-2 Community Edition** — Versilian Studios / Sam Gossner, **CC0 1.0** (https://github.com/sgossner/VSCO-2-CE). Renderizado no SoundCraft 0.21.
