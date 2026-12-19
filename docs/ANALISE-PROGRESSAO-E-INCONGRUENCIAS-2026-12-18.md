# Análise da progressão do Capítulo 1: incongruências e redesenho (18/12/2026)

> **Status:** análise e proposta. Nenhum código foi alterado.
>
> **Origem dos dados:** levantamento do código atual em `game.gd` (STORY_FALLBACK, STORY_DONE_FLAGS, FLOOR_LOCATIONS), `asfitas_main.gd` (handlers e `_on_lock_accepted`) e `world_builder.gd` (`interact()`).
>
> **Atenção:** o código já tem `WorldState` e sockets na Sala de Máquinas (`machine_socket_filled`, `valve_real_submit`). Outra frente de trabalho está mexendo nisso agora. Este documento muda **onde os itens nascem e por que o jogador vai buscá-los**, não a mecânica do socket.

## 1. A ordem atual (como o código roda)

| # | Andar | Sala | Conclui com | Itens que recebe | Exige |
|---|---|---|---|---|---|
| 0 | 0 | Corredor | `map_taken` | mapa | — |
| 1 | 1 | Escritório | `office_note_read` (bilhete de Glados) | laptop → `diagrama_valvulas`; armário → **fusível 1**, polaroid, cartão de hino, fita VHS | armário: `armario_key` (do passo 3) |
| 2 | 2 | Achados | `drawer_open` (0712) | caderno, grampo, fita 02, **chave de fenda**, `knows_perdicao` | data do calendário (passo 1) |
| 3 | 3 | Arquivo | `archive_box_open` | `armario_key`, **fusível 3**, recibo | porta: PERDICAO; caixa: chave de fenda |
| 4 | 4 | Enfermaria | `music_box_open` (31425) | **fusível 2**, cassete | partitura (Escritório) + móbile |
| 5 | 5 | Capela | `candles_done` | cabo da válvula (confessionário) | ordem das velas |
| 6 | 6 | Máquinas | `valves_done` | — | 3 fusíveis + cabo + ordem C-A-B |
| 7 | 9 | Quarto? | `memory_done` | — | polaroid + recibo + grampo |
| 8 | 10 | Crisálida | `tape01_done` | — | — |

Cada andar tem um labirinto próprio, gerado (`maze_floor`, seed × andar). Hoje esse labirinto só serve de **caminho** até a porta da sala: não guarda nada.

## 2. Incongruências encontradas

### A. Fusíveis (o caso apontado)
1. **Os fusíveis chegam sozinhos.** Saem como brinde de três puzzles que não têm relação com eles: armário, caixa 13 e caixa de música. O jogador nunca decide buscar um fusível, e a meta "REÚNA OS TRÊS FUSÍVEIS" está cumprida antes de ser anunciada.
2. **Ninguém pede fusível antes da Sala de Máquinas.** Não há bilhete, diagrama nem aviso que explique por que um fusível de porcelana estaria num armário de escritório ou numa caixa de música de bebê.
3. **No mundo eles não existem.** O fusível 1 aparece só no texto do armário; o 3, só no texto da caixa 13; o 2, só no texto da caixa de música.
4. **O `machine_panel()` legado** conta os fusíveis do inventário. O caminho novo usa sockets, então existem dois caminhos para o mesmo estado (`fuses_inserted`).

### B. Ordem e retrocesso
5. **O armário do Escritório (andar 1) precisa da chave do Arquivo (andar 3).** O passo 1 é "concluído" só lendo um bilhete, e o armário fica para depois. Com isso, o fusível 1, a Polaroid, o cartão de hino e a fita VHS (que o VCR do Arquivo pede) ficam presos num retrocesso **que nenhum objetivo indica**.
6. **A fita VHS sem etiqueta vem do armário, mas o VCR está no Arquivo.** Quem segue a ordem chega ao VCR sem a fita e só a consegue depois de abrir a caixa 13. Isso funciona, mas não é dito em lugar nenhum.
7. **A Capela foi esvaziada pela ordem nova.**
   - A gaveta dos Achados já dá `knows_perdicao` e a chave de fenda (o próprio código diz isso: "missal… continua como confirmação").
   - O missal e o cartão de hino, que eram o enigma da palavra, viraram redundantes.
   - O texto das velas ainda diz que o altar abre com "uma chave de fenda, ainda fria", **mas o código não entrega item nenhum** ali. É texto de outra versão.
