# CONTRATO — ENIGMAS EO-01 A EO-06 ENTRE SITE E JOGO

**Status:** `[PROPOSTA]`. Nada foi implementado. Este contrato evita que os dois agentes criem valores diferentes.

## Respostas fixas

| EO | Pergunta | Resposta exibida |
|---|---|---|
| EO-01 | O nome do começo | `The House With No Windows` |
| EO-02 | Quem veio antes? | `Thomas` |
| EO-03 | Onde ela está? | `Andar 11` |
| EO-04 | O que isso é? | `Minha casa` |
| EO-05 | Quem mentiu para nós? | `Nosso deus` |
| EO-06 | Quem irá nos salvar? | `Arquivista` |

## Dados compartilhados

| Peça | Valor | Dono |
|---|---|---|
| Áudio do EO-01 | `0111 0000 0011 0100` | site |
| Tíquete | `A-0417`; `1976-04-17` | ambos |
| Ficha | `C-12`; `1987` | ambos |
| Planta | casa de madeira; cozinha/sala/quarto sem porta | site desenha; jogo modela |
| Missal | “promessa” raspada | site desenha; jogo usa |
| Cifrado | `TRCHBVUFMA` | site |
| Chave | `TAMN` | jogo/site |
| Caixa do andar 7 | `034` | jogo |
| Tablet | vídeo de terceiros | jogo |

## Regras

- O site **não** valida passos intermediários; ele só vê a resposta final.
- O jogo **não** deve alterar os dados compartilhados sem atualizar este contrato e o v8.
- O site não prova que o jogador viu o jogo; o EO-06 é uma dependência narrativa, não uma checagem.
- O digest do site não é segurança forte para respostas curtas; é ofuscação contra leitura casual.
- O nome do antagonista e o número proibido não entram em respostas/pistas novas. O legado do jogo não será renomeado em massa.
- O vídeo é de terceiros; não redistribuir. Formato `.ogv` local ou link, a decidir.
- O tablet depende de UI de inventário; sem UI, “guardar” não existe.
- A ordem do botão 7, do mapa e do áudio do site precisa ser fechada antes de implementar.
