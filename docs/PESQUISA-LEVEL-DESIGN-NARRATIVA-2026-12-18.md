# Pesquisa — Level Design + Narrativa para DreamMaze

Data: 2026-12-18/19 · Escopo: horror FPS found footage, hub-elevador → labirinto gerado por andar → 1 sala/andar, perseguidor "o Ele".
Regra de citação: só aparecem fontes **abertas e lidas** nesta pesquisa (ver §7). Falhas de acesso registradas no fim.

---

## 1. Resumo

O problema "o jogador vai de sala em sala porque sim" tem uma causa estrutural: hoje cada andar é **um nó isolado numa corrente linear** (elevador → labirinto → sala → elevador). Não existe *pergunta* aberta que puxe o jogador nem *dependência* entre andares. A literatura converge em três consertos:

1. **Transformar a corrente em grafo de chave-fechadura com dependências cruzadas** (Boss Keys / Boris the Brave / Dormans): a sala do andar N guarda a chave (objeto, informação ou estado) que abre algo no andar M — inclusive *para trás*. Volta-se a andares antigos com um motivo novo (backtracking com propósito, estilo mansão de Resident Evil).
2. **Dar uma meta narrativa sempre visível** (Thomas Grip, "4 Layers"): o jogador não faz coisas "para a história andar", faz coisas *por causa* da história. Cada sala precisa responder uma pergunta e abrir uma nova ("questions as hooks", lacuna de informação).
3. **Usar o Ele como diretor de ritmo** (AI Director de L4D, menace gauge de Alien: Isolation): o perseguidor não é só ameaça, é o metrônomo de tensão/alívio que torna as salas (e o elevador) lugares de respiro e o labirinto um lugar de pressão.

Recomendação estrutural: **hub (elevador) + andares como "ciclos curtos" (Unexplored) + 3–4 travas de longo alcance que atravessam andares**, mais uma meta-pergunta central ("quem é Carlito/o que aconteceu neste prédio/o que o Ele quer") respondida em fragmentos que o jogador *monta*, não lê.

---

## 2. Princípios acionáveis (30)

