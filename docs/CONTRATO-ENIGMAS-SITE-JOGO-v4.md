# CONTRATO — EO-01 A EO-06: PÓS-SETOR 4 → DOWNLOAD → JOGO

**Status:** `[PROPOSTA]` no fluxo do site; o Godot tem painel, andar 7, caixa e EO-02/04/05/06 em handlers/testes headless. Sem site, sem aprovação visual, sem walkthrough real.

## Fluxo

1. Site: senha `Obrigada Carlito`.
2. RAM-019…RAM-024.
3. `setorConcluido(resolvidos, 4) === true` (6/6).
4. Site mostra o **download do jogo** e o bloco **EO-01…EO-06**.
5. Jogador baixa, joga, volta e digita as respostas.

## Site — opção A

- Bloco dentro do Setor 4, no branch `!protegido`.
- Condição: `setor.n === 4 && liberado && setorConcluido(resolvidos, 4)`.
- Aparece depois dos seis cartões/CTA; não duplicar `labirinto-cta`.
- EO fora de `PUZZLES`: 36, 6×6, barra, Relatório, `ram.setores.v1`, gate/cooldown do Setor 5 intactos.
- EO **não** são obrigatórios para o Setor 5, salvo decisão contrária.
- Estado `ram.eo.resolvidos.v1`.
- Digests `answers-eo.json`/`selos-eo.js`/`conferirEo`.

## Download

- Link/arquivo definido pelo usuário; o prompt não inventa URL.
- Variável explícita, por exemplo `VITE_JOGO_DOWNLOAD_URL`.
- Sem URL: estado “não configurado”, sem link falso.
- Build Godot e `.ogv` não entram no `public/` do site.
- `.ogv` é de terceiros; se o build público o excluir, o tablet do EO-01 não existe nessa cópia.

## Jogo

- Pistas físicas; o site só valida a resposta final.
- Vídeo: `assets_sourced/private/video/eo01_tablet.ogv`; Theora/Vorbis; 960×720; 4:3; 503,7 s; ~79 MB; ignorado pelo Git; não redistribuir; não testado no Godot.
- Elevador/andar 7/8/11 sob gate até aprovação.
- Sem renomear legado em massa; sem nome do antagonista/número proibido em respostas/pistas novas.

## Respostas

| EO | Pergunta | Resposta |
|---|---|---|
| EO-01 | O nome do começo | `The House With No Windows` |
| EO-02 | Quem veio antes? | `Thomas` |
| EO-03 | Onde ela está? | `Andar 11` |
| EO-04 | O que isso é? | `Minha casa` |
| EO-05 | Quem mentiu para nós? | `Nosso deus` |
| EO-06 | Quem irá nos salvar? | `Arquivista` |

Digest é ofuscação, não segurança. O site não verifica a cadeia do jogo.
