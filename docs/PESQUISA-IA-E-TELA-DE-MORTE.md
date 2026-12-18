# Pesquisa — IA de caçada, pausa e tela de morte (17/12/2026)

Pesquisa feita para orientar as mudanças no Drifter, na pausa (ESC) e na morte.
Fontes consultadas via busca web (17/12/2026); o resumo abaixo é o que foi
aplicado no código, com o "porquê" de cada decisão.

## 1. IA de inimigo que persegue

| Fonte | Ideia que ficou |
|---|---|
| *The thing that follows the light: a stalker as a state machine* (andersonmancini.dev/blog/ravenhush-presence) | O perseguidor é uma máquina de estados (DORMANT → STIRRING → STALKING → OVERWHELM → RECEDING → DORMANT). Ele **nasce longe** (~62 m no caso dele) e **nunca perto do ponto de partida**, e **nunca age enquanto o jogador lê um papel**; nunca chega a menos de ~5,5 m de "bote" instantâneo. |
| *3D Horror – Systems* (docs.summerengine.com, skill Make Game) | Escolha de spawn: pegar o ponto **mais distante** dentro de uma janela (6–18 m no exemplo). "**Below 6 m is unfair — no time to react**." E: "**Fully idle while reading a note or state != PLAYING**" — a IA não pode andar enquanto o jogo está em leitura/pausa. |
| *Game AI architecture* (gamedev-skills.github.io/awesome-gamedev-agent-skills) | Camadas: **perceber** (blackboard: `target`, `last_known_pos`, `can_see`, `heard_at`, atualizado a 5–10 Hz) → **decidir** (intenção) → **path** (A* em grade) → **steer** → animação. "**Omniscient AI feels like cheating. Chase the last-known position, then search**" em vez de ler a posição viva do jogador. |
| *C++ Fast Track for Games Programming Part 16: AI* (3dgep.com) | **Mirar (aim) é separado de andar (drive)**: a "torre" gira para o jogador enquanto o corpo segue o caminho; no estado de busca, ele olha para o último ponto visto e gira para procurar. |
| *Enemy States* (wiki.ncot.uk) | Estados legíveis (patrulha → persegue → procura → volta) e, na busca, o inimigo **gira no último ponto visto** em vez de ficar parado, para o jogador "ler" a IA. |
| *Human Enemy AI in The Last of Us* (Game AI Pro 2, cap. 34) | Checar visibilidade dos pontos do caminho (em vez de assumir que o caminho está livre) para o inimigo não se iludir com paredes. |

### O que estava errado no Drifter (DreamMaze)

1. **Nascia perto do elevador.** O spawn usava só distância de **caminho** (18–28 m) e uma `spawn_exclude` que não cobria de fato o corredor de entrada (o centro da linha do sul fica em z=29,0, e o retângulo começava em z=29,4). Num labirinto sinuoso, 18 m de caminho podem ser ~6 m em linha reta — encostado no elevador onde o jogador chega.
2. **Parecia "dar as costas".** O corpo só encarava a direção do próximo waypoint; ao contornar esquina / chegar num ponto antigo, ele ficava de costas para quem estava vendo.
3. **"Se perdeu":** o rastro da caçada era renovado a cada 1,5 s com a posição **atual** do jogador; chegando no ponto antigo sem linha de visão, ficava parado ali até a próxima renovação.

### O que foi aplicado

- **Spawn (`ele_presence.gd` `_relocate_far` + `data/story_events.json`)**:
  - distância de caminho `spawn_min_path` 20 → `spawn_max_path` 32;
  - **nova** `spawn_min_euclid: 11.0` — também em linha reta (≥ 11 m);
  - `spawn_exclude: [[18.0, 25.5, 32.0, 37.0]]` cobrindo o sul do labirinto (linhas 10–11 e além), onde ficam o elevador/porta de entrada;
  - entre os candidatos válidos, escolhe a **metade mais distante em linha reta** e, se possível, **fora da vista do jogador**.
