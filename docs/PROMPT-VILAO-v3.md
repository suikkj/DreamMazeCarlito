# PROMPT — O VILÃO “ELE” (C-01) — v3 — **OBSOLETO**
> **OBSOLETO:** use `PROMPT-VILAO-v4.md`. O v3 ainda pedia sorriso/dentes e tratava o chapéu como pendência; o v4 fecha o cowboy inteiro como silhueta preta com apenas olhos vermelhos.
## *Entre Monstros e Máquinas — As Fitas* · silhueta com sorriso, olhos vermelhos e walk próprio

> **Substitui `PROMPT-VILAO-v2.md`.** O v2 ainda tratava olhos ciano e “sorriso só de perto” como decisões abertas. O usuário decidiu: **olhos vermelhos**, **silhueta com sorriso**, **modelo do Drifter como base** e **animação de andar de verdade, sem T-pose**.
>
> **Status:** contrato de arte e animação. Nada foi implementado no Godot. O runtime atual de `ElePresence` ainda é uma cápsula; o `ele.glb` do projeto é outro modelo (low-poly procedural), e o `drifter.glb` do mod está em `Downloads/Drifter Ele/`, fora do build.

---

## 0. Decisões fechadas

| Item | Decisão |
|---|---|
| Olhos | **Vermelhos**, emissivos, pequenos; sem ciano |
| Rosto | **Silhueta com sorriso**: boca/teeth aparecem; não é “sem rosto” nem retrato |
| Sorriso | Leitura a 3–6 m; em silhueta, a linha de dentes é uma faixa pálida/emissiva; não depende de pele ou olhos para existir |
| Base | `drifter.glb` repintado pelo usuário; asset privado, sem redistribuição |
| Animação | **Walk autorada no rig**, 24 fps, sem root motion; o GLB só tem `respawn_countdown_idle`, então não existe walk pronta |
| T-pose | Permitida só como bind/modelagem; **proibida** como frame de gameplay. O clipe `walk` não pode começar/terminar em T/A-pose |
| Chapéu | As duas imagens divergem (boné na concept, aba larga na silhueta). O chapéu do **mod** vence; não escolher no escuro. A prancha usa o chapéu do mod e declara qual é |

---

## 1. Fonte e direitos

- `Downloads/Drifter Ele/Ele Skin/drifter.glb`: 5,0 MB, **327 nodes**, 1 mesh skinned, 1 skin, **1 animação** (`respawn_countdown_idle`), 7 materiais, bones de arma. É um rig de herói de Deadlock, não um asset pronto.
- `drifter_physics.glb`: 721 KB; conferir colisão antes de usar.
- `drifter.vmdl`: Source 2; não importa no Godot.
- `ele_theme.py`: tema do mod (casaco quase preto, pele fria, olhos ciano). **O ciano não é mais a decisão do jogo**; use-o só como referência de material, se quiser. O jogo usa vermelho.
- `Commission_-_Ele-removebg-preview*.png`: referência de arte; o sorriso/mão vêm daí.

**Privacidade:** modelo da Valve + texturas repintadas pelo usuário. Uso privado autorizado; não publicar GLB/texturas, não commitar em repo público, não redistribuir build. Guardar em `assets_sourced/private/drifter_ele/` e registrar em `CREDITS.md` local. **Antes de qualquer `git add -A`, adicionar `assets_sourced/private/` e `*.glb` do mod ao `.gitignore`; o GLB da Valve não pode entrar no repositório.**

**Não confundir:** `assets/models/ele.glb` (205 KB) é o low-poly procedural do `build_ele.py`, com `idle/walk/hunt/attack/listen`; `menu_backdrop.gd` usa esse. O `ElePresence` de runtime cria cápsula + olhos. O alvo é substituir a cápsula pelo GLB do mod e manter o fallback procedural.

---

## 2. Silhueta com sorriso

O alvo não é um rosto detalhado. É uma **mancha preta** com:
- chapéu de aba (do mod) e copa irregular;
- gola alta e pontuda;
- ombros largos e casaco longo;
- mão esquerda grande com garras;
- dois olhos vermelhos pequenos;
- **sorriso**: uma faixa horizontal de dentes pálidos, levemente emissiva, dentro da sombra. Em 15 m, o sorriso pode desaparecer; a 3–6 m, ele é a assinatura. A silhueta continua legível sem ele.

**Materiais do sorriso:** `Ele_Teeth` com albedo pálido (0,72, 0,68, 0,56), emission baixa (0,35–0,5) e roughness 0,6. Não iluminar a boca com luz própria forte; o brilho é de dentes, não de lanterna. A boca é uma linha escura; os dentes são a única leitura clara. Não modelar lábios, gengiva ou língua em detalhe.

**Teste:** render de silhueta preta com a faixa de dentes; render frontal com rim light vermelho; NV (só olhos e dentes). O sorriso não pode virar um “sorriso de desenho animado” branco demais; é uma sombra que sorri.

---

## 3. Do Drifter ao “Ele” jogável

