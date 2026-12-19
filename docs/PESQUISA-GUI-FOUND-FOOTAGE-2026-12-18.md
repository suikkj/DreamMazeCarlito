> **DESCARTADO (18/12/2026):** direção found footage substituída pela v3 — ver `docs/DIRECAO-ARTE-UI-v3-EXPEDIENTE.md`. Imagens/HTML desta versão em `docs/_arquivo-gui/v2-found-footage-*`.

# PESQUISA DE GUI — DIREÇÃO FOUND FOOTAGE (v2)
## DreamMaze · *Entre Monstros e Máquinas — As Fitas* · menu, HUD, inventário, leitura, pausa, mapa, desktop e teclado

> **Data:** 18/12/2026 · **Alvo:** `C:/Users/lucas/Documents/Projetos programação/DreamMazeCarlito` (branch `ui-v2`) · **Status:** pesquisa + especificação + **conceitos visuais em HTML/CSS**.
>
> **Honestidade:** nada aqui foi implementado no jogo. Os PNGs em `docs/img/gui-conceito/` são **mockups conceituais** renderizados de HTML/CSS/SVG (fontes em `docs/gui-conceito-html/`), não UI implementada e não capturas do jogo. Nenhum arquivo de `scripts/`, `data/`, `tools/` ou `BUILD_REPORT.md` foi tocado; nenhum commit foi feito.
>
> **Substitui:** a direção minimalista flutuante com acento teal ("v1 genérica", inspirada nas telas `asilbek-odilov-frame-*.jpg`) foi **arquivada** em `docs/img/gui-conceito-v1-generico/` e `docs/gui-conceito-html-v1-generico/`. Este documento é a fonte da nova direção **found footage** e substitui qualquer rascunho anterior de `docs/PESQUISA-GUI-2026-12-18.md`.

---

## 1. Resumo executivo

O usuário rejeitou o primeiro conjunto de conceitos como **"muito vibecoded"** e pediu uma reformulação completa com temática **found footage**. A crítica é procedente: a v1 era um menu/UI "limpo demais" — tipografia editorial flutuante, acento teal, cartões translúcidos com brilho suave e foco em amarelo. Funcionava como *skin* de terror sofisticado, mas não parecia **uma fita encontrada** nem o **visor de uma filmadora**.

A v2 parte de três decisões:

1. **A interface É a gravação.** O menu principal é uma fita rodando (`▶ PLAY  SP`, contador `0:00:00:00`, data/hora); o HUD é o viewfinder de uma camcorder (`● REC`, `SP`, timecode com frames, bateria, zoom `W—T`, brackets de foco); a pausa é o `❚❚ PAUSE` de um videocassete; a leitura é um documento escaneado dentro de um frame pausado; o inventário é uma **Biblioteca de Fitas** com etiquetas de papel escritas à mão e um monitor de reprodução; o mapa é uma **captura de tela** da planta; o desktop KALI-OS é uma **gravação de tela VHS**; o teclado é um close com OSD.
2. **Imperfeição física, não filtro.** Os fundos foram gerados a partir de capturas reais do projeto com artefatos de fita: *chroma shift*, scanlines, ruído, *dropouts*, *tracking band*, *head-switching noise* na base, vinheta e desgaste de cor (`docs/gui-conceito-html/make_bg2.py`). O OSD tem contorno preto grosso, seleção **invertida em bloco branco** (menu de VCR), papel envelhecido com fita adesiva, carimbo e escrita à mão.
3. **Legibilidade continua sendo regra.** O terror analógico não justifica texto ilegível. OSD grande (26–48 px), dados 16–22 px, contornos pretos e caixas de fundo garantem leitura sobre footage; a transcrição do documento tem coluna de leitura assistida; acessibilidade está na §11.

> **Revisão pós-QA (mesmo dia):** a tela **03 (inventário)** foi refeita pelo agente principal depois de a inspeção visual apontar resíduo de dashboard na grade de cartões: agora é um **índice de VCR** (lista de provas com timecode, teclas F1–F3, marcadores em linha, fitas físicas no rodapé) — PNG e HTML regerados, contact sheet atualizada.

Foram produzidos **10 telas-conceito + contact sheet** em 1920×1080, todos legíveis em PT-BR e coerentes com o canon (DREAMMAZE; NOVO JOGO/CONTINUAR/OPÇÕES/CRÉDITOS/SAIR; FITA 01 — CARLITO PASCOAL; FITA 02 — ORIBELA NARCISO; FITA 03 — KALI MINERVA; Eris; T.U.R.; 4º andar; itens reais do inventário como CHAVE DO ARMÁRIO, FUSÍVEL DE PORCELANA I–III, CARTÃO DE HINO, PLANTA DO LABIRINTO, CIFRA — MINERVA, MISSAL DE AGALEON).

---

## 2. Diagnóstico: por que a v1 soou "vibecoded"

| Sintoma da v1 | Por que soa genérico | Correção na v2 |
|---|---|---|
| Texto solto flutuando sobre cena desfocada + acento teal `#6FD3C0` | É o vocabulário de "landing page dark premium" aplicado a jogos; o teal não pertence a nenhuma câmera/VHS | OSD branco com contorno preto, seleção invertida em bloco branco, vermelho `REC`; teal eliminado |
| Cormorant/Cinzel elegantes em tudo | Parece catálogo editorial, não gravação | Oswald (condensada de OSD) + IBM Plex Mono (dados); Cormorant só em transcrição longa; Special Elite nas etiquetas de papel |
| Cartões translúcidos, bordas finas, glow suave | É UI de dashboard moderno | Etiquetas de papel, blocos de seleção opacos, texto-mode de VCR, monitor de tubo, ruído |
| Fundo desfocado e escurecido | Esconde a cena e apaga a textura do jogo | Footage nítida com sujeira de fita; blur só onde a diegese pede (monitor, inspeção) |
| "Minimalismo" como objetivo | O vazio era ausência de decisão | A UI tem **camadas**: footage + OSD + artefatos + objeto físico (etiqueta, fita, papel) |
| Foco em amarelo suave + brilho | Estética de app | Foco = inversão binária (branco/preto) ou OSD piscando; sem *glow* decorativo |

O conjunto v1 não foi apagado: está em `docs/img/gui-conceito-v1-generico/` e `docs/gui-conceito-html-v1-generico/` para comparação.

---

## 3. Pesquisa ampliada

### 3.1 Found footage e analog horror: a gramática

- **Found footage** é a técnica em que a obra se apresenta como material gravado e "encontrado" (documentário falso, câmera na mão, ausência de trilha não diegética, falhas de mídia). Exemplos canônicos: *A Bruxa de Blair* (1999), *[REC]* (2007), *Atividade Paranormal*, *Cloverfield*.[^18][^21][^22] A regra para a UI: o jogador está assistindo **material bruto**, não um produto editado.
- **Analog horror** radicaliza isso usando mídia analógica (VHS, transmissão local, fitas de treinamento, PSAs) e o "erro" como parte da ficção: *Local 58*, *The Mandela Catalogue*, *Gemini Home Entertainment*, *The Backrooms (Found Footage)* de Kane Pixels, a tradição de VHS edits de *FNAF*, *Marble Hornets*.[^19][^20][^23] O vocabulário é: OSD de VCR, estática, tela azul de "sem sinal", câmera ligada/desligada, *timecode*, *tracking*.
- **Jogos de terror que usam a câmera como interface**: *Outlast* (camcorder com visão noturna, bateria que drena e faz a NV falhar/piscar, gravação de evidências), *Outlast 2* e *The Outlast Trials*;[^8][^2] *Fears to Fathom*; a linhagem de "found footage" em horror indie é discutida inclusive em relação a VHS e Resident Evil.[^17] *Silent Hill 2 Remake* (2024) oferece **desligar toda a UI** e filtro "anos 90", guiando o jogador por comportamento do personagem, som e visão — prova de que a UI pode ser opticamente mínima sem perder orientação.[^9]
- **Liminal spaces**: *The Backrooms* e o horror de escritórios/arquivos vazios (a própria estética do projeto). A câmera não encontra "monstros" o tempo todo; ela encontra **salas erradas**.[^14]

**O que isso ensina para o DreamMaze:** a UI deve simular uma **gravação em primeira pessoa feita por Eris** com uma filmadora, encontrada depois como FITA 01/02/03. O menu não é um menu de jogo: é uma fita que alguém deixou rodando. O inventário não é uma mochila: é a **carteira de papéis** de Eris organizada como acervo de fitas.

### 3.2 OSD de camcorder/VCR: o que um aparelho real mostra

Manuais da Sony Handycam (páginas "Screen indicators" e "Screen indicators during recording") listam os símbolos que definem o vocabulário:[^24][^25]

- **Estado**: `[STBY]` / `REC` (ponto vermelho piscando), `PLAY ▶`, `PAUSE ❚❚`, `STOP ■`, `FF ▶▶`, `REW ◀◀`;
- **Mídia**: `SP` (Standard Play) / `LP`, contador de fita `0:00:00`, tempo restante, `END OF TAPE`;
- **Imagem**: modo de cena/`AUTO`, abertura `F2.4`, ganho, `HD`/`SD`, balanço de branco, foco manual, `STEADYSHOT`, zoom `W`–`T` (wide–tele), `DIGITAL ZOOM`;
- **Energia**: ícone de bateria segmentado, `BAT %`;
- **Data/hora**: carimbo `DD/MM/AAAA` + `HH:MM` gravado na imagem (burn-in) ou OSD de reprodução;
- **Som**: microfone, nível, `A/V`;
- **VCR/TV**: `NO SIGNAL`, tela azul, `TRACKING`, `HI-FI`, contador de fita.

