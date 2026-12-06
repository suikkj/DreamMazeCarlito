# ENIGMAS CRUZADOS — LOTE 2 (EC-07…EC-12) — v3
## *DreamMaze* ↔ Projeto RAM — seis enigmas adicionais

> **Status:** design. **Nada foi implementado no site nem no jogo.** Este lote não substitui EC-01…EC-06 de `ENIGMAS-CRUZADOS.md`.
>
> **Regra:** o site faz a **pergunta** e guarda só o **digest**; a **resposta só existe no jogo**. Nada de resposta em `puzzles.js`. Pipeline: `_gabarito/answers.json` → `node tools/selos.mjs` → `npm test`.
>
> **Duas peças:** cada EC tem uma **pista nova no site** e um **complemento novo no jogo**. Nenhum dos dois resolve sozinho; os dois exigem implementação.
>
> **Nome:** o jogo é **DreamMaze**. “Entre Monstros e Máquinas — As Fitas” é o universo/documento.
>
> **Canon/Proposta:** todas as respostas, falas e objetos novos deste lote são **[PROPOSTA]**. `ERIS` vem de `FITA_04` e também é `[PROPOSTA]`. O ramal `1301` é novo; **não é o login `0313`**. Não há `Otto Minerva` neste lote.

---

## 1. As duas peças

| EC | Pista nova no site | Complemento novo no jogo | Resposta no jogo |
|---|---|---|---|
| EC-07 | `RAM-013`: marcador de página `131` na foto da margem | `missal`: página 131, linha 6, grafite sob luz rasante | `NÃO CONFIE NA LUZ` |
| EC-08 | `RAM-014`: dois tons DTMF no áudio estéreo | `phone`: telefone do Escritório; secretária eletrônica | `1301 ERIS` |
| EC-09 | `RAM-018`: metade da etiqueta BC412 | `parcel_bc412`: leitor BC412; metade que falta | `NÃO ABRA O PACOTE 13` |
| EC-10 | `RAM-004`: lado B do vinil | `music_box`: fita cassete invertida no tocador | `A CÂMERA NÃO MENTE` |
| EC-11 | `RAM-010`: `Min3rv4` e duas direções de antena | `map_board`: terceira direção; sobreposição no mapa | `O MAPA ESTÁ INCOMPLETO` |
| EC-12 | `RAM-009`: moldura da pintura com microfilme | `microfilm_13`: leitor de microfilme no Arquivo | `O CENTRO FOI APAGADO` |

**Objetos novos no jogo:** `parcel_bc412`, `microfilm_13`. **Objetos existentes:** `missal`, `phone`, `music_box`, `map_board`. Os apps `dtmf`, `bc412` e `reverse_audio` no laptop **também são novos**.

**Nenhum desses artefatos de site existe hoje.** Todos os “Pista do site (nova)” são adições propostas ao RAM; nada foi colocado em `public/` nem em `_gabarito/`. Elas não podem ser apresentadas como pistas já publicadas.

**Onde entra:** este lote é **novo** — página `/arquivo-cruzado-2`. Ele **não é o Setor 07 do lote 1** e **não altera os 36 pacotes existentes**, nem suas respostas, digests ou contagens. Os IDs `RAM-013`, `RAM-014`, `RAM-018`, `RAM-004`, `RAM-010` e `RAM-009` são **âncoras temáticas**, não substituições dos enigmas originais.

Nenhum bloqueia a Fita 01.

---

## 2. EC-07 — A margem que não devia existir

**Pergunta no site:**

> No Setor 03 tem um livro com um marcador na página 131. A foto da margem está apagada, mas dá pra ver que alguém escreveu com grafite. O Carlito passou por essa capela. Quando você abrir o missal na página 131, me diz a frase da margem. Eu preciso saber se ele estava falando comigo.

**Campo:** “Qual é a frase da margem?”

**Resposta no jogo:** `NÃO CONFIE NA LUZ` **[PROPOSTA]**

**Onde, no jogo:** Capela, púlpito lateral. O `missal` (`interact("missal")`) abre na página 131; a margem tem uma anotação a grafite. A lanterna de lado revela a frase; a câmera aproxima.

**Pista do site (nova):** o marcador `131` e a margem apagada em `RAM-013`; sem ela, o jogador não sabe onde olhar.
**Complemento do jogo (novo):** a linha 6 e o grafite; o site não mostra a frase.

**Mecânica — cifra de livro:**
- O site dá a página; o jogo dá a linha e a margem.
- A anotação está na margem, não no corpo da oração; luz frontal não revela.
- A frase tem quatro palavras e é um aviso, não uma oração.

**Pistas (site):**
1. O missal fica no púlpito lateral, não no altar; a página está marcada com uma fita vermelha.
2. A anotação está na margem; use a lanterna de lado, porque a tinta é grafite.
3. São quatro palavras; nenhuma delas aparece no site.

