# CONTRATO — ENIGMAS EO-01 A EO-06 (SITE SETOR 4 + JOGO)

**Status:** `[PROPOSTA]`. Nada implementado.

## Onde ficam

- **Site:** bloco extra dentro do **Setor 4**, depois de RAM-019…RAM-024.
- **Não** vira Setor novo, rota nova ou item de `PUZZLES`.
- `PUZZLES` continua **36**; 6 setores × 6 pacotes; `TOTAL_PACOTES` continua 36.
- O gate `Obrigada Carlito` e o cooldown de 3 h do Setor 4 continuam valendo.
- **Jogo:** pistas físicas nas salas; o site só valida a resposta final.

## Respostas

| EO | Pergunta | Resposta |
|---|---|---|
| EO-01 | O nome do começo | `The House With No Windows` |
| EO-02 | Quem veio antes? | `Thomas` |
| EO-03 | Onde ela está? | `Andar 11` |
| EO-04 | O que isso é? | `Minha casa` |
| EO-05 | Quem mentiu para nós? | `Nosso deus` |
| EO-06 | Quem irá nos salvar? | `Arquivista` |

## Dados

| Peça | Valor | Dono |
|---|---|---|
| Áudio | `0111 0000 0011 0100` | site |
| Tíquete | `A-0417`, `1976-04-17` | ambos |
| Ficha | `C-12`, `1987` | ambos |
| Planta | casa de madeira; cozinha/sala/quarto sem porta | site desenha; jogo modela |
| Missal | “promessa” raspada | site desenha; jogo usa |
| Cifrado | `TRCHBVUFMA` | site |
| Chave | `TAMN` | jogo/site |
| Caixa | `034` | jogo |
| Vídeo | `assets_sourced/private/video/eo01_tablet.ogv` | jogo |

## Vídeo

- Theora/Vorbis; 960×720; DAR 4:3; 503,7 s; ~79 MB.
- Privado, ignorado pelo Git; não redistribuir, não commitar, não incluir no export público sem decisão.
- Ainda não testado no `VideoStreamPlayer` do Godot.
- O arquivo é de terceiros; uso privado.

## Regras

- Site não valida passos intermediários; só a resposta final.
- Jogo não altera dados compartilhados sem atualizar este contrato e o v8.
- Digest é ofuscação, não segurança; respostas curtas são brute-forçáveis offline.
- O EO-06 revela o método; o site não prova que o jogador passou pelo jogo.
- Nome do antagonista/número proibido não entram em respostas/pistas novas; legado do jogo não será renomeado em massa.
- O tablet depende de UI de inventário; sem UI, “guardar” não existe.
- A ordem botão 7 × mapa × áudio e a aprovação do elevador continuam pendentes.
