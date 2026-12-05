# PROMPT — ANIMAÇÃO DO VILÃO “ELE” — v1
## *Entre Monstros e Máquinas — As Fitas* · levantar, andar e mãos que interagem

> **Status:** contrato de animação. **Nada foi implementado, extraído ou animado.** O v4 (`PROMPT-VILAO-v4.md`) manda na aparência: cowboy inteiro em **silhueta preta**, apenas **olhos vermelhos**. Este documento manda no movimento.
>
> **Escopo:** estas animações são **somente do “Ele” (C-01)**. O protagonista é um **humano comum, branco**, com rig e materiais humanos; não reutilizar o rig do Drifter, a garra, a silhueta preta ou os olhos vermelhos no jogador, Carlito, Eris, Kali ou Oribela.
>
> **Números de duração, ângulo, blend e frames são [PROPOSTA] de autoria**, não canon. Ajustar ao rig e ao resultado em jogo; não tratar como especificação fechada.
>
> **Alvo:** `C:/Users/lucas/Documents/Projetos programação/DreamMazeCarlito`.

---

## 0. Premissa

- O VPK `cowboy_drifter_fixed_dir.vpk` tem 24 entradas: 1 `vmdl_c`, 3 `vmat_c`, 18 `vtex_c`, 2 `vsnd_c`. **Nenhum arquivo de animação explícito na listagem**, mas o `.vmdl_c` pode embutir clipes. Inventariar antes de afirmar que falta.
- O rig será o do cowboy extraído por SourceIO/Source2Viewer. **Os nomes dos bones só são conhecidos depois da extração.** Até lá, usar nomes de função: pelve, coluna, peito, pescoço, cabeça, clavícula, braço, antebraço, mão humana, lado da garra, coxa, canela, pé, aba do chapéu, caudas do casaco.
- O sentido da garra **não foi confirmado** (na imagem ela aparece à esquerda da tela; pode ser o braço direito do personagem). Usar **“lado da garra”** e **“lado humano”**; só fixar esquerda/direita depois do turnaround.
- A silhueta é chapada e preta: **não há rosto, textura ou brilho para ajudar a ler peso**. A atuação vem do contorno, da pausa e da assimetria. Revisar sempre em preto sobre fundo claro.
- O VPK e o rig são da Valve + mod privado. Guardar em `assets_sourced/private/`, cobrir no `.gitignore`, não redistribuir.

---

## 1. Regras globais

1. **24 fps**; clipes exportados como Actions separadas no glTF.
2. **Sem root motion.** O `ElePresence` move o nó; a animação não desloca o root.
3. **Pés plantados** no contato; medir deslizamento.
4. **Nenhum clipe de runtime começa/termina em T/A-pose.** A bind pose pode ser T/A para modelagem; o frame 0 exportado é a pose do clipe.
5. **Loop sem pop:** o último frame não é uma duplicata congelada do primeiro; o loop fecha na pose de contato.
6. **Peso e atitude:** a garra tem massa; o lado humano compensa. Passos ligeiramente desiguais (claudicação sutil) dão estranheza sem parecer bug.
7. **Blend:** `walk ↔ idle` 0,15–0,25 s; `walk → hunt` 0,2 s; `rise → idle` 0,3 s.
8. **Áudio por marker**, não por timer: passos, arrasto de garra, estalo de junta e respiração em `AnimationPlayer` method tracks.
9. **Nada de dano gráfico.** O jogo não tem combate; a “captura” é checkpoint.

---

## 2. Catálogo de clipes

### 2.1 `rise` — levantar (one-shot, 3–5 s)
Alvo: Crisálida e primeiro avistamento.

