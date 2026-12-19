# PROMPT — JOGO: implementar EO-01 a EO-06

Você é o agente responsável pelo jogo **DreamMaze** em Godot. Trabalhe somente no repositório do jogo. Não edite o site.

## 1. Estado verificado

- Repositório: `C:/Users/lucas/Documents/Projetos programação/DreamMazeCarlito`
- Branch `ui-v2`; HEAD `a0fd7d1`; `main` em `6917db2`; `ui-v2` 59 commits à frente.
- O v8 está em `docs/ENIGMAS-CRUZADOS-v8.md` e **não está rastreado**.
- Também não rastreados: `docs/PROMPT-ELEVADOR-v3.md`, `docs/PROMPT-SALAS-v2.md`, `docs/tools/enigmas_v8_verify.py`, v5/v7 e docs obsoletos.
- Verificador: `python3.12 docs/tools/enigmas_v8_verify.py` — `7-034`, `1987−1976=11`, `TRCHBVUFMA`/`TAMN` → `ARQUIVISTA`.
- `BUILD_REPORT.md` está defasado.
- Inventário só existe como dados (`Game.run["inventory"]`), sem UI.
- O elevador de 15 andares e o andar 11 são `[PROPOSTA]` e contradizem o `ROTEIRO-CAP1.md`.

## 2. Gate: não bloqueie tudo

O usuário **ainda não aprovou** 15 andares, botão 7, 8/11 apagados e andar 11 inacessível. Portanto:

- **Não implemente** o elevador/andar 7/andar 11 antes da aprovação.
- **Pode implementar agora** o que não depende disso: EO-02 (Achados), EO-05 (Capela) e EO-06 (Arquivo). EO-04 (“Quarto?”) pode ser feito se a sala atual permitir, sem tocar no elevador.
- Primeiro entregue um relatório curto do que já existe e do que será feito; depois a fatia mínima.
- Se o usuário aprovar o elevador, aí implemente a fatia de EO-01/EO-03.

## 3. Contrato compartilhado com o site

Não invente valores diferentes.

| Peça | Valor |
|---|---|
| Tíquete | `A-0417`, `1976-04-17` |
| Ficha | `C-12`, `1987` |
| Cifrado | `TRCHBVUFMA` |
| Chave | `TAMN` |
| Planta | casa de madeira; cozinha/sala/quarto sem porta |
| Missal | “promessa” raspada |
| Áudio | `0111 0000 0011 0100` |
| Respostas | ver tabela |

## 4. Respostas

Só as perguntas/respostas são fixas; os passos são `[PROPOSTA]`.

| EO | Pergunta | Resposta |
|---|---|---|
| EO-01 | O nome do começo | `The House With No Windows` |
| EO-02 | Quem veio antes? | `Thomas` |
| EO-03 | Onde ela está? | `Andar 11` |
| EO-04 | O que isso é? | `Minha casa` |
| EO-05 | Quem mentiu para nós? | `Nosso deus` |
| EO-06 | Quem irá nos salvar? | `Arquivista` |

## 5. Tarefas por EO

### EO-02 — Achados
- `ledger` com três tíquetes; `A-0417` é o único com verso espelhado.
- Lanterna por trás do papel para ler `THOMAS`.
- Data `1976-04-17`; ficha de Carlito é `[PROPOSTA]` sem data canônica.
- Não colocar o nome no site.

### EO-05 — Capela
- Cartão de hino com a ordem das velas.
- Verso do cartão com a legenda dos quatro símbolos; o cartão atual só tem a ordem, então o verso é `[PROPOSTA]`.
- `confessional` abre após a ordem correta; carta com símbolos de Agaleon.
- A carta diz que a salvação era um acordo, não uma promessa.

### EO-06 — Arquivo
- `crypto_table` com Vigenère.
- `TRCHBVUFMA` + `TAMN` → `ARQUIVISTA`.
- A palavra abre a gaveta do `crypto_table`; não criar carimbo com a resposta.
- O site só valida a resposta final; não invente checagem de cadeia.

### EO-04 — “Quarto?”
- Maquete da casa sobre a mesa; parede falsa; fita reversa “Eu construí isso”.
- A planta do site e a maquete precisam ser a mesma casa.
- Defina uma medição legível; “as proporções coincidem” não é mecânica.

### EO-01/EO-03 — bloqueados até aprovação
- Se aprovado: painel com 15 andares `-3` a `11`; `7` após o mapa; `8` e `11` apagados; andar 7 com caixa `034` e tablet.
- O botão 7 precisa estar apagado antes do mapa e aceso depois; a ordem com o áudio do site deve ser fechada.
- O `8` é chamariz; explique por que existe ou remova.
- O tablet precisa de UI de inventário; sem UI, “guardar” não é jogável.

## 6. Legado

O código atual tem identificadores antigos (`C-13`, `box13` etc.). **Não renomeie em massa.** A regra de não usar o nome do antagonista nem o número proibido vale para **respostas e pistas novas**. Audite o legado e reporte; não quebre IDs.

## 7. Vídeo

- O vídeo é de terceiros; uso privado. **Não baixe nem converta sem autorização.**
- Godot não toca YouTube nativamente. Decisão: `.ogv` local em `assets_sourced/private/` ou link no navegador.
- Se não houver decisão, deixe placeholder explícito e não finja que toca.
- A fala do Carlito é “O que? O meu video? Por que ele ta aqui?”.

## 8. Evidência

- Rodar Godot headless/console; capturar tela e logs.
- Atualizar `BUILD_REPORT.md` com HEAD, implementado, stub e não testado.
- Testar: `A-0417`, `C-12`, velas, `crypto_table`, maquete; se aprovado, portas, viagem, botão 7, botão 11, caixa `034`, tablet.
- Não usar `git add -A`; não commitar docs obsoletos nem assets privados.
- Se algo falhar, reporte; não simule sucesso.

## 9. Aceite

- [ ] Fatia mínima (EO-02/05/06; EO-04 se possível) com evidência.
- [ ] Elevador/andar 7/11 só depois de aprovação.
- [ ] Inventário com UI ou ação bloqueada com relatório.
- [ ] Vídeo com formato decidido; sem download não autorizado.
- [ ] `BUILD_REPORT.md` atualizado.
- [ ] Nenhum commit sem `git diff --stat` e lista seletiva.

## 10. Decisões para reportar

- 15 andares/7/8/11.
- `.ogv` ou link.
- Ordem botão 7 × mapa × áudio.
- Canon de `Thomas`, `Arquivista`, datas e “minha casa”.
- Como medir a maquete/planta.
- Como o cartão ganha o verso.
- Se o `8` fica como chamariz.