Detalhe de autenticidade importante: aparelhos de épocas diferentes não misturam tudo. Uma filmadora MiniDV (anos 2000) tem `HD` e timecode com frames; um VCR de fita VHS tem `SP/LP`, contador e `PAUSE`/`STOP`. O conceito é híbrido **deliberado** (a ficção usa fitas VHS com câmera digital), e o spec deve escolher um vocabulário fixo por superfície para não parecer "filtro": propomos **OSD de camcorder** no HUD/menu/inspeção e **OSD de VCR** na pausa, leitura, mapa e fim de fita. O texto da UI adota `SP` e `TC hh:mm:ss:ff` como o "dialeto do arquivo T.U.R.".

### 3.3 Artefatos de VHS/CRT: o que é físico e o que é enfeite

Guias técnicos recentes detalham a origem dos artefatos:[^27][^28][^29]

| Artefato | Causa física | Como usar no DreamMaze |
|---|---|---|
| **Chroma bleed** | Cor gravada com banda muito menor que a luminância ("color under") | 2–4 px de deslocamento de canais R/B na footage e sombra colorida em texto grande |
| **Tracking band** | Comutação entre os dois cabeçotes; erro de transporte | Faixa de ruído horizontal perto da base, possivelmente "rolando" devagar em movimento |
| **Head-switching noise** | Início/fim de quadro fora do alcance do cabeçote | 20–28 px de chuvisco/riscos irregulares **na base** do frame |
| **Dropouts** | Óxido que soltou da fita | Riscos brancos curtos, agrupados, aleatórios (nunca linhas geométricas uniformes) |
| **Scanlines / interlacing** | Varredura entrelaçada | Linhas finas de 1–2 px; delgadas para não virar "filtro de monitor" |
| **Color fade / warm shift** | Carga magnética e tempo | Saturação baixa, altas puxando para creme, verdes/olivas sujos |
| **Wave / jitter** | Fita esticada, transporte irregular | Deslocamentos horizontais de 4–20 px em bandas curtas (uma ou duas por frame) |
| **Ghosting / ringing** | Largura de banda do luma | Eco horizontal discreto à direita de textos/objetos claros |

**Regra de restrição:** VHS real é **suave e sujo**; glitch pesado só em pausa, dropout ou tracking ruim. Texto de UI nunca deve ser ilegível por causa do artefato — o OSD é "gerado pelo aparelho", então fica **mais nítido** que a footage (o ruído age na footage e nas bordas, não no corpo do texto).

### 3.4 Jogos e bases de referência

| Referência | O que observar | O que não copiar |
|---|---|---|
| **Outlast / Outlast 2 / The Outlast Trials** | Camcorder como ferramenta: `REC`, bateria que drena, visão noturna, gravação de evidências, prompt; UI quase toda no visor.[^8][^2] | A barra de "bateria + visão noturna" como único HUD; não temos combate/fuga com bateria de NV do jeito Outlast |
| **Resident Evil 7 / RE2 Remake / RE4 Remake** | Inventário como tela diegética; grade + exame 3D; `usar/combinar/examinar`; itens que giram e revelam detalhes; recursos escassos.[^3][^4] | Maletas/baús; no DreamMaze a "mochila" é a carteira de papéis e o acervo de fitas |
| **Silent Hill 2 Remake** | Opção de desligar UI; filtro 90s; orientação por olhar do personagem e som.[^9] | Não temos orçamento de animação facial/olhar; usar legendas e som |
| **Alien: Isolation** | Terminais retrô, âmbar sobre preto, OSD de engenharia; informação em camadas.[^5] | O visual "futurista-1979" âmbar; o nosso é T.U.R./arquivo burocrático |
| **Signalis** | Inventário de 6 espaços como pressão formal; UI contida; tipografia/identidade fortes.[^52] | Estética retrô-futurista alemã; não temos grade 6 |
| **Papers, Please** | Documento como objeto de jogo: inspecionar, comparar, carimbar; burocracia como tensão.[^13][^55] | A mesa de inspeção com regras; aqui a leitura é narrativa, não puzzle de passar/deter |
| **Return of the Obra Dinn / dizeres de dossiê** | Papel, tinta, dossiê, 1-bit | O dithering 1-bit; nossa footage é vídeo |
| **Phasmophobia** | Diário/journal como caderno de investigação, revisões de UI.[^50] | O diário em abas de livro; nosso acervo é fita/arquivo |
| **IMSCARED** | Meta-horror mínimo, tela de computador, corrupção de texto | O meta-jogo com arquivos no desktop do jogador |
| **Mouthwashing** | Minimalismo e ambiguidade; UI que some para dar lugar à cena.[^57] | Baixa fidelidade PSX; aqui o objetivo é "fita VHS real" |
| **Fears to Fathom** | Episódios found-footage, câmera/telefone como interface | — |

Bases de acervo visual: **Game UI Database** (1.489 jogos, ~61,5 mil telas; filtros por "Inventory", "Gameplay & HUD", "Item & Ability Menus")[^1][^2][^3][^4][^5][^6] e **Interface In Game** (filtro de horror, 407 jogos; RE2 com seções de Inventory).[^7] Elas confirmam que a maioria dos jogos de terror usa UI **convencional** (grade, lista, botões) e que o "found footage" costuma ser só filtro de imagem — exatamente o que queremos superar.

Pacotes de UI úteis como **referência de peças** (não copiar): *VHS UI — Camcorder, VCR, CCTV & TV OSD Kit* (heyheythere),[^31] *DEAD CHANNEL — VHS & CRT Horror UI*, *VHS UI Pack (7-WaysStudio)*, *Retro Horror UI & VHS Pack*. Eles mostram o inventário de símbolos esperado: pontos REC, PLAY/PAUSE/REW/FF, bateria, `TRACKING`, `NO SIGNAL`, scanlines, cantos de visor.

### 3.5 O que a pesquisa de interação diz sobre inventário e leitura

- Inventário de terror funciona quando **cada item é uma decisão**: espaço limitado, uso no mundo, combinação e inspeção (RE4: "usar, combinar, organizar"; RE2: examine para achar pistas).[^3][^4] A comunidade de survival horror discute repetidamente por que grades pequenas e itens-chave que ocupam espaço geram tensão — e que o excesso de gestão vira tédio.[^47][^49]
- **Examinar** é uma mecânica de leitura: girar/zoom em um objeto para encontrar gravações, números de série, etiquetas (o nosso `TUR 0313` e a etiqueta "Dr. Linus"). Isso transforma o item em documento.
- **Documentos** funcionam melhor como **objeto físico + transcrição legível**: o papel dá materialidade e o texto limpo garante leitura (e acessibilidade). *Papers, Please* mostra que a burocracia pode ser o próprio verbo do jogo.[^13]
- **Menus de terror**: o padrão mais forte não é "menu de site", é **camada de mídia** (VHS/CRT) sobre uma cena real; *Silent Hill 2 Remake* mostra que até a ausência de UI é uma escolha de direção.[^9]
- **UI diegética** não é "esconder tudo": é escolher que objeto do mundo explica cada informação.[^11][^12] Para found footage, a fonte é a **filmadora** e a **fita** — não um painel de vidro.

### 3.6 Reddit e comunidade (permalinks; Reddit bloqueia leitura direta — registrado via índice de busca)

- r/Games — "What games do interface horror right…": discussão sobre jogos que usam a interface contra o jogador (IMSCARED, Undertale, etc.).[^42]
- r/analoghorror — "How does this VHS effect look like?" e "2nd attempt at analog horror": crítica de overlays de VHS, uso de noise e OSD.[^43]
- r/godot — "CRT, VHS and PSX post-processing for Godot 4 with 20 presets and a VHS on-screen display"; "Does the found footage VHS aesthetics work?"; "Found footage style test in godot": confirma que o pipeline esperado é pós-processamento em `CanvasLayer`/shader com OSD separado.[^44][^45]
- r/foundfootage — escolha de camcorders e estética de footage real.[^46]
- r/IndieDev / r/HorrorGames / r/survivalhorror — threads recorrentes sobre inventário de terror "parecer genérico" e o que faz um inventário funcionar.[^47][^49][^48]
- r/PhasmophobiaGame — redesign de journal: lições de agrupamento e leitura.[^50]

### 3.7 Síntese: o que adotar da pesquisa

1. **Uma superfície = um aparelho.** OSD de camcorder no jogo; OSD de VCR na pausa/leitura/mapa; papel para documentos; CRT para o laptop.
2. **Seleção invertida** (texto preto em bloco claro) é o padrão VCR/camcorder mais reconhecível e mais legível que qualquer brilho colorido.
3. **Artefatos com parcimônia**: chroma leve + scanlines + ruído na base + 2–4 dropouts por frame; glitch forte só em pausa/fim de fita.
4. **A câmera é a personagem**: o contador, a bateria e o timecode contam a história (bateria 13% no desktop; `REC` pisca; `PAUSE` congela o mundo).
5. **Objetos físicos ancoram a ficção**: etiqueta de papel escrita à mão, fita VHS com rótulo, papel envelhecido, carimbo do T.U.R.
6. **Documento como objeto + transcrição** para leitura real, não "lore em fonte minúscula".
7. **Inventário como acervo**: cada item tem etiqueta, índice e um "monitor" de reprodução — não uma grade anônima.

---

## 4. Análise das 7 referências do usuário (Desktop/Game GUI) e tradução

As sete imagens (`asilbek-odilov-frame-2996/2998/2999/3002/3003/3006/3042.jpg`, 1920×1080) formam um conjunto coerente de UI de terror "minimal floating + objeto físico":

