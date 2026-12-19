# ENIGMAS CRUZADOS — v5 (cadeia DNBHL)

**Status:** `[PROPOSTA]` integral. Nada foi implementado no site nem no Godot.
**OBSOLETO:** este documento foi substituído pelo `ENIGMAS-CRUZADOS-v7.md`; fica apenas como histórico. Contém “13 andares” e “O ELE” em propostas antigas.
**Substitui:** `ENIGMAS-CRUZADOS-v4.md` como lote ativo; o v4 fica como histórico.
**Formato:** cada EO é uma fase com 3–5 passos. A saída de um passo é a chave do próximo; o site só valida a resposta final. Sem feedback parcial.
**Página:** `/arquivo-cruzado-5` (proposta), separada do Setor 3.

> **Cânone fixo do EO-01:** o áudio é um “morse” falso: ponto = `0`, traço = `1`. O binário mostra `7-034`. O elevador leva ao andar 7; lá, uma caixa com cadeado `034` contém um tablet com o vídeo. A pergunta é “O nome do começo”; a resposta é `The House With No Windows`.
>
> O vídeo não será redistribuído. O tablet usa uma cópia local privada (`assets_sourced/private/`, fora do Git) ou abre o link no navegador; nada disso foi testado no Godot. O conteúdo do vídeo não é descrito aqui: só o título foi confirmado.

---

## 1. Regras da cadeia

- **Fase = fase, não “pista + resposta”.** O jogador resolve pequenos passos fora e dentro do jogo; o site só recebe o resultado final.
- **Verificação intermediária:** cada passo tem de produzir algo que se autoverifica — andar válido, palavra, arquivo que abre, coordenada, áudio inteligível.
- **Sem dica de formato no site.** As três dicas do site são narrativas e não dizem quantos dígitos, linhas ou símbolos existem.
- **Dependência crescente:** EO-01 a EO-03 ensinam o formato; EO-04 a EO-07 misturam mídias; EO-08 a EO-10 exigem voltar a fases anteriores.
- **Resposta final nunca em `puzzles.js`:** `_gabarito/answers.json` → `selos.mjs` → digest.

---

## 2. As dez fases

| EO | Título | Mecânica | Resposta final |
|---|---|---|---|
| EO-01 | O Começo | Morse falso → binário → andar 7 → cadeado 034 → vídeo | `The House With No Windows` |
| EO-02 | O mapa que não tem saída | mapa do andar 7 + rota | `NAO HA SAIDA` |
| EO-03 | Três nomes | fichas C-11/C-12 + áudio | `JERICO ORIBELA SUNNY` |
| EO-04 | A casa de madeira | foto + Vigenère + áudio reverso | `A CASA NAO E UMA CASA` |
| EO-05 | O quarto sem porta | planta + negativo + contagem | `O QUARTO NAO EXISTE` |
| EO-06 | O primeiro guia | terminal + fita + escolha | `O ELE NAO E O CARLITO` |
| EO-07 | O arquivo continua | pós-créditos + carimbo + relógio | `O ARQUIVO CONTINUA` |
| EO-08 | O andar que falta | 13 andares + grafo + fusíveis | `O ANDAR SETE E O UNICO` |
| EO-09 | A crisálida | quatro provas + memória | `O PRIMEIRO GUIA` |
| EO-10 | O nome do começo | meta-resposta com EO-01…EO-09 | `O ELE E O PRIMEIRO GUIA` |

> EO-02…EO-10 são **propostas**. Só o EO-01 foi especificado pelo usuário. As respostas e mecânicas podem ser trocadas antes de qualquer implementação.

---

## 3. EO-01 — O Começo (fase completa)

**Descrição do site:** “Que dor de cabeça... Onde que eu to..? Um elevador? Eu to em um prédio por acaso? Deixa eu ir até o elevador.”

