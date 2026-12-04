# DreamMaze: Carlito — documento de design

> **Status:** vertical slice jogável (v0.1) em Godot 4.7.2.
> **Gênero:** survival horror em primeira pessoa, found footage, labirinto.
> **Duração alvo:** 4–6 horas na primeira campanha.
> **Plataforma:** Windows desktop (Forward+). Sem web.
> **Base:** Projeto RAM / Setor 04 — o jogo responde às perguntas do site.

## 1. Premissa

Carlito Pascoal acorda num labirinto que não reconhece, com uma câmera na mão e pouca memória do próprio
passado. Ele grava tudo: o corredor, as portas, as salas, a coisa que anda atrás dele. O Arquivo guarda
registros que não existem mais; cada sala é uma ficha, e cada ficha pede uma resposta que só o site tem.

O jogo é a gravação. O jogador nunca vê Carlito; vê o que a câmera vê.

## 2. Pilares

1. **O labirinto é o antagonista.** As paredes não são cenário: são o sistema.
2. **A câmera é a interface.** Bateria, REC, timecode, foco, grão e distorção são mecânica, não filtro.
3. **As salas são cofres.** Cada porta é uma promessa; dentro, uma pergunta e uma consequência.
4. **Ele nunca é combatido.** Ouvir, esconder, esperar, correr. Não há arma.
5. **O som chega antes da imagem.** Passos, respiração, batimento e o som da caçada.
6. **Nada de asset de terceiros.** Texturas, áudio e geometria são originais.

## 3. Loop de jogo

```
explorar corredor
   → ouvir / evitar Ele
   → encontrar porta
   → entrar na sala (teleporte; labirinto é liberado)
   → resolver o registro (pergunta do site)
   → pegar a recompensa / abrir a próxima porta
   → voltar ao labirinto (labirinto é reconstruído)
```

O labirinto tem **dez portas** na v0.4: o Escritório (aberto, com cofre), a Sala dos Arquivos (trancada pela chave do cofre) e a Saída (trancada pela chave do Arquivo), além das sete salas de registro. A versão final terá seis capítulos
com 2–4 salas cada (10–14 salas de apoio), mantendo a estrutura de porta → sala → porta.

## 4. O labirinto

- Grade **51 × 51**, célula **4,0 m**, altura **3,1 m**, perímetro fechado.
- Geração **braided**: DFS aleatório + remoção de becos sem saída, criando rotas circulares. O jogador nunca
  fica preso num corredor sem saída.
- Seed fixa por run (`Game.run.seed`), então salvar/carregar e voltar de sala reconstroem o mesmo labirinto.
- Piso, teto e paredes em três `ArrayMesh` (três draw calls); colisão única `ConcavePolygonShape3D`.
- 14 lâmpadas de teto com flicker; sombra só em duas. Props (caixas, barris, papéis, canos, poças) encostados
  nas paredes, nunca no centro do corredor nem no spawn.
- **Portas**: moldura + folha + placa com o nome da sala + luz âmbar. A interação (`E`) dispara o teleporte.

### Por que teleporte

O labirinto inteiro fica na memória, mas o interior da sala é uma **cena separada**. Ao atravessar a porta,
o `Maze` é liberado (`queue_free`) e a `Room` é instanciada; ao sair, o `Maze` é reconstruído pela seed. Isso
mantém o custo de renderização baixo e permite que cada sala tenha geometria, luz e áudio próprios sem
carregar o prédio inteiro. É o pedido explícito do design: "teleportado para a parte interior da sala, para
melhorar a performance".

## 5. As salas (v0.1)

| # | Sala | Pergunta / registro | Estado |
|---:|---|---|---|
| 0 | **Arquivo Morto** | RAM-019 — quantos setores o registro tem | jogável |
| 1 | **Enfermaria** | RAM-020 — ano da foto de registro | jogável |
| 2 | **Livraria** | RAM-021 — quantas capturas mostram a diferença | jogável |
| 3 | **Capela** | RAM-022 — código dos quatro fragmentos | jogável |
| 4 | **Caldeira** | RAM-023 — nome escondido na foto limpa | jogável |
| 5 | **Quarto de Carlito** | RAM-024 — ficha de cinco campos | jogável |
| 6 | **Manutenção** | RAM-025 — número de andares (aquecimento) | jogável |
| 7 | **Depósito** | RAM-026 — nome do portador da câmera | jogável |