**Recompensa (voz do Kali) [PROPOSTA]:**

> Não confie na luz. É isso que ele escreveu. Na margem. Com a letra de quem já não tinha pressa. A capela é o único lugar do labirinto que parece querer que você fique. A luz é quente. A luz é boa. A luz é mentira. Agora eu entendo por que ele nunca rezou ali.

**Por que não é brute force:** quatro palavras; o site não mostra nenhuma. O campo aceita a frase normalizada, sem acento e sem pontuação; `LUZ` sozinho não passa.

---

## 3. EC-08 — O telefone que ainda toca

**Pergunta no site:**

> O áudio do `RAM-014` tem dois canais. Cada lado do fone tem um tom diferente. O telefone do Escritório completa o resto: atende e ouve a secretária eletrônica. Me diz o ramal e quem atende. Eu já ouvi essa voz em algum lugar.

**Campo:** “Qual é o ramal e o nome que a secretária diz?”

**Resposta no jogo:** `1301 ERIS` **[PROPOSTA]**

**Onde, no jogo:** Escritório, telefone sobre a mesa (`interact("phone")`). O jogador atende, ouve dois tons que faltam no áudio do site, disca o ramal e ouve a secretária eletrônica. A voz diz apenas o primeiro nome.

**Pista do site (nova):** o áudio estéreo de `RAM-014` com dois tons; sem ele, o jogador não tem o ramal completo.
**Complemento do jogo (novo):** os outros dois tons e a voz; o site não mostra `1301` nem `ERIS`.

**Mecânica — DTMF:**
- O site emite dois tons em sequência: `1`, `3`. O telefone emite `0`, `1`.
- Lendo na ordem: `1` · `3` · `0` · `1` = `1301`.
- O ramal é `1301`; a secretária eletrônica diz `Eris`.
- O login da Eris é `0313`; este ramal **não é** o login. Não misturar.
- O telefone não é um puzzle de digitação; o jogador escuta e disca.

**Pistas (site):**
1. O telefone é o de disco, não o interfone; atenda com `E`.
2. São quatro tons; dois estão no áudio do site e dois estão no telefone.
3. O ramal não é o login do laptop; os quatro tons dão o número, e a secretária eletrônica dá o nome.

**Recompensa (voz do Kali) [PROPOSTA]:**

> Eris. A voz tá cansada, mas é ela. “Eris, ramal 1301.” Depois ri. Eu não sei de quando é esta gravação. Eu não sei se ela ainda está do outro lado. Eu só sei que o telefone toca uma vez por noite e eu não consigo deixar de atender.

**Por que não é brute force:** o campo exige o ramal de quatro dígitos **e** o nome; o site não mostra nenhum dos dois. Sem feedback parcial. `ERIS` sozinho não passa; `1301` sozinho também não.

---

## 4. EC-09 — A encomenda que não era para chegar

**Pergunta no site:**

> Tem um pacote nos achados e perdidos com uma etiqueta BC412. A foto do site só pegou metade das barras. O leitor do jogo lê a outra metade. O que está escrito na etiqueta? Se for o que eu tô pensando, não abre.

**Campo:** “O que está escrito na etiqueta?”

**Resposta no jogo:** `NÃO ABRA O PACOTE 13` **[PROPOSTA]**

**Onde, no jogo:** Achados e Perdidos, pacote de papelão atrás do balcão (`interact("parcel_bc412")`). O jogador usa o leitor BC412 do laptop; a etiqueta completa decodifica a frase. O pacote 13 é outro; a caixa 13 do Arquivo (`box13`) também é outra. Não confundir.

**Pista do site (nova):** metade da etiqueta BC412 em `RAM-018`; o site não tem as barras finais.
**Complemento do jogo (novo):** o leitor BC412 e a metade que falta; o site não mostra a frase.

**Mecânica — BC412:**
- O código é BC412, não Code 128 nem QR. A etiqueta codifica `NAOABRAPACOTE13` (sem acento); o leitor do jogo insere os espaços e o acento.
- O leitor do jogo tem a tabela; a etiqueta é estreita e comprida.
- A etiqueta tem cinco tokens: quatro palavras e o número 13.
- O jogador pode tentar abrir o pacote antes; a tampa está lacrada.

**Pistas (site):**
1. O pacote está nos achados, atrás do balcão, com fita adesiva vermelha.
2. O leitor BC412 fica no laptop; a etiqueta é estreita e comprida.
3. São cinco tokens; o último é um número. Nenhuma palavra aparece no site.

**Recompensa (voz do Kali) [PROPOSTA]:**

