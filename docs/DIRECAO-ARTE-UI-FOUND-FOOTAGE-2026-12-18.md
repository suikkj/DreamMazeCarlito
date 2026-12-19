> **DESCARTADO (18/12/2026):** direção found footage substituída pela v3 — ver `docs/DIRECAO-ARTE-UI-v3-EXPEDIENTE.md`. Imagens/HTML desta versão em `docs/_arquivo-gui/v2-found-footage-*`.

# Direção de Arte da Interface — FOUND FOOTAGE (v3)

> **Status:** nova direção canônica de UI para o DreamMaze, pedida pelo usuário em
> 18/12/2026 depois de reprovar o conjunto conceitual anterior como "muito
> vibecoded". **Substitui a linguagem visual da v2** (`UI-ART-DIRECTION.md`) para
> menus, HUD, inventário, inspeção, leitura de documento, pausa, mapa, desktop e
> teclado — a v2 continua valendo só para legibilidade mínima, tokens de papel e
> as regras de foco/teclado/acessibilidade que não conflitem com esta.
>
> **Regra-mãe:** a interface é o **OSD de um dispositivo analógico** (filmadora
> camcorder, videocassete VCR, monitor CRT, ou papel filmado). Se uma tela não
> pode ser explicada por um desses objetos, ela não entra. Nada de "UI de site
> com tema de fita".

Conceitos visuais desta rodada: `docs/img/gui-conceito/` (novos, found footage) —
o conjunto reprovado ficou arquivado em `docs/img/gui-conceito-v1-generico/`.
Pesquisa da rodada anterior: `docs/PESQUISA-GUI-2026-12-18.md` (histórico).
Pesquisa found footage: `docs/PESQUISA-GUI-FOUND-FOOTAGE-2026-12-18.md`.

---

## 0. Por que a v2 soou "vibecoded" (diagnóstico honesto)

| Sintoma no conjunto reprovado | Por que lê como "gerado por IA" |
|---|---|
| Lista flutuante em sans condensada + fundo desfocado | É o template "menu minimalista premium": podia ser de um app de música, portfólio ou streaming; não tem dono nem aparelho |
| Acento teal `#6FD3C0` em tudo (título de item, aba ativa, barra, foco) | Cor de marca genérica de UI moderna; nenhuma relação com fita/camcorder |
| Grade translúcida de slots com cantos suaves, abas, "Quick access" | Padrão de dashboard/SaaS; não se parece com nada que um aparelho dos anos 90/2000 desenharia |
| Fundo "blur + escurecido" em modal | Efeito de iOS/glassmorphism, não de VHS/CRT (que tem ruído, não desfoque gaussiano) |
| Papel e objeto 3D bonitos, mas cercados de UI limpa | O papel parecia um adereço dentro de um app, não algo filmado por uma câmera |
| Zero aparelho, zero estado, zero limitação física | Found footage não é paleta: é **dispositivo + matéria + restrição** (4:3, contador, OSD, data, tracking) |

**A virada:** parar de desenhar "uma UI bonita" e passar a desenhar **o que a
filmadora/VCR escreveria na tela** e **o que a fita faz com a imagem**. O jogo já
se chama *As Fitas*: cada capítulo é uma fita (FITA 01 — CARLITO PASCOAL, FITA 02
— ORIBELA NARCISO, FITA 03 — KALI MINERVA). A UI passa a ser a prova física
disso.

---

## 1. O que é found footage de verdade (pesquisa)

### 1.1 Lições da comunidade (r/analoghorror, r/outlast, artigos)

