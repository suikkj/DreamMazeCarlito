# ENIGMAS CRUZADOS — LOTE 2 (EC-07…EC-12) — **OBSOLETO**
> **OBSOLETO:** use `ENIGMAS-CRUZADOS-v3.md`. Este v2 ainda tem `OTTO MINERVA`, `O QUARTO NÃO EXISTE` e `package_13`; não usar.
## *DreamMaze* ↔ Projeto RAM — seis enigmas adicionais

> **Status:** design. **Nada foi implementado no site nem no jogo.** Este lote **não substitui** EC-01…EC-06 de `ENIGMAS-CRUZADOS.md`; ele é uma segunda camada, opcional.
>
> **Regra:** o site faz a **pergunta**; a **resposta** só existe dentro de *DreamMaze*. O site nunca guarda a resposta em `puzzles.js`: guarda o digest em `selos.js`, gerado de `_gabarito/answers.json`.
>
> **Base:** Setores 1–3 dos arquivos do Desktop (`Setor 1.txt`, `Setor 2.txt`, `Setor 3.txt`). As mecânicas são **retomadas** do site — cifra de livro, DTMF, BC412, backmasking, triangulação e microfilme — e **novas no cruzamento**, não invenções de um sistema que o site já não tenha. Nada de repetir César +13, espectrograma, morse invertido, química −13, zip/metadata ou as oito travas.
>
> **Duas peças:** cada EC tem um **artefato no site** e um **complemento no jogo**; nenhum dos dois resolve sozinho. O site pergunta e guarda o digest; o jogo entrega a peça que falta.
>
> **Canon/Proposta:** `NÃO CONFIE NA LUZ`, `ERIS FORTUNA`, `0313`, `NÃO ABRA A CAIXA 13`, `A CÂMERA NÃO MENTE`, `O MAPA ESTÁ INCOMPLETO` e `OTTO MINERVA` são **[PROPOSTA]** até o usuário aprovar. `ERIS FORTUNA` vem de `FITA_04 — E. FORTUNA`, também `[PROPOSTA]`; `OTTO MINERVA` não foi confirmado nos três setores. Não promover nada a canon.
>
> **Canon:** nome do jogo **DreamMaze**; “Entre Monstros e Máquinas — As Fitas” é o universo/documento. O “Ele” é silhueta preta com olhos vermelhos; não usar “musgo e vidro”. O que não está no canon é **[PROPOSTA]**.

---

## 1. Mapa do lote

| EC | Título | Sala | Mecânica nova | Resposta no jogo |
|---|---|---|---|---|
| EC-07 | A margem que não devia existir | Capela | cifra de livro (página/linha) | `NÃO CONFIE NA LUZ` |
| EC-08 | O telefone que ainda toca | Escritório | DTMF + secretária eletrônica | `ERIS FORTUNA` |
| EC-09 | A encomenda que não era para chegar | Achados e Perdidos | código de barras BC412 | `NÃO ABRA A CAIXA 13` |
| EC-10 | A fita que toca ao contrário | Enfermaria | backmasking | `A CÂMERA NÃO MENTE` |
| EC-11 | O mapa que esqueceu o caminho | Corredor / mapa | triangulação de três sinais | `O MAPA ESTÁ INCOMPLETO` |
| EC-12 | O microfilme que não foi revelado | Arquivo Morto | microfilme + lente | `OTTO MINERVA` |

Nenhum bloqueia a Fita 01. São o **Arquivo Cruzado**, para depois do capítulo.

---

## 2. EC-07 — A margem que não devia existir

**Pergunta no site:**

> A capela tem um missal que não é missal. O Carlito rabiscou uma frase na margem da página 131, mas a tinta sumiu. A única coisa que sobrou foi uma linha torta embaixo de seis palavras. Vai lá, abre o livro na página 131 e me diz o que está escrito na margem. Eu preciso saber se ele estava falando comigo.

**Campo:** “Qual é a frase da margem?”

**Resposta no jogo:** `NÃO CONFIE NA LUZ`

**Onde, no jogo:** Capela, púlpito lateral. O `missal` (`interact("missal")`) abre a página 131; a margem tem uma anotação a lápis que só aparece com a lanterna/luz rasante. A câmera dá zoom; o jogador lê a frase.

