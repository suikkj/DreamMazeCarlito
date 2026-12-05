# PROMPT — CARLITO PASCOAL — FITA 01 — v1
## *Entre Monstros e Máquinas — As Fitas* · protagonista humano, primeira pessoa e corpo para reflexos

> **Status:** contrato de arte, corpo e animação. **Nada foi implementado, modelado ou extraído.** O jogo continua com o `player.gd` atual e a cápsula de colisão.
>
> **Escopo:** **somente o protagonista da Fita 01, Carlito Pascoal.** Ele é um **homem branco comum, de 34 anos**, humano, sem poderes. Não usar o rig do Drifter, a silhueta preta, os olhos vermelhos, a garra ou qualquer material do “Ele”.
>
> **Alvo:** `C:/Users/lucas/Documents/Projetos programação/DreamMazeCarlito`.

---

## 0. Canon vs. [PROPOSTA]

| Item | Fonte | Status |
|---|---|---|
| Nome: Carlito Pascoal; 34 anos; guia de expedição da T.U.R.; C-13 | `ROTEIRO-CAP1.md` §4.1 | **canon** |
| Ex-fotógrafo/documentarista/consertador de câmeras; ama câmeras, odeia aventura; olheiras; mãos de quem conserta; voz rouca de cigarro | §4.1 | **canon** |
| Frio/apatia depois das expedições; a “forma alegre” tenta voltar | §4.1 | **canon** |
| Entregou Jericó e Oribela (canon); Sunny Dantas é [PROPOSTA]; 45 dias por cabeça | §4.1 | **canon + [PROPOSTA]** |
| Primeira pessoa, câmera na mão, sem combate | §2/§6 | **canon** |
| Acordar no corredor, levantar a câmera e ligar o VHS | §6.1 | **canon** |
| Roupa, cabelo, barba, altura, peso, cor exata da pele | não está no canon | **[PROPOSTA]** |
| Forma alegre com 25–30 anos | `TECNICO-CAP1.md` (asset) | **[PROPOSTA]** |
| Uniforme/colete da T.U.R., mochila, rádio, bota | inferência de lore | **[PROPOSTA]** |

**Regra:** o prompt não transforma [PROPOSTA] em canon. Se o usuário aprovar a prancha, ela vira referência de produção; não reescrever o roteiro por causa dela.

---

## 1. Carlito — leitura do personagem

- **Idade:** 34. Não é atleta; carrega a câmera, fuma, dorme mal.
- **Corpo:** homem branco comum, 1,74–1,78 m [PROPOSTA], magro de ombros estreitos, postura ligeiramente curvada; mãos grandes de quem abre câmera, unhas curtas, manchas de graxa.
- **Rosto:** olheiras fundas, pele branca com subtom neutro (não “branca de papel”), barba por fazer [PROPOSTA], cabelo curto/médio despenteado [PROPOSTA], olhos castanhos [PROPOSTA]. Nada de beleza de herói; um rosto cansado que já foi simpático.
- **Expressão:** a forma fria é contida, olhar baixo, boca neutra; a forma alegre acende os olhos e gesticula. O mesmo ator, não dois modelos.
- **Voz:** rouca, rápida quando fala de câmeras, lenta quando fala de si; não é locução de herói. O áudio é separado; o modelo não leva voz.
- **Sem gore, sem cicatriz de monstro, sem marca sobrenatural.** O horror dele é moral, não visual.

---

## 2. Roupa [PROPOSTA]

- **Base:** camisa escura de manga comprida, calça de trabalho, botas gastas.
- **T.U.R.:** colete de campo ou jaqueta leve com faixa/ID `C-13`, bolsos, rádio no ombro, sem logo grande. Paleta: oliva escuro, cinza, preto; **nada de vermelho** (vermelho é da Voz/“Ele”).
- **Câmera:** filmadora antiga com alça no pescoço; bolsa pequena de fitas; sem arma.
- **Desgaste:** barro nos joelhos, poeira, suor, fita adesiva no equipamento. O figurino conta que ele está em expedição, não em desfile.
- **Silhueta:** humana, estreita, com a câmera como volume no peito/ombro. Não confundir com o cowboy.

---

## 3. Primeira pessoa — mãos e câmera

O jogo é bodycam/found footage: **o corpo inteiro quase nunca é visto**. O viewmodel é opcional e não deve virar um par de braços flutuando.

