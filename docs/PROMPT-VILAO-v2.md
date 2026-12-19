# PROMPT — O VILÃO “ELE” (C-01) — v2 — **OBSOLETO**
> **OBSOLETO:** use `PROMPT-VILAO-v4.md`. O v2 ainda tratava olhos ciano e “sorriso só de perto” como decisões abertas; o v4 fecha o cowboy inteiro como silhueta preta com apenas olhos vermelhos.
## *Entre Monstros e Máquinas — As Fitas* · silhueta, mod do usuário, rig e presença

> **Este documento substitui `PROMPT-VILAO-v1.md`.** O v1 foi escrito antes de o mod ser localizado e contém três erros: pedia os arquivos, mandava ignorar o Drifter e tratava o `ele.glb` como cápsula. O mod está em `C:\Users\lucas\Downloads\Drifter Ele\`; o `ele.glb` do projeto é um modelo low-poly separado, e o visual de runtime ainda é uma cápsula.
>
> **Para quem executa:** Blender + Godot 4.7.2. Este é um contrato de arte e integração; nada aqui foi importado ou verificado no engine.
>
> **Alvo:** `C:/Users/lucas/Documents/Projetos programação/DreamMazeCarlito`.

---

## 0. Fonte de verdade — o mod do usuário

| Arquivo | Tamanho/estrutura | Uso |
|---|---|---|
| `Downloads/Drifter Ele/Ele Skin/drifter.glb` | 5,0 MB; **327 nodes**, 1 mesh skinned, 1 skin, **1 animação** (`respawn_countdown_idle`), 7 materiais, bones de arma | Base visual do “Ele”; modelo do Drifter de Deadlock, repintado pelo usuário |
| `Downloads/Drifter Ele/Ele Skin/drifter_physics.glb` | 721 KB | Colisão/física; inspecionar antes de usar |
| `Downloads/Drifter Ele/drifter.vmdl` | 124 KB | Fonte Source 2; não importa direto no Godot |
| `Downloads/Drifter Ele/ele_theme.py` | script | Tema aplicado às texturas: casaco quase preto, pele fria, **olhos ciano** |
| `Downloads/Drifter Ele/build_ele_skin.py` | script | Pipeline VPK/Deadlock; não é pipeline Godot |
| `Commission_-_Ele-removebg-preview*.png` | PNGs | Referência de arte (rosto/sorriso/mão) |

**Direitos e privacidade:** o modelo é do Deadlock (Valve) com texturas repintadas pelo usuário. O usuário autorizou uso privado, sem monetização. O build é privado; não redistribuir, não publicar o GLB nem as texturas, não commitar em repositório público. Guardar em `assets_sourced/private/drifter_ele/` e registrar a origem em `CREDITS.md` local. O repositório do jogo não deve receber o asset da Valve.

**O que já existe no projeto:** `assets/models/ele.glb` (205 KB) é um low-poly procedural do `tools/build_ele.py` com chapéu, rig e cinco animações (`idle`, `walk`, `hunt`, `attack`, `listen`). O `menu_backdrop.gd` já instancia esse GLB. O `ElePresence` em runtime ainda cria uma cápsula + dois olhos; é isso que precisa ser trocado. Não confundir os dois modelos.

---

## 1. Interpretação de “faça apenas a silhueta”

O alvo é **silhouette-first**, não um retrato e não um boneco sem rosto. A leitura a 15 m deve ser: chapéu/aba, gola alta, ombros largos, casaco longo, mão esquerda grande. O rosto do mod (sorriso, dentes, olhos) existe, mas fica **na sombra**, como detalhe de leitura próxima; a silhueta não depende dele. A cena da Crisálida usa o mesmo corpo com o rosto do Carlito mais velho; o modelo não deve ter um rosto fixo de monstro.

**Decisão pendente:** a imagem de referência tem olhos **vermelhos**; `ele_theme.py` aplica olhos **ciano** (`EYE_GLOW_MUL = [0.6, 1.5, 1.9]`). O prompt assume **vermelho da imagem** até o usuário confirmar. Não trocar para ciano silenciosamente. O sorriso/dentes também é uma decisão: manter o sorriso do mod, mas só emissivo/visível a curta distância; se o usuário quiser “sem rosto”, remover boca/dentes e deixar apenas os olhos.

---

## 2. Design — o que deve sobreviver

| Elemento | Regra |
|---|---|
| Silhueta | 2,25–2,40 m; cabeça pequena; ombros 0,92–1,05 m; casaco até a canela |
| Chapéu | aba larga e assimétrica (imagem `Ele2`); se o mod original tiver boné, manter o boné e ajustar o resto |
| Gola | alta, pontuda, esconde o pescoço |
| Casaco | pesado, quase preto; forro vermelho só quando a luz entra; sem brilho de super-herói |
| Mão | esquerda 0,32–0,40 m, dedos longos, garras pretas; segunda leitura depois do chapéu |
| Olhos | dois pontos emissivos; vermelho (default) ou ciano (se o usuário confirmar); não são lanterna |
| Rosto | sombra; sorriso/dentes só de perto; não modelar poros/pele detalhada |
| Paleta | preto carvão, cinza sujo, vermelho sangue; nada de neon verde |
| Textura | usar as texturas repintadas do mod; não invocar pintura nova sem o usuário |

**Teste de silhueta:** preencher de preto puro; a 15 m, chapéu, gola, ombros, caimento e mão devem ser reconhecíveis. Testar em NV (só olhos), contraluz e fundo claro/escuro.

---

## 3. Do GLB de 327 nodes ao asset de jogo

O `drifter.glb` é um rig completo de herói de Deadlock, com bones de arma e uma única animação. Não é um asset pronto para o Godot.

1. **Importar** no Blender 5.0; verificar escala (o Deadlock usa escala de herói; medir em metros) e frente (-Y no Blender / -Z no Godot).
2. **Remover** bones de arma (`weaponPivot`, `weapon`, `weaponHand_*`, `muzzle_fx`, etc.) e qualquer malha de arma; preservar a hierarquia da coluna, braços, mãos, pernas e casaco.
3. **Decimar** o mesh skinned para **8.000–12.000 tris** no LOD0, 3–5k no LOD1 e 1k no LOD2. Aplicar o modificador com preservação de pesos; conferir deformação nos ombros, cotovelos e casaco. Não decimar até perder a silhueta.
4. **Materiais:** manter os 7 slots do mod (head, hair, upper_body, eyes, teeth, lower_body, coat); trocar só o material dos olhos para emissivo. Não usar o `.vmdl` Source 2 no Godot.
5. **Animações:** o GLB tem só `respawn_countdown_idle`. Autorar/retargetar `idle`, `walk`, `hunt`, `listen`, `attack` (nomes existentes no `build_ele.py` e no `ElePresence`). Sem root motion; 24 fps; loops de 1–2 s. Se não houver rig compatível, autorar no Blender, não fingir que a animação veio do mod.
6. **Colisão:** capsule 0,38 m de raio, 1,9 m de altura; o casaco não é colisão. `ElePresence` continua movendo o nó em linha reta; não trocar a IA.
7. **Exportar** `ele_game.glb` para `assets/models/` (ou `assets_sourced/private/` se o asset da Valve não puder ir para o build). O `ele.glb` procedural atual pode ficar como fallback.

**Não** usar o GLB de 5 MB com 327 nodes em runtime. Não manter bones de arma. Não copiar o rig do Drifter para outro personagem sem revisar pesos.

---

## 4. Integração no Godot

- `scripts/asfitas/ele_presence.gd`: `_build_visual()` deve instanciar o GLB e obter `AnimationPlayer`; manter `_eyes` como fallback.
- Mapear `State` → animação: `DORMANT` = idle/olhos apagados; `STALK` = walk; `CHASE` = hunt; `RETREAT` = walk; `listen` em pausa de escuta.
- `menu_backdrop.gd` já usa `ele.glb`; conferir se a silhueta do menu é a mesma do jogo.
- `asfitas_main.gd` instancia `ElePresence`; não mudar a API nem os sinais de `ThreatDirector`.
- Não colocar voz no GLB; voz é áudio separado.
- Testes: `--loc=corredor --devlight`, `--loc=achados`, `--chain`, NV, silhueta preta, colisão com parede, Crisálida.

---

## 5. Prompt de concept/model sheet

**Positivo:** “tall gaunt humanoid, wide-brimmed battered hat, high pointed collar, long heavy near-black coat with deep red lining, broad angular shoulders, long arms, oversized left hand with black claws, two small emissive red eyes, face in shadow, faint sharp-toothed grin only at close range, analog horror, silhouette-first, 2.35 m, orthographic front/side/back model sheet, neutral A-pose, private fan project”.

**Negativo:** “Drifter, Deadlock logo, copy of Valve asset, detailed skin pores, cartoon, anime, neon green, glowing green, superhero, clean fashion, symmetric doll, high-poly, text, UI”.

**Prancha:** três vistas + silhueta preta + close dos olhos/mão. A prancha é para modelagem; não é screenshot do jogo.

---

## 6. Aceite

- [ ] Silhueta preta legível a 15 m; chapéu, gola, ombros e mão reconhecíveis.
- [ ] Modelo do mod preservado; 8–12k tris LOD0; bones de arma removidos; 5 animações.
- [ ] Olhos vermelhos (ou ciano, se confirmado); sorriso só de perto; sem rosto de retrato.
- [ ] `ElePresence` troca cápsula pelo GLB sem mudar API; `--chain` passa.
- [ ] `menu_backdrop` e Crisálida funcionam.
- [ ] Nenhum asset da Valve no repositório público; créditos locais.
- [ ] Capturas frente/lado/costas, NV, menu e Crisálida.

**Pendências para o usuário:** (1) olhos vermelhos ou ciano? (2) sorriso/dentes ou apenas olhos? (3) autoriza o GLB da Valve apenas em `assets_sourced/private/` e build privado? (4) o mod original usa boné ou chapéu largo?
