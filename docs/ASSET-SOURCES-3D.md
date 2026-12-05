# Fontes 3D avaliadas para “As Fitas”

Avaliação feita em dezembro/2026 para o Capítulo 1. O critério não é “tem modelo
grátis”, é **o modelo sustenta um close de horror found footage sem parecer
low-poly de protótipo**.

## Veredito rápido

| Fonte | Licença | Compatível com Godot | Serve para As Fitas? | Uso recomendado |
|---|---|---|---|---|
| **Kenney** (`kenney.nl`) | CC0 | GLB/GLTF, OBJ, FBX | **Não para hero assets.** Kit modular low-poly, estilo limpo e infantil. | Blocagem de layout, protótipos, colisão, placeholders. |
| **Kay Lousberg / KayKit** (`kaylousberg.itch.io`) | Varia por pack; muitos gratuitos | GLB/FBX | **Não para realismo.** Estilo estilizado, proporções cartunescas. | Props de teste, personagens stylized, não o corredor. |
| **Mixamo** (`mixamo.com`) | Adobe; uso no jogo permitido, sem redistribuir personagem isolado | FBX (converter para GLB) | **Parcial.** Excelente para corpo/armaduras/animações; não resolve cenário. | Base para corpo/braços animados, se o viewmodel voltar. Exige conta Adobe. |
| **itch.io — tag 3D** | Variável por pack | GLB/FBX/OBJ | **Depende do pack.** Tem coisa muito boa e muito protótipo; não dá para tratar como um único fornecedor. | Procurar packs específicos de portas, arquivo, industrial; checar licença individual. |
| **Free3D** | Variável; muitos modelos não comerciais | OBJ/FBX, às vezes sem PBR | **Evitar como fonte automática.** Qualidade e licença inconsistentes; muitos sem normal/roughness. | Só com página e licença conferidas; nunca em lote. |
| **Poly Pizza** (`poly.pizza`) | CC BY 3.0 (maioria) | GLB | **Não para close realista.** Arquivo do Google Poly, low-poly, ótimo para leitura à distância. | Props secundários, silhuetas, blocagem. Atribuição obrigatória. |
| **Hakan Bacon — Hedges and Fences** | Ver página do pack | GLB/FBX | **Não.** É cerca/vegetação externa; não tem relação com o interior brutalista. | Nada no Capítulo 1. |

## O que foi usado de verdade nesta rodada

- **Vinish — Elevator Doors** (CC BY 4.0): portas de aço, moldura de mármore,
  botoeira e display. É o primeiro asset de porta que aguenta um close no
  corredor. Foi escurecido e teve a rugosidade ajustada no Godot para não
  estourar sob a luz fria. Crédito em `CREDITS.md`.
- **ambientCG — 2K PBR**: Concrete034, PaintedPlaster017, WoodFloor051,
  MetalPlates006 e Tiles074. Color + NormalGL + Roughness (+ Metalness quando
  existe). As texturas antigas de 512 px foram trocadas por 2K.
- **Poly Haven** e **tevy.dev**: já estavam no projeto; continuam sendo a base
  de props e portas internas.
- **OpenGameArt — FPS Arms (para, CC0)**: foi baixado e testado, mas a pose
  estática não fecha uma pegada de filmadora. O viewmodel foi desligado por
  padrão; em found footage a câmera é o ponto de vista, então mãos flutuando
  são pior que ausência de mãos. `--showhands` existe só para inspeção.

## O que eu não usaria

### Kenney, KayKit e Poly Pizza para o corredor
São ótimos para fazer o jogo rodar, mas o estilo é declaradamente low-poly. O
corredor precisa de concreto manchado, juntas, metal escovado e escala humana;
um caixote estilizado no meio disso quebra a direção de arte. Use esses packs
para **blocagem** e depois substitua os hero assets.

### Free3D em lote
Muitos modelos são conversões antigas sem PBR, com licença “free” que não
permite uso comercial. Baixar 20 portas e descobrir depois que três não podem
ser usadas é retrabalho. Se for usar, escolha **uma** referência, leia a licença
e refaça a topologia/materiais.

### Mixamo como solução de mãos
O Mixamo resolve **corpo e animação**, não a pegada. Para segurar uma filmadora
de verdade seria preciso importar um personagem, posar os dedos, criar um
attach na mão direita e outro apoio na esquerda. É um trabalho de rig, não um
download. Se o viewmodel voltar, o caminho é uma mão riggada + IK de duas mãos,
não um GLB estático.

## Fontes melhores para o próximo passo

1. **Poly Haven** — HDRIs, materiais PBR e props realistas; CC0. Já é a base do
   projeto.
2. **ambientCG** — biblioteca enorme de materiais PBR; CC0; use 2K ou 4K nos
   hero surfaces.
3. **Vinish.dev** — portas, elevadores e painéis de arquitetura com licença
   CC BY 4.0; ideal para portas que precisam de close.
4. **tevy.dev** — portas, paredes e módulos de interiores CC0.
5. **Mint.gg** — props realistas CC0 (inclusive eletrônicos e personagens
   estáticos); bom para objetos de cena, não para viewmodel animado.
6. **Sketchfab** — filtre por CC0/CC BY e “downloadable”; verifique o autor e
   o license antes de baixar. Bom para scans de objetos específicos.
7. **Fab / Quixel** — biblioteca AAA; verifique o preço/licença por asset; não
   é uma fonte CC0 irrestrita.
8. **Mixamo** — só para animações/corpo, com conta Adobe.

## Regra para este projeto

- **Hero assets** (elevador, porta de close, parede do corredor, mão): asset
  dedicado com PBR e licença clara, ou geometria própria com material 2K.
- **Props de leitura média**: Poly Haven/tevy/Mint.
- **Blocagem e silhueta**: Kenney/Poly Pizza, substituir antes de mostrar.
- Toda fonte nova entra em `CREDITS.md` com autor, URL, licença e alterações.