1. **Importar** `drifter.glb` no Blender 5.0; conferir escala em metros e frente (-Y Blender / -Z Godot).
2. **Remover** bones/armas: `weaponPivot`, `weapon`, `weaponHand_*`, `muzzle_fx` e malhas de arma. Preservar coluna, braços, mãos, pernas, pés e casaco.
3. **Decimar** para 8.000–12.000 tris no LOD0; 3–5k LOD1; 1k LOD2. Preservar pesos; conferir ombros, cotovelos e cauda do casaco.
4. **Materiais:** manter os 7 slots; olhos vermelhos emissivos; dentes pálidos; casaco quase preto; forro vermelho. Não reescrever as texturas do usuário sem pedir.
5. **Rig:** o esqueleto do Drifter serve; não reutilizar o rig para outro personagem sem revisar pesos. Não exportar 327 nodes para o runtime.
6. **Exportar** `ele_drifter.glb` para `assets_sourced/private/drifter_ele/` (ou `assets/models/` só se o asset da Valve não for redistribuído). O `ele.glb` procedural fica como fallback.

**Chapéu:** **não verificado.** O `drifter.glb` tem 327 nodes e um único mesh (`drifter.vmdl_c.coat`); não há node chamado hat/cap. O chapéu pode estar na malha ou nas texturas. Renderizar no Blender e declarar antes de modelar; as duas imagens divergem (boné vs aba larga). Não “corrigir” no escuro.

---

## 4. Walk — o requisito principal

O `drifter.glb` **não tem walk**. O único clipe é `respawn_countdown_idle`. Portanto:

- **Autorar** no Blender, no esqueleto do Drifter, um ciclo de caminhada de **32–40 frames a 24 fps** (1,33–1,66 s). 
- Contato → down → passing → up → contato oposto; pelvis sobe/desce 2–3 cm; ombros contra-rotacionam; braços balançam; cauda do casaco atrasa 2–4 frames.
- **Sem root motion**; o `ElePresence` move o nó. Pés não podem deslizar: a planta do pé fica presa no contato.
- O clipe começa e termina em contato, não em T/A-pose. O frame 0 do **runtime** é walk, não bind.
- Loop sem pop: frame final = frame 0 (pose), sem duplicar o keyframe de forma que congele.
- Exportar `walk` como ação separada no GLB; manter `idle`, `hunt`, `listen`, `attack`.
- `AnimationPlayer` no Godot: `walk` em loop; `AnimationTree`/state mapping; `DORMANT` = idle, `STALK` = walk, `CHASE` = hunt, `RETREAT` = walk.
- Se o rig tiver bones de arma, a walk não pode animá-los; remova-os antes.

**Não** usar Mixamo/retarget sem antes provar o mapeamento de bones e a licença. O caminho padrão é autoria no próprio rig. **Não** dizer que a walk “veio do mod”; ela foi autorada.

**Aceite da walk:**
- [ ] Frame 0 e meio da passada renderizados; nenhum é T/A-pose.
- [ ] Loop de 32–40 frames a 24 fps; sem pop.
- [ ] Pé de contato sem deslizar; pelvis e ombros com contra-movimento.
- [ ] `walk` tocando no Godot via `AnimationPlayer`; `--loc=corredor --devlight` mostra o ciclo.
- [ ] Captura em 1280/1920 e uma silhueta preta em movimento.
- [ ] `--chain` não quebra.

---

## 5. Integração no Godot

- `ElePresence._build_visual()`: instanciar o GLB; obter `AnimationPlayer`; manter a cápsula/olhos como fallback se o GLB falhar.
- Não mudar `State`, `speed_stalk`, `speed_chase`, sinais de `ThreatDirector` nem a API pública.
- `menu_backdrop.gd` pode continuar com o GLB procedural ou usar o do mod; decidir por qualidade, não por pressa.
- Crisálida: mesmo corpo, rosto do Carlito mais velho; o sorriso do “Ele” não é o rosto fixo da Crisálida.
- Áudio: voz separada; o GLB não leva voz.

---

## 6. Prompt de concept/model sheet

**Positivo:** “tall gaunt humanoid, wide-brimmed battered hat (or flat cap if that is the mod), high pointed collar, long near-black coat with deep red lining, broad angular shoulders, long arms, oversized left hand with black claws, two small emissive red eyes, pale emissive tooth strip in a dark smile, silhouette-first, analog horror, 2.35 m, orthographic front/side/back model sheet, neutral A-pose for modeling, private fan project”.

**Negativo:** “cyan eyes, neon green, glowing green, detailed face, skin pores, cartoon grin, anime, Drifter logo, Deadlock logo, copy of Valve asset, text, UI, high-poly, symmetric doll”.

**Prancha:** três vistas + silhueta preta + close do sorriso/olhos/mão + uma pose de walk (não T). A prancha é para modelagem; não é screenshot.

---

## 7. Aceite geral

- [ ] Olhos vermelhos; sorriso visível a 3–6 m; silhueta legível a 15 m.
- [ ] GLB do mod decimado, sem bones de arma, 5 animações, walk autorada.
- [ ] `ElePresence` troca cápsula pelo GLB sem mudar API; `--chain` passa.
- [ ] Nenhum asset da Valve no repo público; créditos locais.
- [ ] Capturas: frente, lado, costas, NV, walk frame 0/meio, menu, Crisálida.
- [ ] Nada disso foi implementado ainda.

**Única pendência de arte:** qual chapéu o mod usa de fato (boné ou aba larga). Abrir o GLB e declarar; não adivinhar.
