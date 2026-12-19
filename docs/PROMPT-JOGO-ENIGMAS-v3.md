# PROMPT — JOGO: EO-01 a EO-06, vídeo .ogv e gate do elevador

> **Contrato ativo:** `CONTRATO-ENIGMAS-SITE-JOGO-v3.md`. O site coloca os EO no Setor 4 (opção A, bloco extra).

Você é o agente do jogo **DreamMaze** em Godot. Trabalhe somente no repositório do jogo. Não edite o site.

## Estado verificado

- Repo: `C:/Users/lucas/Documents/Projetos programação/DreamMazeCarlito`
- Branch `ui-v2`; HEAD `a0fd7d1`; `main` em `6917db2`.
- O v8 está em `docs/ENIGMAS-CRUZADOS-v8.md`, **não rastreado**.
- Também não rastreados: `docs/PROMPT-ELEVADOR-v3.md`, `docs/PROMPT-SALAS-v2.md`, `docs/tools/enigmas_v8_verify.py`, v5/v7 e docs obsoletos.
- Verificador: `python3.12 docs/tools/enigmas_v8_verify.py`.
- `BUILD_REPORT.md` está defasado.
- Inventário só existe como dados (`Game.run["inventory"]`), sem UI.
- O elevador de 15 andares/andar 11 é `[PROPOSTA]` e contradiz o `ROTEIRO-CAP1.md`.

## Vídeo — já baixado e convertido

- Arquivo: `assets_sourced/private/video/eo01_tablet.ogv`.
- Theora/Vorbis; **960×720**, DAR **4:3**; 503,7 s; ~79 MB.
- O `.gitignore` cobre `assets_sourced/private/`; ele não aparece no `git status`.
- É conteúdo de terceiros, para uso privado. **Não commitar, não incluir no export público e não redistribuir.**
- Godot 4 usa `VideoStreamPlayer` com Theora/Vorbis em `.ogv`. **Teste o carregamento e a reprodução antes de dizer que funciona.**
- Se o vídeo falhar no Godot ou ficar pesado, reporte; não troque o formato sem autorização. Uma redução para 480p/q4 é possível, mas é decisão do usuário.
- O áudio do vídeo é o do arquivo; não sincronize a fala do Carlito com um frame que você não verificou.

## Gate do elevador — leia antes de codar

O prompt tem um **gate deliberado**:

- **Não implemente** o elevador de 15 andares, o botão `7`, os botões `8`/`11` apagados ou o andar 7/11 até o usuário aprovar explicitamente.
- **Pode implementar agora:** EO-02 (Achados), EO-05 (Capela) e EO-06 (Arquivo). EO-04 (“Quarto?”) se a sala atual permitir, sem tocar no elevador.
- Primeiro entregue um relatório curto do que existe e do que fará; depois a fatia mínima.
- Se o usuário disser “aprovado” para 15 andares/7/8/11, o gate cai e você pode implementar EO-01/EO-03.

Motivos do gate: o roteiro atual diz que o elevador está morto até o mapa e desce para um labirinto; o build atual não tem cabine com colisão; o inventário não tem UI; a ordem entre o áudio do site (manda ao 7) e o botão 7 (só após o mapa) não foi fechada; 15 labirintos são uma obra grande. O gate evita que o agente promova canon e quebre a Fita 01 sozinho.

## Contrato compartilhado

| Peça | Valor |
|---|---|
| Tíquete | `A-0417`, `1976-04-17` |
| Ficha | `C-12`, `1987` |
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
- Data `1976-04-17`; ficha de Carlito é `[PROPOSTA]` sem data canônica.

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
- Painel com 15 andares `-3` a `11`; `7` após o mapa; `8`/`11` apagados; andar 7 com caixa `034`.
- Tablet: `eo01_tablet.ogv`; falas e ações; UI de inventário.
- O `8` é chamariz; explique por que existe ou remova.
- A ordem áudio do site × mapa × botão 7 precisa ser fechada.

## Legado

O código tem identificadores antigos (incluindo `C-13`, `box13`). Não renomeie em massa. A regra de não usar o nome do antagonista nem o número proibido vale para **respostas e pistas novas**. Audite o legado e reporte.

## Evidência

- Rodar Godot headless/console; capturar tela e logs.
- Testar o `.ogv` no `VideoStreamPlayer`; se falhar, reportar com erro.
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

- Aprovar 15 andares/7/8/11.
- 480p/q4 se o vídeo pesar.
- Ordem botão 7 × mapa × áudio.
- Canon de `Thomas`, `Arquivista`, datas e “minha casa”.
- Como medir a maquete/planta.
- Como o cartão ganha o verso.
