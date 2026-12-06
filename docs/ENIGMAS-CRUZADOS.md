# ENIGMAS CRUZADOS — 6 enigmas entre o site e *As Fitas*
> **Lote 2:** os seis novos (EC-07…EC-12) estão em `ENIGMAS-CRUZADOS-v3.md`; este arquivo permanece como lote 1.

**O que é:** seis enigmas opcionais que ligam o site de enigmas do RAM ao jogo *Entre Monstros e Máquinas — As Fitas*. A **pergunta** fica no site; a **resposta** só existe dentro do jogo. O site não guarda a resposta em texto: guarda o digest, como os outros 36 pacotes.

**Base:** os três últimos enigmas de cada setor dos seus arquivos:

| Setor | Últimos três | Mecânicas que eu reusei |
|---|---|---|
| 01 — Mensagens Perdidas | RAM-006 (Protocolo), RAM-004 (Disco de Vinil), RAM-002 (Esse som…) | imagem em grid, espectrograma, morse |
| 02 — Fantasma do Profano | RAM-011 (Química), RAM-012 (Droste), RAM-010 (Sintonia) | número atômico −13, metadados/zip, sintonia de antena |
| 03 — Antigas Gravações | RAM-015 (Adivinhe Fora), RAM-016 (Ponto Risco), RAM-017 (Desbloqueando) | imagem embaralhada, morse invertido, sequência de 8 minigames |

**Regra:** nenhum dos seis bloqueia a Fita 01. Eles são a camada **Arquivo Cruzado** — para quem termina o capítulo e quer continuar ouvindo o arquivo. O site pergunta; o jogo responde; o site recompensa com um texto do Kali.

---

## 1. Mapa dos seis

| EC | Título | Pergunta no site | Resposta no jogo | Onde, no jogo | Minigame? |
|---|---|---|---|---|---|
| EC-01 | A foto que não foi revelada | Quem está no centro da foto — e qual é a ficha? | `JERICÓ C-11` | “Quarto?”, estúdio/darkroom | sim: ampliador |
| EC-02 | O áudio que não era pra ser ouvido | O que o espectrograma revela? | `ELE ESTÁ ATRÁS DE VOCÊ` | Arquivo, tocador + laptop | sim: espectrograma |
| EC-03 | O rádio que não devia pegar | Qual é o código e quantos dias ele comprou? | `4513 135` | Sala de Máquinas, rádio | sim: sintonia + morse invertido |
| EC-04 | A fórmula do caos | Quais são os três números e a palavra? | `33 21 29 CAOS` | Enfermaria, armário de remédios | não: aritmética + tabela |
| EC-05 | O arquivo que não abre | Qual é a frase da última foto? | `ISSO É UM PURGATÓRIO` | Escritório, laptop | sim: gerenciador de arquivos |
| EC-06 | As oito travas | Qual é a frase final do terminal? | `TENHAM CORAGEM CÓSMICA` | Arquivo, terminal | sim: 8 minigames |

---

## 2. Os seis enigmas

### EC-01 — A foto que não foi revelada

**Pergunta no site:**

> Tem uma foto na fita do Carlito que ele não mostra. Ele fala dela e a câmera corta. Achei o negativo no escritório do Linus, mas não consigo revelar daqui. A luz vermelha do estúdio ainda funciona. Vai lá. Revela. Depois me diz quem está no centro e qual é a ficha. Não é pra mim... é pra ela.

**Campo:** “Quem está no centro da foto — e qual é a ficha?”

**Resposta no jogo:** `JERICÓ C-11`

**Onde, no jogo:** no “Quarto?”, depois da bancada de revelação. O jogador encontra o envelope `NEGATIVO — JERICÓ` no armário do Escritório (ou na caixa 13, se você quiser amarrar ao recibo). No darkroom, ele coloca o negativo no ampliador.

