# ENIGMAS CRUZADOS — v7 (sequência do roteiro)

**Status:** `[PROPOSTA]` integral. Nada foi implementado no site nem no Godot.
**OBSOLETO:** substituído pelo `ENIGMAS-CRUZADOS-v8.md`; este arquivo fica como histórico.
**Substitui:** `ENIGMAS-CRUZADOS-v5.md` e o rascunho v6, que foi apagado por estar fraco.
**Regras:** nenhuma resposta usa o nome do antagonista nem o número proibido; as pistas também evitam os dois.
**Formato:** cada EO tem 4–5 passos; a saída de um passo é a chave do próximo; o site só valida a resposta final.
**Ordem do roteiro:** corredor/elevador → labirinto → Achados → Escritório/Arquivo → Capela → “Quarto?” → Crisálida. A numeração dos EO é ordem de puzzle; a ordem de jogo é a do roteiro. Por isso o EO-05 (Capela) é jogado antes do EO-04 (“Quarto?”), embora venha depois no número.

> **EO-01 fixo:** Morse falso (ponto `0`, traço `1`) → `0111 0000 0011 0100` → andar `7` → cadeado `034` → tablet/vídeo → pergunta “O nome do começo” → `The House With No Windows`.

---

## 1. Respostas

| EO | Pergunta | Resposta | Estado |
|---|---|---|---|
| EO-01 | O nome do começo | `The House With No Windows` | fixo |
| EO-02 | Quem veio antes? | `Thomas` | fixo; canon novo |
| EO-03 | Onde ela está? | `Andar 11` | fixo; andar inacessível |
| EO-04 | O que isso é? | `Minha casa` | fixo; “Quarto?” |
| EO-05 | Quem mentiu para nós? | `Nosso deus` | fixo; Agaleon |
| EO-06 | Quem irá nos salvar? | `Arquivista` | fixo; papel novo |
| EO-07 | O que o arquivo faz? | `O arquivo continua` | proposta |
| EO-08 | Qual andar não deveria existir? | `O andar que não existe` | proposta |
| EO-09 | Quem foi o primeiro? | `O primeiro guia` | proposta |
| EO-10 | O que o começo se tornou? | `O arquivista e o primeiro guia` | proposta |

`Thomas` e `Arquivista` não aparecem no `ROTEIRO-CAP1.md`; são canon novo do usuário. O andar 11 também é novo.

---

## 2. EO-02 — Quem veio antes?

1. **Site:** tíquete antigo de Achados, série `A-0417`, com uma dobra que esconde o nome.
2. **Jogo:** `ledger` de Achados tem três tíquetes; o jogador acha `A-0417` e vira o papel.
3. **Jogo:** o nome está escrito ao contrário; a câmera do jogo tem espelhamento e o jogador lê `THOMAS`.
4. **Site:** resposta `Thomas`.

**Checagem intermediária:** só o tíquete `A-0417` tem o verso espelhado; os outros dois são falsos. O espelhamento pela câmera é `[PROPOSTA]` e não existe no build atual; o site não mostra o nome.

---

## 3. EO-03 — Onde ela está?

1. **Site:** foto de Oribela com a ficha `C-12`; ao fundo, um painel de elevador com um botão apagado.
2. **Jogo:** `elevator_panel` tem o botão `11` sem luz; ele não responde.
3. **Jogo:** a ficha `C-12` tem `XI` na margem; o jogador converte o numeral romano para `11`.
4. **Site:** resposta `Andar 11`.

**Checagem intermediária:** `XI` é o único numeral na ficha; o botão 11 é o único apagado. O elevador recusa o andar de forma diegética.

---

## 4. EO-04 — O que isso é?

1. **Site:** planta de uma casa de madeira; a cozinha e a sala estão desenhadas, mas o quarto não tem porta.
2. **Jogo:** no “Quarto?”, a maquete da casa está sobre a mesa; uma parede é falsa.
3. **Jogo:** atrás da parede, uma fita toca ao contrário; o `vhs_player` revela “Eu construí isso”.
4. **Site:** resposta `Minha casa`.

**Checagem intermediária:** a planta e a maquete precisam coincidir; a fita só abre depois que a parede falsa é removida.

---

## 5. EO-05 — Quem mentiu para nós?

1. **Site:** página do missal com uma linha raspada; a tinta ainda marca “promessa”.
2. **Jogo:** Capela; as velas devem ser acesas na ordem do cartão de hino.
3. **Jogo:** o `confessional` esconde uma carta antiga: a salvação era um acordo.
4. **Site:** resposta `Nosso deus`.

**Checagem intermediária:** a ordem das velas é dada pelo cartão; a carta só aparece depois da ordem correta. O site não mostra a frase.

---

## 6. EO-06 — Quem irá nos salvar?

1. **Site:** bloco cifrado `TRCHBVUFMA`; abaixo, “a chave são as primeiras letras das quatro conclusões”.
2. **Jogo:** `crypto_table` tem a tabela de Vigenère.
3. **Jogo:** as respostas anteriores dão a chave pela **primeira letra de cada resposta**: `T` (Thomas), `A` (Andar 11), `M` (Minha casa), `N` (Nosso deus) → `TAMN`.
4. **Jogo:** decifrar `TRCHBVUFMA` com `TAMN` produz `ARQUIVISTA`.
5. **Site:** resposta `Arquivista`.

**Checagem intermediária:** o texto cifrado não é palavra; a chave só existe depois de quatro respostas. **O site só vê a resposta final**; a dependência é narrativa, não uma checagem do site. Não há como o site saber que o jogador passou pelo EO-02…EO-05.

---

## 7. EO-07 a EO-10 — propostas

- **EO-07:** frame sem imagem + relógio do sistema + tamanho de `FITA_03` → `O arquivo continua`.
- **EO-08:** lista de andares + botão 11 apagado + fusíveis → `O andar que não existe`.
- **EO-09:** quatro provas + três slots no “Quarto?” → `O primeiro guia`.
- **EO-10:** as nove respostas + tablet do EO-01 → `O arquivista e o primeiro guia`.

Nenhuma dessas quatro foi especificada pelo usuário; são propostas.

---

## 8. O que ainda falta

- Aprovar EO-07…EO-10 ou enviar as respostas.
- Confirmar `Thomas`, `Arquivista` e `Andar 11` como canon.
- Corrigir o elevador: a faixa não pode ter o número proibido; a proposta é `-3` a `11`, com o botão 11 apagado.
- O EO-04 vem antes do EO-05 na numeração, mas a Capela vem antes do “Quarto?” no roteiro; a ordem precisa ser decidida.
- Nada foi implementado, nenhum `answers.json` foi gerado e nada foi commitado.
