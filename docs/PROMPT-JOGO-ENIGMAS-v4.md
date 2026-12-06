# PROMPT — JOGO: receber o jogador pós-Setor 4, vídeo .ogv e EO-01 a EO-06

> **Contrato ativo:** `CONTRATO-ENIGMAS-SITE-JOGO-v4.md`.

Você é o agente do jogo **DreamMaze** em Godot. Trabalhe somente no repositório do jogo. Não edite o site.

## Estado verificado

- Repo: `C:/Users/lucas/Documents/Projetos programação/DreamMazeCarlito`
- Branch `ui-v2`; HEAD `a0fd7d1`; `main` em `6917db2`.
- O v8 está em `docs/ENIGMAS-CRUZADOS-v8.md`, não rastreado.
- Também não rastreados: `docs/PROMPT-ELEVADOR-v3.md`, `docs/PROMPT-SALAS-v2.md`, `docs/tools/enigmas_v8_verify.py`, v5/v7 e docs obsoletos.
- Verificador: `python3.12 docs/tools/enigmas_v8_verify.py`.
- `BUILD_REPORT.md` está defasado.
- Inventário só existe como dados (`Game.run["inventory"]`), sem UI.
- O elevador de 15 andares/andar 11 foi **aprovado em 2026-12-06**; a implementação está parcial e contradiz o `ROTEIRO-CAP1.md` original, que fica preservado como canon literário.

## Novo ponto de entrada

O jogo agora é o **destino pós-Setor 4**: o jogador resolve RAM-019…024 no site, baixa o jogo e chega para os EO.

- O site entrega o link/arquivo; o jogo **não** implementa download.
- O jogo pode assumir que o jogador já viu o Setor 4, mas **não** deve assumir que ele viu pistas que só existem no site.
- Não incluir o site, o build do site ou assets do site no repositório do jogo.
- O jogo é privado, sem objetivo monetário.

## Vídeo

- Arquivo: `assets_sourced/private/video/eo01_tablet.ogv`.
- Theora/Vorbis; 960×720; 4:3; 503,7 s; ~79 MB; ignorado pelo Git.
- Conteúdo de terceiros; uso privado. **Não commitar, não incluir em build público e não redistribuir.**
- Godot 4 usa `VideoStreamPlayer` com Theora/Vorbis. **Teste carregamento e reprodução antes de dizer que funciona.**
- Se o build público excluir o vídeo, o EO-01 perde o tablet; isso é decisão do usuário. Não substitua por um vídeo falso.

## Gate do elevador

O prompt mantém o gate deliberado:

- **Implemente** 15 andares, botão 7, 8/11 e andar 7/11 conforme a aprovação explícita de 2026-12-06; o painel, o andar 7 e a caixa já existem.
- **Pode implementar agora:** EO-02 (Achados), EO-05 (Capela), EO-06 (Arquivo); EO-04 (“Quarto?”) se a sala atual permitir, sem elevador.
- Primeiro relatório curto do que existe; depois fatia mínima.
- A aprovação “15 andares/7/8/11” foi dada em 2026-12-06; o gate caiu. O `8` fica sem carga e o `11` recusa.

Motivos do gate: o roteiro atual diz que o elevador está morto até o mapa; o build não tem cabine com colisão; o inventário não tem UI; a ordem áudio do site × mapa × botão 7 não foi fechada; 15 labirintos são uma obra grande. O gate evita que o agente mude canon e quebre a Fita 01 sozinho.

## Contrato compartilhado

| Peça | Valor |
|---|---|
| Tíquete | `A-0417`, `5863-04-17` |
| Ficha | `C-12`, `5874` |
| Cifrado | `TRCHBVUFMA` |
| Chave | `TAMN` |
| Planta | casa de madeira; cozinha/sala/quarto sem porta |
| Missal | “promessa” raspada |
| Áudio | `0111 0000 0011 0100` |

## Respostas

| EO | Pergunta | Resposta |
|---|---|---|
| EO-01 | O nome do começo | `The House With No Windows` |
| EO-02 | Quem veio antes? | `Thomas` |
| EO-03 | Onde ela está? | `Andar 11` |
| EO-04 | O que isso é? | `Minha casa` |
| EO-05 | Quem mentiu para nós? | `Nosso deus` |
| EO-06 | Quem irá nos salvar? | `Arquivista` |

Só as respostas são fixas; os passos são `[PROPOSTA]`.

## Tarefas liberadas agora

### EO-02 — Achados
- `ledger` com três tíquetes; `A-0417` é o único com verso espelhado.
- Lanterna por trás do papel para ler `THOMAS`.
- Data `5863-04-17`; ficha de Carlito é `[PROPOSTA]` sem data canônica.

### EO-05 — Capela
- Cartão de hino: ordem das velas.
- Verso do cartão com a legenda dos quatro símbolos; o cartão atual só tem a ordem, então o verso é `[PROPOSTA]`.
- `confessional` abre após a ordem correta; carta com símbolos de Agaleon.
- A carta diz que a salvação era um acordo, não uma promessa.

### EO-06 — Arquivo
- `crypto_table` com Vigenère.
- `TRCHBVUFMA` + `TAMN` → `ARQUIVISTA`.
- A palavra abre a gaveta do `crypto_table`; não criar carimbo com a resposta.
- O site só valida a resposta final; não invente checagem de cadeia.

### EO-04 — “Quarto?”
- Maquete da casa; parede falsa; fita reversa “Eu construí isso”.
- A planta do site e a maquete precisam ser a mesma casa.
- Defina uma medição legível; “as proporções coincidem” não é mecânica.

## Bloqueado até aprovação

### EO-01/EO-03 — elevador
- Painel com 15 andares `-3` a `11`; `7` após o mapa; `8` sem carga; `11` habilitado mas recusado; andar 7 com caixa `034`.
- Tablet: `eo01_tablet.ogv`; falas e ações; UI de inventário.
- O `8` é chamariz; explique por que existe ou remova.
- A ordem áudio do site × mapa × botão 7 precisa ser fechada.

## Legado

O código tem identificadores antigos. Não renomeie em massa. A regra de não usar o nome do antagonista nem o número proibido vale para **respostas e pistas novas**. Audite o legado e reporte.

## Evidência

- Rodar Godot headless/console; capturar tela e logs.
- Testar o `.ogv` no `VideoStreamPlayer`; se falhar, reportar.
- Atualizar `BUILD_REPORT.md` com HEAD, implementado, stub e não testado.
- Testar: `A-0417`, `C-12`, velas, `crypto_table`, maquete; se aprovado, portas, viagem, botão 7, botão 11, caixa `034`, tablet.
- Não usar `git add -A`; não commitar docs obsoletos nem assets privados.
- Se algo falhar, reporte; não simule sucesso.

## Aceite

- [ ] Fatia mínima (EO-02/05/06; EO-04 se possível) com evidência.
- [ ] Vídeo testado no Godot ou erro documentado.
- [ ] Elevador/andar 7/11 só depois de aprovação.
- [ ] Inventário com UI ou ação bloqueada com relatório.
- [ ] `BUILD_REPORT.md` atualizado.
- [ ] Nenhum commit sem `git diff --stat` e lista seletiva.

## Decisões para reportar

- Aprovado em 2026-12-06: 15 andares/7/8/11, com implementação parcial.
- 480p/q4 se o vídeo pesar.
- Ordem botão 7 × mapa × áudio.
- Canon de `Thomas`, `Arquivista`, datas e “minha casa”.
- Como medir a maquete/planta.
- Como o cartão ganha o verso.