**Mecânica — cifra de livro:**
- O site dá a página; o jogo dá a linha e a margem. Não é César: é localização física.
- A anotação está na margem, não no corpo da oração; a lanterna de lado revela o grafite.
- A frase tem quatro palavras; a última não é uma pessoa.

**Pistas (site):**
1. O missal fica no púlpito lateral, não no altar. A página está marcada com uma fita vermelha.
2. A anotação está na margem, não no corpo da oração. Use a lanterna de lado; a tinta é grafite.
3. São quatro palavras e a frase é um aviso, não uma oração. O site não mostra nenhuma delas.

**Recompensa (voz do Kali):**

> Não confie na luz. É isso que ele escreveu. Na margem. Com a letra de quem já não tinha muita pressa. Eu fiquei pensando se era pra mim ou pra ele mesmo. A capela é o único lugar do labirinto que parece querer que você fique. A luz é quente. A luz é boa. A luz é mentira. Agora eu entendo por que ele nunca rezou ali.

**Por que não é brute force:** são quatro palavras e a resposta não aparece no site; o jogador precisa abrir o missal na página certa e ler a margem. O campo aceita a frase normalizada, sem acento e sem pontuação; não aceita só `LUZ`.

---

## 3. EC-08 — O telefone que ainda toca

**Pergunta no site:**

> O telefone do escritório toca uma vez por noite. Quando eu atendo, só tem chiado. Mas a secretária eletrônica gravou um ramal e um nome. Eu não consigo ouvir daqui. Se você atender e ouvir a gravação, me diz quem é. Eu já ouvi essa voz em algum lugar.

**Campo:** “Quem atende o ramal?”

**Resposta no jogo:** `ERIS FORTUNA`

**Onde, no jogo:** Escritório, telefone sobre a mesa (`interact("phone")`). O jogador atende, ouve os tons DTMF e a secretária eletrônica. O ramal é `0313`; a voz diz o nome completo. O telefone não é um puzzle de Digite; é ouvir e reconhecer.

**Mecânica — DTMF:**
- O áudio tem os tons de `0`, `3`, `1`, `3`; o jogador pode usar o decodificador do laptop ou reconhecer os pares.
- `0313` é a senha do login da Eris, marcada como `[PROPOSTA]` no roteiro; o telefone não a repete em texto.
- O nome só aparece na gravação; o site não mostra `Eris` nem `Fortuna`.

**Pistas (site):**
1. O telefone é o de disco, não o interfone. Atenda com `E`.
2. São quatro tons. O primeiro é `0`; o último é `3`.
3. O ramal é o mesmo número do login do laptop. A gravação diz o nome completo; o site não mostra nenhum dos dois.

**Recompensa (voz do Kali):**

> Eris Fortuna. A voz tá cansada, mas é ela. Ela fala como se estivesse do outro lado de uma parede muito fina. “Eris Fortuna, ramal 0313.” Depois ri. Eu não sei se ela tá viva. Eu não sei se isso é uma gravação. Eu só sei que o telefone toca uma vez por noite e eu não consigo deixar de atender.

**Por que não é brute force:** nome + sobrenome; o site não os mostra juntos. O campo aceita `ERIS FORTUNA` e `ERIS`? **Não**: exigir nome e sobrenome; sem feedback parcial.

---

## 4. EC-09 — A encomenda que não era para chegar

**Pergunta no site:**

> Tem uma caixa nos achados e perdidos com uma etiqueta que não é etiqueta. O leitor do jogo consegue ler. Eu tentei ler daqui e só vi listras. O que está escrito? Se for o que eu tô pensando, não abre.

**Campo:** “O que está escrito na etiqueta?”

**Resposta no jogo:** `NÃO ABRA A CAIXA 13`

**Onde, no jogo:** Achados e Perdidos, caixa de papelão atrás do balcão (`interact("package_13")`). O jogador usa o leitor BC412 do laptop ou a lupa; o código de barras decodifica a etiqueta. A caixa 13 do Arquivo é outra; não confundir.

**Mecânica — BC412:**
- O código é BC412, não Code 128 nem QR. O leitor do jogo tem a tabela; o site só mostra a imagem da etiqueta.
- A etiqueta tem quatro palavras; a última é `13`.
- O jogador pode tentar abrir a caixa antes; a tampa está lacrada, e o texto é a única pista.

**Pistas (site):**
1. A caixa está nos achados, atrás do balcão, com fita adesiva vermelha.
2. O leitor BC412 fica no laptop; a etiqueta é estreita e comprida.
3. São quatro palavras. A primeira é `NÃO`; a última é `13`.