8. **O cartão de hino** tem duas existências: é item no armário (`cartao_hino`) e também `interact` na Capela (`hymn_card`).
9. **O objetivo do Escritório é "leia o bilhete",** um passo de leitura sem esforço, enquanto a sala tem o laptop, o telefone, o armário e o diagrama.

### C. Itens órfãos ou sem uso
10. **`diagrama_valvulas`** (laptop) não é exigido por nada. A ordem C-A-B fica acessível sem ele.
11. **`fita_02` e `fita_cassete_oribela`** são preparação da Fita 02. Tudo bem, mas no Capítulo 1 não têm uso nem explicação.
12. **A Polaroid** só é usada no fim (Quarto), então o jogador carrega o item a jogo inteiro sem saber para quê.
13. **A `cifra_arquivista` / MINERVA** é um side-quest (`eo06`) sem ligação com a progressão.

### D. Labirinto subutilizado
14. Andares 1–6 têm labirinto gerado, mas **não há nada para buscar neles**: o labirinto é só o tempo entre portas. É o espaço mais perigoso do jogo (o Ele mora lá) e o que menos pede ao jogador.
15. Os andares 7, 8 e 11 existem no elevador sem função clara para o Capítulo 1 (o 7 tem a caixa 034 e o tablet; ok).

### E. Consistência de mundo
16. **A Sala de Máquinas está no andar 6,** mas "o elevador de carga" leva ao Quarto, no andar 9. Não há justificativa diegética para o elevador principal não chegar lá. Sugestão: o principal não para no 9 (botão morto) e por isso o de carga é obrigatório. Basta deixar isso explícito no painel.
17. **A porta Enfermaria → Máquinas** diz "emperrada até abrir a caixa de música". Não há relação física entre as duas coisas.

## 3. Redesenho proposto

**Princípio:** cada puzzle pede **uma coisa que o jogador já entende que precisa**. Os itens-chave estão no mundo e são achados, não dados de brinde. O labirinto de cada andar vira parte do puzzle daquele andar.

### 3.1 Sala de Máquinas + labirinto do andar 6 (pedido do autor)
**Fluxo novo:**
1. **Chegada.** O jogador entra na Sala de Máquinas (andar 6) e vê o painel de força aberto com **3 soquetes vazios** e as marcas de fuligem onde os fusíveis estavam. Ao lado, um **bilhete do técnico** (diegético):
   > "Tirei os três fusíveis antes que ele ligasse a caldeira de novo. Escondi pelo andar. Marquei na planta."
2. **Busca.** A planta do andar 6 está presa na parede da sala (`readable`). O jogador pode fotografá-la com a filmadora ou levá-la como item `planta_andar6`. Ela mostra **3 marcas a lápis** no labirinto do andar 6. Por não ser seta de objetivo, respeita a regra do projeto: o jogador lê o mapa e se orienta.
3. **Os 3 fusíveis no labirinto do andar 6**, cada um com um mini-obstáculo diferente para não virar só coleta:
   | Fusível | Onde | Como pegar |
   |---|---|---|
   | F1 | **caixa de passagem elétrica** num beco | caixa parafusada: **chave de fenda** (dos Achados) gira 4 parafusos |
   | F2 | **pendurado num cano**, num trecho escuro | só aparece com a **visão noturna** da filmadora (F). Gasta bateria, a mecânica que já existe |
   | F3 | **no bolso de um macacão** num nicho | é o ponto onde o Ele patrulha: pegar exige esperar ele passar (usa `hide_spot`) |
