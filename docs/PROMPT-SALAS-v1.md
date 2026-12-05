# PROMPT — SALAS, LAYOUT E CONSTRUÇÃO — v1
## *Entre Monstros e Máquinas — As Fitas* · Capítulo 1

> **Status:** contrato de redesign e refactor. Nada aqui foi implementado; o `world_builder.gd` atual continua sendo a verdade do build.
>
> **Alvo:** `C:/Users/lucas/Documents/Projetos programação/DreamMazeCarlito`.
>
> **Objetivo:** melhorar as 10 salas, a disposição dos props e a legibilidade dos interagíveis sem quebrar puzzles, flags, IDs de interação ou o fluxo do Capítulo 1.
>
> **Elevador:** a especificação detalhada de cabine/portas está em `PROMPT-ELEVADOR-v2.md`; este documento não implementa nem redesenha o elevador.

---

## 0. O que existe hoje

`scripts/asfitas/world_builder.gd` tem **1.355 linhas** e constrói todas as salas em funções `_build_*`:

| Local | Função | Linha de referência |
|---|---|---:|
| Corredor | `_build_corridor` | 623 |
| Labirinto | `_build_maze` | 724 |
| Achados e Perdidos | `_build_lost_found` | 802 |
| Capela | `_build_chapel` | 868 |
| Escritório | `_build_office` | 975 |
| Arquivo | `_build_archive` | 1067 |
| Enfermaria | `_build_nursery` | 1127 |
| Sala de Máquinas | `_build_machine_room` | 1180 |
| Quarto? | `_build_quarto` | 1256 |
| Crisálida | `_build_chrysalis` | 1299 |

Ajudantes centrais:
- `box(size, pos, mat, collide := true, parent := self, rot_y := 0.0)` — linha 129. Se `collide=false`, o cubo é só visual; o jogador atravessa.
- `prop(key, x, z, yaw, height, y, collide)` — linha 153; usa `AssetLibrary.place_fit`.
- `interact(id, pos, size, prompt, cb, enabled, rot_y)` — linha 439; cria `Area3D` na layer 4.
- `_elevator(at, yaw)` — linha 506; `open_elevator()` — linha 576.
- `asfitas_main.gd`: `take_map()` chama `world.open_elevator()` e depois `_load_location("labirinto")`; `freight_elevator()` chama `goto_location("quarto")` direto.

**Diagnóstico:** as salas são funcionais, mas a composição é “caixa + props aleatórios + uma luz”. Falta hierarquia visual, percursos claros, agrupamento de props, materialidade e colisão consistente. O elevador é o caso mais grave: a cabine é feita de caixas sem colisão; o GLB `elevator_doors.glb` tem 5 nodes e **nenhuma animação**; `open_elevator` só move `Door_L/Door_R`; não há descida.

---

## 1. Regras de layout (valem para todas as salas)

1. **Spawn seguro:** 1,2 m livres ao redor do ponto de spawn; nenhum prop em cima dele.
2. **Linha de visão de entrada:** ao entrar, o jogador deve ver um **focal** (porta, altar, mesa, elevador) e um caminho; não uma parede vazia.
3. **Três zonas:** entrada (escura, aperto), percurso (props nas laterais), focal (luz e silhueta). Não iluminar tudo por igual.
4. **Props em clusters:** 2–4 objetos formam uma “cena” (mesa + cadeira + papel; banco + caixa + lâmpada). Nada de espalhar props isolados no centro.
5. **Colisão:** todo prop sólido tem colisão; props pequenos (papel, vela, fita) não bloqueiam o jogador. `box(..., false)` só para detalhe visual sem volume.
6. **Passagem:** corredores com 1,4–2,0 m livres; nunca deixar um prop reduzir a passagem a menos de 1,0 m.
7. **Luz:** uma fonte principal por zona; luzes práticas (lâmpadas, vela, tela) explicam a luz. Não usar omni global.
8. **Materiais:** cada sala tem 2–3 materiais dominantes; não misturar 8 texturas sem hierarquia.
9. **Som:** cada focal tem um som próprio (zumbido, goteira, rádio); o silêncio também é uma escolha.
10. **Performance:** orçamento de props por sala; LOD/multi-mesh quando houver repetição; sem malha de 50k tris em prop de chão.

---

## 2. As 10 salas — o que mudar

### Corredor de Pedra
- **Focal:** elevador ao fundo, emoldurado por pedra; a luz do corredor deve levar até ele.
- **Layout:** caixotes só nas laterais, nunca no eixo; um corrimão/pipe contínuo para guiar; poças refletindo a luz.
- **Adicionar:** porta de manutenção, extintor, fiação, poeira; um banco quebrado perto do elevador.
- **Remover:** caixas no centro e props genéricos que tapam a porta.
- **Aceite:** o elevador é visível a 20 m; a passagem central tem 1,6 m.