| Frame | Conteúdo | O que o usuário claramente gosta | Tradução para found footage no DreamMaze |
|---|---|---|---|
| **2996** | Menu principal sobre cena 3D abandonada; logo pequeno no topo esquerdo; lista vertical à esquerda sem caixa; item ativo em teal; microtexto de controles nos cantos | Cena 3D como fundo real, tipografia contida, lista sem "botões", microtexto discreto | Vira **fita rodando**: `▶ PLAY SP`, contador, data/hora, título `DREAMMAZE` em OSD condensado, lista em **menu de VCR com seleção invertida em bloco branco** e etiqueta de papel manuscrita `C. PASCOAL`; nada de teal |
| **2998** | HUD: objetivo em caixa alta no topo esquerdo + sublinhas; notificação de item à direita com ícone 3D grande + `THE KEY WAS FOUND` + `[TAB] INVENTORY`; sem barras de vida/stamina/minimapa | HUD periférico, notificação com objeto "de verdade", ausência de dashboard | Vira **viewfinder de camcorder**: `● REC`, `SP`, bateria segmentada, zoom `W—T`, timecode `SP 00:14:32:07`, data/hora, brackets de foco, mira; notificação = cartão `MEMÓRIA — ITEM GRAVADO` com miniatura da chave; legenda com backplate; objetivo só como OSD transitório |
| **2999** | Leitura de documento: papel físico envelhecido e inclinado à esquerda (com argolas/espiral), coluna de texto legível à direita, scroll fino, prompts `ESC CLOSE` | Documento como objeto + texto limpo ao lado; nada de modal de site | Vira **scan de VHS**: papel envelhecido com todos os parágrafos (não só os 3 primeiros), brilho de scanner, OSD `❚❚ PAUSE SP`, e **transcrição/leitura assistida** à direita com todo o conteúdo + assinatura; scroll só quando o texto exceder |
| **3002** | Inspeção: chave realista em close com spotlight frio, fundo escuro, rótulo `KEY` embaixo, prompts `NEXT/ROTATE` | Close de objeto com luz direcionada, fundo desaparecendo, rótulo discreto | Vira **frame pausado**: chave maior com chroma leve, OSD `❚❚ PAUSE`, `TRACKING`, brackets de visor, **zoom digital 2.0×** com a gravação `TUR 0313`, etiqueta de papel `CHAVE DO ARMÁRIO` |
| **3003** | Pausa: `PAUSE` + Return to Game/Load Game/Options/Quit à esquerda, cena desfocada e escurecida atrás, sem caixa | Pausa como camada sobre o mundo, lista limpa, sem modal | Vira **PAUSE de videocassete**: `❚❚ PAUSE` gigante, `SP 0:42:17 STILL`, menu em painel VCR com seleção invertida, **fita VHS física** à direita com rótulo manuscrito, `TRACKING` |
| **3006** | Inventário: abas ITEMS/WRITING AND HINTS/MEMORIES, grade 4×4, quick access 1–4, preview 3D grande à direita, ações Use/Combine/Examine | Abas + grade + preview grande + ações; hierarquia clara | Vira **BIBLIOTECA DE FITAS**: abas `ITENS / ESCRITOS E PISTAS / MEMÓRIAS`, 16 espaços visíveis (20 no total) como **cartões-etiqueta de fita** (papel envelhecido + índice + `SP`), selo `NOVO`, acesso rápido 1–4, **monitor PAUSE** com a chave e timecode, ações `USAR / COMBINAR / EXAMINAR / DESCARTAR` |
| **3042** | Inspeção de quadro/moldura com spotlight, sem texto longo | Objeto como peça de museu/arquivo, iluminação de destaque | Vira **inspeção dentro da fita** (mesmo padrão da 3002): bracket, zoom digital, etiqueta e OSD; o "quadro" entra como item de acervo |

**O que foi descartado das referências:** paleta teal `#6FD3C0`, tipografia editorial flutuante, cartões translúcidos com brilho, fundo sempre desfocado, "clean UI". **O que foi mantido como princípio:** a cena real como fundo, o objeto físico como âncora, a lista sem caixas, o preview grande, a leitura em duas camadas (objeto + texto) e o HUD periférico sem dashboard.

---

## 5. Direção proposta

### 5.1 Princípios (ordem de prioridade)

1. **É uma gravação, não uma tela.** Toda superfície responde: quem gravou, em que aparelho, com que estado (`REC`, `PAUSE`, `STOP`).
2. **OSD é o texto.** Fonte de vídeo (Oswald) + mono de dados (IBM Plex Mono), contorno preto grosso, caixa preta quando o fundo clareia.
3. **Seleção é inversão.** Foco = bloco claro com texto escuro (VCR), não brilho colorido.
4. **A fita está danificada.** Scanlines, grão, chroma, dropouts, ruído de cabeçote na base; nunca a ponto de ferir a leitura do OSD.
5. **Objetos físicos entram em cena.** Etiqueta manuscrita, fita VHS, papel envelhecido, carimbo, parafusos, LED vermelho.
6. **Uma coisa por tela.** Nenhum dashboard; cada tela tem um propósito e uma ação dominante.
7. **Legibilidade primeiro.** Corpo ≥ 18–20 px a 1080p; metadados ≥ 16 px; contraste com contorno/caixa; alvos de toque/controle ≥ 44 px.
8. **Silêncio e estática também são interface.** A tela pode ficar quase vazia (END OF TAPE) — é tensão, não falta de conteúdo.

### 5.2 Tokens

Tokens canônicos de `docs/UI-ART-DIRECTION.md` (base):

| Token | Hex | Uso na v2 |
|---|---|---|
| `INK` | `#080A07` | fundo, caixas OSD, bezel |
| `BONE` | `#D8D1BC` | papel, texto secundário, madeira/metal claro |
| `RECORD` | `#B3261E` (conceito usa `#C8241C` para brilho em tela) | `● REC`, LED, `NOVO`, erro, destrutivo |
| `AMBER` | `#C9A227` | **só** objeto físico (papel/etiqueta, carimbo, marcador `VOCÊ`) e o item selecionado quando sobre papel; não é mais cor de foco de UI |
| `PHOSPHOR` | `#A6B79A` | linhas de estado do decor (ex.: `SP`, `MEMÓRIA`), texto de sistema em CRT |
| `COLD` | `#6E858B` | raro: água/metal, linha de status fria |
| `LINE` | `#3B4034` | bordas de 1–2 px em painéis escuros |
| `MUTED` | `#8C8375` | nunca para texto essencial; mínimo de legibilidade exige clarear para ~`rgba(208,198,176,.9)` em OSD |
| `PAPER` / `PAPER_INK` | `#E6DFC8` / `#1B1712` | documentos, mapa, etiquetas |
| **OSD white** (novo, derivado de BONE) | `#F2EFE0` | texto de OSD e seleção invertida |
| **OSD black** (novo) | `#070A08` | texto sobre bloco invertido |
| **VCR blue** (extra) | `#0A1A4A` → `#071230` | somente `END OF TAPE` |

> **Nota:** `RECORD`/`AMBER` do conceito usam variações de brilho (`#C8241C`) para simular fósforo de vídeo. A implementação deve manter os tokens canônicos no `ArchiveTokens` e permitir apenas variantes de luminância documentadas.

### 5.3 Tipografia

| Papel | Fonte | Tamanho (1080p) | Uso |
|---|---|---|---|
| **OSD display** | **Oswald 600/700** (condensada) | 30–124 px | `DREAMMAZE`, `PLAY`, `PAUSE`, `REC`, `TECLADO`, `END OF TAPE`, títulos de tela |
| **OSD dados** | **IBM Plex Mono 600** | 16–26 px (mín. 16) | timecode, data, bateria, prompts, rótulos, descrições curtas |
| **Papel / etiqueta** | **Special Elite** | 19–54 px | etiquetas de fita, carta, planta, carimbo |
| **Transcrição longa** | **Cormorant Garamond 500** (opcional) ou IBM Plex Mono | 21–28 px | leitura assistida quando o texto for longo; no conceito 05 usamos mono para o "OCR" |
| **Cinzel** | reservada | — | não usar em OSD; só se uma capa/placa física futura pedir |

Contorno de OSD: `text-shadow` preto em 4 direções + sombra vertical; em Godot, `Label` com `theme_override_colors/font_outline_color = #000`, `outline_size = 6–10` (escala 1080p) e `shadow_offset`. Nunca usar contorno fino: o contorno é o que garante leitura sobre footage clara.

### 5.4 Movimento e som

| Evento | Movimento | Som |
|---|---|---|
| Abrir tela/menu | corte + 120 ms de estática/rolagem vertical de 6 px (como sintonizar) | chiado de fita 120 ms + clique de deck |
| Navegar item | **sem animação**; troca imediata do bloco invertido; `▶` pisca a ~0,9 Hz | bipe curto de OSD (1,1 kHz, 40 ms) |
| Confirmar | flash de 1 quadro (inversão) + 80 ms de *tracking* fino | clique mecânico + avanço de fita |
| Notificação de item | entra pela direita em 180 ms com 2 px de overshoot (VCR, não mola) | bipe duplo + motor de fita |
| Texto de documento | máquina de escrever 40–60 c/s; `Space` acelera | teclado mecânico baixo |
| Pausa | corte para frame congelado + faixa de *tear* de 2 quadros; overlay entra em 100 ms | "clunk" de pausa + tom de 60 Hz do motor |
| Erro (senha) | shake de 4 px por 120 ms; display em vermelho | zumbido curto + estática |
| Fim de fita | corte para azul + ruído 250 ms | "clunk" de stop + silêncio |

**Fotossensibilidade:** nenhum flicker acima de 3 Hz; `REC` pisca a 0,9–1,1 Hz; *tracking* lento (≤ 0,5 Hz); opção "Reduzir artefatos" desliga jitter/pisca e mantém o OSD. `prefers-reduced-motion`/Configurações de Acessibilidade.

---

## 6. Especificação por tela (resumo)

