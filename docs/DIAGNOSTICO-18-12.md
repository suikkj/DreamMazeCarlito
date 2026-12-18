# Diagnóstico geral do jogo — 18/12/2026

Dois instrumentos novos, repetíveis:

1. **`--qa-playtest --qa-phase=diag`** (`scripts/qa_playtest.gd` → `_phase_diag`)
   roda em todas as salas (`corredor`, `escritorio`, `achados`, `arquivo`,
   `enfermaria`, `capela`, `maquinas`, `quarto`, `crisalida`, `floor_7`,
   `floor_8`) e nos labirintos (B2, gerado 1 e gerado 7). Em cada um confere:
   - **interato sem objeto visível** — a caixa do interato precisa tocar algum
     mesh (folga 8 cm) ou haver mesh a ≤18 cm do centro (pega interato "no ar");
   - **interato inalcançável** — tem de existir ponto de pé com linha de visão
     a ≤2,45 m (usa a grade de colisão do QA);
   - **interatos ativos sobrepostos** — dois prompts habilitados na mesma caixa
     (AABB de mundo respeitando rotação), onde o prompt pode trocar sozinho;
   - **mesh fora da sala** — centro a mais de 2,4 m da caixa da sala (cabine do
     elevador atrás da parede é permitida);
   - **mesh enterrado** — 100% abaixo do piso (ignora lajes de piso/teto e
     soleiras finas);
   - **objeto flutuando solto** — mesh pequeno no ar que não encosta no piso,
     no teto, nas paredes nem em outro mesh;
   - **fita reversa do quarto** — desabilitada no início e habilitada (com a
     maquete desligada) depois de resolver a maquete.
2. **`python tools/static_checks.py`** — flags lidas e nunca setadas, itens
   usados e nunca dados, itens sem `ITEM_NAMES`, chamadas `main.*` que não
   existem, notas com título/corpo vazios, strings proibidas, ids de interato
   repetidos. (Os avisos de "flag só escrita"/"item só colecionável" saem como
   INFO: são estados sem consequência, não erros.)

## Erros encontrados e corrigidos