**Minigame — `DarkroomFocus`:**
- Três controles: **foco**, **exposição** e **tempo**.
- O foco é o único que revela o rosto; a exposição errada queima; o tempo errado lava.
- Quando o foco chega ao ponto, a foto revela **Jericó no centro, com a câmera na mão**; o verso tem `JERICÓ — C-11`.
- Sem lockout; é um puzzle de paciência, não de punição. O jogador pode tentar quantas vezes quiser.

**Pistas (site):**
1. O negativo está no armário do Escritório; a bancada de revelação fica no “Quarto?”, atrás da parede de câmeras.
2. O ampliador tem três controles. O foco é o que decide se o rosto aparece; a exposição só decide se ele queima.
3. O verso da foto tem um nome e uma ficha. Os dois juntos são a resposta.

**Recompensa (site):**

> Jericó. C-11. O homem que consertou a câmera. O Carlito escolheu ele. A foto é a última antes. Eu já vi essa foto em algum lugar. Não sei se foi no arquivo ou num sonho. A Oribela tá sorrindo. O Jericó tá com a câmera. O Carlito tá atrás, sem olhar pra lente. É a última vez que os três estão no mesmo quadro. Eu queria que fosse mentira. Acho que não é.

**Por que não é brute force:** a resposta tem nome + ficha; o site não mostra nenhum dos dois. O jogador precisa revelar a foto e ler o verso.

---

### EC-02 — O áudio que não era pra ser ouvido

**Pergunta no site:**

> Tem um rolo no Arquivo que o Carlito gravou sem querer. Quando eu escuto, só tem chiado. Mas o chiado tem uma sombra. Se você colocar no espectrograma do laptop, a sombra vira letra. Eu não consegui terminar de ler. Me diz o que tá escrito. Acho que eu não quero ler sozinho.

**Campo:** “O que o espectrograma revela?”

**Resposta no jogo:** `ELE ESTÁ ATRÁS DE VOCÊ`

**Onde, no jogo:** no Arquivo Morto, no tocador de fitas, etiqueta `ARQUIVO-03`. O jogador leva o rolo ao laptop do Escritório (ou usa o analisador do Arquivo, se você preferir manter tudo na mesma sala).

**Minigame — `Spectrogram`:**
- O laptop tem um aplicativo de espectrograma (o mesmo que o Linus usava para analisar as fitas).
- O jogador ajusta **janela** e **resolução**; o chiado vira uma imagem com a frase em letras.
- A frase aparece em uma faixa horizontal; o jogador pode aumentar o zoom.
- Sem lockout; a dificuldade é achar a configuração certa.

**Pistas (site):**
1. O rolo está no tocador de fitas do Arquivo, etiqueta `ARQUIVO-03`.
2. O laptop do Linus tem um aplicativo de espectrograma; aumente a janela e a resolução.
3. A frase tem quatro palavras; a última é `VOCÊ`.

**Recompensa (site):**

> Eu li. “Ele está atrás de você.” Eu não sei se é o Carlito falando com a Oribela ou o contrário. O chiado tem uma respiração. Eu pausei. A respiração continuou. Desliguei o laptop. Acho que ele não gostou. A tela ficou com uma sombra por uns segundos. Não era o reflexo. Eu não olhei pra trás. Dessa vez eu não olhei.

**Por que não é brute force:** a frase tem quatro palavras e não aparece no site; o áudio do site é só chiado (ou nem existe).

---

### EC-03 — O rádio que não devia pegar

**Pergunta no site:**

> O rádio da Sala de Máquinas pega uma estação que não existe. O sinal é fraco e vem invertido. Tem um código de quatro dígitos e um número de dias. O Carlito anotou os dois antes de desligar. Se você sintonizar, vê. Me diz o código e os dias. Eu preciso saber quanto tempo ele comprou.

**Campo:** “Qual é o código e quantos dias ele comprou?”

**Resposta no jogo:** `4513 135`

**Onde, no jogo:** na Sala de Máquinas, no rádio do painel, depois de a energia voltar. O jogador sintoniza a frequência **131.3** e ouve o morse invertido.