| # | Princípio | Fonte | Como aplicar no DreamMaze |
|---|---|---|---|
| 1 | Trava/chave é abstrato: item, habilidade, informação, estado do mundo. | [20] | Nem toda trava é chave física: uma senha (informação), luz ligada na Casa de Máquinas (estado), a fita da câmera gravada (item) abrem coisas em outros andares. |
| 2 | Analise níveis como grafo de chaves e portas; linearidade escondida é aceitável, mas o jogador precisa *ver* a trava antes da chave. | [3][20] | Mostrar a porta trancada/botão apagado do elevador **antes** do jogador achar o que a abre. A trava vira pergunta. |
| 3 | Separe *missão* (ordem lógica de tarefas) de *espaço* (geometria); gere a missão primeiro e depois o espaço. | [2] | Gerar por andar primeiro o grafo de missão (ex.: "pegar fusível → ligar luz → abrir sala"), depois esculpir o labirinto em volta. |
| 4 | Ciclos > árvores: um ciclo com trava de um lado e chave do outro gera a sensação de nível "projetado". | [19][28] | Cada labirinto gerado como 1–2 ciclos: entrada → caminho A (trancado) / caminho B (chave) → volta por A. O caminho de volta encurta. |
| 5 | Ciclos dão rota de fuga; dead-ends com perseguidor viram armadilha frustrante. | [19][12] | Nunca colocar a chave num beco sem saída longo se o Ele está ativo; prefira loops para dar "jogo de gato e rato". |
| 6 | Backtracking bom = a volta mostra algo novo; ruim = 6 salas vazias. | [12] | Ao voltar a um andar antigo, mudar algo: luz diferente, objetos mexidos, rastro do Ele, nova fita. |
| 7 | Atalhos de mão única: ganhe o atalho pelo caminho longo. | [12][34] | Porta que só abre "do lado de dentro" da sala → atalho direto ao elevador; escada de serviço entre andares que se destrava. |
| 8 | Save rooms definem o quanto o jogador arrisca — posicione antes do desafio. | [12][15] | Elevador = safe room (música própria, som abafado, salvar). Salas temáticas = semi-seguras, nunca 100%. |
| 9 | Safe rooms acumulam funções: descanso, progressão, hub, narrativa. | [15] | No elevador: quadro de andares que acende conforme progresso, gravador para revisar fitas, mudanças sutis a cada visita (narrativa). |
| 10 | Mansão RE: um prédio coerente, cheio de trancas temáticas e mecanismos, desenhado como armadilha. | [8] | Justificar diegeticamente: o prédio é um "projeto" (instituição/sonho) com lógica própria — chaves com símbolos dos andares (cruz da Capela, engrenagem das Máquinas). |
| 11 | Arquitetura institucional desajustada como antagonista; mais portas trancadas que abertas cria desorientação significativa. | [7] | Use portas trancadas como *texto* (placas, nomes de pacientes, números) — mas cada uma que importa deve ter destino; as falsas, com som/indício de que algo há atrás. |
| 12 | Narrativa ambiental = o jogador *puxa* informação interpretando o espaço ("What happened here?"). | [22][4][5] | Cada sala conta UM acontecimento por arranjo de objetos (cadeira virada + marcas + fita) em vez de nota explicativa. |
| 13 | Ambiente conta história por camadas: worldbuilding + layout + detalhe. | [5][25] | Corredor/Escritório estabelecem regra do mundo; Enfermaria/Capela mostram consequência; Crisálida revela. |
| 14 | Lugar → desejo: "leve-me a um lugar aonde nunca iria". Sequência de espaços como roteiro de parque temático. | [4] | Cada sala precisa de um *visual hook* visível de longe (luz vermelha da Capela pelo vidro do elevador, vapor das Máquinas). |
| 15 | Meta narrativa sempre presente: fazer coisas *por causa* da história, não para destravá-la. | [35] | Objetivo diegético único: ex. "achar as N fitas do Carlito para remontar a gravação da noite X". Cada sala = uma fita/frame. |
| 16 | Camada de "modelagem mental": o jogador deve imaginar o que está acontecendo, não só executar. | [35][10] | Deixe lacunas: gravação corta antes do evento; o jogador infere. |
| 17 | Horror é sobre a *experiência*, não a atividade; truques padrão de indústria podem quebrar o medo. | [10] | Evite marcadores HUD de objetivo; use som e luz como guia. |
| 18 | Progressão por conhecimento (Outer Wilds): o mundo não gira em torno do jogador; a chave é saber. | [6] | Travas de informação: o número da sala do Arquivo está escrito no prontuário da Enfermaria. Jogador que sabe pode pular etapas. |
| 19 | Dedução real (Obra Dinn): observação + cruzar pistas entre cenas; validação em lote evita chute. | [11] | Puzzle-meta "quem é quem" das fitas: identificar pessoas nas gravações por detalhes cruzados entre andares. |
| 20 | Puzzle = divertido + resposta certa; proibir força bruta; o "aha" mora entre as duas promessas. | [17][30] | Teclados/combinações sempre com pista em outro lugar; limitar tentativas via ameaça (barulho chama o Ele), não por bloqueio arbitrário. |
| 21 | Pista antes do cadeado é preferível; mundo com história gera puzzles coerentes. | [32][17] | Plantar a pista no andar anterior, antes de mostrar o cadeado → quando ver o cadeado, o jogador lembra ("aha"). |
| 22 | Kishōtenketsu: introduzir, desenvolver, torcer, concluir — um conceito por fase. | [23][38] | Cada andar = 1 conceito (ex.: Arquivo = gavetas que se mexem): apresenta seguro → desenvolve no labirinto → torção com o Ele → conclusão na sala. |
| 23 | Tensão em ondas: build-up, pico, recuperação, build-up mais alto. Lacunas de informação e incerteza constroem tensão. | [14] | Ciclo por andar: elevador (calma) → labirinto (build) → encontro com o Ele (pico) → sala (respiro inquieto) → elevador. |
| 24 | AI Director: estima intensidade emocional do jogador e alterna Build Up / Sustain Peak / Peak Fade / Relax. | [1] | Medidor `stress` (dano, proximidade, tempo visto) → Ele recua por X s após picos; força Relax ao entrar na sala. |
| 25 | Ameaça persistente com "diretor" que sabe onde o jogador está e sistema que mantém a criatura por perto sem trapacear (menace gauge). | [21] | Ele recebe dicas de área (não posição exata); um "gauge" de ameaça acumulada faz ele se afastar para longe depois de muito tempo perto. |
| 26 | Câmera como mecânica-narrativa (Outlast): o found footage justifica luz, visão noturna e escassez. | [27] | Bateria da câmera = recurso de tensão; gravações feitas pelo jogador viram itens-chave (gravar um símbolo para mostrar em outro lugar). |
| 27 | Escolhas ocultas: o jogo pode observar comportamento e mudar o final sem anunciar. | [39] | Contar quantas vezes o jogador olhou fitas, fugiu, voltou ao Quarto → final ou fala do Ele muda. |
| 28 | Subtexto e o não-dito são mais fortes que exposição; o jogador pode ser cúmplice. | [16][37] | O Ele pode ter relação com o protagonista; revele por ausência (foto rasgada, nome riscado). |
| 29 | Conhecimento proibido: uma porta proibida é uma pergunta com borda. | [40] | O andar "Quarto?" visível no painel desde o início, sem acesso — a pergunta central do jogo. |
| 30 | Wayfinding por landmarks em mundo desconhecido; legibilidade visual estrutura o espaço. | [36][13][29] | Labirinto gerado ganha 2–3 landmarks únicos por andar (relógio parado, maca, poça de luz) + cor-assinatura do andar; tipologias (corredor, arena, gargalo) para variar encontros. |
| 31 | Momentos sem "gameplay tradicional" funcionam se olhar já é interação rica; cada vinheta com mecânica própria. | [24] | Cada sala com UMA interação única e temática (confessionário na Capela, carimbar fichas no Arquivo). |
| 32 | Ambientes com pistas fragmentadas e ambíguas sustentam comunidade de teoria (Signalis). | [9][33] | Não fechar toda resposta; deixar 20% para teoria (combina com o ARG do autor). |

