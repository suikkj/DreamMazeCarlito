# MECÂNICAS — v2
## *Entre Monstros e Máquinas — As Fitas* · quatro mecânicas novas, todas `[PROPOSTA]`

> **Status:** proposta de design para o build do Capítulo 1. Nenhuma destas mecânicas substitui puzzle, combate ou progressão; todas são opcionais para terminar a Fita 01. O usuário ainda precisa aprovar a lista. O que já existe (bateria da câmera, NV, agachar, correr, `RayCast3D` de interação, sala que troca por `Game`) continua como está e não conta como “nova”. **Esconderijo não existe na build atual**: o `HideSpot` é trabalho novo e é pré-requisito da mecânica de respiração.

**Regra:** cada mecânica precisa de (1) entrada, (2) feedback visual/sonoro, (3) custo, (4) reação do “Ele”, (5) laço com um puzzle ou documento, (6) tutorial sem texto de tutorial. Se não tiver os seis, não entra.

### Controles e bateria (uma única tabela)

| Tecla | Ação |
|---|---|
| `WASD` | mover |
| `Shift` | correr |
| `Ctrl` | agachar |
| `C` | prender a respiração (em `HideSpot`) |
| `E` / `Enter` | interagir |
| `F` | visão noturna |
| `M` | mapa |
| `Q` | microfone direcional |
| `R` | rebobinar |
| `RMB` + `scroll` | zoom/foco |

| Consumo | Taxa |
|---|---|
| NV ligada | 0,62%/s |
| Zoom/foco | 0,80%/s |
| Microfone | 1,20%/s |
| Rebobinar | 2,00%/s |
| Limite combinado | 2,60%/s (não soma além disso) |
| Recarga idle | 0,055%/s |
| Bateria inicial | 100% |
| Pilha encontrada | +35% |
| NV desliga sozinha | <0,5% |
| Zoom/mic/rewind exigem | >5% / >8% / >10% |

A bateria é o único recurso; não há stamina, vida ou “sanidade”. Os números acima substituem qualquer outro valor nos docs antigos.

---

## 1. Foco manual da câmera

**O que é:** a filmadora tem zoom e foco manuais. O jogador aproxima a imagem para ler microtexto em paredes, etiquetas, recibos e fotografias que a olho nu são ilegíveis.

| Item | Valor |
|---|---|
| Entrada | `RMB` mantém o zoom; `scroll` ajusta o foco; `RMB` solta volta |
| Zoom | 1,0× → 2,5× (máx. 3,0× com upgrade) |
| Foco | anel de 0–100; fora de foco = blur; dentro = nitidez |
| Custo | +0,80% de bateria/s; o limite combinado de 2,60%/s governa NV + zoom |
| Feedback | HUD mostra `ZOOM 2.0×` e um anel de foco no canto; som de motor; respiração mais alta |
| “Ele” | o zoom reduz o FOV e o cone de visão; o “Ele” pode se aproximar pelas laterais |
| Puzzles | recibo do Escritório, etiqueta da caixa 13, ficha C-11; EC-01/EC-05 são bônus |
| Falha | sem bateria, o zoom morre; não bloqueia; o jogador pode voltar depois |
| Tutorial | o primeiro recibo do Escritório tem letra miúda; a missão “LEIA O RECIBO” sugere `RMB` |

**Aceite:** a 1280×720, o texto de 8 px do recibo fica legível a 2,5×; a 1920×1080, idem; o blur não causa náusea; soltar `RMB` retorna em 150 ms.

---

## 2. Microfone direcional

**O que é:** a câmera tem um microfone shotgun. Segurar `Q` amplifica o som à frente; o HUD mostra um waveform e a direção; vozes e passos atravessam paredes finas.

| Item | Valor |
|---|---|
| Entrada | `Q` hold; `scroll` estreita/alarga o cone (30°–90°) |
| Alcance | 18 m no cone estreito; 8 m no largo |
| Custo | +1,20% de bateria/s; o “Ele” ouve o amplificador a 12 m |
| Feedback | waveform no canto inferior; chiado; legendas de som (“passos”, “voz”, “metal”) |
| “Ele” | se o jogador usa o microfone perto dele, ele vira a cabeça e investiga; não é ataque imediato |
| Puzzles | corredor da Enfermaria, voz atrás da parede do Arquivo, primeira aparição; EC-03 é bônus |
| Falha | o cone largo capta mais ruído e o “Ele” ouve mais longe; não bloqueia |
| Tutorial | o primeiro corredor tem um som de metal; o HUD sugere `Q` uma vez |

