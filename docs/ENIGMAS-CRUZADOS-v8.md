# ENIGMAS CRUZADOS — v8 (EO-01 a EO-06)

**Status:** `[PROPOSTA]` nos passos intermediários; os valores EO-01…EO-06 e as datas `A-0417/5863` e `C-12/5874` foram aprovados pelo usuário. O Godot tem handlers/testes headless para EO-02/04/05/06; o site e a aprovação visual continuam pendentes.
**Substitui:** `ENIGMAS-CRUZADOS-v7.md` como lote ativo. O v7 fica como histórico.
**Escopo:** somente EO-01 a EO-06. EO-07 em diante saem deste documento.
**Regras:** nenhuma resposta usa o nome do antagonista nem o número proibido; as pistas também evitam os dois. O site valida só a resposta final, sem feedback parcial.
**Ordem de jogo:** corredor/elevador → labirinto → Achados → Escritório/Arquivo → Capela → “Quarto?”. A numeração dos EO é ordem de publicação, **não** ordem de jogo: o EO-04 só fica disponível quando o “Quarto?” é liberado; o EO-05 fica disponível na Capela; o EO-06 exige os dois. Não são “qualquer ordem”.

> **Cânone fixo do EO-01:** Morse falso (ponto `0`, traço `1`) → `0111 0000 0011 0100` → andar `7` → cadeado `034` → tablet/vídeo → pergunta “O nome do começo” → `The House With No Windows`.

---

## 1. EO-01 — O Começo

**Pergunta:** O nome do começo  
**Resposta:** `The House With No Windows`

### Passos
1. **Site:** um áudio parece Morse, mas não forma letras. O jogador percebe que ponto = `0` e traço = `1`.
2. **Áudio:** quatro grupos separados por silêncios longos: `0111`, `0000`, `0011`, `0100`.
3. **Binário:** `0111` = andar `7`; `0000`, `0011`, `0100` = `0`, `3`, `4`.
4. **Jogo:** o painel do elevador tem quinze andares (`-3` a `11`); o jogador aperta `7`.
5. **Andar 7:** em frente ao elevador, uma caixa com cadeado de três dígitos; o código `034` abre.
6. **Tablet:** o vídeo começa; Carlito diz “O que? O meu video? Por que ele ta aqui?”. O jogador pode assistir ou guardar.
7. **Site:** o título do vídeo é a resposta: `The House With No Windows`.

### Verificações intermediárias
- O painel só aceita o andar se o binário foi lido corretamente.
- O cadeado só abre com `034`.
- O tablet mostra o título no arquivo ou na tela inicial; o jogador precisa ler, não adivinhar. **O nome do arquivo/título na tela é `[PROPOSTA]`; o vídeo real não foi analisado.**
- O conteúdo do vídeo não foi analisado; o título foi confirmado na página pública.

**Dificuldade:** baixa-média. Ensina que a mídia “falsa” esconde uma camada binária.

---

## 2. EO-02 — Quem veio antes?

**Pergunta:** Quem veio antes?  
**Resposta:** `Thomas`

### Passos
1. **Site:** um tíquete antigo de Achados e Perdidos, série `A-0417`, data `5863-04-17`; o nome está coberto por uma dobra.
2. **Jogo:** o `ledger` de Achados tem três tíquetes; o jogador encontra o de série `A-0417`.
3. **Jogo:** o verso está escrito ao contrário; em vez de espelhar a câmera, o jogador encosta o papel no vidro e usa a lanterna por trás. O nome aparece: `THOMAS`. **Essa mecânica é `[PROPOSTA]` e não existe no build.**
4. **Jogo:** a data do tíquete é anterior à ficha de entrada de Carlito; a ficha de Carlito é `[PROPOSTA]` e ainda não tem data canônica. O que importa é a ordem relativa, não um ano inventado.
5. **Site:** resposta `Thomas`.

### Verificações intermediárias
- Só o tíquete `A-0417` tem o verso espelhado; os outros dois são falsos.
- A data de 5863 é anterior à ficha de Carlito; a data de Carlito ainda não é exibida. O que importa é a ordem relativa, não um ano inventado.
- O nome não aparece no site; o site não mostra o formato.

**Dificuldade:** baixa-média. Primeira troca de mídia (site → papel → jogo).

---

## 3. EO-03 — Onde ela está?

**Pergunta:** Onde ela está?  
**Resposta:** `Andar 11`

### Passos
1. **Site:** foto de Oribela com a ficha `C-12`; ao fundo, um painel de elevador com o `8` apagado e o `11` sem carga.
2. **Jogo:** o `elevator_panel` tem o `8` sem luz; o `11` também está sem luz, mas aceita o toque e recusa o destino.
3. **Jogo:** a ficha `C-12` tem o ano de entrada `5874`; o tíquete do EO-02 tem `5863`.
4. **Conta:** `5874 − 5863 = 11`; o resultado escolhe o botão `11`, não o `8`.
5. **Jogo:** o elevador recusa o andar com uma mensagem diegética; o jogador entende que o destino existe, mas está bloqueado.
6. **Site:** resposta `Andar 11`.