| # | Tela | Camada/OSD | Layout 1920×1080 | Interações | Estados | Godot 4.7 (notas) |
|---|---|---|---|---|---|---|
| **01** | **Menu principal** — fita rodando | Footage do corredor + OSD de camcorder/VCR: `▶ PLAY SP`, `FITA 01`, data/hora, counter `0:00:00:00`, title card, `VCR menu`, etiqueta manuscrita | Título `DREAMMAZE` em OSD 124 px a x=74/y=186; faixa invertida `FITA 01 — CARLITO PASCOAL · CAP. 1`; lista de 5 itens (58 px/linha) em bloco de 660 px a y=538; OSD topo/cantos; prompts centrais | `↑↓`/D-pad navega; `Enter`/A confirma; `Esc`/B volta; mouse hover/clique | normal, selecionado (inversão + `▶`), hover (sublinhado/realce discreto), pressionado (flash 1 quadro), desabilitado (`CONTINUAR` sem save: 40% e sem hover), foco de teclado = selecionado | `Control` root + `VBoxContainer` para lista; `Theme` com `StyleBoxFlat` opaco para foco; `grab_focus()`; `focus_neighbor_*`; `CanvasLayer` 80 acima do VHS |
| **02** | **HUD exploração** — viewfinder | Footage + OSD de camcorder: `● REC SP`, `W—T`, bateria, `HD AUTO F2.4`, `SP hh:mm:ss:ff`, data/hora, brackets, mira, legenda, prompt, cartão de memória | Cantos a 64–70 px; título de sala no topo centro (transitório); notificação 660×~190 à direita y=292; legenda e prompt centrais na base; nada no centro além de mira/brackets | Nenhuma navegação; `E` interage, `F` NV, `M` mapa, `Tab` carteira; passivo | REC piscando; notificação entra/sai (6 s) com barra de tempo; prompt só com alvo; legenda até 2 linhas; NV ligado/desligado; bateria ≤20% em vermelho e piscando | `CanvasLayer` 70; HUD `Control` full-rect `mouse_filter=IGNORE`; `Label` com outline; bateria desenhada em `_draw()` (sem `ProgressBar`); `hint_screen_texture` do VHS fica no layer 60 |
| **03** | **Biblioteca de Fitas** — inventário / índice do VCR *(revisado no QA)* | Tela de VCR + OSD; **índice de provas em lista** (não grade de cartões): 13 linhas `prova + timecode + NOVO`; monitor de reprodução 4:3; etiqueta manuscrita; ações OSD sem borda; 3 etiquetas de fita físicas no rodapé | Cabeçalho OSD 64 px; teclas `F1/F2/F3` y=142; lista `.vcr-menu` 13×42 px em x=64/y=246 (largura 836); `MARCADORES 1–4` a y=806; `FITAS NO ACERVO` (etiquetas de papel) a y=904; monitor 896×424 a x=930/y=212; etiqueta+descrição+ações à direita | Setas sobe/desce na lista (revela o preview); `Tab`/LB-RB troca tecla `F1 ITENS / F2 ESCRITOS E PISTAS / F3 MEMÓRIAS`; `Enter`/A usa; `C` combina; `F` examina; `X` descarta (segurar, item não-essencial); mouse hover/clique; arrastar item para o mundo; `1–4` marcadores | selecionado (bloco invertido `#EDE9DA` + `▶` + sombra dura 3 px, sem glow), `NOVO` (texto vermelho à direita do timecode, em coluna própria), vazio, arrastando, desabilitado (`DESCARTAR` 42% quando não descartável), confirmação | `VBoxContainer` de `Button` com `theme_type_variation` de linha OSD; `SubViewport` 896×424 para o preview 3D; `_get_drag_data`/`_can_drop_data`; foco 2D explícito; nenhuma `StyleBoxFlat` arredondada |
| **04** | **Inspeção de item** — close de fita | Frame pausado + OSD `❚❚ PAUSE`, `TRACKING`, timecode, item 03/13; zoom digital 2.0× | Chave 840 px inclinada −22°; brackets 1010×618; caixa de zoom 330×330 a x=1402/y=190; etiqueta de papel + OSD na base | Arrastar mouse / analógico direito gira; roda / `↑↓` zoom; `E` lê etiqueta; `Esc`/B volta; `Tab`/RB próximo item | repouso, girando (cursor de mão), zoom 1×–4×, etiqueta destacada, carregando preview | `SubViewport` + `Camera3D` orbitando o `.glb`/malha; ou `TextureRect` pré-render se não houver modelo 3D; `InputEventMouseMotion` relativo |
| **05** | **Leitura de documento** — scan de VHS | Footage + papel + OSD `❚❚ PAUSE SP`; coluna de transcrição/leitura assistida | Papel 690×904 a x=92/y=96; transcrição a x=880 (900 px) com título OSD 54 px e bloco mono 21 px; prompts na base | `Esc` fecha; `←→`/stick gira o papel (se 3D) ou alterna foco; `↑↓`/roda rola quando exceder; `Space` acelera o typewriter; `Tab` alterna realce | digitando (typewriter), completo, rolando (barra aparece só se overflow), papel girado, foco no papel/transcrição | `RichTextLabel` com `visible_characters` para typewriter; `ScrollContainer` com `custom_minimum_size`; se papel 3D, `SubViewport` 690×904 |
| **06** | **Pausa** — `PAUSE` do videocassete | Footage congelada com tear + OSD de VCR + menu + fita física | `❚❚ PAUSE` 78 px à esquerda; painel `MENU DA FITA` 650 px a y=386; fita 640 px à direita com rótulo; prompts/`TRACKING` na base | `↑↓` navega; `Enter` confirma; `Esc` retoma; mouse; `Tab`? não | selecionado (inversão), hover, foco, confirmação de "sair para o desktop" (segunda tela), disabled | `process_mode = PROCESS_MODE_ALWAYS` no overlay e no root que captura ESC; `get_tree().paused = true`; `_input` para pausa; `accept_event()`; `grab_focus()` no retomar |
| **07** | **Mapa** — captura com OSD | Papel fotocopiado + OSD de pausa; brackets | Folha 1528×884 rotacionada −0,55°; planta SVG/`_draw()` com 11 espaços + legenda; OSD nas bordas | `M` fecha; `←→`/LB-RB troca piso (15 folhas); `Esc` fecha; mouse arrasta papel se 3D | piso atual, portas trancadas (círculo), salas visitadas (hachura), `VOCÊ` (triângulo), sem rota/entidade | `Control` com `_draw()` lendo `data/labyrinth_layout.json` + `Game.ROOM_FLOORS`; não desenhar minimapa; `M` via `_input` |
| **08** | **Desktop KALI-OS** — gravação de tela | OS em modo texto + overlay `● REC SP` / `TELA: KALI-OS` / timecode | Ícones 110×~92 à esquerda (6); janela `FITAS` 1160×612 a x=228/y=102; janela `LEIA-ME.TXT` 520×190 à direita; taskbar 48 px | Mouse/teclado: setas movem foco, `Enter` abre, `Esc` fecha janela; cliques; duplo clique | ícone selecionado, janela ativa/inativa, `FITA_01` selecionada, `FITA_02` bloqueada, `FITA_03` gravando (barra/led), `LEIA-ME` aberto/fechado | `SubViewport` 1280×960 (4:3) dentro do monitor 3D com shader CRT; aqui em 16:9 é o recorte de exibição; `NinePatchRect`/`StyleBoxTexture` para janela; `Theme` próprio |
| **09** | **Teclado / cadeado** — close com OSD | Footage + painel metálico 3D + OSD `● REC SP`; display LED vermelho | Painel 566×786 a x=196/y=132; display 466×130; teclado 3×4 (teclas 126×98); instruções OSD à direita (x=878) | Mouse/setas movem foco; `Enter`/`#` confirma; `*` apaga (segurar); `Esc` sai; dígitos 0–9 do teclado físico | foco na tecla, dígito inserido, apagando, erro (shake + display vermelho), bloqueado (timer 30–60 s), 3/3 tentativas | `GridContainer` 3 col; `Button` com variações; `Timer` para lockout; nunca mostrar a resposta na UI; som de erro; `InputEventKey` com `physical_keycode` nos testes |
| **10** | **END OF TAPE** (extra) | Tela azul de VCR com ruído irregular | Texto central; `STOP SP`; timecode; data; faixa de ruído | `←←`/Backspace rebobina (volta ao menu/desktop); `Enter` ejetar; `Esc` sair | repouso; ruído animado | Pode ser uma `ColorRect` + `Label`s + shader de ruído procedural (não usar imagem em loop pesada) |

---

## 7. Inventário e mecânicas — especificação detalhada

### 7.1 Conceito: "Biblioteca de Fitas"

A carteira de papéis de Eris é apresentada como um **acervo de fitas/arquivo** (o desktop KALI-OS e o inventário compartilham a mesma ficção de "arquivo T.U.R."). **Revisão de QA (18/12):** a primeira versão (grade 4×4 de cartões-etiqueta + abas + quick access em cards) foi barrada por parecer *dashboard de site com tema VCR*. A tela final usa a linguagem que um VCR de verdade tem: um **ÍNDICE** — lista numerada de provas com timecode (como o índice de busca do videocassete), seleção em bloco invertido, teclas `F1/F2/F3` no lugar de abas, `MARCADORES 1–4` em uma linha e **etiquetas de fita físicas** (FITA 01–03) no rodapé. `SP` só existe no transporte do monitor/cabeçalho — nunca repetido em cartão de papel.