Cada sala tem: geometria própria (15 × 11 × 3,15 m), paleta e props por tipo (estantes, macas, bancos, caldeira,
guarda-roupa), três luzes, terminal de registro com formulário, porta de saída e uma **área segura** — Ele não
entra. O terminal valida a resposta com normalização (acento/caixa) e registra no save.

As respostas vêm de `data/questions.json`, gerado a partir do gabarito do site (`_gabarito/answers.json`) e
dos textos dos pacotes RAM-019…RAM-024. Na versão final, cada sala terá o puzzle completo do site, não só o
campo de resposta.

## 6. Ele

**Aparência:** figura alta e fina, casaco escuro, cartola de aba larga, rosto pálido, dois olhos vermelhos
emissivos. Construída com primitivas (cilindro, esfera, caixa) — sem asset de terceiros.

**Estados:**

| Estado | Comportamento |
|---|---|
| `DORMANT` | Invisível/parado até o gatilho narrativo (tempo ou evento definido pelo Lucas) |
| `PATROL` | Anda por células aleatórias, devagar (1,05 m/s) |
| `LISTEN` | Para, inclina a cabeça, escuta o último ruído |
| `HUNT` | Persegue a última posição conhecida (2,62 m/s), acelera se vê o jogador |
| `STUNNED` | Após matar, fica parado enquanto o jogo reinicia |

**Percepção:**
- Distância (22 m) + cone de visão (≈82°) + raycast contra o cenário.
- Escuta por passos: andar gera ruído baixo; **correr gera ruído alto** e denuncia a posição.
- Salas são seguras; Ele não é instanciado nelas.

**Morte:** se chega a < 0,95 m, a tela glicha, "SINAL PERDIDO", e o jogador volta ao checkpoint (porta da
última sala). Sem recarga longa; a morte ensina.

**Gatilhos:** os eventos exatos de caçada ficam **em aberto para o Lucas definir** (ex.: após a primeira chave,
após o terceiro registro, ao entrar no corredor X). A v0.1 usa um timer de 22 s após o início; o código já
aceita `Game.set_flag("entity_awake", true)` para acordar por evento.

## 7. Câmera e HUD

- Câmera na mão: FOV 74°, mouse look com yaw no corpo e pitch na cabeça, bob de passo, sway, tremor sutil.
- **Sem lanterna**: a câmera é uma filmadora. `F` ativa a **visão noturna** (intensificador verde no shader VHS,
  ganho, grão e scanlines extras). A bateria de 100% drena ~0,62%/s com a NV ligada e recarrega devagar quando desligada.
- HUD: `● REC` piscando, timecode, `BAT ██████░░░░`, `NV`, nome da sala, prompt `[E]`, legenda, data `03/12/2026 02:14`,
  `PLAY ▶` (diegético: é uma fita sendo reproduzida).
- Vinheta de ameaça pulsa em vermelho conforme a proximidade d'Ele.
- Sem voz de IA. Tudo por legenda e som.
- Pausa (`Esc`) abaixa o Master em 14 dB e abre volume, sensibilidade e tela cheia; ao voltar, restaura.

## 8. Áudio

Tudo sintetizado em `tools/gen_audio.py` (22050 Hz, mono, 16-bit):

| Camada | Arquivo | Uso |
|---|---|---|
| Drone/ambiente | `ambience.wav` (44 s loop) | corredor |
| Batimento | `heartbeat.wav` (1,9 s loop) | volume por proximidade |
| Caçada | `chase.wav` (12 s loop) | só em `HUNT` |
| Respiração d'Ele | `creature_breath.wav` | 3D, por proximidade |
| Respiração do Carlito | `breath.wav` | player |
| Passos | `step_1..4.wav` | alternados por velocidade |
| Porta / papel / pickup / switch | sons curtos | interação |
| Stinger | `stinger.wav` | quando Ele acorda / mata |
| Glitch | `glitch.wav` | morte |
| Hiss | `vhs_hiss.wav` | textura de fita |
| Música do menu | `music_menu.wav` (46 s loop) | só no menu |

Buses: `Master`, `Music`, `SFX`, `Creature`, `Ambience`.

## 9. Direção de arte

- Referências de **ritmo e ambientação**: Bad Parenting 1 (rotina doméstica que quebra), IMSCARED (HUD mínimo,
  quebra de expectativa, criatura fragmentada). Nenhum asset é copiado.
- Estética: PSX/VHS — baixa resolução interna (62%), texturas nearest, grão, scanlines, chroma, tracking,
  vinheta, paleta verde-oliva/âmbar/sangue.
- Texturas procedurais: concreto, azulejo institucional, madeira, metal, teto acústico, pedra, com normal maps.
- Iluminação: luz prática no teto, névoa, glow baixo, AgX; escuridão legível (não preto absoluto).