**Minigame — `RadioTune`:**
- Um dial analógico; o jogador gira até a frequência; o sinal fica mais limpo perto de 131.3.
- O morse vem invertido: ponto vira traço, traço vira ponto. O jogador tem a tabela de morse no Escritório (ou no cartão do rádio).
- Decodificado, o áudio diz: `45 13 135`.
- O código é `45` (dias) + `13` (ficha C-13); os dias são `45 × 3 = 135`.
- Errar a frequência = estática; não há punição; o sinal volta.

**Pistas (site):**
1. A frequência está entre 130 e 132; o ponteiro fino importa.
2. O morse vem invertido: ponto vira traço, traço vira ponto.
3. O código é o pagamento: dias por cabeça e a ficha do guia.

**Recompensa (site):**

> 45-13. 45 dias, C-13. O código é o Carlito. Os 135 dias são o preço de três pessoas. Ele comprou três meses de vida com três nomes. Eu queria dizer que ele foi vítima. Não sei se foi. Acho que ele escolheu. É isso que me fode. A pior parte não é o que o “Ele” fez; é o que o Carlito aceitou fazer pra continuar.

**Por que não é brute force:** a resposta tem código + total; o site não diz a ficha, o total nem o número de pessoas. O jogador precisa ouvir o rádio e fazer a conta.

---

### EC-04 — A fórmula do caos

**Pergunta no site:**

> Achei três frascos na Enfermaria. Os rótulos estão errados. O Linus tinha mania de esconder coisa em número atômico. Tira 13 de cada um e lê os símbolos. Se você acertar, a palavra é o que sobrou daqui. Eu já sei qual é. Só quero ver se você chega lá.

**Campo:** “Quais são os três números e a palavra?”

**Resposta no jogo:** `33 21 29 CAOS`

**Onde, no jogo:** na Enfermaria, no armário de remédios atrás do biombo. Três frascos com etiquetas `33`, `21`, `29`; uma tabela periódica na parede do posto.

**Minigame?** Não. É aritmética + leitura de tabela:
- `33 − 13 = 20` → **Ca** (Cálcio)
- `21 − 13 = 8` → **O** (Oxigênio)
- `29 − 13 = 16` → **S** (Enxofre)
- `Ca O S` → `CAOS`

O jogador pode examinar os frascos e a tabela; a câmera dá zoom. Não há cronômetro.

**Pistas (site):**
1. Os frascos estão no armário de remédios da Enfermaria, atrás do biombo.
2. Os frascos têm três números; a tabela periódica está na parede do posto.
3. Subtraia 13 e leia os símbolos; a tabela dá os nomes.

**Recompensa (site):**

> CaOS. Era isso que o Linus queria preservar. Não a pessoa. O caos. A crisálida não guarda o que a pessoa tem de bom; guarda o que ela tem de imprevisível. Agora eu entendo por que a Glados sorria. Ela não estava vendendo salvação. Estava vendendo uma cópia do caos com o rosto de alguém. E o Carlito comprou. Três vezes.

**Por que não é brute force:** a resposta tem três números + palavra; o site não mostra os números. A palavra tem quatro letras, mas o jogador precisa dos três números para o site aceitar.

---

### EC-05 — O arquivo que não abre

**Pergunta no site:**

> Tem uma foto no laptop do Linus que não abre. Eu tentei renomear pra .zip e deu certo. Dentro tem cinco fotos. Cada uma tem uma frase nos metadados. A última é a que importa. Me diz a última. Eu preciso saber se ele sabia onde estava.

**Campo:** “Qual é a frase da última foto?”

**Resposta no jogo:** `ISSO É UM PURGATÓRIO`

**Onde, no jogo:** no laptop do Linus, no Escritório, arquivo `camera_04.jpg`. O jogador usa “abrir como arquivo” no gerenciador (ou renomeia para `.zip`).