- **Capacidade:** a carteira comporta 20 provas (13 no conceito; `CARTEIRA 13/20` no cabeçalho do item). A lista mostra 13 linhas a 42 px; acima de ~15 provas a lista rola com a barra de tracking do VCR. Os **marcadores 1–4** (`CÂMERA`, `PLANTA`, `FITA 01`, `—`) são atalhos e não gastam espaço. As **fitas do acervo** (FITA 01–03) ficam como etiquetas de papel no rodapé esquerdo.
- **Teclas de função (não abas de site):** `F1 ITENS` (padrão), `F2 ESCRITOS E PISTAS`, `F3 MEMÓRIAS`, em fonte OSD com a tecla entre colchetes e a ativa em bloco invertido. A troca preserva o índice de seleção por tecla; `Tab`/LB-RB alterna.
- **Cabeçalho OSD:** `BIBLIOTECA DE FITAS`, `T.U.R. // ARQUIVO 01 // FITA 01`; `SP 03:13`, bateria `13%` em vermelho (24 px para leitura), `SESSÃO 03/12/2026 · 4º ANDAR`, `ACERVO T.U.R. · 3 FITAS`. Contadores não se repetem: `PROVA 01/13` / `CARTEIRA 13/20` só na ficha do item.
- **Monitor de reprodução:** 896×424, `❚❚ PAUSE SP`, timecode, data, `ITEM xx/13`, barra de ruído na base; mostra o item selecionado como um frame parado da fita (chave em spotlight com chroma e scanlines). Para itens de papel, mostra a folha escaneada; para fitas, o cassete; para itens sem imagem, um cartão "SEM REGISTRO" com estática.
- **Ficha do item:** etiqueta manuscrita grande (`CHAVE DO ARMÁRIO` + `Dr. Linus · TUR 0313 · item-chave`), contador `13 ITENS / 20 ESPAÇOS`, descrição em mono 21 px (fonte: `ITEM_DESCRIPTIONS` do jogo) e ações.
- **Ações (ordem e estados):** `▶ USAR` (selecionada por padrão; `Enter`/A), `COMBINAR` (`C`/X), `EXAMINAR` (`F`/Y), `DESCARTAR` (`X`/segurar 0,8 s). Ações inválidas para o item ficam `disabled` (opacidade 40%, sem foco).
- **Estados das linhas:** `default`; `selected` (bloco invertido `#EDE9DA` + seta `▶` + sombra dura 3 px; **sem glow**); `new` (`NOVO` em vermelho numa coluna à direita do timecode, não colado ao nome); `dragging` (fantasma da etiqueta); `disabled` (ação `DESCARTAR` a 42% quando o item não é descartável); `error` (time-base wobble de 2 px + `NÃO COMBINA` por 0,8 s).

### 7.2 Interações novas (o que a v1 não tinha)

1. **Seleção 2D na grade:** setas/D-pad percorrem colunas e linhas; foco nunca sai da grade; ao entrar na grade, seleciona o último item usado; `Shift+seta`? não.
2. **Arrastar para o mundo (drag-to-world):** arrastar o cartão para fora do painel fecha o inventário e entra em "modo de uso": o item fica na "mão" (ícone no canto inferior, prompt `E — USAR CHAVE DO ARMÁRIO`); mirar num alvo válido (fechadura, armário, painel) mostra contorno OSD e `[E] USAR`; soltar o mouse sobre o alvo também funciona. `Esc`/B cancela e devolve o item. Em teclado/gamepad: `Enter` em `USAR` já ativa o alvo mais próximo sob a mira (sem arrastar).
3. **Combinar:** `C` abre o modo de combinação: o item selecionado vira "âncora" (borda tracejada), o jogador escolhe um segundo item; o monitor mostra o **preview da combinação** (ex.: `CABO DE VÁLVULA` + `PAINEL` → `CABO INSTALADO`; `FUSÍVEL` + `PAINEL`; `GRAMPO` + `CIFRA`?); se inválido, `COMBINAÇÃO INVÁLIDA` em vermelho OSD + shake curto; se válido, os dois cartões se fundem (crossfade de 150 ms) e o novo item entra com `NOVO`. Tabela de combinações deve viver em dados (`data/`), não no script de UI.
4. **Examinar:** `F` abre a tela 04 para o item selecionado; ao voltar, o item mantém a seleção e o selo `NOVO` desaparece.
5. **Descartar/usar no mundo:** `DESCARTAR` só é habilitado para itens marcados como descartáveis (papéis consumidos, itens de lixo) e exige segurar 0,8 s (barra circular/piscante no cartão); itens-chave nunca podem ser descartados (`Não descartável`).
6. **Acesso rápido 1–4:** `1 CÂMERA` (alterna NV), `2 PLANTA` (abre mapa), `3 FITA 01` (abre a fita atual no desktop, se aplicável), `4` vazio (recebe o último item usado como atalho). [PROPOSTA] — o autor confirma quais atalhos quer.
7. **Economia de espaço:** 16 espaços na carteira; itens clonáveis não empilham (fusíveis I/II/III são itens distintos). Se um item novo chega com a carteira cheia, abre-se um estado "CARTEIRA CHEIA" com a escolha `DESCARTAR UM PAPEL` (apenas descartáveis) ou `VOLTAR`; nunca perder item-chave silenciosamente. Sons, fitas e itens de cena não entram na carteira.
8. **NOVO:** selo vermelho no cartão até primeira inspeção; contador de novos no cabeçalho da aba (`ITENS · 1 NOVO`).
9. **Filtro/organização:** dentro da aba ITENS, `Q`/`Y` alterna ordenação `ÍNDICE` (padrão) / `RECENTES`; não é obrigatório no MVP.
10. **Estados vazios:** aba sem itens mostra `NENHUM REGISTRO NESTA ABA` + linha estática; grade vazia mostra 16 slots tracejados e `CARTEIRA VAZIA` no monitor.

### 7.3 Navegação e input (tabela única)

| Ação | Mouse | Teclado | Gamepad |
|---|---|---|---|
| Navegar grade/lista | hover + clique | setas / `WASD` | D-pad / stick esquerdo |
| Confirmar / usar | clique | `Enter` / `E` | A |
| Voltar / fechar | botão `×`/fora | `Esc` | B |
| Trocar aba | clique na aba | `Tab` / `Q`–`E` | LB / RB |
| Combinar | botão `COMBINAR` | `C` | X |
| Examinar | botão `EXAMINAR` | `F` | Y |
| Descartar | segurar botão | segurar `X` | segurar X 0,8 s |
| Arrastar para o mundo | arrastar | `Enter` em `USAR` | A em `USAR` |
| Acesso rápido | clique nos slots | `1`–`4` | D-pad cima (abre) |
| Pausa/menu | clique | `Esc` | Start |
| Documento: rolar | roda | `↑↓` / `PgUp/PgDn` | stick direito / D-pad |
| Documento: acelerar | — | `Space` (segurar) | A (segurar) |
| Inspeção: girar | arrastar | `←→` | stick direito |
| Inspeção: zoom | roda | `↑↓` | gatilhos LT/RT |

### 7.4 Fluxo de telas (pilha)

`Título → (Novo Jogo) → Frame 3D → Boot/Login → LEIA-ME → Desktop KALI-OS ↔ Fita (HUD) ↔ Pausa ↔ Carta/Carteira (Inventário) ↔ Inspeção ↔ Documento ↔ Mapa ↔ Teclado/Cadeado → END OF TAPE`.

Regra de pilha (`game-ui-ux`): só a tela do topo recebe input; ao fechar um modal, o foco volta ao controle que o abriu; `Esc` sobe um nível; `process_mode = ALWAYS` nas telas que precisam fechar com o mundo pausado; `focus_behavior_recursive`/`mouse_behavior_recursive` nas telas abaixo.

---

## 8. Demais telas — notas finas

- **Menu principal (01):** não é "título com botões", é a fita começando. `NOVO JOGO` → confirmação de sobrescrita se houver save; `CONTINUAR` mostra o contador do save (`00:42:17`) e fica `disabled` sem save; `OPÇÕES`/`CRÉDITOS` abrem em **papel** ou **painel VCR** (nunca modal web); `SAIR` confirma em vermelho. A etiqueta manuscrita `C. PASCOAL` é um objeto; não é botão.
- **HUD (02):** o cartão de memória é a única notificação e some em 6 s (barra de tempo fina). Objetivo e nome de sala são transitórios (3,5 s e 2,5 s). `F2.4`, `AUTO`, `HD` são estados do aparelho. A legenda usa caixa preta (backplate) e no máximo 2 linhas. A mira é decorativa (não é crosshair de tiro).
- **Inspeção (04):** o zoom digital é uma "lente" retangular com cantos de foco; a legenda diz o que está ampliado para não haver "zoom falso". A chave tem 2 detalhes: gravação `TUR 0313` e etiqueta `Dr. Linus`. `E` lê a etiqueta em voz alta (legenda textual no canto, 2 linhas) — acessibilidade.
- **Documento (05):** o papel contém **todo** o texto que a transcrição mostra (mesma sequência, mesma assinatura); a transcrição é "leitura assistida", não OCR mágico. O carimbo é gráfico no papel e texto no rodapé da transcrição. Quando o texto exceder a altura, aparecem a barra de rolagem e o fade; `Space` acelera o typewriter; o cursor de mão some em exportação limpa.
- **Mapa (07):** a planta do conceito é **esquemática e [PROPOSTA]** — a implementação deve derivar de `data/labyrinth_layout.json` + `Game.ROOM_FLOORS` (`floor_for_location`), nunca de coordenadas artísticas. Sem rota, sem "você está aqui" em tempo real além do triângulo na sala atual, sem marcador do "Ele". Setas trocam a folha (15 páginas); a folha 01 mostra o 4º andar. O aviso `O MAPA NÃO MOSTRA ONDE ELE ESTÁ` é diegético e verdadeiro.
- **Desktop KALI-OS (08):** a tela é uma **gravação de tela** do laptop, em 16:9, mas o `SubViewport` real continua 1280×960 (4:3) dentro do monitor 3D. O `REC` do overlay pertence à gravação da tela; o `FITA_03 GRAVANDO` pertence ao OS. O caminho `KALI:/TUR/ARQUIVO01` é do OS fictício (não Windows). A janela `LEIA-ME.TXT` não cobre o rodapé. A frase `"Se der bosta então você vai ver o porquê."` é a linha final canônica do LEIA-ME e não leva assinatura `— Kali`.
- **Teclado (09):** display LED vermelho com dígitos acesos e `—` apagado; foco branco; 3 tentativas (`2/3` usadas no conceito); erro = shake + display vermelho + som; bloqueio 30–60 s com contador `BLOQUEADO 00:42`; a resposta nunca aparece na tela. O papel `GAVETA 03` está fora das teclas.
- **END OF TAPE (10):** tela azul de VCR com ruído irregular e `STOP SP`; oferece `REBOBINAR` (volta ao desktop/menu), `EJETAR` (fecha a fita) e `SAIR`; não é um "game over", é o fim da fita.

---

## 9. Implementação em Godot 4.7 (notas técnicas)