1. 0,0–0,8 s: deitado/agachado, imóvel; a garra treme uma vez.
2. 0,8–1,6 s: a mão humana encontra o chão; o ombro sobe antes do tronco.
3. 1,6–2,8 s: coluna sobe em segmentos; a cabeça é a última; o chapéu escorrega e é ajustado.
4. 2,8–3,6 s: joelhos destravam com um estalo; a garra arrasta o peso.
5. 3,6–4,2 s: primeiro passo cambaleante; blend para `idle`.
- **Não** fazer um levantar heroico e fluido. É lento e errado, como articulações deslocadas.
- O último frame já é `idle` (não T/A).

### 2.2 `idle` — parado (loop, 2 s)
- Respiração mínima; cabeça inclinada 4–6°; garra pendendo.
- Um dedo da garra pulsa uma vez por ciclo; o lado humano fica imóvel.
- O chapéu não balança; a aba é rígida.

### 2.3 `walk` — andar (loop, 32–40 frames)
- Contato → down → passing → up → contato oposto.
- Pelve 2–3 cm; ombros contra-rotacionam; caudas do casaco atrasam 2–4 frames.
- Garra balança com massa; braço humano compensa; passos ligeiramente desiguais.
- Sem root motion; pés plantados.
- Mapear `STALK` e `RETREAT` para `walk`; `CHASE` para `hunt`.

### 2.4 `hunt` — perseguir (loop, 24–28 frames)
- Corrida curta e inclinada; tronco à frente; garra baixa, quase arrastando.
- Se for cortada por escopo, usar `walk` acelerada (1,3×) e registrar a decisão.

### 2.5 `listen` — escutar (loop, 4–6 s)
- Parado; cabeça gira em passos discretos, 15–20° por vez; o chapéu vira antes do corpo.
- Uma pausa longa no meio; a garra fecha devagar.
- Toca quando o jogador está escondido/próximo.

### 2.6 `attack` / `grab` — captura (one-shot, 0,8–1,2 s)
- A garra avança e fecha; o corpo humano recua.
- **Sem hitbox, sem dano, sem sangue e sem membro arrancado.** O clipe é um gesto de captura; o corte para checkpoint/fade é do jogo.
- Termina em `idle` ou `hunt`; não em T.

### 2.7 `turn_in_place` — virar (one-shot, 0,6–0,9 s)
- 90° e 180°; pivô no pé de apoio; o tronco lidera, a cabeça segue.
- Evita o corpo girando rígido quando o `ElePresence` muda de direção.

### 2.8 Transições
`rise → idle`, `idle → walk`, `walk → idle`, `walk → hunt`, `hunt → idle`, `attack → idle`. Blends de 0,15–0,3 s.

---

## 3. Mãos e interação

**Regra:** a **mão humana** faz o gesto fino; o **lado da garra** faz força, pressão e violência. A garra é grande demais para dedos normais; não prometer que o IK resolve maçaneta sem uma pose própria.

### 3.1 Clipes de interação

| Clipe | Uso | Mão |
|---|---|---|
| `reach_door` | aproximar da maçaneta | humana |
| `push_door` | empurrar porta pesada | garra espalmada |
| `open_door` | girar maçaneta/puxar | humana |
| `touch_wall` | dedos arrastando na pedra | humana |
| `grab_object` | fita, bilhete, laptop | humana |
| `drop_object` | soltar no chão/mesa | humana |
| `press_button` | elevador, painel, keypad | indicador humano ou ponta da garra |
| `close_lid` | fechar o laptop | humana |
| `adjust_hat` | ajeitar o chapéu | humana |
| `drag_claw` | arrastar a garra no chão/parede | garra |
| `look_at_camera` | cabeça gira devagar para a lente | — |

### 3.2 IK no Godot

- Um `Marker3D` por interagível (`door_*`, `elevator_panel`, `laptop`, `drawer`, `keypad`, `note_*`).
- A animação autora o **pré e o pós** do gesto; o IK leva a mão ao marker e volta.
- Usar `SkeletonIK3D` ou o `SkeletonModifier3D` moderno — **verificar o que existe no 4.7.2** antes de codar.
- Limitar ângulos, suavizar alvo e desligar o IK no fim; sem vibração.
- A garra pode precisar de um “dedo guia” ou de uma pose dedicada; não usar o mesmo rig de mão para tudo.
- O `Marker3D` não substitui o `Area3D` de interação; os IDs (`elevator`, `drawer`, `keypad`, etc.) continuam sendo a verdade.