### Verificações intermediárias
- A ficha e o tíquete são as únicas datas que batem; a diferença é exatamente 11.
- Há dois botões apagados (`8` e `11`); a conta elimina o `8`.
- O site não mostra a conta; a resposta é um lugar, não um número solto.

**Dificuldade:** média. A resposta é um andar que o jogador não pode visitar.

---

## 4. EO-04 — O que isso é?

**Pergunta:** O que isso é?  
**Resposta:** `Minha casa`

### Passos
1. **Site:** planta de uma casa de madeira, com cozinha, sala e um quarto sem porta.
2. **Jogo:** no “Quarto?”, há uma maquete da mesma casa sobre a mesa; uma parede é falsa.
3. **Jogo:** o jogador mede a planta e a maquete; as proporções coincidem, provando que é a mesma casa.
4. **Jogo:** atrás da parede falsa, uma fita toca ao contrário; o `vhs_player` revela “Eu construí isso”.
5. **Site:** resposta `Minha casa`.

### Verificações intermediárias
- A planta e a maquete têm as mesmas divisões e proporções; uma casa genérica não fecharia.
- A fita só é acessível depois da parede falsa.
- O site não mostra a frase; o jogador precisa ouvir.

**Dificuldade:** média-alta. Exige comparação espacial e áudio reverso.

---

## 5. EO-05 — Quem mentiu para nós?

**Pergunta:** Quem mentiu para nós?  
**Resposta:** `Nosso deus`

### Passos
1. **Site:** página do missal com uma linha raspada; a tinta ainda marca “promessa”.
2. **Jogo:** na Capela, o cartão de hino define a ordem das velas; o verso do cartão tem a legenda dos quatro símbolos do selo. O cartão foi implementado; a leitura visual ainda não foi aprovada.
3. **Jogo:** o jogador acende as velas na ordem correta; o `confessional` abre.
4. **Jogo:** dentro, uma carta antiga usa quatro símbolos do selo de Agaleon; o cartão de hino funciona como chave de substituição.
5. **Jogo:** a carta diz que a salvação era um acordo, não uma promessa.
6. **Site:** resposta `Nosso deus`.

### Verificações intermediárias
- A ordem das velas vem do cartão, não do site.
- Os símbolos só fazem sentido com o cartão de hino.
- A carta só aparece depois da ordem correta.
- O site não mostra a frase; a resposta é a conclusão.

**Dificuldade:** alta. Primeira contradição direta do canon religioso.

---

## 6. EO-06 — Quem irá nos salvar?

**Pergunta:** Quem irá nos salvar?  
**Resposta:** `Arquivista`

### Passos
1. **Site:** bloco cifrado `TRCHBVUFMA`; abaixo, “a chave são as primeiras letras das quatro conclusões”.
2. **Jogo:** `crypto_table` tem a tabela de Vigenère.
3. **Chave:** `T` (Thomas), `A` (Andar 11), `M` (Minha casa), `N` (Nosso deus) → `TAMN`.
4. **Jogo:** decifrar `TRCHBVUFMA` com `TAMN` produz `ARQUIVISTA`.
5. **Jogo:** a palavra decifrada abre a gaveta do `crypto_table`; não há carimbo com a resposta. O jogador confirma `ARQUIVISTA` no terminal. A gaveta foi implementada; a leitura visual ainda não foi aprovada.
6. **Site:** resposta `Arquivista`.

### Verificações intermediárias
- O texto cifrado não é palavra; a chave só existe depois das quatro respostas.
- `ARQUIVISTA` é uma palavra real e a gaveta abre com ela; não há uma cópia da resposta antes da decifração.
- O site só vê a resposta final; a dependência é narrativa e matemática, não uma checagem do site.

**Dificuldade:** alta. É o primeiro EO que depende da cadeia inteira.

---

## 7. O que não existe

- Tíquete `A-0417` com data `5863-04-17`, verso espelhado e ficha de Carlito sem data canônica: `[PROPOSTA]`.
- Ficha `C-12` com ano `5874` (fixado pelo usuário): `[PROPOSTA]` apenas nos traços físicos.
- Maquete com parede falsa e fita reversa: `[PROPOSTA]`.
- Carta com símbolos de Agaleon: `[PROPOSTA]`.
- Gaveta do `crypto_table` que abre com `ARQUIVISTA`: `[PROPOSTA]`.
- O vídeo não foi baixado, convertido ou testado; Godot não toca YouTube nativamente.
- O inventário não tem UI; “guardar o tablet” ainda não é jogável.
- Nada foi implementado no site ou no jogo; nenhum `answers.json` foi gerado; nada foi commitado.