- **Caçada com predição (`_tracked_pos` + `hunt_lead: 0.45`)**: sem linha de visão, o rastro aponta para onde o jogador **está indo** (posição + velocidade × 0.45 s, limitada à velocidade de corrida), não para onde ele estava 1,5 s atrás.
- **Chegou no ponto antigo e não vê ninguém**: renova o alvo **na hora** em vez de parar ali (`hunt: true`).
- **Encarar quem está vendo**: com LOS e a até 10 m (`chase_face_range: 10.0`) — ou a qualquer distância abaixo de 2,4 m — o corpo gira para o **jogador** (`_face_player`), separado do seguir do caminho (aim ≠ drive).
- **Pausa/leitura**: com `world`/`player` em `PROCESS_MODE_PAUSABLE`, o Drifter fica **totalmente parado** enquanto o jogo está em modal (nota, teclado, mapa, pausa) — o mesmo princípio de "idle while reading a note".

## 2. Pausa (ESC)

- O jogo não pausava de verdade: `main` é `PROCESS_MODE_ALWAYS` (precisa disso para UI/input) e **tudo herdava ALWAYS** — `get_tree().paused = true` não parava ninguém: o Drifter continuava caçando com o menu de pausa aberto.
- Correção: `world.process_mode = Node.PROCESS_MODE_PAUSABLE` e `player.process_mode = Node.PROCESS_MODE_PAUSABLE`. Agora ESC congela mundo, jogador e Drifter (medido no QA: 0,000 m de deslocamento em 0,9 s).

## 3. Tela de morte

| Fonte | Ideia que ficou |
|---|---|
| *Game over screen · Components* (brunodelorence.com/components/game-over-screen) | "Um beat em tela cheia, meio final, mas curto": chegada lenta, depois a escolha. **"Um botão que ainda está sendo socado da luta não pode pular a escolha: input só conta quando as opções estão na tela."** 2–3 saídas com uma linha dizendo para onde levam. |
| *Game over screen: what it is for, the 5 jobs* (electrified.vlvd.net) | Cinco trabalhos: fechamento, feedback, pontuação, **escolha** e ritmo. Congelar o quadro + som + mensagem clara. Curto demais não registra; longo demais entedia. |
| *Difficulty, failure and the moment players quit* (h-idris.com) | Quatro trabalhos em ~2 s: dizer **o que aconteceu**, mostrar o que foi mantido, **Retry primeiro** (um toque), e sair do caminho rápido. |

### O que foi aplicado (`asfitas_main.gd` `_on_caught`, `choice_ui.gd`)

- **Morte com modal aberto**: se o jogador morre interagindo com o elevador/teclado/mapa, a morte **não espera mais sair do modal** — `_close_gameplay_modals()` fecha teclado, painel de andares, mapa, inventário, nota, zoom e tablet, e o fluxo de morte segue na hora.
- **Mundo congelado**: `_set_modal(true)` (árvore pausada + `world`/`player` PAUSABLE) — nada mais acontece depois: o Drifter não se mexe nem mata de novo, o jogador não anda.
- **Fade out até o preto**: o flash "SINAL PERDIDO" toca, `_fade_to(1.0, 0.55)` leva a tela a preto e só então a escolha aparece **sobre o preto** (`choice.open(..., black=true)`).
- **Guarda de input**: os primeiros **450 ms** da tela de morte ignoram cliques/teclas (o "soco" do susto não escolhe "Rebobinar" sem querer).
- Opções: **Rebobinar a fita** (volta ao elevador do andar onde morreu; Drifter longe de novo) e **Sair da gravação** (desktop).

## 4. Verificação (QA in-engine)

- `death_ui` 13/13: ESC pausa e congela Drifter + jogador; morrer com teclado aberto fecha o modal e mostra a morte na hora; fundo preto (`_dim.color.a >= 0.99`), árvore pausada, Drifter e jogador 0,000 m depois de 0,8 s; Rebobinar volta jogável.
- `death` 7/7: "SINAL PERDIDO" com as duas opções, Rebobinar renasce no elevador do andar e Drifter > 8 m, Sair volta ao desktop.
- `floors` 29/29, `escape` 13/13 (fuga ainda possível: 1 tentativa, 0 mortes), `elevator_lab` 14/14 (Drifter ainda alcança e mata quem fica parado no elevador).
- `office_walls` 15/15, `clues` 5/5, `docs`, `tape_save` 13/13, `glados_door` 6/6.