### 3.1 Estado atual

- `player.gd` já tem `camcorder` (câmera física), `_arms` e `_show_arms`.
- `assets_sourced/oga/fps_arms_viewmodel.glb` (CC0) é uma pose estática de antebraços/mãos; fica **oculta por padrão** e só aparece com `--showhands`; `--noarms` força off.
- `camcorder.position = (0.10, -0.22, -0.24)`, escala 0.46; a câmera não é uma segunda `Camera3D`.
- A câmera de visão está no `Head` (`camera.fov = 74`, `near = 0.04`, `far = 90`).

### 3.2 O que modelar

- **Mãos/antebraços** humanos, pele branca, mangas da T.U.R., **sem relógio nem aliança** [PROPOSTA], unhas curtas, nós dos dedos marcados.
- **Pose de descanso:** mão direita no corpo da câmera, esquerda apoiando a lente; sem dedos atravessando o prop.
- **Pose de interação:** a mão livre alcança maçaneta, gaveta, bilhete, keypad; a câmera continua na outra mão.
- **Sem viewmodel permanente:** o padrão continua bodycam sem braços; o viewmodel aparece em `wake`, `raise_camera`, `pick_up`, `read_note`, `press_button` e `open_door` se o usuário quiser. Caso contrário, manter `--showhands` como QA.

### 3.3 Clipes de mão

| Clipe | Uso | Duração [PROPOSTA] |
|---|---|---:|
| `hands_idle` | respiração, câmera baixa | loop 2 s |
| `raise_camera` | erguer até o rosto no prólogo | 1,2 s |
| `lower_camera` | abaixar para olhar a olho nu | 0,7 s |
| `clean_lens` | manga na lente, “Ainda funciona, velha.” | 1,4 s |
| `press_rec` | dedo no REC | 0,3 s |
| `press_button` | elevador/keypad | 0,5 s |
| `open_door` | maçaneta + empurrar | 0,9 s |
| `pick_up` | fita, bilhete, fusível | 0,8 s |
| `read_note` | segurar papel, virar | 1,5 s |
| `type_keypad` | dedos no teclado | 1,0 s |

**Sem T-pose:** os clipes começam e terminam em pose de descanso/interação, não em bind.

---

## 4. Acordar — canon

A sequência atual em `asfitas_main.gd` (`_start_corridor`, ~852–873):

1. `player.set_cinematic(true)`.
2. `player.set_wake_pose(0.45, -0.62)`.
3. Tween de `head.position.y` até **1.58** e `head.rotation.x` até 0 em **3,6 s**.
4. `set_wake_pose(1.58, 0.0)`; `set_cinematic(false)`.

O prompt deve **preservar essa API e o timing canon** (3–4 s), melhorando a leitura. **Os sub-tempos abaixo são [PROPOSTA]**, não timing de código:

- 0,0–0,6 s: tela preta; respiração; um olho abre.
- 0,6–1,4 s: mão direita procura o chão; a câmera está no chão, fora de quadro.
- 1,4–2,4 s: cotovelo, joelho, tronco; a mão livre procura apoio; a câmera continua no chão.
- 2,4–3,2 s: ele pega a câmera; a mão limpa a lente; o corpo da câmera entra no canto inferior direito.
- 3,2–3,6 s: ergue até o rosto; clique, whirr, VHS; `REC`.
- 3,6 s: controle devolvido; `camera_raised = true`; HUD liga.

**Não** fazer cutscene em terceira pessoa; o jogador **é** o Carlito. O corpo completo não aparece no acordar.

---

## 5. Corpo completo — só onde ele é visto

O corpo inteiro é necessário para:

1. **Reflexo/gravação** (vidro, poça, monitor, Crisálida).
2. **Crisálida:** o Carlito frio e a forma alegre (25–30) no mesmo rig.
3. **Sombra** e silhueta em contraluz, se o level design pedir.
4. **Câmera de terceira pessoa?** Não. O jogo não tem terceira pessoa no Cap. 1.

**Especificação [PROPOSTA]:**
- 1,74–1,78 m; 70–76 kg; proporção humana comum; nada de músculos de herói.
- 8–12k tris LOD0; 3–5k LOD1; ~1k LOD2; 4 bones de dedo por mão se o orçamento permitir.
- Rig humanoide padrão, compatível com Godot 4.7; **não** usar o rig do Drifter.
- Materiais PBR: pele, olhos, cabelo, tecido, couro, metal da câmera. 1K–2K; sem SSS caro.
- Duas formas: `carlito_cold` (34, olheiras, ombros caídos) e `carlito_warm` (25–30, postura aberta, olhos acesos); mesmo rig, materiais/pose diferentes.

