# Fontes de assets gratuitos para DreamMaze

Pesquisa feita em 04/12/2026. A regra é separar **CC0** (sem crédito, pode
redistribuir), **CC BY** (crédito obrigatório) e **licença de marketplace**
(grátis para usar no jogo, mas não redistribuir o arquivo cru).

## Resumo executivo

Para o DreamMaze, a combinação mais segura e realista é:

1. **Poly Haven** — móveis e HDRIs com fotogrametria, tudo CC0, sem login.
2. **ambientCG** — paredes, pisos, teto, metal e madeira em PBR, tudo CC0.
3. **tevy.dev** — cofre, portas e paredes modulares em GLB CC0, escala métrica,
   LODs e peças móveis; download direto sem login.
4. **Vinish.dev** — 14 portas prontas (painel, segurança, saída de incêndio,
   cofre, rolô), GLB com peças separadas; **CC BY 4.0**, crédito obrigatório.
5. **Quixel Megascans / Fab** — o acervo fotogramétrico mais forte para paredes
   e props de herói; grátis na Fab desde nov/2026, mas exige conta Epic.
6. **Greanapple Interior Kit v1** — kit modular realista com paredes, porta de
   carvalho, mesa, estante e colisão para Godot 4; grátis, licença royalty-free
   (não redistribuir os arquivos como estão).
7. **Mint.gg / Grab3D** — CC0 e download direto; bons para props secundários e
   blockout. A qualidade é menor que Poly Haven/Quixel, então não usar como
   herói sem upgrade de material.

## Tabela de fontes