**Minigame — `FileArchive`:**
- O gerenciador de arquivos do laptop tem uma opção escondida: “Abrir como arquivo”.
- Dentro, cinco fotos `01.jpg` a `05.jpg`.
- Cada foto tem um metadado `Comment`:
  1. `ELE ESTÁ MORTO.`
  2. `ELE SEMPRE ESTEVE MORTO.`
  3. `ERA TUDO MENTIRA.`
  4. `AQUI NÃO É UM SONHO.`
  5. `ISSO É UM PURGATÓRIO.`
- A última é a resposta. O jogador pode ler os metadados no inspetor de arquivos.

**Pistas (site):**
1. A foto está no desktop do laptop do Linus, `camera_04.jpg`.
2. Renomeie para `.zip` ou use “abrir como arquivo” no gerenciador.
3. As cinco fotos estão em ordem de nome; a última é `05.jpg`; os metadados estão em `Comment`.

**Recompensa (site):**

> Purgatório. Ele sabia. O Carlito sabia. A Oribela não. O Jericó descobriu no fim. Eu não sei o que é pior: entrar sem saber ou descobrir com a câmera na mão. A última foto é a que ele não mostrou pra ninguém. Acho que ele tentou me avisar. Acho que eu não quis ouvir. Agora eu tô aqui, com a porra do laptop e a fita que não acaba. E ele ainda quer que eu assista.

**Por que não é brute force:** a frase é longa e está na quinta foto; o site não mostra os metadados.

---

### EC-06 — As oito travas

**Pergunta no site:**

> Tem um terminal no Arquivo com oito travas. Eu já abri quatro. Depois disso, a tela começou a escrever sozinha. Não é um código. É uma frase. Se você terminar, me diz a frase. Eu quero saber o que o Linus deixou pra quem chegasse depois.

**Campo:** “Qual é a frase final do terminal?”

**Resposta no jogo:** `TENHAM CORAGEM CÓSMICA` (aceitar também `CORAGEM CÓSMICA`)

**Onde, no jogo:** no fundo do Arquivo Morto, atrás do projetor de microfilme. Um terminal antigo com oito travas.

**Minigame — `EightLocks`:**
Oito minigames em sequência, cada um com uma trava. Se o jogador falhar, a trava atual reinicia; as anteriores ficam abertas (checkpoint por trava).

1. **Firewall** — bloquear pacotes do “Ele” sem bloquear o próprio sinal.
2. **Sintonia** — repetir a sintonia do rádio, agora com 6×6 e limite de 8 repetições.
3. **Porta lógica** — acertar a combinação de AND/OR/NOT do painel.
4. **Pilha de pacotes** — ordenar as fitas por data e por horário.
5. **Interferência** — limpar o VHS até a imagem ficar legível.
6. **CRC** — encontrar o checksum que fecha o arquivo.
7. **Compilador cego** — escrever a linha de código que o terminal espera, sem ver o resultado.
8. **Handshake triplo** — sincronizar três sinais (elevador, rádio, câmera) no mesmo pulso.

No fim, o terminal imprime:

```
TENHAM CORAGEM CÓSMICA.
NÃO SEJAM O PIETRO DA HISTÓRIA.
```

**Pistas (site):**
1. O terminal está no fundo do Arquivo, atrás do projetor de microfilme.
2. As oito travas são os oito minigames; não há atalho, mas há ordem.
3. A frase é a última linha do diário de Jericó.

**Recompensa (site):**

> Tenham coragem cósmica. Não sejam o Pietro da história. Eu não sei quem é Pietro. O Jericó sabia. O Carlito não. A frase fica no terminal. Se você terminou as oito travas, você já sabe o que ela custa. Agora sai do Arquivo e vai ver a Oribela. Ela ainda está esperando. E eu ainda não sei se vou conseguir.

**Por que não é brute force:** são oito minigames e uma frase; não há campo de tentativa no site antes de o jogador terminar o jogo.

---

## 3. Onde encaixar no roteiro