### 9.1 Camadas e cena

```
AsFitasRoot (Node)
├─ World (Node3D, PROCESS_MODE_PAUSABLE)
├─ VHSLayer (CanvasLayer, layer 60)  → ColorRect + shader (hint_screen_texture)
├─ HudLayer (CanvasLayer, layer 70)  → Control root (theme) + OSD
├─ ModalLayer (CanvasLayer, layer 80) → inventário, inspeção, documento, mapa, pausa
└─ FadeLayer (CanvasLayer, layer 100) → transições
```

- `CanvasLayer` **não tem `theme`**: aplicar o `Theme` no `Control` raiz de cada camada.
- O HUD fica **acima** do VHS; o OSD não deve ser afetado pelo shader de scanline (ou recebe só uma fração via shader separado).
- `Control` full-rect com `mouse_filter = MOUSE_FILTER_IGNORE` em HUD; painéis modais com `STOP`.
- Containers obrigatórios: `MarginContainer` (safe area 5% = 96/64 px) → `VBoxContainer`/`HBoxContainer`/`GridContainer`. Nada de `position = Vector2(...)` para layout principal (a v1 da UI do projeto já sofria disso — ver `UI-ART-DIRECTION.md` §0).

### 9.2 Tema e OSD

- Um `Theme` em `ui/theme/archive_theme.tres` com variações: `OsdDisplay`, `OsdMono`, `OsdSmall`, `OsdInvert`, `VcrMenuRow`, `VcrMenuRowSelected`, `PaperLabel`, `DocTitle`, `DocBody`, `HudDim`.
- Fontes: `Cinzel.ttf`, `CormorantGaramond.ttf` (+Italic), `IBMPlexMono-Regular/Medium.ttf`, `SpecialElite-Regular.ttf`, `Oswald.ttf` — já estão em `assets/fonts/`. Após adicionar fontes/`class_name`, rodar `godot --headless --editor --quit` uma vez.
- **Contorno de OSD**: `Label` com `theme_override_colors/font_outline_color = Color(0,0,0,1)`, `theme_override_constants/outline_size = 8` (1080p) e `theme_override_colors/font_shadow_color` com offset (2,2). Em `LabelSettings`/`RichTextLabel`, equivalentes.
- **Seleção invertida**: `StyleBoxFlat` opaco `#EDE9DA`, `content_margin_left/right`, `font_color` escuro na variação `Selected`; nunca `StyleBoxEmpty` como único foco.
- **9-slice**: janelas do desktop e painéis metálicos via `StyleBoxTexture` (`texture_margin_*`) ou `NinePatchRect`; fontes de arte em `assets/ui/` (o conceito usa CSS; a implementação deve gerar PNGs 9-slice a partir do mesmo desenho ou desenhar em `_draw()`).
- **Etiquetas físicas**: `PanelContainer` com `StyleBoxTexture` de papel + `Label` Special Elite; o texto é vivo (nunca cozido no PNG), exceto rótulos fixos de cenário.

### 9.3 Shaders e pós-processamento

- **VHS overlay:** `ColorRect` full-rect com shader `canvas_item` lendo `hint_screen_texture` (Godot 4) — requer `BackBufferCopy` ou o próprio `ColorRect` marcado para copiar a tela; aplicar: chroma shift (2–4 px), *color-under* (borrar croma), scanlines (seno/largura 1–2 px), grão procedural, *tracking band* com deslocamento horizontal, *head-switching noise* na base (faixa de 20–28 px com ruído), dropouts ocasionais, vinheta e *warm shift*.[^34][^35][^36][^37][^38]
- **Ordem no frame:** cena → VHS (60) → HUD (70) → modais (80). O shader VHS pode ser aplicado só à footage (recomendado) com um segundo passe mais leve para textos OSD; nunca aplicar chroma pesado em `Label` de leitura.
- **CRT do laptop:** `SubViewport` 1280×960 (4:3) com o desktop renderizado; shader `crt.gdshader` no monitor 3D (curvatura, scanlines, phosphor, glare); na falta do monitor 3D, fallback 2D com moldura de bezel.
- **Referências de shader:** *VHS and CRT monitor effect* e *VHS CRT Broadcast* (Godot Shaders).[^37][^38] O `VHS` atual do projeto já usa `hint_screen_texture`; adicionar os termos novos (head-switch, chroma) sem multiplicar passes.
- **Performance:** shader único, sem `BackBufferCopy` por elemento; ruído procedural via hash no shader (não textura de 1080p animada); `SubViewport` do preview só atualiza quando visível (`update_mode = UPDATE_WHEN_VISIBLE`).

### 9.4 Interação e foco

- Foco inicial: primeiro item selecionado + `grab_focus()`; `focus_neighbor_*` explícitos na grade (2D) e nos menus.
- `focus_behavior_recursive = FOCUS_BEHAVIOR_DISABLED` e `mouse_behavior_recursive = MOUSE_BEHAVIOR_DISABLED` na tela abaixo de um modal (Godot 4.5+; 4.7).
- Pausa: `get_tree().paused = true`, overlay e root de input com `process_mode = PROCESS_MODE_ALWAYS`; capturar `Esc` em `_input` e chamar `get_viewport().set_input_as_handled()`.
- Input no gameplay: `_unhandled_input`; UI em `_gui_input`/`_input` com `accept_event()`.
- Drag & drop: `_get_drag_data` no cartão, `_can_drop_data`/`_drop_data` no `Interactable` sob a mira; fantasma com `set_drag_preview`.
- **i18n:** todos os textos em `tr()`; chaves novas para `BIBLIOTECA DE FITAS`, `MEMÓRIA — ITEM GRAVADO`, `COMBINAÇÃO INVÁLIDA`, `CARTEIRA CHEIA`, `NENHUM REGISTRO`, etc. Layout com folga para alemão/inglês (+30%) e para escala 200%.

### 9.5 Testes

- Layout em `SubViewport` 1280×720, 1920×1080 e 2560×1080: todo `Control` visível dentro do viewport; nada cortado; foco nunca nulo ao abrir.
- Testes de input com `InputEventKey` usando `keycode` **e** `physical_keycode`; não usar automação de teclado do SO.
- Teste de inventário: abrir, navegar, selecionar, combinar, descartar (segurar), arrastar para alvo, fechar; verificar que o foco volta ao abridor.
- Teste de pausa: `paused == true` após `Esc`, overlay visível, segundo `Esc` retoma; mundo não se move durante pausa.
- Capturas reais no engine a 1920×1080 para comparar com estes conceitos; não declarar "UI pronta" sem captura e sem foco testado.
- Compatibilidade: o padrão do projeto é `window/stretch/mode="canvas_items"` + `aspect="expand"`; safe area de 5% para TV.

---

## 10. Acessibilidade

- **Tamanho:** corpo ≥ 18–20 px a 1080p (conceitos usam 21–25 px em texto de leitura; OSD de dados 16–24 px; nenhum texto essencial < 16 px). Escala de UI 80–200% via `content_scale_factor`/configurações — não redimensionar labels individualmente. (Xbox 101: 18 px em PC, 26 px em console/TV; escala até 200%.)[^39]
- **Contraste:** texto de OSD sempre com contorno preto + sombra; sobre papel, tinta escura `#1B1712`; sobre cena clara, backplate preto. Alvo 4.5:1 para texto e 3:1 para elementos grandes (Xbox 102; Game Accessibility Guidelines).[^40][^41]
- **Cor não é o único sinal:** `REC` = ponto vermelho + palavra + pisca; `NOVO` = selo com texto; trancada = círculo + legenda; item selecionado = bloco invertido + `▶` + borda; erro = vermelho + texto + shake.
- **Legendas:** sempre disponíveis; caixa preta; 2 linhas; tamanho ajustável; sem colisão com prompt (legenda acima do prompt). Falas do "Ele" e do "Você serviu um bom trabalho." sempre legendadas.
- **Fotossensibilidade:** nenhum flicker > 3 Hz; opção `Reduzir artefatos` desliga jitter/pisca/ruído animado; opção `Reduzir VHS` baixa intensidade de chroma/scanline; manter contraste.
- **Motora:** remapeamento completo (teclado/gamepad); alternativas sem arrastar (usar por menu); hold de descarte ajustável ou modo "toggle"; alvos ≥ 44 px (na grade 193×108 px).
- **Cognitiva:** uma ação dominante por tela; prompts persistentes no rodapé; nomes de item completos (não só ícones); estados vazios explicam o que fazer.
- **Configurações fora da diegese:** volume, sensibilidade, escala de UI, legendas, VHS, fotossensibilidade e remap ficam em `OPÇÕES` convencional (não esconder atrás de uma fita). O visual pode ser temático, mas os controles precisam ser reconhecíveis (sliders, toggles, valores).
- **Leitura assistida:** a transcrição do documento existe justamente para quem não consegue ler a caligrafia/papel; a fala da etiqueta (`E`) tem texto.

---

## 11. Riscos e anti-padrões

| Anti-padrão | Por que evitar |
|---|---|
| **"Teal minimal" / skin de landing page** | Foi a rejeição do usuário; texto flutuante + acento decorativo não parece fita |
| **Excesso de filtro** (glitch em tudo, chroma pesado, texto tremendo) | Vira "filtro do Instagram"; VHS real é suave e sujo. OSD deve permanecer nítido |
| **Texto pequeno "porque é VHS"** | Ilegível não é atmosfera; usar ≥ 16 px e contraste |
| **Misturar eras** (HD + contador de VCR + timecode de cinema + fonte moderna) | Escolher o dialeto por superfície; a ficção T.U.R. já justifica `SP` + `HD` no HUD, mas não no VCR |
| **Misturar línguas** (`END OF TAPE` é ícone; o resto em PT-BR) | Manter só os OSDs consagrados em inglês (`REC`, `PLAY`, `PAUSE`, `STOP`, `SP`, `TRACKING`, `END OF TAPE`); todo o resto em PT-BR |
| **Cozinhar texto dinâmico na imagem** | Nomes, contadores, itens selecionados, hora e legenda são `Label`/`AtlasTexture` vivos |
| **Dashboard / cards arredondados / sombra de SaaS** | Não são UI de fita; bordas retas, blocos opacos, texto-mode |
| **Esconder configurações/acessibilidade na diegese** | Configurações convencionais; diegese fica para HUD, terminal e documentos |
| **Confiar em cor** | Sempre texto + forma |
| **Blink rápido / ruído animado agressivo** | Risco de fotossensibilidade e cansaço; limitar a 1 Hz e oferecer redução |
| **VHS de 16:9 "como se fosse 4:3"** | Declarar que é um recorte/transfer 16:9 de material 4:3; não fingir que VHS doméstico era widescreen |
| **Inventário que só muda de pele** | As mecânicas (combinar, arrastar, examinar, descartar, estados, acesso rápido) precisam existir de verdade; senão é um card de site |
| **Resposta de puzzle na UI** | O teclado nunca mostra a senha; dica vive no mundo/documento |