### Labirinto
- **Focal:** a porta que some; cada corredor deve ter uma “pista” de material (pedra, metal, papel).
- **Layout:** braided, sem becos sem saída; 2–3 marcos por região (luminária, cano, marca no chão).
- **Adicionar:** setas de giz, lâmpadas queimadas, marcas de arrasto; não encher de props.
- **Aceite:** o jogador consegue se orientar por marcos, não por minimapa.

### Achados e Perdidos
- **Focal:** balcão/gaveta com cadeado `0712`; sino na parede.
- **Layout:** caixas e prateleiras em U; corredor central livre; balcão em diagonal para o cadeado.
- **Adicionar:** etiquetas, malas, casacos, quadro de chaves; uma lâmpada piscando sobre o balcão.
- **Aceite:** o cadeado é legível a 3 m; o sino não fica escondido atrás da porta.

### Capela
- **Focal:** altar/missal e a porta do Arquivo; velas em três pontos.
- **Layout:** nave central, bancos laterais; o missal em um púlpito lateral, não no altar (o jogador precisa andar).
- **Adicionar:** confessionário, cortina, cera derretida, hinos; luz quente baixa.
- **Aceite:** a ordem `AGALEON → PIEDADE → PERDIÇÃO` é legível no missal; o corredor de fuga não fica bloqueado.

### Escritório
- **Focal:** mesa do Linus + laptop + telefone; a nota de Glados na mesa.
- **Layout:** mesa em diagonal, estante atrás, sofá e arquivo lateral; janela com cortina.
- **Adicionar:** abajur, cinzeiro, papéis, quadro, cabo de rede; um tapete para separar a zona.
- **Aceite:** o laptop é visível ao entrar; a gaveta e a nota não se sobrepõem.

### Arquivo Morto
- **Focal:** caixa 13 selada e a ficha C-13; estantes altas formando corredores.
- **Layout:** corredores de 1,2 m entre estantes; a caixa 13 em uma mesa de consulta, não no chão.
- **Adicionar:** escada, carrinho, fichários, lâmpada de mesa; poeira e papel.
- **Aceite:** o jogador vê a caixa 13, mas precisa contornar uma estante; a passagem não fica menor que 1,0 m.

### Enfermaria
- **Focal:** berçário de 13 berços e a caixa de música.
- **Layout:** berços em duas fileiras, corredor central; a caixa em uma mesa lateral; luz fria.
- **Adicionar:** biombos, soro, brinquedos, azulejo quebrado; um berço vazio no centro.
- **Aceite:** a caixa de música é visível, mas não óbvia; a melodia `31425` é legível na partitura.

### Sala de Máquinas
- **Focal:** painel de válvulas `C → A → B` e o elevador de carga.
- **Layout:** caldeira, tubos, plataforma; válvulas em três alturas; passagem de manutenção.
- **Adicionar:** manômetros, vapor, escada, grades, luz de sódio; o elevador de carga ao fundo.
- **Aceite:** as três válvulas são encontradas por exploração; o painel não fica atrás de props.

### Quarto?
- **Focal:** bancada de revelação com slots `MEU/DELES/NÃO É MEU`; parede secreta.
- **Layout:** quarto pequeno, cama, bancada, fotos; a parede secreta atrás da bancada.
- **Adicionar:** ampliador, bacias, fotos penduradas, cortina; luz vermelha de revelação.
- **Aceite:** os três slots são legíveis; a parede abre sem teleportar o jogador.

### Crisálida
- **Focal:** a crisálida e o “Ele”; escolha final.
- **Layout:** câmara circular/octogonal, chão limpo, foco central; o jogador entra e a câmera muda.
- **Adicionar:** casulos laterais, veios dourados, poeira; luz baixa e vermelha.
- **Aceite:** a escolha é legível; nada de props no caminho; o “Ele” é silhueta.

---

## 3. Interagíveis — IDs que não podem quebrar

Preservar os IDs usados por `interact()` e por `asfitas_main.gd` (lista real do `world_builder.gd`):

