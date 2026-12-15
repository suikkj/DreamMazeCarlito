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

## Regra de ouro

Nenhuma alegação de “pronto para lançar” sem: build identificada (commit),
regressão completa verde, QA de progressão/save/input, auditoria visual das
salas e uma partida humana sem atalhos. Os testes automatizados reduzem risco;
não substituem a experiência de um jogador novo.
