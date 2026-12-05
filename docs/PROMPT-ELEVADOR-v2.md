# PROMPT — ELEVADOR: CABINE, PORTAS E ANIMAÇÃO — v2
## *Entre Monstros e Máquinas — As Fitas* · especificação de arte e animação

> **Status:** **somente prompt.** Nada será alterado no `world_builder.gd`, no `asfitas_main.gd` ou na cena por enquanto. O v1 era um contrato de implementação; este v2 é a especificação detalhada da cabine e das portas, com a descida marcada como fase futura.
>
> **Substitui `PROMPT-ELEVADOR-v1.md`.**
>
> **Alvo:** `C:/Users/lucas/Documents/Projetos programação/DreamMazeCarlito`.

---

## 0. O que existe hoje (diagnóstico)

- `_elevator()` em `scripts/asfitas/world_builder.gd` (~linha 506) constrói a cabine atrás das portas com `box(..., false)`: fundo, laterais, teto e piso **sem colisão**.
- `elevator_doors.glb` (Vinish, CC BY 4.0) tem **5 nodes**: `Frame`, `Button_Up`, `Button_Down`, `Door_L`, `Door_R`; **nenhuma animação**.
- `Door_L` e `Door_R` têm a mesma translação `[0, 0.0165, -0.04]`; o movimento é feito por `Tween` de `position:x` em ±0,54 m por 1,15 s em `open_elevator()`.
- `take_map()` abre as portas, espera, faz fade e `_load_location("labirinto")`; `freight_elevator()` chama `goto_location("quarto")` direto. Não há descida real.
- A captura `shots/elevator_v3/` mostra as portas fechadas no frame final. **Isso não prova que o tween falhou**: o enquadramento `elevator_near` pode estar dentro/colado no vão. A próxima etapa é capturar de fora e ler as posições, não “consertar no escuro”.

---

## 1. Cabine — dimensões e composição

Unidade: metro. O vão da parede tem 2,50 m; a cabine pode recuar sem sair do nicho.

| Item | Valor |
|---|---|
| Largura interna | 2,24 m |
| Profundidade interna | **1,60 m** (não 0,86 m) |
| Altura interna | 2,40 m |
| Piso | chapa de aço xadrez, 0,06 m; soleira na altura do corredor |
| Fundo | painel de aço escovado, 2,24×2,40 m, com placa de inspeção |
| Laterais | painéis de aço escovado; corrimão a 1,02 m; faixa de proteção a 0,35 m |
| Teto | painel removível; luminária central 0,56×0,10 m, luz quente 2.700 K |
| Portas | duas folhas de 1,02×2,16 m; vão livre 1,10–1,20 m quando abertas |
| Painel interno | à direita, 0,22×0,42 m; botões `3`, `2`, `1`, `ABRIR`, `FECHAR`, `ALARME` |
| Indicador | acima da porta, display vermelho de 7 segmentos com seta ▲/▼ e andar |
| Materiais | aço escovado, pintura martelada, borracha, latão envelhecido; sem plástico limpo |
| Desgaste | riscos verticais, marcas de mão, poeira nos cantos, parafusos oxidados |
| Luz | uma lâmpada principal; uma luz de emergência vermelha fraca; sem omni global |
| Som | motor distante, cabo, relé, ventoinha, chiado elétrico |

**Composição:** a cabine deve parecer **usada e claustrofóbica**, não um elevador de shopping. O jogador precisa ver o fundo e o teto ao entrar; a câmera não pode atravessar o fundo.

**Colisão (fase de implementação, não agora):** piso, fundo, laterais e teto precisam de `StaticBody3D`/`AnimatableBody3D` na layer 1. As portas fechadas bloqueiam; abertas liberam. `box(..., false)` só para detalhe sem volume.

---

## 2. Portas — animação de abrir e fechar

As portas são duas folhas independentes. Não animar o `Frame`; não mover a parede de pedra. O movimento é horizontal, com uma pequena folga vertical.

### 2.1 Abrir

| Tempo | Evento |
|---:|---|
| 0,00 s | relé clica; luz do botão acende; campainha curta |
| 0,08 s | folhas destravam; 2–3 px de recuo |
| 0,10–0,95 s | `Door_L` vai de x=0 a x=−0,54; `Door_R` de 0 a +0,54; `TRANS_SINE`, `EASE_IN_OUT` |
| 0,55 s | pequeno judder de 0,015 m por 0,06 s (trilho gasto) |
| 1,10 s | folhas param; vão livre 1,10–1,20 m; luz da cabine acende |
| 1,20 s | som de fim de curso; porta fica aberta até o input |