**Animações de corpo:** `idle_cold`, `idle_warm`, `walk`, `run`, `crouch`, `rise_from_floor`, `look_at_camera`, `laugh_warm`, `still_cold`, `kneel_chrysalis`. Sem combate; sem morte gráfica.

---

## 6. Integração no Godot

- **Não** trocar `PlayerCharacter` por outro controller; preservar `set_wake_pose`, `set_cinematic`, `set_viewmodel_visible`, `enter_hide`, `exit_hide`.
- `camcorder` continua sendo o prop; não criar segunda câmera.
- `_arms` atual é fallback CC0; o novo viewmodel entra por `AssetLibrary`/GLB, com `--showhands` e `--noarms` mantidos.
- `camera.fov = 74`, `CAM_HEIGHT = 1.58`, `CAM_CROUCH_HEIGHT = 1.05` são a verdade do código; `TECNICO-CAP1.md` fala 1.62 — **medir no jogo**, não “corrigir” no escuro.
- `player.gd` ainda tem `_nv_light` (`NightVisionFill`, linhas 60 e 228–235) e o shader atual usa `pow(lum*2.9, 0.72)`. **A NV v3 não está no working tree/HEAD**; não assumir que o visual noturno está pronto. Isso é tarefa separada, não deste modelo.
- Flags de teste: `--tape01`, `--skip-intro`, `--showhands`, `--noarms`, `--chain`.

---

## 7. Pipeline de asset

1. Blender 5.0; corpo base humano (MakeHuman/CC0 ou modelagem própria), sem rig do Drifter.
2. Escala em metros; frente -Y Blender / -Z Godot; pés no chão.
3. Rig humanoide; pesos de ombro, cotovelo, quadril, joelho; dedos opcionais.
4. Texturas 1K/2K; pele branca comum, sem SSS pesado; olhos castanhos.
5. Exportar `carlito_body.glb` e `carlito_arms.glb` separados; LODs.
6. Guardar em `assets/models/carlito/`; se usar asset de terceiro, registrar licença em `CREDITS.md`.
7. **Mixamo:** só com licença verificada e mapeamento de bones; o padrão é autorar no rig próprio.
8. Nada da Valve; nada do VPK do “Ele”; nada de `assets_sourced/private/drifter_ele/`.

---

## 8. Aceite

- [ ] Carlito é humano comum, branco, 34; sem silhueta preta, olhos vermelhos, garra ou rig do vilão.
- [ ] Mãos em primeira pessoa sem clipping na câmera; `--showhands` funciona; `--noarms` funciona.
- [ ] Acordar em 3,6 s, com `set_wake_pose`/`set_cinematic` preservados; sem terceira pessoa.
- [ ] Corpo completo para reflexo/Crisálida; duas formas no mesmo rig.
- [ ] Nenhum T-pose no runtime; mãos começam/terminam em descanso.
- [ ] `--tape01 --skip-intro` e `--chain` passam.
- [ ] Capturas 1280/1920: mãos, acordar, reflexo, Crisálida.
- [ ] `.gitignore` cobre assets privados; nada commitado sem pedido.

---

## 9. Armadilhas

- **Não** usar o cowboy como base do Carlito. O usuário foi explícito: o modelo do inimigo não é o protagonista.
- **Não** pintar Carlito de preto chapado nem dar olhos vermelhos; isso é do “Ele”.
- **Não** mostrar braços o tempo todo: o jogo é bodycam; o viewmodel é exceção.
- **Não** trocar a altura da câmera nem o FOV sem medir; o código atual é 1.58/74.
- **Não** afirmar que a NV v3 está aplicada: o working tree tem o shader antigo e o `OmniLight3D`.
- **Não** usar `git add -A` antes de o `.gitignore` cobrir `assets_sourced/private/`.
- **Não** resolver o conflito “Oribela ‘Jericó’” aqui; é canon separado.

**Status:** apenas prompt. O próximo passo é a prancha de aparência (rosto, roupa, cabelo) antes de modelar; o corpo só é necessário para reflexo/Crisálida.