> Não abra o pacote 13. Eu li isso e senti vontade de abrir. É engraçado como a gente funciona. A etiqueta não é uma proibição; é um convite. Eu não abri. Ainda. Mas eu anotei o código. Se eu desaparecer, procura o pacote. Se eu não desaparecer, procura também.

**Por que não é brute force:** frase de cinco tokens; a resposta não está no site. `PACOTE 13` sozinho não passa.

---

## 5. EC-10 — A fita que toca ao contrário

**Pergunta no site:**

> As duas músicas do `RAM-004` têm um lado B que ninguém ouviu. Embaixo da caixa de música da Enfermaria tem uma fita cassete sem etiqueta. Se você tocar ao contrário, tem uma voz. Não é a melodia. É uma frase. Me diz a frase. Eu preciso saber se é o Carlito ou alguma outra coisa.

**Campo:** “O que a fita diz ao contrário?”

**Resposta no jogo:** `A CÂMERA NÃO MENTE` **[PROPOSTA]**

**Onde, no jogo:** Enfermaria, mesa lateral, caixa de música (`interact("music_box")`). O jogador pega a fita e usa o tocador do Arquivo ou o laptop para inverter. A frase aparece no áudio; não há texto na fita.

**Pista do site (nova):** as duas músicas do `RAM-004` e o “lado B”; o site não tem o áudio invertido.
**Complemento do jogo (novo):** o inversor e a voz; o site não mostra a frase.

**Mecânica — backmasking:**
- O áudio normal é uma canção de ninar; invertido, a consoante vira palavra.
- O jogador precisa inverter a reprodução, não só ouvir.
- A frase tem quatro palavras; o site não mostra nenhuma.

**Pistas (site):**
1. A fita está embaixo da caixa, não dentro; a caixa precisa ser aberta primeiro.
2. O tocador do Arquivo tem a opção de inverter; o laptop também.
3. São quatro palavras; a frase é uma afirmação sobre a câmera.

**Recompensa (voz do Kali) [PROPOSTA]:**

> A câmera não mente. A voz é do Carlito. Ele fala devagar, como se estivesse lendo. Eu não sei se ele acreditava nisso ou se estava tentando convencer alguém. A câmera mente, sim. Ela enquadra, ela corta, ela escolhe. Mas ele precisava acreditar que não. Era a única coisa que ele tinha.

**Por que não é brute force:** quatro palavras; o site não mostra a resposta. `CÂMERA` sozinho não passa.

---

## 6. EC-11 — O mapa que esqueceu o caminho

**Pergunta no site:**

> O `RAM-010` termina com o ID de sessão `Min3rv4` e duas direções de antena. O terceiro sinal só aparece no mapa do jogo. Quando você sobrepuser os três no mapa de papel, aparece uma frase no vão onde a rota deveria estar. Qual é a frase?

**Campo:** “Qual é a frase que aparece na sobreposição?”

**Resposta no jogo:** `O MAPA ESTÁ INCOMPLETO` **[PROPOSTA]**

**Onde, no jogo:** Corredor / mapa (`M`). O jogador usa o `map_board`, digita `Min3rv4` no terminal do mapa e encontra a terceira marca de antena na Sala de Máquinas. As três direções se cruzam no corredor de serviço já desenhado no mapa, não no meio do Arquivo. O `Quarto?` aparece como caixa no mapa, mas a rota até ele está apagada. A posição exata da interseção e a UI de sobreposição são `[PROPOSTA]` e devem ser medidas no layout final.

**Pista do site (nova):** `Min3rv4` e duas direções em `RAM-010`; o site não tem a terceira.
**Complemento do jogo (novo):** a terceira direção e a sobreposição; a frase não aparece no site.

**Mecânica — triangulação:**
- Três sinais com direções diferentes; o jogador traça linhas no mapa e encontra a interseção.
- A interseção cai no corredor de serviço entre as duas colunas do mapa — não no meio do Arquivo.
- O `Quarto?` aparece como caixa no mapa, mas a rota até ele está apagada; a frase fala da rota, não da existência da sala.

**Pistas (site):**
1. As marcas estão no corredor, na sala de máquinas e no arquivo; são direções, não pontos.
2. Use o mapa de papel; trace as três linhas até elas se cruzarem.
3. São quatro palavras; a frase fala do mapa, não do quarto.

**Recompensa (voz do Kali) [PROPOSTA]:**

> O mapa está incompleto. Eu li isso e fiquei olhando pra caixa do Quarto?. A sala existe. A porta existe. O caminho é que não. O Carlito desenhou a sala e esqueceu a rota. Ou apagou. Eu não sei o que é pior. Eu ainda tô procurando um lugar pra dormir.

**Por que não é brute force:** quatro palavras; o site não mostra a resposta. `QUARTO` sozinho não passa.

---

## 7. EC-12 — O microfilme que não foi revelado