**Recompensa (voz do Kali):**

> Não abra a caixa 13. Eu li isso e senti vontade de abrir. É engraçado como a gente funciona. A etiqueta não é uma proibição; é um convite. Eu não abri. Ainda. Mas eu anotei o código. Se eu desaparecer, procura a caixa. Se eu não desaparecer, procura também.

**Por que não é brute force:** quatro palavras; a resposta não está no site. O campo exige `NÃO ABRA A CAIXA 13`; `CAIXA 13` sozinho não passa.

---

## 5. EC-10 — A fita que toca ao contrário

**Pergunta no site:**

> Embaixo da caixa de música da Enfermaria tem uma fita cassete sem etiqueta. Se você tocar ao contrário, tem uma voz. Não é a melodia. É uma frase. Me diz a frase. Eu preciso saber se é o Carlito ou alguma outra coisa.

**Campo:** “O que a fita diz ao contrário?”

**Resposta no jogo:** `A CÂMERA NÃO MENTE`

**Onde, no jogo:** Enfermaria, mesa lateral, caixa de música (`interact("music_box")`). O jogador pega a fita e usa o tocador do Arquivo ou o laptop para inverter. A frase aparece no áudio; não há texto na fita.

**Mecânica — backmasking:**
- O áudio normal é uma canção de ninar; invertido, a consoante vira palavra. O jogador precisa inverter a reprodução, não só ouvir.
- A frase tem quatro palavras; a última é `MENTE`.
- A caixa de música continua com a melodia `31425`; a fita é outra camada.

**Pistas (site):**
1. A fita está embaixo da caixa, não dentro. A caixa precisa ser aberta primeiro.
2. O tocador do Arquivo tem a opção de inverter; o laptop também.
3. São quatro palavras. A primeira é `A`; a última é `MENTE`.

**Recompensa (voz do Kali):**

> A câmera não mente. A voz é do Carlito. Ele fala devagar, como se estivesse lendo. Eu não sei se ele acreditava nisso ou se estava tentando convencer alguém. A câmera mente, sim. Ela enquadra, ela corta, ela escolhe. Mas ele precisava acreditar que não. Era a única coisa que ele tinha.

**Por que não é brute force:** frase de quatro palavras; o site não mostra a resposta. O campo exige a frase completa; `CÂMERA` sozinho não passa.

---

## 6. EC-11 — O mapa que esqueceu uma sala

**Pergunta no site:**

> O mapa do Carlito tem uma sala que não existe e uma que existe e não está no mapa. Quando eu sobreponho os três sinais da antena, aparece uma frase no lugar da sala que falta. Qual é a frase? Eu não quero entrar nela sem saber.

**Campo:** “Qual é a frase que aparece na sobreposição?”

**Resposta no jogo:** `O QUARTO NÃO EXISTE`

**Onde, no jogo:** Corredor / mapa (`M`). O jogador encontra três marcas de antena (corredor, máquinas, arquivo), sobrepõe no mapa de papel e vê a frase no espaço vazio. Não é um mapa de dashboard; é uma anotação do Carlito.

**Mecânica — triangulação:**
- Três sinais com direções diferentes; o jogador traça linhas no mapa e encontra a interseção.
- A interseção cai no espaço em branco entre o Corredor e o Arquivo; a frase aparece quando as três linhas se cruzam.
- O `Quarto?` não aparece na lista de salas; o mapa não deve revelá-lo de graça.

**Pistas (site):**
1. As três marcas estão no corredor, na sala de máquinas e no arquivo. Não são pontos; são direções.
2. Use o mapa de papel; trace as três linhas até elas se cruzarem.
3. A frase tem quatro palavras. A primeira é `O`; a última é `EXISTE`.

**Recompensa (voz do Kali):**

> O quarto não existe. Eu li isso e ri. Não foi um riso bom. O mapa tem uma sala que o Carlito desenhou e uma que ele esqueceu. A que ele esqueceu é a que tem a cama. A que ele desenhou é a que tem a câmera. Eu não sei o que isso diz sobre ele. Eu sei o que diz sobre mim: eu ainda estou procurando um lugar pra dormir.

**Por que não é brute force:** são quatro palavras e a resposta não está no site; o jogador precisa sobrepor as três direções. O campo exige a frase completa; `QUARTO` sozinho não passa.