`agaleon`, `archive_docs`, `archive_shadow`, `bell`, `box13`, `cabinet`, `calendar`, `candle_*`, `chapel_bell`, `chrysalis`, `confessional`, `corkboard`, `crypto_table`, `door_*`, `drawer`, `elevator`, `elevator_panel`, `ficha_c12`, `ficha_c13`, `fish_photo`, `freight`, `fuse_panel`, `glados_note`, `laptop`, `ledger`, `lost_shadow`, `map_board`, `med_chart`, `memory_bench`, `missal`, `music_box`, `note_poeoerr`, `nursery_bear`, `nursery_shadow`, `phone`, `radio_scene`, `secret_wall`, `shadow_scene`, `teddy`, `valve_*`, `vhs_player`.

Não inventar `safe`, `radio`, `candles`, `photo` ou `keypad` como IDs de mundo; `keypad` é UI, `candles` é `candle_*`, e `photo` é `fish_photo`.

Regras:
- Um `Area3D` por interação; prompt de 1 linha; não empilhar duas áreas no mesmo ponto.
- O `id` é a chave; não renomear sem atualizar o `match` em `asfitas_main.gd`.
- Props que são só leitura não precisam de colisão; props que bloqueiam precisam.
- O prompt deve caber em 32 caracteres; verbo no infinitivo (“ABRIR”, “EXAMINAR”, “USAR”).
- O ícone/prompt é UI; não modelar texto 3D no prop.

---

## 4. Refactor do `world_builder.gd` — incremental

Não reescrever 1.355 linhas de uma vez. O caminho seguro:

1. **Extrair `RoomBuilder`** (classe base) com `box`, `prop`, `interact`, `_mat_*`, `_sign`, `_lamp` e `_clear`.
2. **Mover uma sala por commit** para `scripts/asfitas/rooms/<sala>.gd`, começando pelo Corredor. Manter a chamada pública `world.build(loc, main)` e os mesmos `spawn_position`/`spawn_yaw`/`title`/`objective`.
3. **Criar `RoomSpec`** (Dictionary/Resource) com: id, bounds, spawn, focal, props, lights, interactables, música. O `RoomBuilder` só instancia; a sala declara dados.
4. **Catálogo de props** em `assets/props/manifest.json` (nome, path, altura, colisão, tags). `AssetLibrary.place_fit` continua sendo a API.
5. **Auditoria de colisão:** para cada `box(..., false)`, decidir: detalhe (ok) ou volume (deve ser `true`). Rodar uma cena de teste e tentar atravessar.
6. **Spawn safe:** verificar 1,2 m livres; nenhum prop em cima do spawn.
7. **`--chain`** após cada sala; não quebrar puzzles.
8. **Screenshots** 1280×720 e 1920×1080 por sala; comparar antes/depois.

**Não** mudar a lógica de `Game`/flags/puzzles nesta refatoração. Primeiro paridade visual; depois conteúdo.

---

## 5. Mapa interativo

- O mapa é **papel**, não dashboard. Usar `map_paper.png`/`map_board` existentes ou gerar uma prancha de papel com `tools/gen_ui_v3.py`; desenhar rotas com `Line2D`/`Control`.
- O mapa abre com `M`, pausa o mundo, mostra o andar atual e os locais visitados; não mostrar o labirinto inteiro de graça.
- O mapa deve ter legenda, norte, escala e marcas de caneta; não usar ícones de app.
- O `map_ui.gd` atual é a base; trocar o visual, não a lógica de descoberta.
- Testar 1280/1920/2560; o mapa não pode cortar nomes.

---

## 6. Geração de arte — o que é possível nesta máquina

Não há GPU NVIDIA/ComfyUI (`nvidia-smi`/`comfy` ausentes). O caminho realista:
- **Blender procedural** para props modulares (caixas, móveis, tubos, portas) e para o elevador; exportar GLB.
- **Pillow/numpy** para papel, mapas, etiquetas, texturas e pranchas (`tools/gen_ui_v3.py`).
- **Assets existentes** (`assets_sourced/tevy`, `vinish`, `polyhaven`) com licença registrada.
- Arte final pintada/gerador externo é uma decisão do usuário; não fingir que o procedural é AAA.

---

## 7. Aceite

- [ ] Nenhum prop no spawn; passagens ≥1,0 m; props sólidos com colisão.
- [ ] Cada sala tem focal, três zonas e uma luz prática.
- [ ] IDs de interação preservados; `--chain` passa.
- [ ] Screenshots antes/depois 1280/1920; sem clipping.
- [ ] Mapa de papel legível, sem dashboard.
- [ ] Nenhum asset de terceiro sem crédito; GLB da Valve só em `assets_sourced/private/`.
- [ ] `world_builder.gd` reduzido por extração, sem mudar o comportamento.

**Este documento não implementa nada.** O próximo passo é o Opus/Blender executar uma sala por vez, com captura e `--chain` a cada commit.
