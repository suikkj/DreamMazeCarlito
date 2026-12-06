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