| EC | Sala | Momento | Bloqueia a Fita 01? | Recompensa no jogo |
|---|---|---|---|---|
| EC-01 | “Quarto?” | depois da bancada de revelação | não | foto revelada; lore de Jericó |
| EC-02 | Arquivo + Escritório | depois de pegar o rolo | não | áudio do “Ele”; lore |
| EC-03 | Sala de Máquinas | depois de religar a energia | não | anotação do Carlito; 135 dias |
| EC-04 | Enfermaria | depois de entrar no berçário | não | frascos; lore do Linus |
| EC-05 | Escritório | depois de abrir o laptop | não | cinco fotos; “Purgatório” |
| EC-06 | Arquivo | depois de abrir a caixa 13 | não | terminal; frase de Jericó |

**Narrativa:** os seis são o que o Kali encontrou **depois** de assistir às duas primeiras fitas. Ele não consegue resolver tudo sozinho; ele deixa as perguntas no site e as respostas no jogo. A última recompensa (EC-06) é a deixa para a Fita 03: “Agora sai do Arquivo e vai ver a Oribela.”

---

## 4. Implementação no site (sem respostas no bundle)

### 4.1 Setor 07 — As Fitas

Adicione um sétimo setor **opcional** ao `SECTORS`:

```js
{
  n: 7,
  code: "SETOR 07",
  name: "As Fitas",
  tier: [5, 5],
  state: "selado",
  intro:
    "Seis perguntas que não se respondem aqui. A resposta está na fita. O site só pergunta; o jogo responde. Nada disso bloqueia os 36 pacotes — é o arquivo que o Kali deixou depois de assistir às duas primeiras fitas.",
}
```

Se você preferir não mexer nos 36, coloque os seis em uma página separada (`/arquivo-cruzado`) com o mesmo componente de puzzle e um `selos` próprio. O importante é não colocar as respostas no bundle.

### 4.2 `puzzles.js` — só perguntas