| # | Sintoma (o que o jogador veria) | Causa | Correção |
|---|---|---|---|
| 1 | **Luminária da cabine do elevador no meio do corredor/labirinto** (ou fora da sala, no vazio) — em todo elevador | `_fixture(Vector3(0, 2.38, cab_z - 0.18), …)` criava o tubo de luz em coordenadas **locais da cabine**, mas sem pai (`_fixture` sempre anexa ao mundo) → nascia em `(0, 2.38, -0.98)` do mundo | Posição convertida para mundo: `at + Vector3(0, 2.38, cab_z - 0.18).rotated(UP, yaw)` |
| 2 | **Tubo de luz flutuando a ~1 m na frente da porta do elevador** (corredor e labirintos) | `fixture_pos` com offset local z=0,42 do cabeçalho (e outro `_fixture` solto em `(0,2.35,-11)` no corredor) | Offset z 0,42 → 0,20 (encosta no cabeçalho do GLB); tubo solto do corredor removido |
| 3 | **Botão de chamar o elevador sem objeto**: a caixa "APERTAR O PAINEL" ficava 40 cm à frente dos botões `Button_Up/Button_Down` do GLB (que estão em z local ≈0,19) e **dentro** da caixa "ABRIR ELEVADOR" | `panel_area_pos` em z local 0,55 | z 0,55 → 0,22 (abraça os botões do GLB) e não cruza mais a caixa das portas |
| 4 | **Sino da capela invisível**: prompt "TOCAR O SINO" no ar; o comentário dizia "sino na parede", mas nunca havia sino | Só existia o `interact()` | Sino de bronze construído (suporte de madeira na parede, corrente, corpo cônico, borda, badalo, corda) em (4,72, 2,0, 3,7) |
| 5 | **Degraus da escada do Quarto? flutuando no ar** (5 de 8 sem apoio) | Degraus posicionados em diagonal sem longarina | Duas longarinas de madeira (BoxMesh rotacionado, `rotation.z = atan2(2.10, 2.52)`) sob os degraus |
| 6 | **Dois postes do guarda-corpo da passarela das Máquinas flutuando além do fim da plataforma** (x=6,0; a grade termina em x≈5,1) | Lista de postes com x=6,0 | Último poste em x=5,0 (dentro da grade e encostado nos corrimãos) |
| 7 | **Bilhete da Glados e nota amarela sobrepostos no Escritório** — dois papéis fisicamente um sobre o outro e duas áreas de E em cima uma da outra (o prompt trocava sozinho) | Bilhete em (0,64, −0,16) e nota amarela em (0,52, −0,22) | Bilhete movido para (0,78, −0,55) com área 0,26×0,14×0,26; nota amarela com área 0,27×0,16×0,22 |
| 8 | **Videocassete e ficha C-13 do Arquivo Morto** com áreas de E encostadas (10 cm de cruzamento) | `vhs_player` 0,9×0,5×0,6 e `ficha_c13` 0,9×0,4×0,6 | vhs 0,72×0,46×0,56; ficha 0,84×0,4×0,48 em (5,78, −4,84) |
| 9 | **"LER OS DOCUMENTOS"** do Arquivo Morto ficava 8 cm à frente das folhas na parede (a caixa não tocava os papéis) | Área em z −6,50 com 0,5 de fundo; papéis em z ≈ −6,84 | Área em z −6,64 com 0,44 de fundo (toca os papéis) |
| 10 | **Fita reversa do Quarto?**: prompt "OUVIR A FITA REVERSA" disponível antes de resolver a maquete, no mesmo lugar de "MEDIR A MAQUETE" (só recusava com mensagem) | `interact("reverse_tape", …)` sempre habilitado | Nasce `enabled = Game.get_flag("eo04_solved")`; `examine_maquette()` habilita a fita e **desliga** a maquete (as caixas ficam uma sobre a outra; só uma pode responder ao E) |
| 11 | **Área da vela do meio da Capela invadia a da estátua de Agaleon** (topo da caixa da vela 16 cm dentro da caixa da estátua) | vela y 1,22 ±0,30; estátua y 1,78 ±0,425 | Vela y 1,10 altura 0,50 (topo 1,35 < base da estátua 1,355) |

## Falsos positivos que serviram para calibrar o diagnóstico

- `_area_aabb()` do QA usa um **quadrado conservador** (max(x,z)) para o
  `aim` — gerava "sobreposição" falsa entre áreas retangulares (bancada × parede
  secreta no Quarto, gaveta × mesa no Arquivo). O diagnóstico usa
  `_area_aabb_real()` (AABB de mundo da caixa girada).
- Lajes de piso/teto e a soleira do elevador (`y = −0,02`, atrás da parede)
  eram acusadas como "enterradas" — filtradas por espessura/área.
- Interatos **desabilitados** (portas/fitas ainda presas) não disputam prompt:
  a checagem de sobreposição considera só os habilitados.
- `scripts/maze.gd` e `scripts/room.gd` são o protótipo antigo (não são
  carregados por `asfitas_main.gd`, que roda `scenes/asfitas.tscn`); ficaram
  fora das checagens estáticas (usam itens `chave_arquivo`/`chave_saida`/`registro:*`).

## Resultado

- `diag`: **86/86** (11 salas + 3 labirintos + fita reversa).
- `static_checks.py`: 0 problemas (20 avisos INFO).
- Regressões: `office_walls` 15/15, `glados_door` 6/6, `clues` 5/5, `death`
  7/7, `death_ui` 13/13, `tape_save` 13/13, `keys` 14/14, `keypad_mouse` 3/3,
  `docs`, `continue` 8/8, `tablet`, `nursery_event` 11/11, `mobile`,
  `story` 84/84, `autoplay` 66/66, `elevator_lab` 14/14, `escape` 13/13,
  `floors` 29/29, `map2` 20/20, `nav` 7/7.
