# Diagnóstico 2 (18/12/2026) — o que foi acrescentado

Segunda rodada de diagnóstico geral. Além de re-rodar tudo o que existia, entraram
checagens novas (para pegar erros que a primeira rodada não via) e a aplicação
dos 26 documentos da proposta `TEXTOS-PAPEIS-E-DOCUMENTOS-NOVOS.md`.

## Checagens novas

1. **`diag` — interato quebrado (G):** todo interato precisa de `prompt` não vazio e
   `on_use` Callable válido (o E tem de fazer alguma coisa). +11 checks (1 por sala/
   labirinto). `diag` passou a **100 checks**.
2. **`docs_fit`** (fase QA nova): abre pelos caminhos reais do jogo (`read_doc`,
   `read_med_chart`, `read_mochila_tag`) os **26 documentos** e o desktop com os 5
   arquivos juntos; confere que o título é o do texto e que `note.body_fits()`
   (o texto cabe na carta, sem estourar a folha). 4 checks.
3. **`static_checks.py` — `documents()`:** todo documento de `documents.gd` precisa
   ser lido em algum lugar (`doc_flat`/`doc_wall`/`read_doc`); todo id de documento
   usado precisa existir em `documents.gd`; acervo ≥ 26.
4. **`shots_docs`** (fase QA nova): 18 prints dos documentos novos no lugar
   (mesa, parede, prateleira, berço, painel, bancada, altar, mural, labirinto).

## Erros que a rodada pegou e como ficaram

- `hit_med_chart` × `hit_doc_medicacao` sobrepostos (o documento do quadro de
  medicação nasceu com interato próprio dentro da caixa do `med_chart`): o papel
  virou só mesh e o `med_chart` chama `main.read_med_chart()`.
- Posto de enfermagem escuro/estourado (prancheta era um retângulo branco sobre
  balcão preto): luz prática no posto + papel com albedo menor.
- Mochila da Oribela: etiqueta criada em coordenadas locais erradas (nascia a
  5 m da mochila); mochila trocou de nível/passou para o topo da estante, ganhou
  alça, tiras, bolso, zíper e etiqueta pendurada por barbante; luz de leitura na
  prateleira.
- Escada do Quarto? — a correção anterior (longarinas visíveis + 0,3 m p/ a
  esquerda) não estava no arquivo (voltou a versão com as vigas dentro dos
  degraus): reaplicada.
- Luzes práticas curtas onde a leitura ficava no escuro: etiqueta de berço,
  bancada do maquinista, ponta da bancada do Quarto? (luz de darkroom).

## Resultado

- `diag` 100/100 · `docs_fit` 4/4 · `shots_docs` PASS · `static_checks` 0 problemas.
- Demais fases (ver BUILD_REPORT.md, seção "Diagnóstico 2 e documentos novos").


## Rodada 3 (mesma data) — designs dos papéis

- `static_checks.designs()`: toda imagem de `AsFitasDocs.DESIGNS` existe em disco
  e todo título com design aparece em `_show_note` ou nos documentos.
- `docs_fit`: em vez de exigir `body_fits` de todos, exige que **todo papel com
  design abra o zoom com a imagem certa** (e nunca a folha de texto); os 5
  arquivos do desktop continuam no leitor e precisam caber.
- `office_walls`, `glados_door`, `docs` e `clues` atualizados para o bilhete,
  missal e cartão de hino virarem design (zoom) e o leitor ficar para o que não
  é papel.