### 3.3 Sincronia com o elevador

- `press_button` toca no botão no mesmo frame em que `open_elevator()` começa.
- A mão sai do botão antes de a porta abrir; a garra não atravessa a folha.
- O clipe de `open_door` não é usado no elevador; o elevador é botão + porta automática.
- Alinhar com `PROMPT-ELEVADOR-v2.md` (abrir 1,1 s; fechar 0,85 s).

---

## 4. Integração no Godot

- `AnimationTree` com máquina de estados; não trocar a API pública do `ElePresence`.
- Mapeamento: `DORMANT` = `idle`/`rise`; `STALK` = `walk`; `CHASE` = `hunt`; `RETREAT` = `walk`; captura = `attack`.
- `AnimationPlayer` com method tracks para passos, garra, respiração e botão.
- Fallback: se o GLB falhar, cápsula + olhos atuais; não quebrar `ThreatDirector`.
- Não usar `AnimationPlayer` para mover o root; o nó é movido pelo `ElePresence`.
- Testar `--loc=corredor --devlight`, `--openlift`, `--chain`.

---

## 5. Pipeline de autoria

1. Extrair o VPK; abrir `drifter.vmdl_c` no SourceIO/Source2Viewer.
2. Listar bones e clipes embutidos; se houver walk/idle, usar como referência, **não como prova de qualidade**.
3. Remover armas, munição e bones não usados.
4. Decimar 8–12k tris LOD0; 3–5k LOD1; ~1k LOD2; preservar pesos de ombro, cotovelo, quadril, joelho e caudas.
5. Autorar as Actions no rig; exportar glTF com animações separadas.
6. No Godot: conferir loops, root imóvel, pés plantados, materiais pretos e olhos emissivos.
7. Capturar contact sheet de cada clipe em frames 0/25/50/75%.

**Mixamo/retarget:** só com licença e prova de mapeamento de bones. O padrão é autorar no próprio rig. Não afirmar que a walk “veio do mod” sem inventário.

---

## 6. Aceite verificável

- [ ] `rise` 3–5 s, começa deitado/agachado, termina em `idle`, sem salto.
- [ ] `walk` 32–40f/24fps, loop, pés plantados, sem T/A-pose, sem root motion.
- [ ] `idle`, `listen`, `hunt`, `attack`, `turn_in_place` com blends.
- [ ] Contact sheet em silhueta preta sobre fundo claro; contorno legível.
- [ ] Medir deslizamento de pé no `walk`; corrigir.
- [ ] `press_button` sincronizado com `open_elevator`; `open_door` com porta.
- [ ] `--loc=corredor --devlight` mostra `rise → walk`; `--chain` passa.
- [ ] Nenhum asset da Valve no git; `.gitignore` cobre `assets_sourced/private/`.

---

## 7. Armadilhas

- **Silhueta preta esconde erro interno, mas amplifica contorno.** Revisar sempre em preto.
- **Garra grande** cruza pesos com o casaco; IK sozinho não resolve maçaneta.
- **IK de perna/garra vibra**; limitar e suavizar.
- **Sentido da garra** não confirmado; não fixar esquerda/direita antes do turnaround.
- **VPK pode não ter clipes**; inventariar antes de prometer.
- **SourceIO no Blender 5.0** não testado; pode exigir Source2Viewer/VRF.
- **Não** usar `git add -A` antes de o `.gitignore` cobrir o asset privado.

**Status:** apenas prompt. O próximo passo de menor risco é extrair o VPK, listar bones/clipes e gerar o turnaround em silhueta — isso resolve garra, walk e mapeamento do rig de uma vez.