---

## 12. Backlog sugerido (fases)

| Fase | Entrega | Critério de aceite |
|---|---|---|
| **F0 — Tokens e tema OSD** | `ArchiveTokens` + `Theme` (`OsdDisplay`, `OsdMono`, `OsdInvert`, `VcrRow`, `PaperLabel`), fontes Oswald/Plex/Special Elite | `--headless --editor --quit` sem erro; `theme.get_font` imprime as fontes certas; contraste medido |
| **F1 — Kit VHS/OSD** | Shader VHS v2 (chroma, scanlines, tracking, head-switch, dropouts), textura/fonte de OSD, 9-slice de papel/etiqueta, ícones OSD (1-bit) | Screenshot em 1920×1080 com footage real; OSD nítido; artefatos desligáveis |
| **F2 — Título (01)** | Cena Title com footage + OSD + menu VCR invertido + etiqueta + confirmações | Navegável por teclado/gamepad; estados; foco visível; 1280/1920/2560 sem corte |
| **F3 — HUD (02)** | OSD viewfinder completo, notificação de item, legenda, prompt, objetivo/sala transitórios, bateria em `_draw` | HUD não cobre o centro; legenda não colide com prompt; REC pisca a ~1 Hz |
| **F4 — Inventário (03) + Inspeção (04)** | Biblioteca de Fitas, abas, grade, acesso rápido, monitor/SubViewport, ações, combinar, descartar, drag-to-world, exame 3D | Todas as interações funcionam por mouse/teclado/gamepad; estados testados; itens reais do jogo |
| **F5 — Documentos e mapa (05, 07)** | Leitura com papel+transcrição+typewriter+scroll; mapa `_draw()` a partir do layout e `ROOM_FLOORS` | Texto nunca cortado; scroll só quando excede; mapa sem rota/entidade; 15 folhas |
| **F6 — Pausa, desktop, teclado, fim de fita (06, 08, 09, 10)** | Pausa VCR com fita; desktop modo texto dentro do SubViewport; teclado com lockout; END OF TAPE | `paused` correto; foco/trap; teclado nunca mostra a resposta; 3 tentativas/30–60 s |
| **F7 — Acessibilidade e QA** | Escala 200%, alto contraste, reduzir artefatos, remap, legendas, testes 3 resoluções, capturas no engine | Checklist §10 e §9.5 completo; `BUILD_REPORT.md` honesto |

---

## 13. Conceitos visuais entregues

**Todos são CONCEITOS em HTML/CSS/SVG renderizados em 1920×1080 — não UI implementada nem capturas do jogo.** Fontes em `docs/gui-conceito-html/` (abrir com `file://` em navegador Chromium; fontes em `../../assets/fonts/`; fundos em `bg/`). Arte SVG em `art/` (`key.svg`, `vhs.svg`, ícones, cursores). Fundos VHS gerados por `make_bg2.py` a partir de capturas reais do projeto (`shots_final_corr`, `shots_ch1_office`, `shots_v33_office`, `shots_v33_archive`, `shots_ch1_cam`).

| Arquivo (PNG 1920×1080) | Tela | Legenda |
|---|---|---|
| `01-menu-principal.png` | Fita rodando | `DREAMMAZE` em OSD; faixa invertida `FITA 01 — CARLITO PASCOAL`; menu VCR (`NOVO JOGO` selecionado); OSD `PLAY SP`, data/hora, contador; etiqueta manuscrita `C. PASCOAL` |
| `02-hud-exploracao.png` | Viewfinder | `● REC`, `SP 00:14:32:07`, bateria 60%, zoom `W—T`, `HD AUTO F2.4`, data/hora; sala `ESCRITÓRIO`; cartão `MEMÓRIA — ITEM GRAVADO` com a chave; legenda `"Você serviu um bom trabalho."`; prompt `[E] EXAMINAR` |
| `03-inventario-grade.png` | Biblioteca de Fitas (índice do VCR) | Teclas `F1 ITENS / F2 ESCRITOS E PISTAS / F3 MEMÓRIAS`; índice com 13 provas e timecode; linha selecionada em bloco invertido; `NOVO` à direita; `MARCADORES 1–4`; etiquetas físicas `FITA 01/02/03`; monitor `❚❚ PAUSE SP` com a `CHAVE DO ARMÁRIO`; ações `USAR / COMBINAR / EXAMINAR / DESCARTAR` em OSD puro |
| `04-inspecao-item.png` | Close de fita | Chave ampliada com chroma; brackets; `TRACKING`; `DIGITAL ZOOM 2.0×` mostrando `TUR 0313`; etiqueta de papel `CHAVE DO ARMÁRIO`; prompts |
| `05-leitura-documento.png` | Scan de VHS | Papel `AO PRÓXIMO GUIA` (5 parágrafos, assinatura, carimbo) + `TRANSCRIÇÃO // LEITURA ASSISTIDA` com o mesmo texto; OSD `PAUSE SP`; prompts |
| `06-pausa.png` | `PAUSE ❚❚` | `PAUSE SP 0:42:17 STILL`; painel `MENU DA FITA`; fita VHS física `FITA 01 — CARLITO PASCOAL`; `TRACKING` |
| `07-mapa.png` | Captura + OSD | `PLANTA DO 4º ANDAR` em papel fotocopiado; 11 espaços; trancadas nas portas; `VOCÊ`; legenda; `PAUSE SP`; `O MAPA NÃO MOSTRA ONDE ELE ESTÁ` |
| `08-desktop-kali-os.png` | Gravação de tela | Desktop `KALI-OS` modo texto; janela `FITAS — KALI:/TUR/ARQUIVO01` com FITA_01/02/03; `LEIA-ME.TXT`; taskbar; overlay `● REC SP`, `TELA: KALI-OS 00:13:07:22` |
| `09-teclado-cadeado.png` | Close + OSD | Painel metálico `GAVETA 03` com display LED `03— —`, teclado 3×4 (3 em foco), etiqueta `GAVETA 03`; instruções OSD; `2/3 TENTATIVAS` |
| `10-end-of-tape.png` | Extra | Tela azul de VCR `END OF TAPE`; `STOP SP`; `REBOBINAR / EJETAR / SAIR`; ruído irregular; timecode/data |
| `contact-sheet.png` | Contact sheet | 10 miniaturas (4+4+2 centralizado), título, nota "NÃO IMPLEMENTADO" e paleta |

**Arquivado (v1):** `docs/img/gui-conceito-v1-generico/*.png` (9 telas) e `docs/gui-conceito-html-v1-generico/` (fontes + CSS + script).

**Como regenerar:** abrir cada HTML em Chromium a 1920×1080 (ou usar `browser_exec` com `Emulation.setDeviceMetricsOverride` e `capture_screenshot`); `make_bg2.py` regenera os fundos VHS a partir das capturas; os SVGs em `art/` foram gerados por `build_art.py` (arquivado em `docs/gui-conceito-html-v1-generico/`).

---

## 14. Fontes verificadas (acesso 18/12/2026)

> ✔ = página aberta e lida via extração; ◦ = resultado de índice de busca (URL conferida na SERP; Reddit bloqueia leitura direta). Todas as URLs foram pesquisadas e não foram inventadas.

**Bases de UI**
1. ✔ Game UI Database — https://www.gameuidatabase.com/
2. ✔ Game UI Database — The Outlast Trials — https://www.gameuidatabase.com/gameData.php?id=1937
3. ◦ Game UI Database — Resident Evil 7 — https://www.gameuidatabase.com/gameData.php?id=395
4. ◦ Game UI Database — Resident Evil 2 (2019) — https://www.gameuidatabase.com/gameData.php?id=87
5. ◦ Game UI Database — Alien: Isolation — https://www.gameuidatabase.com/gameData.php?id=381
6. ◦ Game UI Database — Silent Hill 2 (2024) — https://www.gameuidatabase.com/gameData.php?id=1989
7. ✔ Interface In Game — https://interfaceingame.com/ ; horror — https://interfaceingame.com/games/?themes=horror ; Resident Evil 2 — https://interfaceingame.com/games/resident-evil-2/

