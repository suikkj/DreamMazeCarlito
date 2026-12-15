# Pesquisa de QA e bugs de jogos — aplicada ao DreamMaze

Pesquisa feita em 15/12/2026 antes da auditoria final do Capítulo 1. O objetivo
não é copiar uma checklist genérica: é cruzar as categorias de falha mais
relatadas em QA de jogos com o que o DreamMaze realmente tem (jogo linear de
terror, primeira pessoa, sem combate, com saves, portas, puzzles, áudio e um
inimigo que persegue).

## Fontes consultadas

- **Bugnet — Types of Game Bugs: 14 Categories With Examples** (Lena Schultz,
  02/12/2026): separa tipo de bug de severidade e lista 14 tipos (crash/hang,
  progressão/softlock, save/load, performance, lógica, física/colisão, IA,
  input, rede, rendering, animação, áudio, UI/texto, localização).
  https://bugnet.io/blog/types-of-game-bugs-with-examples
- **QAPractices — Game Testing Fundamentals Guide**: loop principal, regras,
  save/load, checkpoints, menus, UI em resoluções, level design, colisão,
  eventos scriptados, IA, conteúdo opcional, performance e certificação.
  https://qapractices.com/documentation/game-testing-fundamentals-guide/
- **Knit of Shadows — Indie Game Release QA Checklist**: congelar a build
  testada, separar blockers de bugs comuns, testar o caminho completo do
  jogador (launch → jogo → save → quit → relaunch → continue), tratar
  save/load como release-critical e re-testar regressões.
  https://knit-of-shadows-cloud.vercel.app/guides/indie-game-release-qa-checklist/
- **AgentArea — game-qa-lead** (taxonomia e severidade): crash/hang,
  progression blocker, save/data, gameplay logic, physics/collision, rendering,
  audio, UI/UX/input, performance, localização, acessibilidade.
  https://agentarea.ru/skills/alterlab-ieu-alterlab-gameforge-skills-agents-game-qa-lead/
- **gstack-game — Game QA skill**: checklist de progressão, save/load, visual
  (Z-fighting, clipping, UI overflow, câmera), áudio (triggers, volume,
  crossfade, loops, mute) e performance.
  https://github.com/fagemx/gstack-game/blob/main/skills/game-qa/SKILL.md.tmpl
- **VGBT / arXiv 2311.16645 — taxonomia de bugs de jogos**: 63 categorias,
  incluindo Player Stuck, corrupção visual, som e transições de estado.
  https://arxiv.org/html/2311.16645v1
- **Quest-n-Click — Checking Your Game**: `validate` de referências, `solve`
  para provar que o final é alcançável, `lint` do grafo de puzzles e
  `solve --prove` para procurar softlock; depois walkthrough real.
  https://github.com/Quest-n-Click/quest-n-click/wiki/EN-Create-Checking-Your-Game
- **Code-note — Game Testing & QA**: severidade S1–S5, softlock/hardlock,
  physics/animation/audio/UI bugs e a necessidade de playtest manual além do
  teste automatizado. https://code-note-vr.vercel.app/game-testing--and--qa

## Categorias de bug que o DreamMaze precisa responder

| Categoria | Pergunta de QA | O que o DreamMaze tem | Evidência/ferramenta |
|---|---|---|---|
| Crash/hang | Abre, joga e fecha sem crash? | Godot 4.7.2, cenas 3D pesadas | `flow`, `smoke`, `chain`, QA autoplay |
| Progressão/softlock | O jogador consegue chegar ao final? | ordem de salas + subpassos (mapa/elevador, armário, cabo) | `mission-test`, `test_lote2_logic`, QA 62 checks |
| Save/load | Progresso sobrevive a sair, reabrir e carregar save antigo? | autosave JSON + migração v2/v3 | `test_b722_load`, `migrate_run`, QA |
| Lógica de jogo | Regras e puzzles dão o resultado certo? | fechaduras, velas, válvula, fusíveis, memória | `chain`, `test_lote2_logic`, QA |
| Física/colisão | Sem atravessar parede, cair ou ficar preso? | player CharacterBody3D, maze walls | `maze-test`, `doors-test`, `audit` |
| IA/inimigo | Drifter aparece só no labirinto, persegue e assusta/mata? | ElePresence/ThreatDirector, catch_mode kill | `smoke`, `lote3_runtime_test`, QA labirinto |
| Input | Teclas/controles respondem? | E, Tab, Q, R, C, Z, I, WASD | `elevator-test`, `inventory-test`, QA input W |
| Áudio/música | Faixas certas por cena, sem trilha errada? | Music: menu/explore/safe/office/tension/chase | QA registra `Music.state`; `test_audio_buses` |
| UI/texto | HUD legível, sem sobreposição/corte? | HUD 2D sobre VHS, 3 resoluções | `test_ui_layout`; screenshots QA |
| Visual/render | Luz, texturas, câmera e composição? | cenas 3D procedurais + GLB Drifter | `audit` 11 salas; screenshots QA; inspeção visual |
| Câmera/clipping | Spawn/câmera presos? | entrada do labirinto via rota BFS | `maze-test`, screenshot QA labirinto |
| Performance | Carrega e mantém fluidez? | build 3,9 GB, PCK embutido | smoke/QA tempo de execução; ainda falta soak longo |
| Acessibilidade | Opções básicas funcionam? | legendas, fotossensibilidade, volume, VHS | código/testes de UI; falta audição humana |
| Localização | Textos PT-BR consistentes? | PT-BR único; strings de UI | revisão de strings + screenshots |
| Build/release | A build é a mesma que passou nos testes? | `build/DreamMaze.exe`, commit `ui-v2` | QA roda na fonte e na build exportada |