---

## 3. Modelos estruturais

### A. Corrente linear (atual) — ❌
`Elevador → A → B → C …` Sem dependências, cada sala é um destino isolado. Causa o "porque sim".

### B. Hub-and-spoke puro — ⚠️
Elevador como hub, andares como raios independentes em qualquer ordem. Dá liberdade mas mantém andares desconectados; motivação vem só de coleta.

### C. Grafo chave-fechadura com travas cruzadas — ✅ (base)
Exemplo de grafo para DreamMaze (C = chave, T = trava):

```
Elevador(hub) ──1 Corredor──► [C: crachá]          (T: painel só tem 1-3)
             ──2 Escritório──► precisa crachá; [C: senha do Arquivo] [pista: nº do leito]
             ──3 Achados────► [C: fusível]  [fita 1]
             ──4 Arquivo────► senha; [C: prontuário → info p/ Enfermaria]
             ──5 Enfermaria─► leito certo (info); [C: chave da Capela]
             ──7 Máquinas───► fusível → liga energia → acende andares 6, 8 no painel
             ──6 Capela─────► chave + energia; [C: fita 2 / símbolo]
             ──8 Quarto?────► só abre com as N fitas assistidas (trava narrativa)
             ──9 Crisálida──► final
```
Note a trava **para trás**: Achados (3) dá o fusível que só serve em Máquinas (7), e Máquinas reabre andares antigos com estado novo → retorno com propósito.

### D. Ciclos (Unexplored) — ✅ (dentro de cada andar)
Cada labirinto gerado = ciclo principal com trava e chave em lados opostos + atalho de mão única de volta ao elevador. Gera sensação de autoria com geração procedural [19][28][2].