**Aceite:** o waveform reage em <100 ms; o som do “Ele” fica direcional; usar `Q` não pausa o jogo; a 720p o waveform é legível; o custo de bateria é visível.

---

## 3. Prender a respiração

**O que é:** em armários, embaixo de mesas e atrás de cortinas, o jogador pode segurar a respiração para não ser ouvido. O medidor é a própria respiração, não uma barra de stamina.

| Item | Valor |
|---|---|
| Entrada | `E` entra/sai do `HideSpot`; `C` hold segura a respiração (não usar `Ctrl`: já é agachar) |
| Duração | 4,0 s; depois o jogador solta com um gasp |
| Custo | o gasp gera ruído de 8 m; o “Ele” investiga |
| Feedback | vinheta fecha, som de coração, a tela pulsa; o HUD não mostra barra |
| “Ele” | sem respiração, a audição dele cai 70%; com gasp, sobe 100% por 3 s |
| Puzzles | a primeira perseguição dos Achados; a Enfermaria; a Sala de Máquinas |
| Falha | se o “Ele” já viu o jogador, prender a respiração não o faz desistir; é preciso sair |
| Fallback | se M0-AI atrasar, use stinger scripted e um passo de som; a mecânica continua válida |
| Tutorial | o primeiro armário tem um adesivo “SILÊNCIO”; o prompt mostra `[C] PRENDER A RESPIRAÇÃO` |

**Aceite:** o tempo de 4 s é consistente; o gasp é audível; o “Ele” reage ao gasp; a tela não fica preta; acessibilidade permite aumentar para 6 s.

---

## 4. Rebobinar a fita

**O que é:** a filmadora permite rebobinar os últimos 8 s da gravação. O jogador pode rever um movimento, um vulto ou uma frase que não entendeu; a fita é a prova. Quando o “Ele” pega o jogador, o jogo rebobina automaticamente em vez de mostrar “game over”.

| Item | Valor |
|---|---|
| Entrada | `R` hold por 0,8 s para rebobinar; `R` solta volta ao presente |
| Janela | 8 s; a imagem fica em preto e branco, com tracking e chiado |
| Custo | +2,00% de bateria/s; o “Ele” ouve o motor a 10 m |
| Feedback | timecode volta; o HUD mostra `REW`; o áudio reverte; o vulto pode ser visto |
| “Ele” | durante o rewind, o mundo continua; o “Ele” se move; não é pausa segura |
| Puzzles | primeira aparição, mão no corredor, captura; EC-02/EC-04 são bônus |
| Captura | ao ser pego: estática, rewind de 3 s, volta ao checkpoint; **sem contador de mortes** |
| Tutorial | depois da primeira aparição scriptada, o HUD sugere `R` uma vez |

**Aceite:** o rewind não altera posição, flags ou inventário; o som reverso é sincronizado; o “Ele” continua se movendo; a captura volta ao checkpoint sem tela de morte; o save não registra “deaths”.

---

## 5. O que fica de fora

- Combate, arma, barra de vida, esquiva, “parry”.
- Inventário em grid, crafting, árvore de skills.
- Sanidade como barra; o medo é diegético.
- Novos puzzles que dependam de uma mecânica nova; as mecânicas revelam pistas, não bloqueiam.
- Qualquer mecânica que obrigue o jogador a ficar parado em um menu durante a perseguição.

---

## 6. Ordem de implementação

1. **Foco manual** — é o que mais melhora a leitura do mundo e o feedback da câmera.
2. **Rebobinar** — resolve o “game over” e dá identidade à fita.
3. **Prender a respiração** — depende de M0-AI (`HideSpot` + `ThreatDirector`); se a IA atrasar, fallback scripted por sala.
4. **Microfone** — é o mais caro em áudio; só depois que a trilha e os sons 3D estiverem estáveis.

Cada uma entra atrás de flag de configuração (`settings.mechanic_focus`, etc.) para poder ser desligada em teste; nenhuma altera o save de progresso.

---

## 7. Critérios de aceite globais

- Nenhuma mecânica impede terminar a Fita 01; todas são opcionais.
- Nenhuma introduz combate ou “game over” tradicional.
- Todas têm prompt de tecla, som e feedback visual; nenhuma depende de texto de tutorial.
- Todas funcionam em 1280×720, 1920×1080 e 2560×1080.
- Todas podem ser desligadas em `CONFIGURAÇÕES > ACESSIBILIDADE` sem quebrar puzzle.
- A bateria continua sendo o recurso comum; nenhuma mecânica cria uma segunda moeda.
- O “Ele” reage a todas; nenhuma é “grátis”.