4. **Posições determinísticas:** são escolhidas pela seed do run entre células de beco ou nicho do labirinto gerado (BFS garante alcance), salvas em `Game.run["fuse_cells"]`. As marcas da planta são desenhadas a partir dessas mesmas células, então mapa e mundo sempre batem.
5. **Volta e encaixe.** Os fusíveis entram nos sockets (o sistema que já existe). Cada soquete acende âmbar; a alavanca geral liga o painel.
6. **Válvulas.** O **diagrama do laptop passa a ser necessário**: as válvulas não têm letra na sala, só cores ou símbolos, e o diagrama traduz para C-A-B. Isso dá uso ao item órfão.
7. **Tensão.** Enquanto houver fusível faltando, o labirinto do andar 6 fica **sem luz** (o painel está morto) e o Ele fica mais ativo. Com os fusíveis encaixados, as luzes do andar voltam e a rota de retorno fica mais segura.

**O que sai:** o fusível 1 do armário, o fusível 3 da caixa 13 e o fusível 2 da caixa de música. Cada um ganha um novo conteúdo coerente (tabela abaixo).

### 3.2 O mesmo padrão nos outros andares (busca no labirinto do andar)
Cada sala passa a ter **1 peça no próprio labirinto do andar**, ligada à sala por uma pista.

| Andar / sala | O que está no labirinto | Por quê |
|---|---|---|
| 1 Escritório | **a chave do armário**, caída no labirinto do andar 1, perto de uma mancha de sangue e de um crachá de Lynnus | resolve a incongruência 5: o armário passa a abrir no próprio andar 1, sem retrocesso |
| 2 Achados | **o calendário arrancado** (a data 0712) está numa parede do labirinto do andar 2. O calendário do Escritório fica com a folha de julho rasgada | o código da gaveta depende de explorar, não de lembrar um quadro da sala anterior |
| 3 Arquivo | **a fita VHS** está num carrinho de arquivo largado no labirinto do andar 3 | a fita do VCR é achada no andar do VCR |
| 4 Enfermaria | **as 2 últimas notas** (o móbile) viram **2 cartões de berço** no labirinto do andar 4 | a caixa de música pede exploração, não só uma leitura na sala |
| 5 Capela | **os fósforos** (velas reais) ficam no labirinto do andar 5, numa caixa de velas votivas | dá função à Capela de novo (incongruência 7) |
| 6 Máquinas | **os 3 fusíveis** (§3.1) | pedido do autor |

### 3.3 Novo conteúdo das caixas que deixam de dar fusível
| Antes | Depois |
|---|---|
| Armário do Lynnus: fusível 1, polaroid, cartão de hino, fita VHS | **diário de manutenção de Lynnus**, com o bilhete sobre a caldeira que **anuncia** os fusíveis + Polaroid. O cartão de hino fica **só na Capela** |
| Caixa 13: armário_key, fusível 3, recibo | **recibo de Jericó** + **ficha C-13** + a **chave da Capela** (a Capela passa a ter porta trancada, ligando Arquivo → Capela) |
| Caixa de música: fusível 2, cassete | **cassete de Oribela** + o **cabo da válvula** embrulhado num pano de berço (o confessionário passa a guardar outra coisa: a nota do Lynnus sobre "o único lugar onde ele não entra") |
| Gaveta dos Achados: caderno, grampo, fita 02, chave de fenda, PERDICAO | caderno + grampo + fita 02 + **chave de fenda**. **Sem PERDICAO**: a palavra volta a ser descoberta na Capela… |

### 3.4 Reordenar a palavra PERDICAO
Problema: na ordem atual o Arquivo (3) vem antes da Capela (5), mas a porta do Arquivo pede a palavra da oração.

Duas opções:
- **A (recomendada):** a oração está **riscada na parede do labirinto do andar 3**, nas três palavras, com a terceira circulada. O missal da Capela confirma depois e ganha uma segunda camada (a ordem das velas). Assim não há `knows_perdicao` gratuito na gaveta.
- **B:** trocar a ordem para Capela (3) → Arquivo (5). Exige mexer em `STORY_FALLBACK`, nos andares e nos testes. É mais caro.