**Jogos e análise**
8. ✔ Outlast Wiki — Camcorder — https://outlast.fandom.com/wiki/Camcorder
9. ✔ PC Gamer — "Silent Hill 2 devs explain why you won't need to use UI in the remake" — https://www.pcgamer.com/games/horror/the-silent-hill-2-devs-explain-why-you-wont-need-to-use-ui-in-the-remake-instead-james-will-just-glare-at-things-devilishly/
10. ◦ Giant Bomb — "Markers I: A Deep Dive Into Dead Space's UI" — https://giantbomb.com/users/3929/articles/markers-i-a-deep-dive-into-dead-spaces-ui
11. ✔ Game Developer — "Video: Designing Dead Space's immersive user interface" — https://www.gamedeveloper.com/design/video-designing-i-dead-space-i-s-immersive-user-interface
12. ✔ Game Developer — "Diegesis and designing for immersion" — https://www.gamedeveloper.com/design/diegesis-and-designing-for-immersion
13. ✔ Game Developer — "Designing the bleak genius of Papers, Please" — https://www.gamedeveloper.com/design/designing-the-bleak-genius-of-i-papers-please-i-
14. ◦ Game Developer — "Backrooms, liminal spaces, and the subliminal menace of loneliness in indie horror games" — https://www.gamedeveloper.com/design/backrooms-liminal-spaces-and-the-subliminal-menace-of-loneliness-in-indie-horror-games
15. ◦ GDC Vault — "MORTIS 101: FAITH's Horror Design Toolkit" — https://www.gdcvault.com/play/1027195/
16. ◦ GDC Vault — "The Art of FAITH: Horror at 192x160 Pixels" — https://gdcvault.com/play/1026045/The-Art-of-FAITH-Horror
17. ✔ VICE — "VHS, Resident Evil, and the Found Footage Tradition" — https://www.vice.com/en/article/vhs-resident-evil-and-the-found-footage-tradition/
18. ✔ Wikipedia — Found footage film — https://en.wikipedia.org/wiki/Found_footage_film
19. ✔ Wikipedia — Analog horror — https://en.wikipedia.org/wiki/Analog_horror
20. ✔ Wikipedia — The Backrooms (Found Footage) — https://en.wikipedia.org/wiki/The_Backrooms_(Found_Footage)
21. ✔ Wikipedia — Rec (film) — https://en.wikipedia.org/wiki/Rec_(film)
22. ✔ Wikipedia — The Blair Witch Project — https://en.wikipedia.org/wiki/The_Blair_Witch_Project
23. ✔ Wikipedia — Marble Hornets — https://en.wikipedia.org/wiki/Marble_Hornets

**OSD de camcorder/VCR e artefatos**
24. ✔ Sony Handycam User Guide — Screen indicators — https://helpguide.sony.net/gbmig/44475101/v1/gb/contents/02/02/02/02.html
25. ✔ Sony Handycam User Guide — Screen indicators during recording — https://helpguide.sony.net/gbmig/44528931/v1/gb/contents/04/01/03/03.html
26. ✔ STUDIO·ITY — "The VHS Aesthetic, Explained" — https://studio-ity.com/glitch/vhs-aesthetic/
27. ✔ Kott — "The VHS Glitch Effect, Reverse-Engineered With Real Tape Artifacts" — https://kott.io/journal/vhs-glitch-effect-real-tape-artifacts
28. ✔ Toolboxday — "The VHS Camcorder Look: What Creates It and How to Film It" — https://toolboxday.com/en/apps/vhs-camcorder-look/
29. ✔ Envato — "Analog horror aesthetic: how to create VHS-inspired horror" — https://elements.envato.com/learn/analog-horror-aesthetic
30. ◦ Know Your Meme — Analog Horror — https://knowyourmeme.com/memes/cultures/analog-horror
31. ✔ itch.io — VHS UI — Camcorder, VCR, CCTV & TV OSD Kit (heyheythere) — https://heyheythere.itch.io/vhs-ui
32. ◦ itch.io — VHS UI Pack (7-WaysStudio) — https://7-waysstudio.itch.io/vhs-ui-pack-150-ui-elements
33. ◦ itch.io — Retro Horror UI & VHS Pack (emerzon) — https://emerzon.itch.io/retro-horror-ui-vhs-pack

**Godot e acessibilidade**
34. ✔ Godot Docs — Control — https://docs.godotengine.org/en/stable/classes/class_control.html
35. ✔ Godot Docs — StyleBoxTexture — https://docs.godotengine.org/en/stable/classes/class_styleboxtexture.html
36. ✔ Godot Docs — BackBufferCopy — https://docs.godotengine.org/en/stable/classes/class_backbuffercopy.html
37. ✔ Godot Docs — Screen-reading shaders — https://docs.godotengine.org/en/stable/tutorials/shaders/screen-reading_shaders.html
38. ✔ Godot Docs — Using Viewports — https://docs.godotengine.org/en/stable/tutorials/rendering/viewports.html
39. ✔ Godot Shaders — VHS CRT Broadcast — https://godotshaders.com/shader/vhs-crt-broadcast/
40. ◦ Godot Shaders — VHS and CRT monitor effect — https://godotshaders.com/shader/vhs-and-crt-monitor-effect/
41. ✔ Xbox Accessibility Guideline 101 — https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/101
42. ✔ Xbox Accessibility Guideline 102 — https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/102
43. ✔ Game Accessibility Guidelines — Basic — https://gameaccessibilityguidelines.com/basic/

**Reddit (permalinks via índice de busca; ◦)**
44. r/Games — "What games do 'interface horror' right…" — https://www.reddit.com/r/Games/comments/ay2he7/what_games_do_interface_horror_right_or_otherwise/
45. r/analoghorror — "How does this VHS effect look like?" — https://www.reddit.com/r/analoghorror/comments/1bo8uk7/how_does_this_vhs_effect_look_like/
46. r/analoghorror — "2nd attempt at analog horror" — https://www.reddit.com/r/analoghorror/comments/154pipc/2nd_attempt_at_analog_horror/
47. r/godot — "CRT, VHS and PSX post-processing for Godot 4 … VHS on-screen display" — https://www.reddit.com/r/godot/comments/1xg2ssv/crt_vhs_and_psx_postprocessing_for_godot_4_with/
48. r/godot — "Found footage style test in godot" — https://www.reddit.com/r/godot/comments/1vo784n/found_footage_style_test_in_godot/
49. r/godot — "Does the found footage VHS aesthetics work?" — https://www.reddit.com/r/godot/comments/1h6lscs/does_the_found_footage_vhs_aesthetics_work/
50. r/foundfootage — "What are some good camcorders people use for making found footage movies?" — https://www.reddit.com/r/foundfootage/comments/1sji22t/what_are_some_good_camcorders_people_use_for/
51. r/IndieDev — "Been working on my horror game's inventory UI…" — https://www.reddit.com/r/IndieDev/comments/1tzq6st/been_working_on_my_horror_games_inventory_ui_does/
52. r/HorrorGames — "Which horror game has the best UI?" — https://www.reddit.com/r/HorrorGames/comments/1s4ziyv/which_horror_game_has_the_best_ui/
53. r/survivalhorror — "What makes an inventory system appropriate for a horror game?" — https://www.reddit.com/r/survivalhorror/comments/1q0auan/what_makes_an_inventory_system_appropriate_for_an/
54. r/PhasmophobiaGame — "Journal UI Design Concept [WIP]" — https://www.reddit.com/r/PhasmophobiaGame/comments/jhnaei/journal_ui_design_concept_wip/
55. r/residentevil — "Your favorite type of inventory menu screen?" — https://www.reddit.com/r/residentevil/comments/1hwtlb0/your_favorite_type_of_inventory_menu_screen/

**Outros jogos citados**
56. ✔ TechRadar — "Signalis turns a divisive survival horror trope into its best feature" — https://www.techradar.com/features/signalis-turns-a-divisive-survival-horror-trope-into-its-best-feature
57. ✔ SuperJUMP — "Minimalism in Mouthwashing" — https://www.superjumpmagazine.com/minimalism-in-mouthwashing/
58. ◦ Capcom — Resident Evil 4 Official Web Manual (Attaché Case) — https://game.capcom.com/manual/re4/en/ps5/page/15/7
59. ◦ Papers, Please Wiki — Inspection mode — https://papersplease.fandom.com/wiki/Inspection_mode

**Internos do projeto (lidos):** `docs/UI-ART-DIRECTION.md`, `docs/PROMPT-GUI-HUD-v3.md`, `docs/GUI-REFERENCES.md`, `scripts/asfitas/inventory_ui.gd` (nomes/descrições de itens), `scripts/asfitas/map_ui.gd` (teclas do mapa), `scripts/asfitas/lock_ui.gd` (teclado), `docs/MECANICAS-v2.md`.

---

## 15. Perguntas abertas para o autor antes de implementar

1. **Hospedagem da UI:** manter inventário/leitura/mapa como `CanvasLayer` 2D (como hoje) ou migrar o inventário para o `SubViewport` do laptop (todo o menu dentro do desktop)? O conceito 03 funciona nos dois; a segunda opção é mais diegética, a primeira é mais legível.
2. **Acesso rápido 1–4:** `CÂMERA / PLANTA / FITA 01 / último item` é o que você quer, ou prefere atalhos de mão (lanterna? câmera?)?
3. **Combinações:** quais pares existem de fato (ex.: `CABO` + `PAINEL`, `FUSÍVEL` + `PAINEL`, `CHAVE` + `ARMÁRIO`)? A UI está pronta para receber a tabela; o script de inventário não foi alterado.
4. **Nome do inventário na tela:** `BIBLIOTECA DE FITAS` (conceito) ou `CARTEIRA` (canon)? O conceito usa o primeiro como título e "Carteira de papéis" como subtítulo; é fácil inverter.
5. **Capacidade:** 16 itens na grade + 4 atalhos ou 20 itens na grade (4×5)? O layout suporta ambos; 16+4 é o desenhado.
6. **Mapa:** confirmar que a planta do 4º andar deve ser esquemática (não derivada da geometria 3D) e que o `VOCÊ` fica na sala atual; e se as 15 folhas continuam como páginas por piso.
7. **OSD híbrido `HD` + `SP`:** aceitar como "dialeto T.U.R." ou padronizar `HD` fora do VCR (pausa/leitura) e `SP` fora do HUD digital?
8. **Texto do documento 014:** o texto `AO PRÓXIMO GUIA` é [PROPOSTA] de lore; validar com o roteiro antes de entrar no jogo.
9. **Arte final:** estes conceitos usam capturas reais do projeto + SVG/CSS. Para produção, quer render 3D do `ele.glb`, capturas novas em 1920×1080 e/ou paint-over? O pipeline `make_bg2.py` aceita qualquer captura.
10. **Fita física da pausa:** manter o cassete 3D/2D à direita ou deixar a tela só com o frame pausado?