## 10. Estrutura da campanha completa (4–6 h)

| Cap. | Sala principal | Pergunta | Mecânica nova | Duração |
|---|---|---|---|---|
| 0 | Átrio | O que o Arquivo guarda? | movimentação, inventário, notas, mapa | 10 min |
| 1 | Livraria | Quem foi apagado dos registros? | catálogo, cofre, chave, primeira caçada | 35–50 min |
| 2 | Enfermaria | O que o corpo lembra? | espelhos, esconderijos, ritmo cardíaco | 40–55 min |
| 3 | Arquivo Morto | Quem assina os arquivos? | fichas, máquina de escrever, elevador | 45–60 min |
| 4 | Capela | O que se confessa quando não há perdão? | velas, sino, coro | 45–60 min |
| 5 | Caldeira | O que mantém o prédio acordado? | válvulas, vapor, perseguição contínua | 45–60 min |
| 6 | Quarto de Carlito | De onde vem o Arquivo? | escolha final, loops, apagamento | 30–45 min |

Para chegar às 4–6 h: 10–14 salas de apoio, 25–35 itens interagíveis, 20+ notas, seis puzzles maiores,
três tipos de aparição da criatura, trilha em quatro camadas e playtest externo.

## 11. Controles

| Tecla | Ação |
|---|---|
| W A S D | andar |
| Mouse | olhar |
| Shift | correr (faz barulho) |
| Ctrl | agachar |
| E | interagir (porta, terminal) |
| F | ligar/desligar visão noturna |
| J | caderno (a implementar) |
| Esc | pausa |

## 12. Arquitetura técnica

```
project.godot
scenes/main.tscn            cena única; o resto é construído em código
scripts/
  game.gd                   autoload: run, save, input, flags
  main.gd                   orquestra menu ↔ maze ↔ room ↔ morte
  maze.gd                   geração braided, malha, colisão, portas, AStarGrid2D
  room.gd                   sala, props, terminal, UI de registro
  player.gd                 CharacterBody3D, câmera, luz, bateria, interação
  entity.gd                 "Ele": FSM, percepção, pathfinding, áudio
  hud.gd                    REC, timecode, bateria, prompt, legenda, ameaça
  menu.gd                   menu VHS, foco, música
  ui_fonts.gd               SystemFont mono/serif
shaders/
  vhs.gdshader              pós-processo found footage
  menu_bg.gdshader          fundo do menu
  vignette.gdshader         vinheta de ameaça
assets/textures/            geradas por tools/gen_textures.py
assets/audio/               geradas por tools/gen_audio.py
data/questions.json         registros e respostas
docs/                       este documento + relatórios
tools/                      geradores
```

**Save:** `user://dreammaze_save.json`, versão 2, com seed, playtime, portas visitadas, respostas, notas,
inventário, flags, checkpoint e mortes. Grava em transições, respostas e pausa.

## 13. Estado atual (v0.1)

Implementado:

- menu principal com foco, música e aviso;
- labirinto braided 51×51 com **10 portas** (Escritório, Sala dos Arquivos, Saída + 7 salas), props detalhados e mapa de portas (M);
- jogador FPS com corrida, agachar, luz, bateria, passos e interação;
- dez salas com tema, props, terminal e pergunta validada (Escritório, Arquivos e Saída inclusos);
- criatura com patrulha, escuta, caçada e morte;
- HUD de camcorder + VHS + vinheta de ameaça;
- save/load e checkpoint;
- texturas e áudio procedurais.

Verificado com execução real: `--flow` percorre menu → maze → sala → resposta → volta → caçada; 10 portas;
resposta RAM-019 aceita; save gravado; criatura aproximando em `HUNT`. Frames renderizados com `--write-movie`
e inspecionados visualmente.

## 14. Próximos marcos

1. **M1 — Salas completas:** transformar cada terminal no puzzle real do site (não só o campo de resposta).
2. **M2 — Eventos d'Ele:** gatilhos narrativos definidos pelo Lucas; aparições (vulto, reflexo, corrida).
3. **M3 — Salas de apoio:** 10–14 salas menores entre as principais; notas, itens, chaves.
4. **M4 — Câmera:** foco, zoom, night vision, fita (gravação limitada), baterias espalhadas.
5. **M5 — Conteúdo de 4–6 h:** capítulos 1–6 completos, playtest e balanceamento.
6. **M6 — Polimento:** acessibilidade, remapeamento, legendas, export Windows.