## Achados da pesquisa que mudaram a abordagem

1. **Jogar de ponta a ponta não é o mesmo que rodar handlers.** O guia de
   release recomenda um caminho completo com launch, jogo, save, quit, relaunch
   e continue. O `--qa-autoplay` cobre o caminho do jogo e o input de
   movimento; o boot/título/desktop foram conferidos com `computer_use` e os
   testes de UI/save continuam separados.
2. **Softlock é tao grave quanto crash.** Por isso o QA verifica `story_step`,
   `room_gate_reason`, objetivo e progressão, não apenas se a cena carrega.
3. **A captura visual precisa ser julgada em contexto.** `--devlight` ilumina
   salas para achar clipping, mas cria glare que não existe na build normal.
   As suspeitas de glare no Quarto e no piso preto da Crisálida sumiram na
   captura normal; eram direção de arte/iluminação, não bug confirmado.
4. **“A vela direita da Capela está deitada” era falso positivo.** O código
   cria as três velas verticais (`CylinderMesh`); o que se vê ao lado é o
   cartão de hino deitado no altar. Não foi alterado.
5. **O único defeito textual real encontrado foi de composição:** o HUD
   mostrava `OBJETIVO: CAPELA: ...` (dois-pontos duplicados). Corrigido para
   `OBJETIVO · CAPELA: ...`; há check no QA e screenshot de antes em
   `shots/qa_errors/`.

## 2ª sessão — o que o autoplay por handlers não via (2026-12-15)

O `--qa-autoplay` dava 65/65 e mesmo assim o jogo tinha bugs graves. Ele
chama handlers e teleporta. Isso não detecta o que o jogador sente: alcance,
mira, colisão, IA com física e o espaço entre as salas. O `--qa-playtest`
(`scripts/qa_playtest.gd`) faz o caminho humano. Ele anda com as actions
`move_forward`/`sprint` por um caminho A* calculado sobre a colisão real,
mira o objeto, espera o prompt do raycast e aperta E por `InputEventKey`.
Digita nos cadeados por tecla, clica nos botões por evento de mouse e
atravessa o labirinto com o Drifter vivo. Cada falha gera um BUG com
screenshot. Bypass só existe para seguir a sessão e fica no relatório.

Técnicas da pesquisa que viraram verificação automática:

| Técnica (fonte) | Implementação | O que achou |
| --- | --- | --- |
| Teste de objeto flutuando/atravessando (Bugnet: clipping; VGBT) | `--qa-phase=props`: raios para baixo contra os **triângulos** reais das malhas, vão > 5 cm = flutuando; AABB encolhida contra colisão estática = atravessando; AABB > 1,2 m com < 15 cm de altura = escala absurda | 36 props flutuando ou atravessando prateleiras, 13 fichários de 2,7–2,9 m, caixotes dentro de pilastras, estante dentro da mesa da caixa 13 |
| Orientação de decalque (visual glitch) | `--qa-phase=planes`: normal global de toda `PlaneMesh` abaixo de 1,2 m; vão até a superfície | 35 papéis, poças, manchas e a nota da senha **em pé**, meio enterrados (`PlaneMesh` já nasce deitada) |
| Oclusão de interação (UX/“can't interact”) | o QA mira o objeto e compara o prompt | o volume de Agaleon engolia a vela do meio e o missal: o enigma das velas não fechava sem encostar no altar |
| Softlock/loop de morte (QAPractices; Indie Release QA) | `elevator_lab`/`continue`: parado no labirinto, mede o intervalo entre mortes; o Drifter tem de matar, mas nunca a menos de 5 s da chegada/renascimento | spawn 2,5 m atrás do jogador e morte a cada 2,5 s ao **Continuar** — exatamente o save real do Lucas |
| IA atravessando parede (AgentArea, gstack-game) | amostra a posição do Drifter a cada 0,25 s contra a colisão | `_move_to` andava em linha reta fora da grade A* de ±5,5 m |
| Pontos de spawn/orientação | W por 1,5 s em cada entrada do labirinto | chegada pelo elevador virada para a parede |
| Áudio como feedback (Indie Release QA: “every state has audio”) | `Music.state` × distância/estado do Drifter; trilha dominante por sala; player tocando e bus não mudo | o Drifter era mudo e a trilha de perseguição nunca tocava numa perseguição |
| Teste de desempenho por sala | `--qa-phase=views`: FPS mín/médio e draw calls | 155–166 FPS, ≤ 324 draw calls: sem gargalo |

Lição: o QA automatizado precisa **jogar pelo mesmo canal do jogador**
(input → física → raycast → UI). Chamar handlers mede a lógica, não o jogo.

## Regra de ouro

Nenhuma alegação de “pronto para lançar” sem: build identificada (commit),
regressão completa verde, QA de progressão/save/input, auditoria visual das
salas e uma partida humana sem atalhos. Os testes automatizados reduzem risco;
não substituem a experiência de um jogador novo.

### Contrato visual do vilão: conferir o render, não a cena

O `drifter.glb` está no jogo com duas falhas de exportação que nenhum teste de
lógica pega: o material `SilhouetteBlack` saiu sem `baseColorFactor` (o padrão
do glTF é branco, então o Drifter aparecia claro, com casaco e bolsa de
detalhe) e os olhos ficaram enterrados ~1–2 cm dentro da malha do rosto. Foi
preciso medir com skinning real (poses dos ossos × binds), conferir o eixo do
rosto (o GLB olha para +X e o nó usa −Z como frente → 90° fora) e contar
pixels vermelhos no PNG. Lição: tarefa visual se aceita com contagem no render
(`_count_red`) e comparação numérica, nunca com "parece preto".
