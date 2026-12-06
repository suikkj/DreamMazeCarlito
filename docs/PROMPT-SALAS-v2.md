# PROMPT — ANDARES, LABIRINTOS E DISTRIBUIÇÃO DAS SALAS — v2

> **Status:** aprovado em 2026-12-06; implementação parcial. O corredor, o labirinto e as seis salas canônicas estão em `-2`; os demais andares ainda são trânsito.
> **Substitui:** `PROMPT-SALAS-v1.md` no que diz respeito à distribuição por andares; o v1 continua válido para composição interna de cada sala.
> **Relação com o canon:** hoje o elevador leva a um labirinto e o elevador de carga leva ao “Quarto?”. A distribuição de 15 andares (`-3` a `11`) é uma mudança de canon pedida pelo usuário.

## 1. Regra geral

- **15 andares:** `-3, -2, -1, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11`.
- Cada andar tem um **labirinto próprio**: seed, topologia, materiais, iluminação e marcos diferentes.
- As 10 salas existentes são **espalhadas**; não ficam todas no mesmo andar.
- O elevador chega a um saguão pequeno; a sala do andar fica a 10–30 s de caminhada.
- O jogador pode voltar; o mapa registra andar e sala, não a solução.
- Nada de labirinto gigante em todos os andares: 2 andares são corredores de trânsito, 3 são labirintos grandes, o resto é médio.

## 2. Distribuição proposta

| Andar | Labirinto | Sala / função |
|---:|---|---|
| -3 | Corredor de Pedra | Elevador; tutorial; porta de manutenção |
| -2 | Labirinto A | Labirinto canônico; porta que some |
| -1 | Labirinto B | Achados e Perdidos |
| 0 | Labirinto C | Escritório do Linus |
| 1 | Labirinto D | Arquivo Morto |
| 2 | Labirinto E | Capela de Agaleon |
| 3 | Labirinto F | Enfermaria / Berçário |
| 4 | Labirinto G | Sala de Máquinas |
| 5 | Labirinto H | “Quarto?” |
| 6 | Labirinto I | Crisálida |
| 7 | Labirinto J | Caixa `034`, tablet e vídeo |
| 8 | Labirinto K | Trânsito / fusíveis |
| 9 | Labirinto L | Fecho / elevador final |
| 10 | Labirinto M | Trânsito / arquivo morto |
| 11 | Labirinto N | Oribela; botão apagado e inacessível |

> Andares 8 a 11 são `[PROPOSTA]`; não têm sala canônica. O andar 7 é o único com a caixa do EO-01. O andar 11 existe no painel, mas não abre.

## 3. Labirintos

- Cada andar tem `seed` própria e um arquivo de layout em `data/floors/floor_<n>.json`.
- O layout atual `data/labyrinth_layout.json` (grid 16×12, entrada `ELEVADOR` em `[8,11]`) vira o **modelo** do andar -2; os outros são variações com outra topologia, não recolor.
- Regras por andar: um elevador de entrada, uma sala focal, 2–3 marcos, no máximo 2 becos sem saída, passagem mínima de 1,4 m.
- O mapa do jogo mostra o andar atual e as salas visitadas; não mostra a solução.
- O “Quarto?” continua sendo a exceção: não é um andar normal; a entrada é pelo elevador de carga da Sala de Máquinas.

## 4. IDs e estado

- Preservar `elevator`, `elevator_panel`, `freight`.
- Adicionar `floor_select`, `floor_indicator`, `parcel_034`, `tablet_video`.
- Estado: `Game.run["floor"]`, `Game.run["floor7_visited"]`, `Game.run["tablet_taken"]`.
- Não renomear IDs sem atualizar o `match` de `asfitas_main.gd`.

## 5. Aceite

- [ ] 15 andares navegáveis; cada um com layout distinto; o 11 não abre.
- [ ] 10 salas distribuídas; nenhuma sala duplicada.
- [ ] Andar 7 com caixa `034` e tablet.
- [ ] Volta entre andares sem quebrar puzzles.
- [ ] Nenhuma alteração de código nesta fase.

Nada disso foi implementado ou testado.