**Passo 1 — site.** Um áudio parece Morse, mas o jogador percebe que não há letras: os pontos são `0` e os traços são `1`. O áudio tem quatro grupos separados por silêncios longos:

```text
0111   0000   0011   0100
```

**Passo 2 — decodificação.** O primeiro grupo dá o andar (`0111` = 7). Os outros três formam o cadeado:

```text
0000 = 0
0011 = 3
0100 = 4
```

**Resultado:** `7-034`.

**Passo 3 — jogo.** O painel do elevador tem treze andares interativos (`-3` a `9`). O jogador aperta `7`. O elevador desce/sobe e abre em um labirinto diferente. Em frente às portas há uma caixa com cadeado de três dígitos.

**Passo 4 — caixa.** O cadeado aceita `034`. Dentro, um tablet ligado. O vídeo começa; o Carlito diz:

> “O que? O meu video? Por que ele ta aqui?”

O jogador pode assistir até o fim ou guardar o tablet no inventário e rever depois. O vídeo é a pista, não um jumpscare.

**Passo 5 — pergunta.** O site pergunta **“O nome do começo”**. Resposta: `The House With No Windows`.

**Normalização:** maiúsculas, sem acentos, sem pontuação; `THE HOUSE WITH NO WINDOWS`. O título do vídeo confirmado é “Obelisk - The House With No Windows” (Lizardmeninc); não foi feita análise do conteúdo.

**Por que não é brute force:** o áudio não é Morse; é binário. O cadeado é um segundo passo, e a resposta final está no título, não no código. O site não aceita `7-034` como resposta.

---

## 4. EO-02 — O mapa que não tem saída

**Descrição:** “Isso é um labirinto? Ok...eu acho? É melhor que aquela casa de madeira pelo menos. E não tem ninguém falando comigo. Essa é nova. Deixa eu ver o mapa que me deixaram.”

**Pequenos passos:**
1. Site: fragmento do mapa do andar 7, sem a porta de saída.
2. Jogo: `map_board` do andar 7; o jogador cruza as rotas e encontra uma sala que o fragmento não mostra.
3. Jogo: a sala tem quatro portas, mas só uma não dá em parede; a contagem de saídas falsas gera uma palavra.
4. Site: a palavra é usada como chave para ler a legenda do mapa.

**Pergunta:** O que o mapa não mostra?  
**Resposta proposta:** `NAO HA SAIDA`.

**Dificuldade:** baixa-média; ensina que o mapa é uma peça, não a solução.

---

## 5. EO-03 — Três nomes

**Pequenos passos:**
1. Site: três trechos de áudio com nomes abafados.
2. Jogo: fichas C-11, C-12 e C-13 no Arquivo; o jogador cruza os nomes.
3. Jogo: a ficha C-13 mostra `45 dias por cabeça`; o jogador precisa escolher os três nomes que Carlito entregou.
4. Site: a resposta é a lista, não o número.

**Pergunta:** Quem Carlito entregou?  
**Resposta proposta:** `JERICO ORIBELA SUNNY`.

**Dificuldade:** média; introduz a ambiguidade “entregues” × “mortos no Exterior”.

---

## 6. EO-04 — A casa de madeira

**Pequenos passos:**
1. Site: foto de uma casa de madeira com uma legenda cortada.
2. Jogo: no “Quarto?”, a casa é uma maquete; por trás, uma fita com áudio reverso.
3. Site: o áudio invertido dá uma chave de Vigenère; a foto diz onde aplicar.
4. Jogo: a maquete tem uma parede falsa; dentro, a frase.

**Pergunta:** O que a casa esconde?  
**Resposta proposta:** `A CASA NAO E UMA CASA`.

**Dificuldade:** média-alta; mistura imagem, áudio e deslocamento.

---

## 7. EO-05 — O quarto sem porta