### Recomendação
**C (macro) + D (micro) + safe-hub (elevador)**. 3–4 travas de longo alcance (energia, senha, fitas, chave da Capela) bastam; mais que isso vira checklist. Mostrar todas as travas cedo (painel do elevador com botões apagados/riscados) para gerar perguntas.

---

## 4. Storytelling ambiental — técnicas com exemplos

- **Cena de "o que aconteceu aqui"** [22][4]: tableau com causa→efeito legível (Bioshock/Rapture usa ruínas, anúncios e áudio-diários [25]). DreamMaze: Escritório com cadeira arrastada até a janela e fita no chão.
- **Casa que conta uma família** (Gone Home [31], Edith Finch [24]): cada cômodo = membro/vinheta. DreamMaze: cada sala = um "inquilino" do sonho / fase da vida de Carlito.
- **Arquitetura simbólica** (Silent Hill 2 [7]): espaço institucional quebrado espelha a psique. Crisálida como andar que "cresce" organicamente sobre o prédio.
- **Revisita alterada** [12]: mesma sala, estado novo após progresso (luz, objetos mexidos, recado do Ele).
- **Documentos como peças de quebra-cabeça, não exposição** (Obra Dinn [11], Signalis [9][33]): fragmentos que só fazem sentido cruzados.
- **Subtexto/cumplicidade** (Mouthwashing [16][37]): revelar culpa do próprio protagonista pelo que o jogador já fez.
- **Mundo indiferente** (Outer Wilds [6]): eventos acontecendo sem o jogador (o Ele "trabalhando" em salas que você visita depois).
- **Câmera diegética** (Outlast [27]): o próprio ato de gravar produz narrativa; fitas antigas vs. gravação do jogador.

---

## 5. Pacing de horror

- **Ondas, não platô** [14]: medo constante vira dormência. Build → pico → alívio → build maior.
- **Estados do diretor** [1]: Build Up / Sustain Peak / Peak Fade / Relax, guiado por intensidade estimada do jogador.
- **Ameaça persistente mas justa** [21]: diretor dá ao Ele dicas da área; regulador afasta após exposição longa.
- **Safe room como respiro e ritual** [15]: elevador com som próprio; o ápice do horror é *violar* o safe room uma única vez (no ato 3).
- **Kishōtenketsu por andar** [38]: torção no 3º quarto do andar.
- **Experiência > atividade** [10]: medo vem da antecipação; esconder o Ele mais do que mostrar.
- Sugestão de curva macro: andares 1–3 = Ele quase só ouvido; 4–6 = encontros; 7 (Máquinas, energia) = virada; 8 = calma enganosa; 9 = clímax.

---

## 6. Armadilhas

1. Travas sem pergunta prévia (chave antes de ver a porta) → coleta sem sentido [3][20].
2. Becos sem saída com perseguidor → frustração, não medo [12][19].
3. Backtracking vazio [12].
4. Exposição por notas longas em vez de cena [22][35].
5. Puzzles resolvíveis por força bruta ou sem pista ("ler a mente do designer") [17].
6. Ele sempre presente → dormência [14][1]; Ele que trapaceia (sabe sempre onde você está) → sensação de injustiça [21].
7. Labirinto procedural sem landmarks → perder-se vira tédio [36][13].
8. Muitas travas simultâneas → checklist; limite a 3–4 de longo alcance.
9. Safe room violado com frequência → perde valor [15].
10. Fechar todos os mistérios → mata teoria/comunidade [33].

---

## 7. Fontes (todas abertas nesta pesquisa)