| Fonte | O que tem | Licença | Login? | Qualidade | Uso no DreamMaze |
|---|---|---|---|---|---|
| [Poly Haven](https://polyhaven.com/models) | Móveis, props, texturas, HDRIs | **CC0** | Não | Alta/fotogrametria | Mesa, estante, armário, HDRIs |
| [ambientCG](https://ambientcg.com/) | 1.500+ PBR seamless | **CC0** | Não | Alta | Paredes, piso, teto, metal, madeira |
| [tevy.dev](https://tevy.dev/models) | 1.655 modelos GLB, LODs, partes móveis | **CC0** | Não | Média/alta | Cofre, porta de segurança, paredes |
| [Vinish](https://vinish.dev/free-3d-models/doors) | 14 portas com dobradiças e maçanetas | **CC BY 4.0** | Não | Média/alta | Porta do escritório, saída, arquivo |
| [Mint](https://mint.gg/free-3d-models) | 3.600+ GLB realistas | **CC0** | Não | Média | Arquivos, cadeiras, props |
| [Grab3D](https://grab3d.com/kits/) | Kits modulares, móveis, portas | **CC0** | Não | Estilizada/média | Blockout, corredor, porta barricada |
| [Quixel Megascans/Fab](https://www.fab.com/sellers/Quixel%20Megascans?ui_filter_price=1&is_free=1) | 23.000 scans (arquitetura, props, superfícies) | Fab Standard License | Sim (Epic) | Muito alta | Paredes, pisos e props de herói |
| [Greanapple Interior Kit](https://greanapple.itch.io/interior-kit) | 20 peças semi-realistas, GLB/FBX, colisão, LOD | Royalty-free (sem revenda) | Não | Média (estilizada) | Kit coeso de sala/escritório; não é herói AAA |
| [Sketchfab CC0](https://sketchfab.com/tags/cc0) | Milhares de modelos | Varia por modelo | Sim | Muito variável | Portas/cofres específicos |
| [itch.io — horror 3D](https://itch.io/game-assets/free/tag-horror/tag-3d) | Kits de horror | Varia | Não | Variável | Kits de sala, props |
| [Kenney](https://kenney.nl/assets) | Kits low-poly | **CC0** | Não | Baixa | Só blockout/protótipo |
| [OpenGameArt](https://opengameart.org/) | Modelos, texturas, sons | Varia | Não | Variável | Buscar por modelo específico |

## Escolhas concretas por peça

### Cofre

- **tevy.dev — Double-Door Office Safe**: 1,5 × 0,79 × 1,04 m, 5.416 tris,
  portas separadas (`safe_door_left`, `safe_door_right`), PBR embutido, CC0.
  <https://tevy.dev/models/double-door-office-safe>
- **tevy.dev — Floor Drop Safe**: cofre de piso 0,64 m, 2.216 tris, porta com
  dobradiça, CC0. <https://tevy.dev/models/floor-drop-safe>
- **Grab3D — Office Safe**: 12.414 tris, kit Cozy Office, CC0; mais estilizado.
  <https://grab3d.com/kits/cozy-office/>
- Para close-up absoluto, procurar um scan de cofre no **Quixel Megascans**;
  se não houver, usar tevy + sujeira/riscos de ambientCG e luz dura.

### Portas

- **Vinish — Panel Door**: porta interna branca de 6 painéis, 0,9 × 2,1 m,
  maçaneta e dobradiças separadas; CC BY 4.0 (crédito).
  <https://vinish.dev/free-3d-models/doors>
- **Vinish — Steel Security Door**: a melhor opção para o corredor/arquivo,
  com painel, fechadura, escovinha e batente; CC BY 4.0.
- **Vinish — Fire Exit Doors**: porta dupla com push bar, vidro e placa de
  saída; ótima para a Saída. CC BY 4.0.
- **Vinish — Vault Door**: cofre redondo com roda e mostrador; CC BY 4.0.
- **tevy.dev — Steel Security Door**: 1,0 × 2,2 m, 3 LODs, CC0, download
  direto. <https://tevy.dev/models/steel-security-door>
- **tevy.dev — Interior Door Wall 2 m**: parede de 2 m + porta de 3 painéis
  que abre; CC0. <https://tevy.dev/models/interior-door-wall-2-m>
- **tevy.dev — Hotel Corridor Door Wall**: parede de corredor com porta;
  CC0. <https://tevy.dev/models/hotel-corridor-door-wall>
- **Sketchfab — Office Doors (Sousinho)**: duas portas de escritório
  desgastadas, PBR 4K, licença **CC BY**; boa para close-up de porta de
  escritório/arquivo. <https://sketchfab.com/3d-models/office-doors-6515d00b831b461695d01591a5b732fd>
- **Sketchfab — Office Door (Jérémy Faivre)**: porta + batente, download
  gratuito; conferir a licença na página.
  <https://sketchfab.com/3d-models/office-door-18c91651e575451bb5548c563554be82>

### Paredes, piso e teto

- **ambientCG** — `PaintedPlaster`, `Concrete`, `Plaster`, `WoodFloor`,
  `MetalPlates`, `Door001`/`Door002`; usar os mapas `Color`, `NormalGL`,
  `Roughness`, `AO`/`ARM`.
  <https://ambientcg.com/list?type=material>
- **Quixel Megascans** — superfícies escaneadas de concreto, gesso, azulejo,
  metal e madeira; ideal para close-up. <https://www.fab.com/sellers/Quixel%20Megascans>
- **tevy.dev — Yellow Office Maze Wall/Doorway**: paredes modulares CC0 de
  2,4 m; úteis como blockout ou labirinto liminal, mas não são hero assets.
- **Greanapple Interior Kit** — paredes modulares de gesso (lisa, vão, janela)
  em grid de 2 m, colisão e LOD; um kit coeso semi-realista para blockout ou
  cena secundária, não para close-up de herói.

### Móveis do Escritório

- **Poly Haven — Metal Office Desk**: mesa industrial de 2 m, 7K tris, CC0.
  <https://polyhaven.com/a/metal_office_desk>
- **Poly Haven — Wooden Bookshelf Worn**: estante de 2,1 m, 10K tris, CC0.
  <https://polyhaven.com/a/wooden_bookshelf_worn>
- **Poly Haven — Modern Wooden Cabinet**: aparador de madeira, CC0.
  <https://polyhaven.com/a/modern_wooden_cabinet>
- **Mint — Office Filing Cabinet**: 1,04 × 1,91 × 1,04 m, 19.260 tris,
  texturas PBR embutidas, CC0.
  <https://mint.gg/free-3d-models/office-filing-cabinet>
- **Greanapple Interior Kit** — mesa de escritório, cadeira, estante, abajur
  e tapete no mesmo estilo.

## O que evitar

- **Kenney/Grab3D low-poly** como herói: são CC0, mas com o nível de detalhe
  que você já reclamou (“Roblox”). Servem para testar layout, não para a
  versão final.
- **Sites “free 3D” sem licença clara** (Free3D, CGTrader free, TurboSquid
  free): quase sempre têm licença de uso pessoal, marca d'água ou restrição
  de redistribuição. Verificar o arquivo `LICENSE` antes de importar.
- **Assets de jogos instalados** (IMSCARED, Phasmophobia, RE, Control):
  ótimos como referência de áudio/ritmo, mas não copiar modelos/texturas.
- **Megascans de árvore/vegetação**: muitos são Unreal-only e não servem para
  exportar para Godot; checar o formato na listagem.

## Como importar no Godot 4

1. Baixe o **GLB** quando existir. Godot importa direto; para FBX use o
   importador nativo do 4.4+ ou converta no Blender.
2. Preserve a escala em metros. O corredor atual usa grid de 4 m, altura 3,1 m;
   as portas de 2,1–2,8 m precisam de ajuste de escala/encaixe.
3. Adicione colisão: `-colonly` no nome do nó (Godot lê na importação) ou um
   `StaticBody3D`/`BoxShape3D` no mesmo lugar.
4. Para portas, mantenha o pivô na dobradiça (`Door`/`door_leaf`) e gire no eixo
   Y. A interação continua sendo um `Area3D` na camada 4, como no projeto.
5. Normal maps: use `normal_gl` (OpenGL), não `normal_dx`; desmarque sRGB em
   normal/roughness.
6. Guarde os créditos CC BY em `CREDITS.md`. Para licenças “no resale”, não
   comite o zip bruto no repositório; mantenha em `assets_sourced/` local ou
   fora do Git.

## Próximo passo recomendado

- **Sem login e sem risco:** trocar primeiro as **texturas de parede/piso/teto**
  por ambientCG e os **móveis** por Poly Haven.
- **Portas/cofre:** usar tevy (CC0) para o primeiro passe; se a geometria não
  convencer no close, substituir a porta do Escritório pela **Panel Door** da
  Vinish (CC BY) e a Saída pela **Fire Exit Doors**.
- **Hero realism:** baixar Quixel Megascans na Fab (conta Epic) para as
  superfícies e um eventual cofre/porta escaneado. O acervo é grande e o
  Standard License permite uso em Godot.

Nenhum asset foi integrado ao jogo ainda, mas o **starter pack já foi baixado**
para `assets_sourced/`:

- `assets_sourced/tevy/` — cofre e portas CC0;
- `assets_sourced/vinish/` — quatro portas CC BY;
- `assets_sourced/polyhaven/` — mesa, estante e armário CC0;
- `CREDITS.md` e `assets_sourced/README.md` — licenças e instruções de importação.

O inventário completo de props, UI, fontes e prioridades está em
[`docs/ASSET-MANIFEST.md`](ASSET-MANIFEST.md). A direção de interface e os
links de referência estão em [`docs/GUI-REFERENCES.md`](GUI-REFERENCES.md).