**Pergunta no site:**

> No Setor 02 tem uma pintura do Labirinto de Creta. A moldura esconde um cartão com a cota `M-13 — ARQUIVO` e um microfilme do verso do mapa. No jogo, o quadro 13 está fora de foco; quando você acerta a lente, aparece uma frase no verso. Me diz a frase. Não é o nome do pintor.

**Campo:** “Qual é a frase no verso do mapa?”

**Resposta no jogo:** `O CENTRO FOI APAGADO` **[PROPOSTA]**

**Onde, no jogo:** Arquivo Morto, leitor de microfilme atrás do projetor (`interact("microfilm_13")`). O jogador ajusta foco e ampliação; o quadro 13 mostra o verso de um mapa do labirinto com a frase. O quadro não é o mesmo `archive_docs`.

**Pista do site (nova):** a pintura e a moldura em `RAM-009`; o site não tem o microfilme.
**Complemento do jogo (novo):** o leitor e o verso do quadro 13; a frase não aparece no site.

**Mecânica — microfilme + lente:**
- Dois controles: foco e ampliação. O foco errado borra; a ampliação errada corta a frase.
- O quadro 13 é o único com o verso; os outros são formulários em branco.
- A frase tem quatro palavras; o site não mostra nenhuma.

**Pistas (site):**
1. O leitor fica no fundo do Arquivo, atrás do projetor de microfilme.
2. O quadro 13 está fora de foco; ajuste a lente antes de ampliar.
3. São quatro palavras; a frase fala do centro do labirinto, não de Heraclião.

**Recompensa (voz do Kali) [PROPOSTA]:**

> O centro foi apagado. No verso do mapa, Heraclião é só um borrão, como se alguém tivesse passado a mão. Eu não sei se o centro existiu. Eu não sei se o labirinto é uma cópia de outro labirinto. Mas a letra é a mesma das margens. Ele sabia que o centro não estava mais lá. E continuou andando.

**Por que não é brute force:** quatro palavras; o site não mostra a resposta. `HERACLIÃO` sozinho não passa.

---

## 8. Onde encaixar

| EC | Sala | Objeto/ID | Momento | Recompensa no jogo |
|---|---|---|---|---|
| EC-07 | Capela | `missal` | depois da ordem do missal | margem na página 131 |
| EC-08 | Escritório | `phone` | depois de atender o telefone | ramal 1301; voz da Eris |
| EC-09 | Achados | `parcel_bc412` | depois de abrir o balcão | etiqueta BC412; aviso |
| EC-10 | Enfermaria | `music_box` | depois de abrir a caixa de música | fita invertida; voz do Carlito |
| EC-11 | Corredor / mapa | `map_board` | depois de visitar as três salas | sobreposição; rota apagada |
| EC-12 | Arquivo | `microfilm_13` | depois da caixa 13 do Arquivo (`box13`) | verso do mapa; centro apagado |

Todos são opcionais. Nenhum altera flags de puzzle, nenhum bloqueia a Fita 01, nenhum exige combate.

---

## 9. Implementação no site (quando aprovado)

- Adicionar as seis perguntas ao `_gabarito/answers.json`; **nunca** a resposta em `puzzles.js`.
- Rodar `node tools/selos.mjs` para gerar os digests em `selos.js`; rodar `npm test`.
- Normalização: caixa alta, sem acentos, sem pontuação; exigir a frase/tokens completos. Sem feedback parcial.
- Este lote **não vira Setor 07**; usar a página `/arquivo-cruzado-2` para não colidir com o lote 1. Se o usuário quiser um Setor 08, atualizar a contagem e os testes.
- Recompensas em `_gabarito/rewards.json`; nenhuma recompensa usa “— Kali” nem promove `[PROPOSTA]` a canon.
- As pistas de site marcadas **[PROPOSTA]** exigem artefato novo no site; não fingir que já existem.

## 10. Implementação no jogo (quando aprovado)

- Criar `parcel_bc412` e `microfilm_13`; **não** `package_13` nem `microfilm`.
- Usar os IDs existentes `missal`, `phone`, `music_box`, `map_board`; não renomear sem atualizar `asfitas_main.gd`.
- Criar apps novos no laptop: `dtmf`, `bc412`, `reverse_audio`; não fingir que já existem.
- Criar a UI de triangulação no `map_board`; o mapa já desenha `Quarto?`, então a frase deve falar da **rota**, não da existência da sala.
- Cada objeto tem prompt curto, zoom/leitura e consequência narrativa; sem HUD permanente.
- O jogo não faz rede; o jogador lê a resposta e digita no site.

**Status:** apenas design. As seis respostas são **[PROPOSTA]**, não estão no site, não há `selos.js` novo e nenhum código do jogo foi alterado.