### 3.5 Pequenas correções
- **Texto das velas:** remover "uma chave de fenda, ainda fria" ou entregar o item de fato. Recomendado: o altar entrega **os fósforos de reserva + a nota**.
- **Escritório:** o objetivo passa de "leia o bilhete" para **"abra o armário do Dr. Lynnus"** (a chave está no labirinto do andar 1).
- **Porta Enfermaria → Máquinas:** em vez de "emperrada até a caixa de música", a porta fica **acorrentada**. O cabo da válvula (§3.3) serve de **alavanca** para arrancar a corrente. É coerente e físico.
- **Elevador:** o botão 9 está morto no painel principal, com a etiqueta "CARGA". Explica por que só o elevador de carga leva ao Quarto.
- **Cifra MINERVA:** dar retorno ao side-quest. A ficha sem número abre a **Fita 02** no acervo do menu, ligando ao `_fita02_open`.
- **Remover o `machine_panel()` legado** depois que o caminho por sockets estiver aprovado, para ter um só caminho de estado.

## 4. Ordem nova resumida
```
Andar 0 Corredor: mapa
Andar 1 labirinto: chave do armário → Escritório: armário (diário do Lynnus anuncia os fusíveis) + laptop (diagrama)
Andar 2 labirinto: folha 0712 → Achados: gaveta (chave de fenda, grampo, fita 02)
Andar 3 labirinto: fita VHS + oração na parede → Arquivo: porta PERDICAO, VCR, caixa 13 (recibo, ficha, chave da Capela)
Andar 4 labirinto: 2 cartões de berço → Enfermaria: caixa de música (cassete, cabo da válvula)
Andar 5 labirinto: fósforos → Capela (chave do Arquivo): velas, confessionário (nota do Lynnus)
Andar 6: Máquinas (bilhete + planta) → labirinto do andar 6 sem luz: 3 fusíveis (chave de fenda / visão noturna / esconder do Ele)
         → sockets → alavanca → válvulas com o diagrama → elevador de carga
Andar 9 Quarto?: bancada (polaroid, recibo, grampo) → parede → Crisálida
```
Cada item é **pedido antes de ser achado** e todo achado tem **dono no mundo**.

## 5. Implementação (proposta de lotes)
| Lote | Escopo | Arquivos | Teste |
|---|---|---|---|
| P1 | Fusíveis no labirinto do andar 6: `fuse_cells` por seed, 3 pickups com obstáculo, bilhete e planta, apagão do andar até o encaixe; tirar os fusíveis do armário, da caixa 13 e da caixa de música; migração de save (quem já tem fusível no inventário mantém) | `world_builder.gd` (`_build_maze` + `_build_machine_room`), `asfitas_main.gd`, `game.gd` | `--chain` + fase nova `fuses_maze` com input real: anda até cada célula, pega, volta e encaixa. Hash do save do autor intacto |
| P2 | Diagrama obrigatório nas válvulas (símbolos) | `_build_machine_room`, `valve_real_submit` | fase `machine_real` |
| P3 | Chave do armário no labirinto do andar 1; novo conteúdo do armário e da caixa 13; objetivo do Escritório | idem | `story` |
| P4 | PERDICAO no labirinto do andar 3 (opção A); a gaveta deixa de dar a palavra; correção do texto das velas | idem + `documents.gd` (texto novo, revisado pelo autor) | `story` |
| P5 | Andares 2, 4 e 5 (folha 0712, cartões de berço, fósforos), corrente da Enfermaria, botão 9 do elevador, retorno da MINERVA | idem | `story` completo |

**Riscos:**
- Mais tempo de labirinto = mais exposição ao Ele. Calibrar com `threat_director`.
- A geração por seed precisa garantir células alcançáveis e longe da porta: usar o BFS que já existe em `labyrinth_layout`.
- **Conflito com a frente de realismo** que está mexendo em `asfitas_main.gd` agora: fazer P1 depois que ela terminar o lote dela, ou coordenar.

## 6. Decisões do autor
1. Aceita tirar os fusíveis das caixas e espalhar no labirinto do andar 6 com planta + bilhete?
2. Os três obstáculos (parafusos / visão noturna / esconder do Ele) ou um só tipo?
3. PERDICAO: opção A (parede do labirinto do andar 3) ou B (inverter Capela e Arquivo)?
4. Aplicar o padrão "1 peça no labirinto de cada andar" a todas as salas (§3.2) ou só à Sala de Máquinas por enquanto?