**Pequenos passos:**
1. Site: planta de um quarto com uma porta desenhada fora da parede.
2. Jogo: negativo fotográfico no “Quarto?”; o negativo mostra a porta real.
3. Jogo: contagem de móveis + número da ficha C-13; a conta dá um índice.
4. Site: o índice escolhe a palavra na legenda.

**Pergunta:** O que o quarto tem?  
**Resposta proposta:** `O QUARTO NAO EXISTE`.

**Dificuldade:** alta; o jogador precisa aceitar que a planta mente.

---

## 8. EO-06 — O primeiro guia

**Pequenos passos:**
1. Site: três falas do “Ele” sem identificação.
2. Jogo: terminal do Arquivo; a fita 03 mostra que o “Ele” já foi guia.
3. Jogo: o jogador compara as vozes e elimina Carlito, Kali e Eris.
4. Site: resposta com o nome do papel, não da pessoa.

**Pergunta:** Quem é o “Ele”?  
**Resposta proposta:** `O ELE NAO E O CARLITO`.

**Dificuldade:** alta; exige juntar as três fitas.

---

## 9. EO-07 — O arquivo continua

**Pequenos passos:**
1. Site: um carimbo de data em um frame sem imagem.
2. Jogo: pós-créditos do laptop; o relógio do sistema pula 13 minutos.
3. Jogo: o arquivo `FITA_03` cresce; o jogador mede o tamanho.
4. Site: a frase do terminal.

**Pergunta:** O que o arquivo faz?  
**Resposta proposta:** `O ARQUIVO CONTINUA`.

**Dificuldade:** alta; é o primeiro enigma que usa o estado do jogo, não um objeto.

---

## 10. EO-08 — O andar que falta

**Pequenos passos:**
1. Site: lista de 13 andares, um sem número.
2. Jogo: elevador; o botão `7` não está no painel até o EO-01 ser concluído.
3. Jogo: fusíveis de três andares; o jogador precisa ligar a energia do andar sem número.
4. Site: a frase que confirma qual andar é o único.

**Pergunta:** Qual andar não deveria existir?  
**Resposta proposta:** `O ANDAR SETE E O UNICO`.

**Dificuldade:** muito alta; depende do estado do elevador.

---

## 11. EO-09 — A crisálida

**Pequenos passos:**
1. Site: quatro provas (foto, ficha, áudio, recibo).
2. Jogo: “Quarto?”; três slots; o jogador precisa escolher a prova certa para cada slot.
3. Jogo: a parede abre; a Crisálida mostra o “Ele” como primeiro guia.
4. Site: a resposta é o papel, não o nome.

**Pergunta:** Quem o “Ele” foi antes?  
**Resposta proposta:** `O PRIMEIRO GUIA`.

**Dificuldade:** muito alta; é a revelação central.

---

## 12. EO-10 — O nome do começo (meta)

**Pequenos passos:**
1. O site exige que as nove respostas anteriores estejam corretas.
2. O jogo mostra o tablet do EO-01 outra vez; o título do vídeo é a chave.
3. O jogador combina a primeira e a última resposta: o começo é o título; o fim é o primeiro guia.
4. O site valida a frase final.

**Pergunta:** O que o começo se tornou?  
**Resposta proposta:** `O ELE E O PRIMEIRO GUIA`.

**Dificuldade:** meta; não é um puzzle novo, é o fecho da cadeia.

---

## 13. O que falta decidir

- Aprovar EO-02…EO-10 ou enviar as respostas que você quer fixar.
- Confirmar se o vídeo será um arquivo local privado ou link no navegador; nenhum dos dois foi testado.
- Confirmar a mudança de canon: o elevador deixa de ser “morto até o mapa” e passa a ter 13 andares interativos. Isso contradiz o `ROTEIRO-CAP1.md` atual; é `[PROPOSTA]`.
- O andar 7 e o cadeado `034` não colidem com `0712` (Achados) nem `0313` (login).
- Nada foi implementado; nenhuma resposta foi gravada em `answers.json`.