---

## 7. EC-12 — O microfilme que não foi revelado

**Pergunta no site:**

> No fundo do Arquivo tem um leitor de microfilme. O quadro 13 está fora de foco. Quando você acerta a lente, aparece uma assinatura no rodapé. Eu preciso do nome completo. Não é o nome do Carlito. É o nome de quem assinou antes dele.

**Campo:** “Qual é o nome completo na assinatura?”

**Resposta no jogo:** `OTTO MINERVA`

**Onde, no jogo:** Arquivo Morto, leitor de microfilme atrás do projetor (`interact("microfilm")`). O jogador ajusta foco e ampliação; o quadro 13 mostra uma ficha antiga com a assinatura `Otto Minerva`. O nome não aparece no site.

**Mecânica — microfilme + lente:**
- Dois controles: foco e ampliação. O foco errado borra; a ampliação errada corta a assinatura.
- O quadro 13 é o único com a assinatura; os outros são formulários em branco.
- O nome é do pai de Kali; a ficha é `[PROPOSTA]`, mas o nome é canon do universo. Não promover a ficha a canon.

**Pistas (site):**
1. O leitor fica no fundo do Arquivo, atrás do projetor de microfilme.
2. O quadro 13 está fora de foco; ajuste a lente antes de ampliar.
3. O nome tem dois sobrenomes. O primeiro é `OTTO`.

**Recompensa (voz do Kali):**

> Otto Minerva. Meu pai. A assinatura está no rodapé, do jeito que ele assinava: sem pressa, sem olhar pra câmera. Eu não sabia que ele tinha passado por aqui. Eu não sei se ele passou. Talvez a ficha seja só uma mentira bem arquivada. Mas o nome é dele. E, por um segundo, eu quis acreditar que ele ainda estava do lado de fora.

**Por que não é brute force:** nome + sobrenome; o site não mostra `Otto` nem `Minerva`. O campo aceita `OTTO MINERVA`; `OTTO` sozinho não passa.

---

## 8. Onde encaixar

| EC | Sala | Objeto/ID | Momento | Recompensa no jogo |
|---|---|---|---|---|
| EC-07 | Capela | `missal` | depois do missal da ordem | margem na página 131 |
| EC-08 | Escritório | `phone` | depois de atender o telefone | ramal 0313; voz da Eris |
| EC-09 | Achados | `package_13` | depois de abrir o balcão | etiqueta BC412; aviso |
| EC-10 | Enfermaria | `music_box` | depois de abrir a caixa | fita invertida; voz do Carlito |
| EC-11 | Corredor / mapa | `map` (`M`) | depois de visitar as três salas | sobreposição; quarto oculto |
| EC-12 | Arquivo | `microfilm` | depois da caixa 13 | assinatura de Otto |

Todos são opcionais. Nenhum altera flags de puzzle, nenhum bloqueia a Fita 01, nenhum exige combate.

---

## 9. Implementação no site (quando aprovado)

- Adicionar as seis perguntas ao `_gabarito/answers.json`; **nunca** a resposta em `puzzles.js`.
- Rodar `node tools/selos.mjs` para gerar os digests em `selos.js`; rodar `npm test`.
- Normalização: caixa alta, sem acentos, sem pontuação; exigir a frase completa. Sem feedback parcial.
- Se virarem Setor 07, atualizar a contagem 36/436 e os testes; se não, usar uma página `/arquivo-cruzado` para não quebrar o bundle atual.
- Recompensas em `_gabarito/rewards.json`; nenhuma recompensa usa “— Kali” nem promove `[PROPOSTA]`.

## 10. Implementação no jogo (quando aprovado)

- Criar as `Area3D`/IDs: `missal_margin`, `office_phone`, `package_13`, `musicbox_reverse`, `map_triangulation`, `microfilm_13`.
- Não renomear os IDs existentes (`missal`, `phone`, `music_box`, `map`) sem atualizar o `match` em `asfitas_main.gd`.
- Cada objeto deve ter prompt curto, zoom/leitura e uma consequência narrativa; não criar HUD permanente.
- O mapa continua sendo papel; a sobreposição é uma anotação, não um minimapa.
- O jogo não faz rede; o jogador lê a resposta e digita no site.

**Status:** apenas design. As seis respostas não estão no site, não há `selos.js` novo e nenhum código do jogo foi alterado.