1. Mike Booth — The AI Systems of Left 4 Dead (Valve, 2009): https://steamcdn-a.akamaihd.net/apps/valve/2009/ai_systems_of_l4d_mike_booth.pdf
2. Joris Dormans — Adventures in Level Design (missions & spaces): https://www.pcgworkshop.com/archive/dormans2010adventures.pdf
3. Game Developer — Mark Brown Boss Keys / Zelda: https://www.gamedeveloper.com/design/take-a-close-look-at-the-level-design-of-some-exceptional-i-zelda-i-games
4. Don Carson — Environmental Storytelling (theme parks): http://doncarsoncreative.blogspot.com/2004/06/environmental-storytelling-creating.html
5. SBGames — Integrative Review of Storytelling Through the Environment: https://sol.sbc.org.br/index.php/sbgames/article/download/45370/45131
6. Game Developer — Outer Wilds curiosity: https://www.gamedeveloper.com/design/live-die-repeat-how-i-outer-wilds-i-piques-curiosity-in-an-ambivalent-solar-system
7. Kill Screen — The Basement's Basement (Silent Hill 2): https://www.killscreen.com/basements-basement/
8. RE Umbrella — The Spencer Mansion: https://www.residentevilumbrella.com/the-spencer-mansion
9. DiGRA — Posthuman Gaming… Signalis: https://dl.digra.org/index.php/dl/article/download/2630/2623
10. Frictional — 9 Years, 9 Lessons on Horror: https://frictionalgames.com/2019-10-9-years-9-lessons-on-horror/
11. Kokutech — Return of the Obra Dinn design analysis: https://www.kokutech.com/blog/gamedev/design-patterns/unique-mechanics/return-of-the-obra-dinn
12. Metroidvania.org — Backtracking and shortcuts: https://metroidvania.org/guides/backtracking-and-shortcuts
13. Eskidemir & Kubat — Visual structure of fictional space (wayfinding): https://strathprints.strath.ac.uk/80383/1/Eskidemir_Kubat_ISUF_2021_The_visual_structure_of_fictional_space_in_video.pdf
14. Three Flavors — Horror Game Design: Tension, Release and Pacing: https://three-flavors.com/articles/haunted/horror-game-design-tension-and-pacing/
15. PC Gamer — The art of crafting the perfect safe room: https://www.pcgamer.com/the-art-of-crafting-the-perfect-videogame-safe-room/
16. Rhetorics of Rape in Mouthwashing (artigo): https://czasopisma.ltn.lodz.pl/Zagadnienia-Rodzajow-Literackich/article/download/2806/2484/5429
17. gamedesign.gg — Puzzle Game Design: Engineering the Aha: https://gamedesign.gg/articles/puzzle-game-design/
18. arXiv — Self-Determination Theory and HCI Games Research: https://arxiv.org/html/2405.12639v1
19. Boris the Brave — Dungeon Generation in Unexplored: https://www.boristhebrave.com/2021/04/10/dungeon-generation-in-unexplored/
20. Boris the Brave — Lock and Key Dungeons: https://www.boristhebrave.com/2021/02/27/lock-and-key-dungeons/
21. Game Developer — The AI of Alien: Isolation: https://www.gamedeveloper.com/design/the-perfect-organism-the-ai-of-alien-isolation
22. GDC Vault — Smith & Worch, What Happened Here?: https://www.gdcvault.com/play/1012647/What-Happened-Here-Environmental
23. Wikipedia — Kishōtenketsu: https://en.wikipedia.org/wiki/Kish%C5%8Dtenketsu
24. Entrevista Ian Dallas — Edith Finch: https://bounthavy.com/en/interview-with-ian-dallas-on-what-remains-of-edith-finch/
25. Wikipedia — Rapture (BioShock): https://en.wikipedia.org/wiki/Rapture_(BioShock)
26. Podcast — Resident Evil 7 (discussão, fonte fraca): https://podcasts.apple.com/us/podcast/235-resident-evil-7-biohazard-with-baron-jones-lv1-gaming/id1591889877?i=1000797373491
27. Game Developer — How Red Barrels Outlasted Outlast: https://www.gamedeveloper.com/design/horror-in-the-making-how-red-barrels-outlasted-i-outlast-i-
28. Game Developer — Unexplored's cyclic dungeon generation: https://www.gamedeveloper.com/design/unexplored-s-secret-cyclic-dungeon-generation-
29. The Level Design Book — Typology: https://book.leveldesignbook.com/process/layout/typology
30. RPS — 10 anos de GMTK / Mind Over Magnet: https://www.rockpapershotgun.com/how-ten-years-of-game-makers-toolkits-design-analysis-informed-mind-over-magnet
31. GDC Vault — Why Is Gone Home a Game?: https://www.gdcvault.com/play/1021182/Why-Is-Gone-Home-a
32. Entrevista Rand Miller — Myst: https://waytoomany.games/2020/05/21/interview-with-rand-miller-co-creator-of-myst/
33. Pixel Project Radio — Signalis Analysis: https://www.iheart.com/podcast/53-pixel-project-radio-a-video-80684573/episode/remember-our-promise-signalis-analysis-283078214/
34. zero1 — Dark Souls review (atalhos de Lordran): https://zero1.gg/reviews/dark-souls-review
35. Thomas Grip — 4-Layers, A Narrative Design Approach: https://frictionalgames.com/2014-04-4-layers-a-narrative-design-approach/
36. Bidwell et al. — Landmarks to wayfind in gameworld (ACM IE '05): https://dl.acm.org/doi/10.5555/1109180.1109183
37. Skybox Critics — Entrevista Wrong Organ (Mouthwashing): https://skyboxcritics.com/2025/07/14/mouthwashings-genesis-sick-jokes-and-the-thin-line-between-goofy-and-grotesque-an-interview-with-wrong-organ/
38. Eurogamer — Mario levels e kishōtenketsu (Hayashida): https://www.eurogamer.net/how-nintendos-best-mario-levels-were-structured-using-chinese-poetry
39. Prairie Schooner — Hidden choices in Silent Hill 2: https://prairieschooner.unl.edu/digital-schooner/hidden-choices-silent-hill-2/
40. Wonders Workshop — Why forbidden knowledge is so powerful: https://wonders-workshop.com/journal/why-forbidden-knowledge-is-so-powerful/

**Falhas de acesso (não citadas):** gamedeveloper.com artigo "What Happened Here" e artigo L4D Director (HTTP 422); reddit.com/r/gamedesign/search.json (erro de fetch); old.reddit.com (exige login); ludo.mx PDF Dormans (HTTP 441, usado espelho pcgworkshop); bloody-disgusting RE (falhou). Vídeos do GMTK citados via artigos [3][30][38], não assistidos. Fonte [18] (SDT) usada só como base teórica de motivação intrínseca; [26] é discussão informal.

---

## 8. Top 10 ideias para o DreamMaze

1. **Painel do elevador como mapa de perguntas**: todos os andares visíveis desde o início, a maioria apagados/riscados; "Quarto?" sempre aceso mas sem resposta. [29][40][3]
2. **Meta-objetivo diegético único**: remontar a fita da "noite" de Carlito — cada sala dá 1 trecho; a gravação final abre o Quarto. [35][11]
3. **Travas cruzadas entre andares** (fusível do Achados → Máquinas; senha do Escritório → Arquivo; prontuário → leito da Enfermaria). [20][2]
4. **Máquinas como virada**: ligar energia muda andares já visitados (luz, portas novas) → backtracking com propósito. [12][8]
5. **Labirinto gerado em ciclos + atalho de mão única ao elevador**; chaves nunca em beco com o Ele ativo. [19][28][12]
6. **Ele com AI Director**: medidor de stress, estados Build/Peak/Fade/Relax, dicas de área em vez de onipresença. [1][21]
7. **Pista antes do cadeado** sempre no andar anterior; barulho de tentativa errada atrai o Ele (anti-força-bruta). [17][32]
8. **Cada sala = tableau "o que aconteceu aqui" + 1 interação única** temática, sem notas longas. [22][24][4]
9. **Landmarks e cor-assinatura por andar** no labirinto procedural para wayfinding. [36][13]
10. **Câmera como chave**: gravar símbolos/rostos para usar em outros andares; finais mudam por comportamento observado (escolhas ocultas). [27][39]
