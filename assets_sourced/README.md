# Assets de terceiros — starter pack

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
