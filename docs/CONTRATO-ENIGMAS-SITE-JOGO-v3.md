# CONTRATO — ENIGMAS EO-01 A EO-06 (SITE SETOR 4, OPÇÃO A + JOGO)

**Status:** `[PROPOSTA]`. Nada implementado.

## Site — opção A fechada

- Os seis EO ficam **dentro do Setor 4**, como bloco extra.
- Renderização em `Archive.jsx`, vista `kind: "setor"`, `n: 4`, **depois** dos cartões RAM-019…RAM-024.
- O bloco aparece quando `acesso4 === true` (senha `Obrigada Carlito`); não exige os seis pacotes resolvidos, salvo decisão contrária.
- **Fora de `PUZZLES`**: 36 pacotes, 6×6, `TOTAL_PACOTES`, barra, Relatório, `resolvidos`, `setorConcluido`, `marcarSetorConcluido`, gate/cooldown do Setor 5 não mudam.
- Estado próprio: `ram.eo.resolvidos.v1`; não usar `ram.setores.v1`.
- Digests próprios: `answers-eo.json` + `selos-eo.js` + `conferirEo`; não tocar nas 36 chaves.
- Sem rota, router, view global ou Setor novo.
- Sem respostas no cliente/metadados; normalizador e digest existentes.

## Jogo

- Pistas físicas nas salas; o site só valida a resposta final.
- Vídeo: `assets_sourced/private/video/eo01_tablet.ogv`; Theora/Vorbis; 960×720; 4:3; 503,7 s; ~79 MB; ignorado pelo Git; não redistribuir.
- Ainda não testado no `VideoStreamPlayer`.
- O elevador/andar 7/8/11 depende de aprovação; o prompt do jogo mantém o gate.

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

| Peça | Valor |
|---|---|
| Áudio | `0111 0000 0011 0100` |
| Tíquete | `A-0417`, `1976-04-17` |
| Ficha | `C-12`, `1987` |
| Cifrado | `TRCHBVUFMA` |
| Chave | `TAMN` |
| Caixa | `034` |

## Regras

- Site não prova que o jogador passou pelo jogo; a cadeia é narrativa/matemática.
- Digest é ofuscação, não segurança.
- Nome do antagonista/número proibido não entram em respostas/pistas novas; legado do jogo não será renomeado em massa.
- O tablet depende de UI de inventário.
- A ordem botão 7 × mapa × áudio e a aprovação do elevador continuam pendentes.