```js
/* ─────────────── SETOR 07 — AS FITAS (opcional) ─────────────── */
{
  id: "EC-01", sector: 7, tier: 5, title: "A foto que não foi revelada",
  brief:
    "Tem uma foto na fita do Carlito que ele não mostra. Ele fala dela e a câmera corta. Achei o negativo no escritório do Linus, mas não consigo revelar daqui. A luz vermelha do estúdio ainda funciona. Vai lá. Revela. Depois me diz quem está no centro e qual é a ficha. Não é pra mim... é pra ela.",
  artifacts: [
    { k: "image", label: "negativo velado", src: "/arquivos/ec01_negativo.jpg", meta: "revelar no jogo" },
  ],
  fields: ["Quem está no centro da foto — e qual é a ficha?"],
  hints: [
    "O negativo está no “Quarto?”, no estúdio do Carlito; a bancada fica atrás da parede de câmeras.",
    "O ampliador tem três controles. O foco é o que decide se o rosto aparece; a exposição só decide se ele queima.",
    "O verso da foto tem um nome e uma ficha. Os dois juntos são a resposta.",
  ],
},
{
  id: "EC-02", sector: 7, tier: 5, title: "O áudio que não era pra ser ouvido",
  brief:
    "Tem um rolo no Arquivo que o Carlito gravou sem querer. Quando eu escuto, só tem chiado. Mas o chiado tem uma sombra. Se você colocar no espectrograma do laptop, a sombra vira letra. Eu não consegui terminar de ler. Me diz o que tá escrito. Acho que eu não quero ler sozinho.",
  artifacts: [
    { k: "text", label: "chiado do rolo", v: "[chiado contínuo — o conteúdo só aparece no espectrograma do jogo]" },
  ],
  fields: ["O que o espectrograma revela?"],
  hints: [
    "O rolo está no tocador de fitas do Arquivo, etiqueta `ARQUIVO-03`.",
    "O laptop do Linus tem um aplicativo de espectrograma; aumente a janela e a resolução.",
    "A frase tem quatro palavras; a última é `VOCÊ`.",
  ],
},
{
  id: "EC-03", sector: 7, tier: 5, title: "O rádio que não devia pegar",
  brief:
    "O rádio da Sala de Máquinas pega uma estação que não existe. O sinal é fraco e vem invertido. Tem um código de quatro dígitos e um número de dias. O Carlito anotou os dois antes de desligar. Se você sintonizar, vê. Me diz o código e os dias. Eu preciso saber quanto tempo ele comprou.",
  artifacts: [
    { k: "text", label: "sinal invertido", v: "[morse invertido — sintonize o rádio no jogo]" },
  ],
  fields: ["Qual é o código e quantos dias ele comprou?"],
  hints: [
    "A frequência está entre 130 e 132; o ponteiro fino importa.",
    "O morse vem invertido: ponto vira traço, traço vira ponto.",
    "O código é o pagamento: dias por cabeça e a ficha do guia.",
  ],
},
{
  id: "EC-04", sector: 7, tier: 5, title: "A fórmula do caos",
  brief:
    "Achei três frascos na Enfermaria. Os rótulos estão errados. O Linus tinha mania de esconder coisa em número atômico. Tira 13 de cada um e lê os símbolos. Se você acertar, a palavra é o que sobrou daqui. Eu já sei qual é. Só quero ver se você chega lá.",
  artifacts: [
    { k: "image", label: "três frascos", src: "/arquivos/ec04_frascos.jpg", meta: "rótulos borrados" },
  ],
  fields: ["Quais são os três números e a palavra?"],
  hints: [
    "Os frascos estão no armário de remédios da Enfermaria, atrás do biombo.",
    "Os números são 33, 21 e 29; a tabela periódica está na parede do posto.",
    "Subtraia 13 e leia os símbolos; a tabela dá os nomes.",
  ],
},
{
  id: "EC-05", sector: 7, tier: 5, title: "O arquivo que não abre",
  brief:
    "Tem uma foto no laptop do Linus que não abre. Eu tentei renomear pra .zip e deu certo. Dentro tem cinco fotos. Cada uma tem uma frase nos metadados. A última é a que importa. Me diz a última. Eu preciso saber se ele sabia onde estava.",
  artifacts: [
    { k: "image", label: "camera_04.jpg", src: "/arquivos/ec05_camera.jpg", meta: "arquivo corrompido" },
  ],
  fields: ["Qual é a frase da última foto?"],
  hints: [
    "A foto está no desktop do laptop do Linus, `camera_04.jpg`.",
    "Renomeie para `.zip` ou use “abrir como arquivo” no gerenciador.",
    "As cinco fotos estão em ordem de nome; a última é `05.jpg`; os metadados estão em `Comment`.",
  ],
},
{
  id: "EC-06", sector: 7, tier: 5, title: "As oito travas",
  brief:
    "Tem um terminal no Arquivo com oito travas. Eu já abri quatro. Depois disso, a tela começou a escrever sozinha. Não é um código. É uma frase. Se você terminar, me diz a frase. Eu quero saber o que o Linus deixou pra quem chegasse depois.",
  artifacts: [
    { k: "text", label: "terminal // 8 travas", v: "> TRAVA 01/08\n> ACESSO NEGADO\n> ..." },
  ],
  fields: ["Qual é a frase final do terminal?"],
  hints: [
    "O terminal está no fundo do Arquivo, atrás do projetor de microfilme.",
    "As oito travas são os oito minigames; não há atalho, mas há ordem.",
    "A frase é a última linha do diário de Jericó.",
  ],
},
```

**Nada de `answer` nesses objetos.** O site só conhece o digest.

### 4.3 `_gabarito/answers.json` — texto puro, fora do bundle

```json
"EC-01": ["jericó c-11", "jerico c-11", "jericó c11", "jerico c11", "jericó c 11"],
"EC-02": ["ele está atrás de você", "ele esta atras de voce", "ele está atras de voce", "ele esta atrás de você"],
"EC-03": ["4513 135", "4513-135", "4513/135", "4513135"],
"EC-04": ["33 21 29 caos", "33-21-29 caos", "33 21 29 caos.", "332129 caos"],
"EC-05": ["isso é um purgatório", "isso e um purgatorio", "isso é um purgatorio", "isso e um purgatorio."],
"EC-06": ["tenham coragem cósmica", "tenham coragem cosmica", "coragem cósmica", "coragem cosmica"]
```