1. **"Retrô é uma limitação, não um estilo."** A comunidade de analog horror
   repete isso: efeito de fita tem que decorrer do que o aparelho fazia — linhas
   de tracking, head-switching noise, chroma bleed, roll vertical, dropout — e
   não um filtro marrom genérico por cima de tudo.
   ([r/analoghorror — how to start an analog horror game](https://www.reddit.com/r/analoghorror/comments/1ps3u7c/how_to_start_the_development_of_an_analog_horror/),
   [crítica de teaser](https://www.reddit.com/r/analoghorror/comments/1qa1znb/my_teaser_trailer_for_my_analog_horror/))
2. **Cada aparelho tem o seu OSD; não misture.** O usuário do Reddit que
   criticou um teaser apontou: um símbolo de REC de camcorder por cima de um
   filtro de película "não faz sentido". **VHS em reprodução (VCR) não mostra
   REC**; mostra `PLAY ▶`, `PAUSE`, `STOP`, `SP/LP` e o contador. A camcorder
   **gravando** mostra `REC ●`. Não empilhe símbolos de aparelhos diferentes.
   ([thread](https://www.reddit.com/r/analoghorror/comments/1h344vz/does_this_look_like_vhs_how_can_i_make_it_better/),
   [thread](https://www.reddit.com/r/analoghorror/comments/1qa1znb/my_teaser_trailer_for_my_analog_horror/))
3. **O OSD é temporário e "oficial e frio".** Em VCR real, `PLAY` aparece por
   alguns segundos e some; o menu azul é o menu de configuração do
   aparelho. A UI de analog horror deve parecer "oficial, fria", não um cartaz
   de terror.
   ([manual LG VCR](https://gscs-b2c.lge.com/downloadFile?fileId=KROWM000011912.pdf),
   [r/analoghorror](https://www.reddit.com/r/analoghorror/comments/1mkkopp/is_there_anything_i_should_change_with_my_third/))
4. **Sem estática 24/7, sem texto vermelho de "ERROR" barato, sem sobrepor
   texto ao OSD.** A fita é limpa na maior parte do tempo; o dano é exceção.
   Texto de OSD colidindo com título de vídeo é o erro mais apontado.
   ([r/analoghorror](https://www.reddit.com/r/analoghorror/comments/1mkkopp/is_there_anything_i_should_change_with_my_third/),
   [r/analoghorror](https://www.reddit.com/r/analoghorror/comments/1fsazo/)) — e regra do projeto: OSD nunca cruza texto legível.
5. **Formato/proporção é parte do dispositivo.** A comunidade discute 4:3 vs
   16:9 sem consenso, mas é unânime que a fita "pensa" em 4:3/480 linhas. Para
   o DreamMaze (jogo 16:9 moderno) a decisão está na §3.4.
6. **Tipografia diegética.** Em terror, a fonte de HUD tende a ser a do
   aparelho (como as fontes de camcorder de *Outlast*), não uma fonte decorativa.
   ([99designs — gaming fonts](https://99designs.com/blog/design-history-movements/gaming-fonts/))

### 1.2 Jogos/filmes que acertam (para estudar, não copiar)

| Referência | O que emprestar (ideia) | Fonte |
|---|---|---|
| **Outlast (2013)** | O HUD é o visor: `STBY` (topo esq.) ↔ `REC`, barra `W——T` (topo centro), bateria hachurada (topo dir.), bloco `HD / AUTO / F2.4` + ícone de olho para NV (canto inf. dir.), **centro vazio**, cinza-LCD monocromático, tudo em caixa alta espaçada. A camcorder também é a mecânica (bateria finita, zoom, NV). | [Frames Cinema Journal — Hoedt](https://framescinemajournal.com/article/this-footage-is-yet-to-be-found-outlast-and-the-found-footage-aesthetic/), [Outlast Wiki — Camcorder](https://outlast.fandom.com/wiki/Camcorder), [recriação da UI no r/outlast](https://www.reddit.com/r/outlast/comments/18xkwnf/i_remade_the_camcorder_ui/) |
| **Outlast 2** | 3 modos de visão (câmera desligada / ligada / infravermelho), bateria com 2 estados, slider de zoom, microfone com gráfico para localizar inimigos. | [vídeo-ensaio "Outlast 2 - User Interface"](https://www.youtube.com/watch?v=qzZVAitUQxM) |
| **Resident Evil 7** | Fitas VHS com rótulo escrito ("Derelict House Footage — Dulvey, June 1") reproduzidas numa TV; a fita é uma **seção jogável** com a interface da gravação (scanlines/leve blur). A posse da fita é diegética (item de inventário). | [VICE — VHS, Resident Evil and the Found Footage Tradition](https://www.vice.com/en/article/vhs-resident-evil-and-the-found-footage-tradition/), [RE Wiki — Derelict House Footage](https://residentevil.fandom.com/wiki/%22Derelict_House_Footage%22) |
| **Kits de UI found footage** (referência de vocabulário de OSD, não de arte) | Inventário de estados reais de OSD: `REC` piscando / `STBY`, `SP`, bateria piscando quando baixa, minutos restantes de fita, data/hora correndo, contador, barra `W-T`, marcas de canto e cruz central (heyheythere VHS UI); `PLAY ▶ / PAUSE / STOP / EJECT / FF / REW / REC`, contador, barra de tracking, "12:00" piscando, slow motion e camadas de dano (tracking band, head-switching noise, dropout, snow, static burst, vertical roll, scanlines, interlace flicker, CRT vignette, chroma bleed); menus de VCR azul + 61 overlays de camcorder/VCR (Lowbit Lab); overlay de camcorder 1920×1080 (PLAY/REC/data/timecode/cantos), botões, slots e barras (DEAD CHANNEL); tela de título "PRESS ANY BUTTON", menu, pausa que mostra PAUSE do VCR, morte em tela azul NO SIGNAL com REBOVINAR (SaucyCandy). | [heyheythere VHS UI](https://heyheythere.itch.io/vhs-ui), [Lowbit VHS & Camcorder Overlays](https://lowbitlab.itch.io/vhs-camcorder-overlays), [Lowbit Analog Horror UI Kit](https://lowbitlab.itch.io/analog-horror-ui-kit), [DEAD CHANNEL](https://nitecritterfx.itch.io/dead-channel-ui), [SaucyCandy](https://saucycandy.itch.io/vhs-horror-ui-kit-unity) |
| **VCR/camcorder reais** | OSD de VCR dos anos 80/90: `PLAY ▶`/`SP` no topo esquerdo, contador `0:00:00` no topo direito, data no canto; menu = **tela azul** com lista numerada e seleção em bloco invertido; `PAUSE ❚❚` pisca; tracking distorce uma faixa horizontal; noise de comutação de cabeça na base do quadro. | [manual LG](https://gscs-b2c.lge.com/downloadFile?fileId=KROWM000011912.pdf), [Rescroll — VHS overlay maker](https://www.rescroll.ai/tools/vhs-overlay-maker), [Movavi — VHS look](https://www.movavi.io/vhs-effect-2/) |
| **Bancos de referência** | Game UI Database (filtrar por HUD/menu/pause; tem Outlast/RE7) e Interface In Game para conferir composição e tamanhos; HUDS+GUIS para HUDs diegéticos. | [Game UI Database](https://www.gameuidatabase.com/), [Interface In Game](https://interfaceingame.com/), [HUDS+GUIS](https://www.hudsandguis.com/) |
| **Fontes** | **VCR OSD Mono** (Riciery Leal — 100% grátis, inclusive comercial; autor confirmou) é a cara do OSD; alternativas OFL: **VT323** (Peter Hull) e **DotGothic16** (Fontworks); **Pixel Operator** (Jayvee Enaguas) é **CC0**. | [DaFont — VCR OSD Mono](https://www.dafont.com/vcr-osd-mono.font), [DaFont comentários](https://www.dafont.com/font-comment.php?file=vcr_osd_mono), [VT323](https://fonts.google.com/specimen/VT323), [DotGothic16](https://github.com/fontworks-fonts/DotGothic16), [catálogo osd-fonts](https://github.com/rotordeck/osd-fonts) |

---

## 2. O sistema: "A Fita é o Meio" — 4 dispositivos, 4 superfícies

| Superfície | Dispositivo (quem escreve na tela) | Estados que o OSD pode mostrar | Tipografia | Paleta |
|---|---|---|---|---|
| **Jogo (HUD)** | **Camcorder** que Carlito carrega e opera | `STBY` ↔ `REC ● 0:00:00`, `SP`, `FITA 01`, zoom `W——T`, bateria (células hachuradas), `HD / AUTO / F2.4`, ícone de olho (NV), data/hora | VCR OSD Mono (OSD) + IBM Plex Mono (prompts, se precisar) | cinza-LCD `#B4BCAF`, REC `#D0342C`, data `#D9B24A`, sombra preta 1 px |
| **Menu principal, seleção de fita, pausa, fim de fita** | **VCR** (aparelho da T.U.R.) reproduzindo a fita | `PLAY ▶`, `PAUSE ❚❚`, `STOP ■`, `REW ◀◀`, `FF ▶▶`, `SP`/`LP`, contador `0:00:00`, data, "SEM SINAL", "FIM DA FITA", menu azul numerado | VCR OSD Mono em 48–120 px; rótulo manuscrito (Special Elite) só na etiqueta física da fita | OSD branco `#F2F1EA`, tela azul VCR `#182A8C`, REC/vermelho de etiqueta `#A83228`, papel de etiqueta `#E7DFC6` |
| **Terminal / desktop KALI-OS** | **Monitor CRT** filmado pela camcorder | fósforo verde/âmbar do terminal + OSD de gravação nos cantos (`REC`, data) | IBM Plex Mono (existente) | fósforo `#A6B79A`/`#C9A227` (canon mantido) |
| **Documentos, mapa, notas, inspeção** | **Papel filmado** em close pela camcorder | OSD de gravação por cima: `REC ●` ou `❚❚ PAUSA`, timecode do trecho, `FITA 01`, zoom `T` | Corpo em Cormorant Garamond (existente); anotações em Special Elite; OSD em VCR OSD Mono | papel `#D8C9A4`, tinta `#1B1712`, OSD `#F2F1EA` com sombra |

**Regras de coerência (não violar):**
- Um OSD por superfície. **Nunca** `REC` + `PLAY` juntos; `REC` só na camcorder
  gravando; `PLAY/PAUSE` só no VCR reproduzindo.
- O OSD de VCR de reprodução é **branco com sombra preta** (não é cinza-LCD).
  O OSD da camcorder é **cinza-LCD esverdeado** (visor de LCD, não emissivo).
  A data é âmbar. Só o `REC ●` e o `❚❚` piscam.
- **Nada de UI no centro.** Centro é imagem: objeto, papel, corredor.
- **Nada de painel/blur/card/gradiente suave.** Fundo é vídeo: preto com grão,
  frame congelado, tela azul chapada.
- A UI do jogo **não tem marca**: quem assina é o aparelho (`SP`, `HD`, `F2.4`)
  e a etiqueta manuscrita da fita.
- Arte da T.U.R. (carimbos, etiquetas, fichas) é **física**: papel com tinta,
  não texto de interface.

---

## 3. Tokens e tipografia

### 3.1 Cor (found footage)

| Token | Hex | Uso |
|---|---|---|
| `TAPE_BLACK` | `#070806` | fundo de vídeo, letra-preta do quadro |
| `LCD_OSD` | `#B4BCAF` | OSD da camcorder (cinza-LCD esverdeado) |
| `OSD_WHITE` | `#F2F1EA` | OSD de VCR (PLAY/PAUSE/menus) |
| `OSD_SHADOW` | `#000000` | sombra dura 1 px (deslocada +1,+1) ou contorno — nunca glow |
| `VCR_BLUE` | `#182A8C` | tela de menu/standby do VCR |
| `REC_RED` | `#D0342C` | ponto REC, aviso gravando |
| `DATE_AMBER` | `#D9B24A` | data/hora estampada, contador quando em pausa |
| `NV_GREEN` | `#9DFF9A` | imagem da visão noturna (não é cor de HUD) |
| `LABEL_PAPER` | `#E7DFC6` | etiqueta de fita, fita adesiva, ficha |
| `LABEL_INK` | `#1D1A15` | caneta permanente na etiqueta |
| `MARKER_RED` | `#A83228` | caneta vermelha (marcações, "NÃO VIRE") |
| `PAPER` / `PAPER_INK` | `#D8C9A4` / `#1B1712` | documento (mantido do canon) |

Fora de uso: teal `#6FD3C0`, dourado brilhante, neon, magenta, roxo; também
**fora** o "blur de fundo" em modais (trocar por frame congelado do jogo com
ruído/interlace, ou tela azul/dados).

### 3.2 Tipografia

| Papel | Fonte | Corpo/tamanho a 1080p |
|---|---|---|
| **OSD do aparelho** (REC, contador, zoom, menus de VCR, prompts) | **VCR OSD Mono** (grátis p/ comercial; coroa/maiúscula; sem kerning fino) | 24–32 px em prompts; 36–48 px em listas de menu; 72–120 px em `PLAY ▶`/`PAUSE ❚❚` e contador |
| **Etiqueta manuscrita** (nome da fita, "CARLITO PASCOAL", "NÃO VIRE", marcadores) | **Special Elite** (já no projeto) — pode ser "estragada" com leve rotação e sublinhado grosso | 36–64 px sobre papel |
| **Documento/leitura** (corpo de texto, cartas) | **Cormorant Garamond** (existente) | ≥ 26 px em tela; papel pode ter zoom |
| **Terminal/desktop** | **IBM Plex Mono** (existente) | 16–20 px (80 colunas) |
| **Usar com parcimônia** | Cinzel / Barlow Condensed / Oswald (existentes) — só em carimbos/signage físicos da T.U.R. e placas, **nunca** em menu | — |

> **Status nos conceitos v2 (18/12):** os mockups HTML usaram **Oswald 600/700** como face
> OSD provisória (já em `assets/fonts/`) + IBM Plex Mono para dados. Na implementação,
> trocar por **VCR OSD Mono** (grátis p/ comercial; baixar `VCR_OSD_MONO_1.001.ttf` e
> registrar crédito a Riciery Leal) ou, se o TTF não estiver disponível, **VT323** (OFL).

Regras: `text-shadow: 1px 1px 0 #000` nos OSDs (como o shadow de 1 clique de
OSD real); **sem** anti-alias suave — o OSD é bloco; caixa alta; não use
typewriter/Cinzel em menu; não use Barlow/Oswald em OSD.

### 3.3 Textura de vídeo (o que fazer e o que não fazer)

- **Sempre:** grão fino de fita (opacidade ≤ 8%), scanlines sutis (2 em 2 px,
  ≤ 15%), leve chroma bleed (1–2 px em bordas vermelhas/brancas), vinheta
  circular leve, poeira/riscos ocasionais, `head-switching noise` nos 16–20 px
  de baixo do quadro (faixa de ruído/entrelaçado), time-base wobble 0–1 px.
- **Às vezes (gatilho de tensão/evento):** tracking band (uma faixa horizontal
  que sobe e distorce ~4–8 px, por 0,4–1,5 s), vertical roll de 2–4 quadros,
  dropout branco curto, static burst na troca de tela.
- **Nunca:** estática o tempo todo; "filme queimado" com riscos verticais
  brancos; repetição infinita de glitch; `REC`/`ERROR` vermelho grande no
  centro; embaçar texto legível; escurecer a cena inteira para "simular fita".
- **Limite de legibilidade:** os artefatos podem cruzar a cena, **nunca** o OSD
  ou o texto; o OSD fica por cima do efeito (é escrituração do aparelho, não
  parte da fita). Exceção: eventos narrativos raros (interferência de "Ele")
  podem atingir o OSD por 0,3–0,6 s.

### 3.4 4:3 ou 16:9?

- **Default recomendado:** quadro 16:9 completo (o jogo é 16:9), com **marcas
  de câmera e OSD** dentro da margem segura (5% = 96 × 54 px a 1080p); a fita é
  tratada como "cópia em widescreen" (VHS widescreen existiu; camcorders
  16:9 idem).
- **Opção de acessibilidade/estilo:** "Moldura 4:3 original" — pilar negro
  lateral com o OSD dentro do 4:3 (aspecto mais found footage). Fica em
  Opções → Exibição, não é default.
- Menus de VCR (tela azul) podem ser 4:3 com barras laterais (o VCR é 4:3) —
  isso é *coerente* com o aparelho e não limita a jogabilidade.

---

## 4. Layout por tela (1920 × 1080, margem segura 96 × 54 px)

### 4.1 Menu principal — VCR sobre fotograma congelado
- **Fundo:** um fotograma do jogo (ex.: corredor do Cap.1) **congelado**, com
  grão/scanlines e um `PAUSE ❚❚` OSD piscando devagar no topo esquerdo; sem
  blur gaussiano. Alternativa de abertura: 0,6 s de tela azul do VCR + "PLAY ▶"
  que some, então o fotograma entra com um static burst (2–6 quadros).
- **Título:** etiqueta de fita física (papel `LABEL_PAPER` com "DREAMMAZE — FITA
  01" em Special Elite, fita adesiva, canto rasgado) em cima do fotograma, à
  esquerda; abaixo dela, em OSD: `FITA 01 — CARLITO PASCOAL   SP   0:00:00`.
- **Lista (esquerda, abaixo da etiqueta):** `1 NOVO JOGO`, `2 CONTINUAR`,
  `3 OPÇÕES`, `4 CRÉDITOS`, `5 SAIR` em VCR OSD Mono 44 px. **Seleção =
  bloco invertido** (texto preto `#070806` sobre barra `OSD_WHITE`), como menu
  de VCR de verdade — nada de brilho/teal/sublinhado. Item desabilitado
  (`CONTINUAR` sem save) fica `MUTED` e sem bloco.
- **Cantos:** topo direito `18. DEZ. 2026  PM 11:42` (data/hora da lore, âmbar;
  o `:` pisca 1 Hz); inferior esquerdo `▲▼ SELECIONAR   ENTER CONFIRMAR   ESC
  VOLTAR` (22 px); inferior direito `SP` e o contador.
- **Movimento/som:** seta muda o bloco na hora (sem tween); a cada passo, clunk
  seco de tecla do painel do VCR + motorzinho; confirmar = "clac" + burst de
  ruído de 3 quadros e corte para a próxima tela. Nenhum fade suave.

### 4.2 HUD de jogo — visor da camcorder (estilo Outlast, aparelho nosso)
- **Sem** barra de vida/stamina/minimapa; **centro vazio**; tudo nos cantos.
- **Topo esquerdo:** `STBY` (cinza-LCD, 26 px, letras espaçadas) em descanso;
  ao gravar (F), vira `REC ● 0:00:12` (ponto vermelho 12 px piscando 1 Hz,
  timecode contando; embaixo, menor `SP   FITA 01`).
- **Topo centro:** `W [▭     ] T` — barra de zoom vazada 360 px, cursor bloco
  deslizando (se houver zoom de gameplay; senão, só aparece quando a câmera
  foca algo).
- **Topo direito:** bateria — contorno retangular 88×40 px com polo à esquerda
  e 4 células hachuradas (`///`) esvaziando; uma célula acesa pisca 1 Hz
  quando ≤ 15%; quando NV está ligado, o consumo dobra e o ícone "pisca
  rápido" por 1 s.
- **Inferior direito (pilha, alinhada à direita):** `HD` ladeado por 4 marcas
  de perfuração de cada lado; `AUTO` em bloco invertido (cinza sobre LCD,
  texto preto); `F2.4`; e o ícone de **olho em retângulo arredondado** quando
  a visão noturna está ativa (senão, ausente).
- **Inferior esquerdo:** data/hora estampada `12. OUT. 1998  PM 09:14` (ânbar,
  28 px) — a lore decide a data; e o contador de fita `0:07:41` pequeno acima.
- **Centro:** 4 marcas finas de canto de foco (só quando mirando um interativo,
  cobrindo o objeto) + cruz de foco de 12 px; poeira na lente (2–4 pontos
  escuros estáticos em coordenadas aleatórias por sessão); "respiração" de
  autofoco (barras de foco abrem/fecham 0,3 s) ao mudar de objeto próximo.
- **Prompt de interação:** `▸ [E] ABRIR PORTA` em OSD, 28 px, piscando o `▸`
  1 Hz; **sem caixa**, sombra 1 px; fica na linha da base (y ≈ 860).
- **Rótulo de lugar/dia:** por 2,5 s ao entrar num espaço, uma linha de OSD
  titulada `INT. CORREDOR — SUBSOLO` (como o *titler* da câmera) aparece sob o
  `REC` e some com um wipe de degraus de 4 px. Não é permanente.
- **Subcategoria (áreas de texto):** legendas em IBM Plex Mono 30 px sobre
  backplate preto 70%, acima do prompt; nunca colidem com OSD.
- **Modo NV:** muda o *vídeo* (monocromático verde, grão, vinheta, alcance
  limitado), não a cor do OSD; o OSD continua cinza-LCD (como recriação do
  Outlast mostrou).
- **Modo "gravação" (F):** REC pisca, anel de gravação na tela, som de motor da
  câmera aumenta de leve e a bateria drena.

### 4.3 Inventário — "Acervo de Fitas" (o novo inventário, com mecânicas)
Conceito: você **não abre uma mochila**; você abre o **acervo de provas da
T.U.R.** num VCR. Uma tela, três zonas (sem cards arredondados):

```
┌──────────────────────────────────────────────────────────────────────┐
│ ACERVO — FITA 01                  PROVAS 03/08         ❚❚ PAUSA     │
│ ──────────────────────────────────────────────────────────────────── │
│  FITAS                     ┌──────── janela 4:3 ────────┐   PROVA 03 │
│  ▸ FITA 01 CARLITO         │  fotograma do trecho marcado  │   CHAVE DO │
│    FITA 02 ORIBELA         │  (com OSD 00:14:22 SP)        │   ARQUIVO  │
│    FITA 03 KALI            └───────────────────────────────┘   [etiqueta│
│    ▸ 00:14:22  CAPTURA                                          de papel]│
│                                                                          │
│  ▸ ITEM 01  CHAVE DO ARQUIVO   — etiqueta manuscrita     [USAR] [JUNTAR]│
│  ▸ ITEM 02  FITA 01            — "CARLITO PASCOAL"      [EXAMINAR]      │
│  ▸ ITEM 03  PILHA 01           — bateria alcalina        [MARCAR]       │
│                                                                          │
│ ▲▼ SELECIONAR  ENTER ABRIR  J JUNTAR  E USAR  ESC FECHAR                │
└──────────────────────────────────────────────────────────────────────┘
```

- **Dispositivo:** VCR de arquivo: fundo `TAPE_BLACK` com grão; à esquerda a
  estante de fitas (FITA 01–03, com etiqueta manuscrita mini), centro a
  **janela 4:3 de captura** (fotograma congelado do trecho, com `❚❚ PAUSA` e
  timecode), à direita/embaixo a **lista de provas** com etiqueta de papel e
  numeração OSD (`PROVA 03`). O foco é um **bloco invertido** de OSD.
- **Abas deixam de ser "pill tabs" de site:** viram duas teclas físicas de VCR
  desenhadas como OSD: `[F1] FITAS` e `[F2] PROVAS` (ou L1/R1 no gamepad) no
  topo; a ativa fica com o bloco invertido.
- **Novas mecânicas de interação (found footage):**
  1. **EXAMINAR (inspeção em modo câmera):** abre a §4.4 — item em close com
     foco/zoom/rotação; pontos quentes (lupa) revelam anotações; `E MARCAR`
     fixa uma pista.
  2. **JUNTAR (combine):** seleciona item A, tecla JUNTAR, escolhe B: a janela
     4:3 divide em **split de telemetria** (A à esquerda, B à direita) com
     `COMBINAR? [ENTER] / [ESC]`; se dá certo, corta em static burst e o novo
     item aparece com `NOVO` piscando; se não, `NÃO COMBINA` em OSD por 0,8 s
     e o frame treme (time-base wobble de 2 px).
  3. **USAR / APLICAR no mundo:** o item fica "na câmera" (aparece no canto do
     HUD como `PROVA 03 ▸ CHAVE` acima do timecode) e ir até a fechadura; o
     prompt muda para `[E] USAR CHAVE DO ARQUIVO`. Arrastar com mouse para o
     alvo também funciona (slot de lupa na tela).
  4. **MARCAR TRECHO / REBOBINAR (seek):** a barra de "tempo" do inventário é
     um contador de fita `00:14:22`; ◀◀/▶▶ rebobinam as capturas registradas
     (gravações automáticas de eventos, estilo Outlast 2) e `MARCAR` cria um
     marcador de prova. Um contador de fita em `OSD` mostra a posição.
  5. **Quick slots = marcas 1–4:** a "carteira de papéis" do canon vira 4
     **marcadores numerados** (`1 ▭ 2 ▭ 3 ▭ 4 ▭`) no rodapé do HUD (não uma
     hotbar colorida); tecla 1–4 equipa; o marcador ativo fica invertido.
  6. **Estados de item:** `NOVO` (inverte/pisca 2 s), `USADO` (etiqueta
     riscada), `DANIFICADO` (etiqueta rasgada/queimada); `DESCARTAR` só com
     confirmação de 2 toques (não é ação de um clique).
- **Acessibilidade:** itens sempre com nome legível em texto (não só ícone);
  nenhuma mecânica exige segurar botão por muito tempo; `F1/F2` e L1/R1;
  escala de OSD em Opções.

### 4.4 Inspeção de item — zoom da câmera no objeto
- Fundo: preto com grão + poeira de lente; objeto em spotlight frio (o
  material já renderizado do jogo, não desenho 2D).
- OSD: `REC ● 0:00:12` (topo esq.), `W [▭   ▲] T  ZOOM 1,6×` (topo centro — a
  mesma barra do HUD), `FITA 01` (topo dir. pequeno), data (canto inf. dir.).
- Colchetes de foco nos 4 cantos do objeto (expandem quando em foco).
- Etiqueta manuscrita no rodapé esquerdo: `PROVA 03 — CHAVE DO ARQUIVO` sobre
  papel (com fita adesiva); abaixo, OSD: `◀ ▶ GIRAR   ▲▼ ZOOM   E MARCAR   ESC
  VOLTAR`.
- Interação: mouse/analógico gira (rotação limitada, com "clunk" e ruído de
  servo ao passar por 90°), roda/trigger dá zoom (com foco caçando por 0,3 s),
  pontos quentes (lupa OSD `⊕`) abrem anotações/manchas/detalhes.

### 4.5 Leitura de documento — papel filmado
- O papel (arte já existente em `assets/docs`, ≥36 designs) aparece **como
  está**: nítido, legível, levemente inclinado, com sombra de luz prática;
  sobre ele, só o que a câmera escreveria: `❚❚ PAUSA  00:14:22` (topo esq.),
  `FITA 01 / TRECHO 2 DE 4` (topo dir.), data (canto inf. dir.), colchetes de
  foco nos cantos da folha.
- Zoom com roda/E (a folha amplia dentro da moldura, sem perder nitidez);
  `◀ ▶ VIRAR PÁGINA` (o papo vira com corte seco + 2 quadros de blur/tracking),
  `ESC FECHAR`. Sem typewriter, sem fade; o texto é lido por leitura direta.
- Nenhum painel de UI por cima do papel; o OSD fica na margem fora da folha.

### 4.6 Pausa — `❚❚ PAUSE` do VCR
- O fotograma do jogo congela (não desfoca): ruído de grão para de pular, mas
  o interlace "pisca" a cada ~2 s num filete; `❚❚ PAUSE` (96 px, piscando 1 Hz)
  no topo esquerdo; contador `0:07:41` topo direito; `SP` abaixo; data inf.
  dir.; a etiqueta da fita (`FITA 01 — CARLITO PASCOAL`, manuscrita) fica
  visível no rodapé esquerdo como se fosse a fita no aparelho.
- Lista: `CONTINUAR`, `REBOBINAR AO ÚLTIMO MARCO` (volta ao checkpoint? ou
  `REINICIAR FITA`), `OPÇÕES`, `FECHAR A FITA` (sair para o menu). Seleção em
  bloco invertido. `OPÇÕES` abre lista legível de OSD (volume com barras
  `▮▮▮▮▯`, sensibilidade, escala de OSD, legendas, OSD legível, moldura 4:3,
  fotossensibilidade) — configuração **convencional** (regra da skill: não
  esconder acessibilidade atrás de diegese).
- Fundo dos menus de opções: tela azul do VCR (`VCR_BLUE`) com texto branco,
  como menu de aparelho — sem imagens, sem cards.

### 4.7 Mapa — o mapa de papel filmado
- Mantém o canon (planta em papel, desenhada pela grade de colisão, com
  legenda de portas e `VOCÊ`). Enquadramento de câmera: papel no centro com
  leve perspectiva, luz prática, sombra da mão da câmera (opcional).
- OSD por cima: `❚❚ PAUSA  00:31:08` (topo esq.), `FITA 01 — SETOR 04` (topo
  dir.), data; colchetes de foco; `ESC FECHAR`.
- Nada de minimapa, bússola, pino de inimigo; a marca do jogador é seta de
  tinta desenhada no papel.

### 4.8 Desktop KALI-OS — a tela do laptop filmada
- O desktop continua sendo o mesmo do canon (Janela, ícones, programs), mas o
  frame inteiro é **uma gravação da câmera**: OSD de camcorder por cima
  (`REC ● 0:02:33`, bateria, data), vinheta CRT, moiré/scanlines do LCD, um
  flicker de sincronia de 1 quadro a cada 8–12 s. O cursor é o cursor do
  KALI-OS; foco/teclado iguais aos de hoje.
- Transição de entrada/saída: a câmera "enquadra" o laptop — 3 quadros de
  autofoco + clunk.

### 4.9 Teclado / cadeado — o zoom da câmera
- Câmera em `T` (tele): colchetes de foco nos dígitos, OSD `REC ●`, `ZOOM
  3,2×`, data; a digitação aparece como blocos invertidos de OSD
  (`▮ ▮ ▮ _`), e `ENTER CONFIRMAR` / `ESC` na base. Erro: frame treme 2 px e
  `CÓDIGO INVÁLIDO` pisca 2×.

### 4.10 Fim de fita / morte (extra)
- **Morte:** a imagem "estoura" (static burst, vertical roll) → tela azul
  `SEM SINAL` → `REBOBINANDO ◀◀` com contador subindo ao contrário → volta ao
  checkpoint com o OSD `PLAY ▶` por 2 s. (Equivalente ao "REWIND" do
  SaucyCandy, com a mecânica de fita do nosso jogo.)
- **Fim de capítulo:** `FIM DA FITA` na tela azul, contador `0:00:00`, opção
  `[ENTER] PRÓXIMA FITA` / `[ESC] MENU`.

---

## 5. Movimento e som

- **Cortes secos.** Nenhum fade/tween de UI: o OSD aparece/seca; transição de
  tela = static burst (2–6 quadros), vertical roll (2–4 quadros) ou tracking
  band (0,4–0,8 s). Duração total ≤ 250 ms.
- **Piscar** em 1 Hz (fase global compartilhada por todos os elementos que
  piscam; 50% duty). `PAUSE` de VCR pisca; `PLAY ▶` aparece por 2–3 s e some
  (como VCR real).
- **Micro-movimento:** OSD estático (seguro) com jitter de 0–1 px ocasional
  (a cada 4–9 s, 1 quadro); a **imagem** tem mais vida (grão, interlacing,
  tracking em tensão).
- **Som (a cargo do audio-design, mas é UI):** clunk de tecla de painel no
  foco (não "click" de web), "clac" no confirmar, whir do motor do VCR no
  PLAY/REW/FF (0,3–0,8 s), bipes de OSD curtos no NCV, motor da câmera em loop
  suave enquanto `REC`, estática curta na troca de tela. Volume de UI em barra
  própria nas opções.
- **Fotossensibilidade:** opção reduz o piscar para troca de opacidade e corta
  roll/burst para ≤ 2 quadros.

---

## 6. Acessibilidade e legibilidade (não negociável)

- OSD de prompt ≥ 24 px / 1080p; listas de menu ≥ 36 px; contador/telemetria ≥
  22 px; texto de documento ≥ 26 px. Contraste OSD vs. imagem: sombra dura 1 px
  e/ou contorno garante leitura sobre luz estourada.
- Opções → **OSD legível**: reduz grão/chroma/tracking a ~25% e desliga o
  jitter; **Escala de OSD** 100/125/150%; **Moldura 4:3 original**; **Legendas**
  liga/desliga; **Fotossensibilidade**.
- Toda ação com mouse tem tecla equivalente; foco sempre visível (bloco
  invertido); foco nunca nulo; `ESC` fecha; `ENTER` confirma; gamepad L1/R1
  para abas, D-pad para lista.
- Não esconder Opções/Acessibilidade atrás de puzzle ou de objeto diegético.

---

## 7. Notas de implementação (Godot 4.7 — não implementado ainda)

- **Camadas:** `CanvasLayer 5` (efeito de fita full-screen: `ColorRect` com
  shader `hint_screen_texture` — grão, scanlines, chroma, tracking,
  head-switch), `CanvasLayer 10` (OSD/HUD: Labels com tema VCR OSD Mono, sem
  StyleBox arredondado, sombra dura via `font_shadow` 1/1/0), `CanvasLayer 20`
  (menus VCR/tela azul), `CanvasLayer 30` (documentos/inspeção em 4:3 se
  moldura ativada). HUD atual (`scripts/hud.gd`, `assets/ui/v3/*`) deve ser
  refeito por cima desse desenho; não reaproveitar `hud_frame_1920.png` nem os
  ícones atuais (são da v2 "teal").
- **Fonte:** baixar `VCR_OSD_MONO_1.001.ttf` (grátis/comercial; crédito ao autor
  Riciery Leal em CREDITS) e opcionalmente `VT323-Regular.ttf` (OFL) como
  fallback; registrar em `CREDITS.md`. Importar com `antialiasing=0` /
  `hinting=none` e `subpixel_positioning=disabled` para cara de bitmap.
- **Piscar:** `var phase := fmod(Time.get_ticks_msec() / 1000.0, 1.0) < 0.5`
  (sem Timer por elemento); pausa de mundo não para o piscar do menu.
- **Tracking/burst:** parâmetros do shader (`tracking_y`, `roll_offset`,
  `burst`) animados por `Tween` de duração 0,2–0,6 s; `OSD legível` multiplica
  por 0,25; `fotossensibilidade` limita a 2 quadros.
- **Moldura 4:3:** `SubViewport` 1440×1080 com o jogo e barras laterais de 240
  px desenhadas por cima; OSD dentro do 4:3. Sem moldura, OSD nas margens de
  96×54 px.
- **Documentos:** `assets/docs/*` já são as artes finais dos papéis — o leitor
  só adiciona moldura de OSD e zoom; não redesenhar.
- **Testes:** capturar 1280×720, 1920×1080, 2560×1080 (OSD nunca corta nem
  invade); verificar foco com mouse desconectado; verificar que OSD nunca
  cruza texto de documento; comparar contraste sobre o frame mais claro e o
  mais escuro do jogo.

---

## 8. Anti-checklist "vibecoded" (reprovar se aparecer)

- ❌ Acento teal/ciano ou qualquer cor de "marca" moderna; gradiente de fundo.
- ❌ Cards, cantos arredondados, sombras suaves, glassmorphism/blur em modal.
- ❌ Lista flutuante sobre cena desfocada sem aparelho/OSD.
- ❌ Hover animado (scale/glow) em botões; seleção que não seja bloco
  invertido/`▶`/piscar.
- ❌ `REC` junto com `PLAY`; `REC` em tela de reprodução; `ERROR` vermelho
  grande; estática 24/7; texto por cima de texto.
- ❌ Fonte decorativa (Cinzel, Barlow, Oswald) em OSD/menu; handwriting em
  prompt.
- ❌ Ícones genéricos de biblioteca (Material/FontAwesome) — ícones só se
  desenhados em pixel-OSD (12×12/16×16, 1 bit) conforme o aparelho.
- ❌ Interface "site": abas pill, breadcrumbs, toasts, badges, filtros.
- ✅ Dispositivo + estado + limitação; frio, oficial, 1-bit; fita rara, dano
  raro; papel e manuscrito só onde é físico; legibilidade sempre.

---

## 9. Decisões em aberto (default proposto — confirmar na aprovação)

1. **Default 16:9** com opção 4:3 original no menu (não 4:3 obrigatório).
2. **Título DREAMMAZE** como etiqueta manuscrita na fita (com o OSD `PLAY`
   acima) em vez de logo em Cinzel.
3. Aposentar **Cinzel** e **Barlow/Oswald** de todas as telas de UI; ficam
   apenas em placas/carimbos físicos do mundo.
4. Data/hora estampada: usar a data da lore (definir com o roteiro; sugestão
   desta rodada: `12. OUT. 1998  PM 09:14`, ano a confirmar).
5. Inventário: manter as duas teclas `FITAS` e `PROVAS` (ou o inventário
   único com a janela de captura do VCR). A lista de itens é a "carteira de
   papéis" do canon reestilizada como etiquetas de prova.
6. Adotar `VCR OSD Mono` (grátis p/ comercial; crédito) como fonte de OSD.

---

## 10. Referências bibliográficas desta direção (todas conferidas no índice/HTTP)

- [Frames Cinema Journal — Madelon Hoedt, "This Footage is Yet to be Found: Outlast and the Found Footage Aesthetic"](https://framescinemajournal.com/article/this-footage-is-yet-to-be-found-outlast-and-the-found-footage-aesthetic/)
- [Outlast Wiki — Camcorder](https://outlast.fandom.com/wiki/Camcorder) (STBY vs REC: 0:00:00 na demo; bateria/zoom/NV)
- [YouTube — "Outlast 2 - User Interface | Video Essay"](https://www.youtube.com/watch?v=qzZVAitUQxM) (3 modos, zoom W-T, bateria, microfone)
- [r/outlast — "I remade the camcorder ui!"](https://www.reddit.com/r/outlast/comments/18xkwnf/i_remade_the_camcorder_ui/) (descrição do layout: STBY, W-T, bateria hachurada, HD/AUTO/F2.4, olho NV)
- [VICE — "VHS, Resident Evil, and the Found Footage Tradition"](https://www.vice.com/en/article/vhs-resident-evil-and-the-found-footage-tradition/)
- [Resident Evil Wiki — "Derelict House Footage"](https://residentevil.fandom.com/wiki/%22Derelict_House_Footage%22)
- r/analoghorror: [how to start an analog horror game](https://www.reddit.com/r/analoghorror/comments/1ps3u7c/how_to_start_the_development_of_an_analog_horror/), [does this look like VHS?](https://www.reddit.com/r/analoghorror/comments/1h344vz/does_this_look_like_vhs_how_can_i_make_it_better/), [teaser critique](https://www.reddit.com/r/analoghorror/comments/1qa1znb/my_teaser_trailer_for_my_analog_horror/), [third episode](https://www.reddit.com/r/analoghorror/comments/1mkkopp/is_there_anything_i_should_change_with_my_third/)
- [heyheythere — VHS UI (camcorder/VCR/CCTV OSD)](https://heyheythere.itch.io/vhs-ui), [Lowbit — VHS & Camcorder Overlays](https://lowbitlab.itch.io/vhs-camcorder-overlays), [Lowbit — Analog Horror UI Kit](https://lowbitlab.itch.io/analog-horror-ui-kit), [DEAD CHANNEL](https://nitecritterfx.itch.io/dead-channel-ui), [SaucyCandy — VHS Horror UI Kit](https://saucycandy.itch.io/vhs-horror-ui-kit-unity)
- [LG VCR manual (OSD, SP/LP, PLAY, tracking)](https://gscs-b2c.lge.com/downloadFile?fileId=KROWM000011912.pdf), [Rescroll VHS overlay maker](https://www.rescroll.ai/tools/vhs-overlay-maker), [Movavi VHS guide](https://www.movavi.io/vhs-effect-2/)
- [Game UI Database](https://www.gameuidatabase.com/), [Interface In Game](https://interfaceingame.com/), [HUDS+GUIS](https://www.hudsandguis.com/)
- [DaFont — VCR OSD Mono](https://www.dafont.com/vcr-osd-mono.font) + [confirmação de uso comercial pelo autor](https://www.dafont.com/font-comment.php?file=vcr_osd_mono), [VT323 (OFL)](https://fonts.google.com/specimen/VT323), [DotGothic16 (OFL)](https://github.com/fontworks-fonts/DotGothic16), [osd-fonts catalog](https://github.com/rotordeck/osd-fonts)
- [99designs — gaming fonts](https://99designs.com/blog/design-history-movements/gaming-fonts/)

---

## 11. Conceitos visuais desta rodada

Ver `docs/img/gui-conceito/` (10 PNGs 1920×1080 em found footage + contact sheet) e o
documento `docs/PESQUISA-GUI-FOUND-FOOTAGE-2026-12-18.md` (59 fontes, tabela de telas
e especificação). O conjunto anterior reprovado está em `docs/img/gui-conceito-v1-generico/`
para registro do antes/depois.

**Revisão de QA (18/12, mesmo dia):** a primeira versão do conceito 03 (inventário)
era uma grade 4×4 de cartões + abas + quick-access em cards — a inspeção visual
apontou que ainda lia como dashboard com skin de VCR. O 03 foi refeito pelo agente
principal como **índice de VCR**: lista de provas com timecode, teclas `F1/F2/F3`,
marcadores 1–4 em linha, etiquetas físicas FITA 01–03 no rodapé, `NOVO` em coluna
própria e ações em OSD puro (sem bordas). HTML e PNG regerados; contact sheet
atualizada. **Ajuste pendente conhecido:** face OSD dos conceitos = Oswald
(provisória; ver §3.2).

*Este documento descreve direção de arte e conceitos — nada disso está
implementado em `scripts/` ainda.*