Duração alvo: **1,10–1,20 s**. Não usar 0,3 s (parece automática demais) nem 3 s (quebra o ritmo).

### 2.2 Fechar

| Tempo | Evento |
|---:|---|
| 0,00 s | aviso sonoro curto; luz do botão pisca |
| 0,10–0,80 s | `Door_L` de −0,54 a 0; `Door_R` de +0,54 a 0; `TRANS_SINE`, `EASE_IN_OUT` |
| 0,62 s | as folhas quase se tocam; pequeno atraso de 0,04 s |
| 0,82 s | contato; trava; som de metal |
| 0,90 s | luz interna estabiliza; indicador muda para ▼ |

Duração alvo: **0,80–0,90 s**. Se o jogador estiver no vão, a porta **não fecha** (sensor/Area3D); ela reabre. Nunca prender o jogador.

### 2.3 Nós e colisão

- `Door_L` e `Door_R` são `Node3D` do GLB; animar `position.x` local.
- Adicionar a cada folha um `AnimatableBody3D` + `CollisionShape3D` (Box 1,02×2,16×0,07), layer 1, mask 0, como filho. A colisão acompanha o tween.
- Não deixar um `StaticBody` fixo no vão central.
- Se as folhas não se moverem visualmente, **medir** `position` em runtime antes de trocar o asset. O GLB não tem animação; o tween é a única fonte.
- Não usar `AnimationPlayer` em CSG; se optar por `AnimationPlayer`, ele anima os nós das portas, não a geometria CSG.

### 2.4 Sons

- Abrir: relé + campainha + trilho + fim de curso.
- Fechar: aviso + trilho + contato + trava.
- Não usar o mesmo som para abrir e fechar; o jogador precisa reconhecer o estado sem olhar.
- Volume: -10 a -14 dB; não competir com a voz.

### 2.5 Indicador

- Display acima da porta: `▲ 3` quando aberto/chamado; `▼` quando descendo; `—` quando parado.
- Fonte 7 segmentos; brilho baixo; não é HUD.
- O display não deve ser o único feedback: portas + som + luz.

---

## 3. Descida — fase futura (não implementar agora)

A descida continua sendo um requisito do jogo, mas **não faz parte deste prompt de cabine/portas**. Quando for autorizada:

- fechar portas (0,8 s), travar input, mover `CabRoot` + jogador por 2,5–3,0 m em 2,4 s;
- câmera shake 0,03–0,05 m a 8–12 Hz; luz pisca 2–3 vezes; motor/cabo;
- fade e `_load_location("labirinto")` ou `("quarto")`;
- fallback para o comportamento atual se o reparent falhar;
- testar `--chain` e colisão.

Não misturar a implementação da descida com a arte/animação das portas. Primeiro a cabine e as portas; depois a viagem.

---

## 4. IDs e integração (quando autorizado)

Preservar:
- `elevator` — área ampla das portas;
- `elevator_panel` — painel externo;
- `freight` — elevador de carga.

Não renomear sem atualizar o `match` em `asfitas_main.gd`. O `elevator_dead()` continua sendo a recusa antes das válvulas; não confundir com a cabine.

---

## 5. Aceite visual (capturas, sem código)

- [ ] Portas fechadas: duas folhas alinhadas, fresta central fina, sem vão preto.
- [ ] Portas abertas: vão de 1,10–1,20 m; interior visível (fundo, piso, teto, corrimão, luz).
- [ ] Frame intermediário: uma folha mais avançada que a outra, sem atravessar o batente.
- [ ] Cabine de fora: proporção 2,24×1,60×2,40; não parece um nicho raso.
- [ ] Colisão: jogador não atravessa fundo/laterais/piso; portas fechadas bloqueiam.
- [ ] Abrir/fechar: 1,1 s/0,85 s; som e luz sincronizados; sem prender o jogador.
- [ ] 1280×720 e 1920×1080; sem clipping de câmera.
- [ ] Nenhum asset da Valve; o elevador da Vinish é CC BY 4.0 e precisa de crédito.

**Status:** apenas prompt. Nenhuma linha do elevador foi alterada. O próximo passo é o usuário autorizar a fase de implementação depois de a arte/animação ser aprovada.