Depois:

```bash
node tools/selos.mjs
```

Isso regenera `src/content/selos.js` com os digests. **Nunca** coloque as respostas em `puzzles.js`, em `rewards.json` ou em qualquer arquivo que vá para `dist/`.

### 4.4 Recompensas

Os seis textos de recompensa entram no mesmo mecanismo dos 36 pacotes. Se o site usa `rewards.json` por `id`, adicione `EC-01` a `EC-06` lá; se as recompensas são renderizadas por um componente, use os textos da seção 2.

### 4.5 Contagem e testes

Se você adicionar o Setor 07, a contagem muda de **36 para 42 pacotes**. Atualize:
- o texto “36 pacotes” na home/índice;
- o teste que conta `PUZZLES.length` (ou que espera 36);
- o `SECTORS` (7 setores) e qualquer navegação que assuma 6;
- o `selos.js` (44 campos + 6 = 50, dependendo de quantos campos cada EC tem).

Se não quiser mexer nos 36, use a página `/arquivo-cruzado` e mantenha a contagem. O conteúdo é o mesmo.

---

## 5. Implementação no Godot

| EC | Script | Tipo | Regra |
|---|---|---|---|
| EC-01 | `minigames/darkroom_focus.gd` | 3 sliders (foco/exposição/tempo) | foco no ponto → foto; sem lockout |
| EC-02 | `minigames/spectrogram.gd` | textura/FFT | janela + resolução → frase; sem lockout |
| EC-03 | `minigames/radio_tune.gd` | dial + morse | 131.3 → morse invertido → `45 13 135`; erro = estática |
| EC-04 | `interactables/atomic_vials.gd` | inspeção + tabela | `33-13=20 Ca`, `21-13=8 O`, `29-13=16 S`; sem timer |
| EC-05 | `minigames/file_archive.gd` | gerenciador de arquivos | `camera_04.jpg` → “abrir como arquivo” → 5 fotos → `Comment` |
| EC-06 | `minigames/eight_locks.gd` | 8 sub-minigames | checkpoint por trava; falha reinicia a trava atual |

**Regras comuns:**
- Todos são **opcionais**; nenhum bloqueia a porta, o elevador ou a crisálida.
- O jogo não precisa de internet nem de API: o jogador lê a resposta no jogo e digita no site.
- O jogo pode mostrar a resposta em um **documento/objeto** (foto, fita, terminal, frasco) para o jogador copiar; não é preciso “telemetria”.
- Se você quiser uma camada extra, o site pode dar um **código** para um armário opcional do jogo; mas isso inverte a direção (site → jogo) e não é necessário para os seis.

**Anti-brute-force no jogo:**
- EC-01/02/04/05: sem lockout; são puzzles de observação, não de tentativa.
- EC-03: o sinal só aparece na frequência certa; errar não pune, só dá estática.
- EC-06: cada trava reinicia se falhar; as anteriores ficam; não há game over.

---

## 6. O que é [PROPOSTA]

- Os seis são **conteúdo opcional**; o Cap. 1 continua fechando sem eles.
- EC-03 usa `4513 135`; se você preferir outro código, troque nos dois lugares (jogo e `answers.json`).
- EC-04 usa `33/21/29`; os números são uma escolha minha para chegar a `Ca O S`.
- EC-05 usa a frase `ISSO É UM PURGATÓRIO`; é uma referência direta ao RAM-012.
- EC-06 usa a frase de Jericó (`TENHAM CORAGEM CÓSMICA`), que já é canon do seu arquivo.
- O Setor 07 é uma sugestão; a página separada `/arquivo-cruzado` mantém os 36 intactos.

---

*Documento de design. O roteiro do Cap. 1 e o técnico continuam sendo a fonte de verdade da narrativa e da implementação; este arquivo é a camada cruzada entre o site e o jogo.*
