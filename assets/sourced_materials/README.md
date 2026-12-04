# Texturas PBR

Texturas 2K do [ambientCG](https://ambientcg.com/), licença **CC0**:

- `Concrete034` — piso de concreto.
- `PaintedPlaster017` — parede de gesso pintado.
- `WoodFloor051` — piso de madeira.
- `MetalPlates006` — metal para cofres, portas e tubulações.

Cada pasta contém Color, NormalGL, Roughness e, quando disponível, Metalness /
AmbientOcclusion. O jogo carrega essas texturas em `scripts/asset_library.gd`
(`pbr_material`) e aplica com triplanar nas paredes, pisos e tetos.
