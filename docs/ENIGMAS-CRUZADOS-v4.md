# ENIGMAS CRUZADOS — LOTE 3 (EO-01…EO-06)

**Status:** `[PROPOSTA]` integral. Nenhum destes enigmas existe hoje no site ou no jogo.
**Relação com os lotes anteriores:** o v4 é **independente**. Ele não substitui o lote 1 (`ENIGMAS-CRUZADOS.md`) nem o lote 2 (`ENIGMAS-CRUZADOS-v3.md`). O v2 é anterior; não foi revalidado nesta rodada.
**Onde entra:** página nova `/arquivo-cruzado-3`; não é Setor 07 nem Setor 08, para não alterar a contagem dos 36 pacotes.
**Nome do jogo:** DreamMaze. **Nada aqui bloqueia a Fita 01.**

---

## 0. Pesquisa: o que foi aproveitado

A pesquisa foi feita em fontes públicas, sem copiar enigmas, textos, chaves ou arquivos dos jogos originais.

| Referência | O que foi observado | O que o lote usa |
|---|---|---|
| **Cicada 3301** (2012–2014) | Puzzles com criptografia e esteganografia; pistas digitais e físicas; imagens com dados escondidos, mensagem telefônica, sites e cartazes com QR; cada pista assinada com a mesma chave OpenPGP. Fonte: [Wikipedia](https://en.wikipedia.org/wiki/Cicada_3301). | Camadas com **verificação** (hash/paridade) e a ideia de que uma pista não vale só por parecer plausível: ela precisa fechar. |
| **Do Not Believe His Lies** (2014) | App de puzzles; a Wikipedia registra a alegação do site oficial de que zero jogadores concluíram e mais de 275 mil participavam; não há dado independente para esses números. Os puzzles ficam mais complexos e alguns usam recursos do aparelho; as respostas parecem formar uma história. Fonte: [Wikipedia](https://en.wikipedia.org/wiki/Do_Not_Believe_His_Lies). | Cadeia de respostas que **vira narrativa**; mudança de mídia; **sem dicas pagas** (decisão do projeto, não do original). |
| **Please Love My Computer Game** (2018) | Casa em preto e branco; exploração não linear; camadas de descoberta; o próprio autor diz que foi feito para grupo/comunidade e que é difícil para uma pessoa sozinha. Fonte: [Steam](https://store.steampowered.com/app/796910/). | Objetos e arquivos fora do caminho principal; o jogador precisa **sair da sala** e voltar com uma ferramenta. |

**O que não foi copiado:** não há chaves PGP reais, runas do Liber Primus, coordenadas reais, pôsteres, puzzles do DNBHL, a fórmula `19320` do PLMCG, nem qualquer texto dos jogos. As mecânicas abaixo são originais na combinação e nos dados.

---

## 1. Regras do lote

- **Duas peças por enigma:** uma pista nova no site e um complemento novo no jogo. Nenhuma resolve sozinha. O EO-06 é independente: o atraso está no WAV e o controle está no jogo; não depende do EO-04 nem do EO-05.
- **Sem feedback parcial:** o site só responde “selo aceito” ou “selo recusado”. O limite de três tentativas por sessão é `[PROPOSTA]`.
- **Normalização:** maiúsculas, sem acentos, sem pontuação; hífens e espaços viram **um separador único** antes do digest. O grafo usa hífens entre os códigos das salas; `DORME-3` normaliza para `DORME 3`.
- **Resposta nunca no site:** `puzzles.js` não contém respostas. O site guarda apenas digest em `_gabarito/answers.json`; `selos.mjs` gera o digest. O “hash lento com sal” é `[PROPOSTA]`; o pipeline real hoje é só `answers.json` → `selos.mjs`.

---

## 2. Tabela-resumo

| ID | Nome | Pergunta do site | Objeto/peça no jogo | Resposta |
|---|---|---|---|---|
| EO-01 | O alfabeto que não tem J | O que o arquivo diz? | `crypto_table` + mesa do Arquivo | `O ELE ESCUTA` |
| EO-02 | A rota que não se cruza | Qual é a rota? | `map_board` + `fuse_panel` | `COR-BER-ENF-ARQ-CAP-ACH-MAQ-QRT` |
| EO-03 | O arquivo que não é texto | O que o arquivo diz? | `box13` + etiqueta da fita | `O ELE NÃO PISCA` |
| EO-04 | O erro que corrige | Qual palavra e quantos erros? | `archive_docs` + cartão de paridade | `DORME 3` |
| EO-05 | O arquivo dentro do arquivo | Qual frase o payload esconde? | `calendar` + `memory_bench` + laptop | `A FITA NÃO ACABA` |
| EO-06 | A voz que não foi gravada | Qual frase a voz diz? | `vhs_player` + offset de amostras | `A VOZ VEM DE DENTRO` |

---

## 3. EO-01 — O alfabeto que não tem J

**Pergunta do site:** “O que o arquivo diz?”

**Peça do site (nova):** um cartão do Arquivo com dez números:

```text
45 35 26 37 34 55 34 59 55 24
```

Abaixo, uma anotação: “o quadrado não tem J; a chave é o nome na ficha da mesa”.

**Peça do jogo (nova):** no `crypto_table`, o jogador encontra uma tabela 5×5 incompleta e a ficha de KALI; ambos são `[PROPOSTA]`. A tabela é montada com a palavra-chave **KALI** seguida do alfabeto sem J.

**Cadeia:**
1. O jogador percebe que os números são coordenadas de duas letras somadas, não valores ASCII.
2. Monta o quadrado com `KALI` e o alfabeto sem J.
3. Subtrai as coordenadas da chave `KALI`, repetida.
4. Lê `OELEESCUTA` e normaliza para `O ELE ESCUTA`.

**Resposta:** `O ELE ESCUTA`.

**Por que não é brute force:** o site não mostra o alfabeto nem a chave; sem o quadrado do jogo, os números não viram texto. O campo exige três palavras.

**Dicas:** (1) “Não é ASCII.” (2) “Duas letras por número.” (3) “A chave está na mesa, não na fita.”

**Verificação:** `tools/enigmas_v4_verify.py` recalcula a cifra e a decifra; o resultado é `OELEESCUTA`. [PROPOSTA]

---

## 4. EO-02 — A rota que não se cruza

**Pergunta do site:** “Qual é a rota que visita as oito salas de serviço e termina no Quarto?”

**Peça do site (nova):** uma lista de arestas; não há desenho ASCII para evitar ambiguidade:

```text
ARQ–ENF   ARQ–CAP   COR–BER   COR–CAP
ENF–BER   ACH–MAQ   MAQ–QRT   BER–CAP
ACH–ARQ   ACH–BER
```

**Legenda:** `COR` Corredor · `BER` Berçário (nursery) · `ENF` Enfermaria · `ARQ` Arquivo · `CAP` Capela · `ACH` Achados · `MAQ` Sala de Máquinas · `QRT` Quarto. O recorte tem oito salas; Labirinto, Escritório e Crisálida ficam fora dele. **O grafo é [PROPOSTA] e não é o mapa físico.**

**Peça do jogo (nova):** o `fuse_panel` mostra duas passagens lacradas, **ACH–ARQ** e **ACH–BER**, e uma terceira, **ACH–CAP**, que recebe o fusível. Ao trocar o fusível, o jogador libera Achados–Capela e elimina as duas pontes falsas. O `map_board` confirma início no Corredor e fim no Quarto.

**Cadeia:**
1. O jogador vê **duas** rotas possíveis no site, uma por `ACH–ARQ` e outra por `ACH–BER`.
2. Volta ao jogo e encontra as duas passagens lacradas e o fusível `ACH–CAP`.
3. Acrescenta a ponte verdadeira e elimina as falsas.
4. Percorre o grafo e encontra uma única rota:
   `COR → BER → ENF → ARQ → CAP → ACH → MAQ → QRT`.

**Resposta:** `COR-BER-ENF-ARQ-CAP-ACH-MAQ-QRT`.

**Por que não é brute force:** início e fim são fixos; sobram 6! = 720 ordens, e a maioria não usa as arestas. O site não aceita rota parcial. A ponte verdadeira só é revelada no jogo.

**Dicas:** (1) “Há duas pontes candidatas.” (2) “O fusível não é decoração.” (3) “Comece no Corredor e não repita sala.”

**Verificação:** o script confirma **duas** rotas no site (`ACH–ARQ` e `ACH–BER`) e **uma** rota no jogo, quando as duas falsas são lacradas e `ACH–CAP` é aberta. O jogo não “escolhe a resposta”: ele elimina as alternativas com evidência física. As arestas são `[PROPOSTA]` e não foram reconciliadas com o layout.

---

## 5. EO-03 — O arquivo que não é texto

**Pergunta do site:** “O que o arquivo diz?”

**Peça do site (nova):** um dump hexadecimal de 12 bytes:

```text
0c 74 7f 03 07 15 0e 13 78 60 05 08
```

**Peça do jogo (nova):** a etiqueta da fita em `box13` tem duas metades: `C13` e `FITA`. O jogador junta as duas para formar a chave `C13FITA`. O laptop tem um app de XOR simples.

**Cadeia:**
1. O jogador reconhece hexadecimal; tenta ASCII e falha.
2. Encontra as duas metades da chave no jogo.
3. Aplica XOR byte a byte com `C13FITA`, repetida.
4. Obtém `OELENAOPISCA`; normaliza para `O ELE NÃO PISCA`.

**Resposta:** `O ELE NÃO PISCA`.

**Por que não é brute force:** o dump não é texto; sem a chave de sete bytes, não há texto legível. Isso **não é criptografia séria**: um XOR repetido pode ser atacado por crib-dragging porque o começo da frase é previsível. O enigma é de dedução, não de segurança.

**Dicas:** (1) “Não é ASCII.” (2) “Duas metades, uma chave.” (3) “XOR, não soma.”

**Verificação:** o script confirma a chave e o texto `OELENAOPISCA`. [PROPOSTA]

---

## 6. EO-04 — O erro que corrige

**Pergunta do site:** “Qual palavra o bloco corrige e quantos erros ele tinha?”

**Peça do site (nova):** um bloco de 70 bits, com três erros:

```text
1011100100100010011011111111010010101010101001100101010110011000100101
```

**Peça do jogo (nova):** em `archive_docs`, um cartão de paridade mostra as posições 1, 2 e 4 e a **ordem dos blocos** (qual bloco é o primeiro nibble). O cartão não diz “Hamming”; o jogador deduz. Sem a ordem, o site sozinho tem os bits, mas não sabe como remontar o ASCII.

**Cadeia:**
1. O jogador agrupa os 70 bits em dez blocos de 7.
2. Calcula o síndrome de cada bloco: `3, 5, 7` nos três primeiros; zero nos demais.
3. Corrige os bits nas posições apontadas.
4. Junta os nibbles corrigidos e lê ASCII: `DORME`.
5. Conta os três bits corrigidos e digita a palavra e o número.

**Resposta:** `DORME 3` (forma canônica: palavra, espaço, número). O campo normaliza hífen e espaço para o mesmo separador, então `DORME-3` e `DORME 3` chegam ao mesmo digest; a resposta canônica é `DORME 3`.

**Por que não é brute force:** a palavra só aparece depois de corrigir os bits; o número de erros é parte da resposta; o site não aceita só `DORME`. A forma canônica é `DORME 3`.

**Dicas:** (1) “Sete bits, um erro por bloco.” (2) “O síndrome é um endereço.” (3) “O resultado é ASCII, não texto direto.”

**Verificação:** o script confirma os síndromes `[3, 5, 7, 0, 0, 0, 0, 0, 0, 0]` e a palavra `DORME`. O `3` é a contagem de bits corrigidos; o site guarda a forma canônica `DORME 3`. [PROPOSTA]

---

## 7. EO-05 — O arquivo dentro do arquivo

**Pergunta do site:** “Qual frase o payload esconde?”

**Peça do site (nova):** uma imagem `fita_13.png` normal; depois do marcador `IEND`, há 13 bytes:

```text
70 75 78 67 70 7d 70 7c 70 70 70 71 70
```

**Peça do jogo (nova):** no `calendar`/`memory_bench`, o jogador encontra a contagem **13 — 1 — 3** (treze marcas, um relógio, três espelhos); a contagem é `[PROPOSTA]` e precisa ser criada nesses objetos. A chave é `1313`. O laptop tem um extrator de bytes após o fim da imagem e um XOR.

**Cadeia:**
1. O jogador abre a imagem e não vê nada.
2. Inspeciona o arquivo e encontra bytes depois do `IEND`.
3. Junta a contagem do jogo e monta a chave `1313`.
4. Extrai os 13 bytes e aplica XOR.
5. Lê `AFITANAOACABA`; normaliza para `A FITA NÃO ACABA`.

**Resposta:** `A FITA NÃO ACABA`.

**Por que não é brute force:** a imagem parece válida; sem o extrator e a contagem, o payload não aparece. **Fraqueza conhecida:** os bytes são imprimíveis (dá para ver que há texto) e a chave é numérica; isso não é esconderijo forte, é camada de descoberta.

**Dicas:** (1) “A imagem termina antes do arquivo.” (2) “Conte o que está na parede.” (3) “13–1–3, não 13–3–1.”

**Verificação:** o script confirma o payload e o texto. [PROPOSTA]

---

## 8. EO-06 — A voz que não foi gravada

**Pergunta do site:** “Qual frase a voz diz?”

**Peça do site (nova):** um WAV estéreo de 40 segundos. O canal direito tem **313 amostras de atraso** em relação ao esquerdo; os dois parecem o mesmo chiado. O site deixa o jogador ampliar a forma de onda e comparar os canais, mas não mostra o número. Depois de alinhar:

```text
L = ruído + voz
R = ruído − voz
```

**Peça do jogo (nova):** o `vhs_player` ganha um **medidor de correlação** e um controle de **offset de amostras**. O jogador ajusta o offset até a correlação subir; com 313 amostras, inverte um canal e subtrai, e o ruído comum se cancela. O número não é para ser ouvido; é medido. O app não se chama “inversor de fase”.

**Cadeia:**
1. O jogador ouve o arquivo e conclui que é só ruído.
2. Percebe que os canais são diferentes quando usa fones.
3. Usa o medidor de correlação do jogo e ajusta o offset até o pico; encontra 313 amostras.
4. Subtrai **L − R** (equivale a inverter R e somar); o ruído comum desaparece e sobra `2·voz`.
5. Ouve a frase e digita.

**Resposta:** `A VOZ VEM DE DENTRO`.

**Por que não é brute force:** a frase não está em nenhum canal sozinho; ela só existe na diferença. O site não oferece transcrição.

**Dicas:** (1) “Ouça com fones.” (2) “Os canais não são iguais.” (3) “Inverta um lado e subtraia.”

**Verificação:** o script testa a identidade `L − R = 2·voz` com amostras; ele **não** testa o atraso nem o medidor. O WAV precisa ser gerado com 313 amostras de atraso para o controle ter função. A frase em si é `[PROPOSTA]` e precisa de gravação; **nenhum teste com jogadores humanos foi feito.** [PROPOSTA]

---

## 9. O que ainda não existe

- Nenhuma das seis pistas do site.
- Nenhum dos objetos novos: `offset de amostras`, `medidor de correlação`, extrator de payload, cartão de paridade, diagrama de serviço e a contagem 13–1–3 do EO-05.
- O grafo do EO-02 não foi reconciliado com `data/labyrinth_layout.json`; as arestas são `[PROPOSTA]`.
- O WAV do EO-06 não foi gravado.
- As respostas não estão em `_gabarito/answers.json`; nenhum digest foi gerado.
- Nada foi alterado em `Sites/RegressaoAMedia`, no DreamMaze ou em `puzzles.js`.

**Próximo passo, se aprovado:** criar os artefatos, reconciliar o grafo, gerar os digests e só então implementar no site e no jogo.
